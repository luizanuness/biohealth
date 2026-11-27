
# =====================================================
# BioHealth | Suite automatizada de testes
# Modulo auxiliar de assertions MySQL - Versao 3
# Compativel com Windows PowerShell 5.1
# =====================================================


# =====================================================
# 1. Interpretar arquivos de casos de teste
# =====================================================

function Get-BioHealthTestCases {

    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $conteudo = Get-Content -LiteralPath $Path -Raw

    $padrao = '(?ms)^-- CASE ([A-Z]+-\d+)[ \t]*\|[ \t]*([^\r\n]+)\r?\n-- EXPECT (\d+)[ \t]*\r?\n(.*?)(?=^-- CASE |\z)'

    $casos = @(
        [regex]::Matches($conteudo, $padrao) |
            ForEach-Object {
                [PSCustomObject]@{
                    Id        = $_.Groups[1].Value
                    Descricao = $_.Groups[2].Value.Trim()
                    Esperado  = [int]$_.Groups[3].Value
                    Sql       = $_.Groups[4].Value.Trim()
                }
            }
    )

    $totalDeclarado = [regex]::Matches(
        $conteudo,
        '(?m)^-- CASE '
    ).Count

    if ($casos.Count -eq 0 -or
        $casos.Count -ne $totalDeclarado) {

        throw "Arquivo de testes invalido: $Path"
    }

    $duplicados = @(
        $casos |
            Group-Object Id |
            Where-Object { $_.Count -gt 1 }
    )

    if ($duplicados.Count -gt 0) {
        throw "Identificadores de teste duplicados."
    }

    foreach ($caso in $casos) {

        if ([string]::IsNullOrWhiteSpace($caso.Sql)) {
            throw "Comando SQL ausente: $($caso.Id)"
        }
    }


# Interpretar secoes opcionais de preparacao e pos-condicao.

foreach ($caso in $casos) {

    $sqlCaso = $caso.Sql
    $setup = ""
    $post = ""

    if ($sqlCaso -match '(?m)^-- SETUP[ \t]*\r?$') {

        $partesSetup = [regex]::Split(
            $sqlCaso,
            '(?m)^-- SQL[ \t]*\r?$'
        )

        if ($partesSetup.Count -ne 2) {
            throw "Secao SETUP invalida: $($caso.Id)"
        }

        $setup = (
            $partesSetup[0] -replace
            '(?m)^-- SETUP[ \t]*\r?$', ''
        ).Trim()

        $sqlCaso = $partesSetup[1].Trim()

        if ([string]::IsNullOrWhiteSpace($setup)) {
            throw "SETUP vazio: $($caso.Id)"
        }
    }

    $partesPost = [regex]::Split(
        $sqlCaso,
        '(?m)^-- POST[ \t]*\r?$'
    )

    if ($partesPost.Count -gt 2) {
        throw "Secao POST duplicada: $($caso.Id)"
    }

    if ($partesPost.Count -eq 2) {

        if ($caso.Esperado -ne 0) {
            throw "POST permitido apenas em casos positivos: $($caso.Id)"
        }

        $sqlCaso = $partesPost[0].Trim()
        $post = $partesPost[1].Trim()

        if ([string]::IsNullOrWhiteSpace($post)) {
            throw "POST vazio: $($caso.Id)"
        }
    }

    if ([string]::IsNullOrWhiteSpace($sqlCaso)) {
        throw "SQL vazio: $($caso.Id)"
    }

    $caso.Sql = $sqlCaso

    $caso | Add-Member `
        -NotePropertyName Setup `
        -NotePropertyValue $setup

    $caso | Add-Member `
        -NotePropertyName Post `
        -NotePropertyValue $post
}



    return $casos
}


# =====================================================
# 2. Executar cliente MySQL diretamente pelo .NET
# =====================================================

function Invoke-BioHealthMySql {

    param(
        [Parameter(Mandatory = $true)]
        [string]$MysqlExe,

        [Parameter(Mandatory = $true)]
        [string[]]$MysqlArgs,

        [Parameter(Mandatory = $true)]
        [string]$Sql
    )

    # Os argumentos atuais sao fixos e nao possuem
    # espacos internos ou aspas.

    foreach ($argumento in $MysqlArgs) {

        if ($argumento -match '[\s"]') {
            throw "Argumento MySQL nao suportado: $argumento"
        }
    }

    $utf8 = New-Object System.Text.UTF8Encoding($false)

    $configuracao = New-Object System.Diagnostics.ProcessStartInfo

    $configuracao.FileName = $MysqlExe
    $configuracao.Arguments = ($MysqlArgs -join " ")

    $configuracao.UseShellExecute = $false
    $configuracao.CreateNoWindow = $true

    $configuracao.RedirectStandardInput = $true
    $configuracao.RedirectStandardOutput = $true
    $configuracao.RedirectStandardError = $true

    $configuracao.StandardOutputEncoding = $utf8
    $configuracao.StandardErrorEncoding = $utf8

    $processo = New-Object System.Diagnostics.Process

    $processo.StartInfo = $configuracao

    try {

        if (-not $processo.Start()) {
            throw "Nao foi possivel iniciar o cliente MySQL."
        }

        # Capturar stdout e stderr de forma assincrona
        # para evitar bloqueio dos buffers do processo.

        $tarefaSaida = $processo.StandardOutput.ReadToEndAsync()
        $tarefaErro = $processo.StandardError.ReadToEndAsync()

        # Enviar SQL em UTF-8 sem BOM.

        $bytesSql = $utf8.GetBytes($Sql + "`n")

        $processo.StandardInput.BaseStream.Write(
            $bytesSql,
            0,
            $bytesSql.Length
        )

        $processo.StandardInput.BaseStream.Flush()
        $processo.StandardInput.Close()

        # Limite de espera: 60 segundos.

        if (-not $processo.WaitForExit(60000)) {

            $processo.Kill()
            $processo.WaitForExit()

            throw "Tempo limite de execucao MySQL excedido."
        }

        $saida = $tarefaSaida.GetAwaiter().GetResult()
        $erro = $tarefaErro.GetAwaiter().GetResult()

        return [PSCustomObject]@{
            Saida    = $saida
            Erro     = $erro
            ExitCode = $processo.ExitCode
        }

    } finally {

        # Garantir encerramento do processo em caso de falha.

        try {

            if (-not $processo.HasExited) {
                $processo.Kill()
                $processo.WaitForExit()
            }

        } catch {
            # O processo pode nao ter sido iniciado.
        }

        $processo.Dispose()
    }
}


# =====================================================
# 3. Executar e classificar cada caso de teste
# =====================================================

function Invoke-BioHealthTestCase {

    param(
    [Parameter(Mandatory = $true)]
    $Caso,

    [Parameter(Mandatory = $true)]
    [string]$MysqlExe,

    [Parameter(Mandatory = $true)]
    [string[]]$MysqlArgs,

    [Parameter(Mandatory = $true)]
    [string]$Fixtures,

    [string[]]$FixturesEsperadas = @("FX-01")
)

    # Preparar transacao isolada.

    
$sql = @"
START TRANSACTION;

$Fixtures

$($Caso.Setup)

SELECT 'BIOHEALTH_CASE_START';

$($Caso.Sql)

SELECT 'BIOHEALTH_CASE_END';

$($Caso.Post)

ROLLBACK;

SELECT 'BIOHEALTH_ROLLBACK_OK';
"@


    # Executar MySQL sem interferencia do stderr
    # do Windows PowerShell.

    $parametrosMySql = @{
        MysqlExe  = $MysqlExe
        MysqlArgs = $MysqlArgs
        Sql       = $sql
    }

    $execucao = Invoke-BioHealthMySql @parametrosMySql

    $saida = @(
        $execucao.Saida -split '\r?\n' |
            Where-Object {
                -not [string]::IsNullOrWhiteSpace($_)
            }
    )

    $erro = $execucao.Erro
    $exitCode = $execucao.ExitCode

    # Validar marcadores de execucao.

    $iniciouCaso = $saida -contains 'BIOHEALTH_CASE_START'

    $terminouCaso = $saida -contains 'BIOHEALTH_CASE_END'

    $rollbackOk = $saida -contains 'BIOHEALTH_ROLLBACK_OK'

    
$fixturesOk = $true

foreach ($fixtureId in $FixturesEsperadas) {

    $idEscapado = [regex]::Escape($fixtureId)

    $padraoFixture = (
        '^{0}\t[^\t]+\tPASS$' -f $idEscapado
    )

    $padraoRegistro = (
        '^{0}\t' -f $idEscapado
    )

    $registrosFixture = @(
        $saida | Where-Object {
            $_ -match $padraoRegistro
        }
    )

    $fixturesAprovadas = @(
        $registrosFixture | Where-Object {
            $_ -match $padraoFixture
        }
    )

    if ($registrosFixture.Count -ne 1 -or
        $fixturesAprovadas.Count -ne 1) {

        $fixturesOk = $false
        break
    }
}


    # -1: falha de infraestrutura ou resultado
    # que nao pode ser classificado com seguranca.

    $obtido = -1

    if ($iniciouCaso -and $fixturesOk) {

        # Caso positivo.

        if ($exitCode -eq 0 -and
            $terminouCaso -and
            $rollbackOk -and
            [string]::IsNullOrWhiteSpace($erro)) {

            $obtido = 0

        # Caso negativo.

        } elseif ($exitCode -ne 0 -and
                  -not $terminouCaso -and
                  -not $rollbackOk) {

            $errosMySql = [regex]::Matches(
                $erro,
                '(?m)^ERROR[ \t]+(\d+)[ \t]+\([0-9A-Z]{5}\)'
            )

            if ($errosMySql.Count -eq 1) {

                $obtido = [int]$errosMySql[0].Groups[1].Value
            }
        }
    }



# Validar pos-condicoes dos casos positivos.

if ($obtido -eq 0 -and
    -not [string]::IsNullOrWhiteSpace($Caso.Post)) {

    $registrosPost = @(
        $saida | Where-Object {
            $_ -match '^BIOHEALTH_POST\t'
        }
    )

    $postsAprovados = @(
        $registrosPost | Where-Object {
            $_ -eq "BIOHEALTH_POST`tPASS"
        }
    )

    if ($registrosPost.Count -ne 1 -or
        $postsAprovados.Count -ne 1) {

        $obtido = -2

        $erro = (
            $erro +
            "`nPos-condicao reprovada: " +
            $Caso.Id
        ).Trim()
    }
}


    # Comparar resultado esperado e obtido.

    $resultado = if ($obtido -eq $Caso.Esperado) {
        "PASS"
    } else {
        "FAIL"
    }

    # Retornar resultado estruturado.

    return [PSCustomObject]@{
        Id        = $Caso.Id
        Descricao = $Caso.Descricao
        Esperado  = $Caso.Esperado
        Obtido    = $obtido
        Resultado = $resultado
        Erro      = $erro.Trim()
        ExitCode  = $exitCode
    }
}
