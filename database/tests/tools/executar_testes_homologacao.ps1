
# =====================================================
# BioHealth | Suite automatizada de testes
# Executor de homologacao - Versao 2
# MySQL 8.4 LTS
# =====================================================

param(
    [string]$MysqlExe = "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe"
)

$ErrorActionPreference = "Stop"

# =====================================================
# 1. Configuracao do ambiente
# =====================================================

$schema = "biohealth_homologacao"
$usuario = "biohealth_teste"

$suiteDir = Join-Path $PSScriptRoot "../suite"

$preflight = Join-Path $suiteDir "00_preflight.sql"
$fixtures = Join-Path $suiteDir "01_fixtures.sql"
$arquivoIdentidade = Join-Path $suiteDir "02_identidade_perfis.sql"
$arquivoVinculos = Join-Path $suiteDir "03_vinculos_autorizacoes.sql"
$arquivoFixturesVinculos = Join-Path $suiteDir "03_fixtures_vinculos.sql"
$arquivoFixturesAutorizacoes = Join-Path $suiteDir "03_fixtures_autorizacoes.sql"
$moduloAssertions = Join-Path $PSScriptRoot "assertions_mysql.ps1"

# Verificar arquivos necessarios

$arquivosObrigatorios = @(
    $MysqlExe
    $preflight
    $fixtures
    $arquivoIdentidade
    $arquivoVinculos
    $arquivoFixturesVinculos
    $arquivoFixturesAutorizacoes
    $moduloAssertions
)

foreach ($arquivo in $arquivosObrigatorios) {

    if (-not (Test-Path -LiteralPath $arquivo -PathType Leaf)) {
        throw "Arquivo nao encontrado: $arquivo"
    }
}

# Carregar modulo de assertions

. $moduloAssertions

# Configuracao da conexao MySQL

$mysqlArgs = @(
    "--no-defaults",
    "--login-path=biohealth_homologacao",
    "--protocol=TCP",
    "-h", "127.0.0.1",
    "-P", "3306",
    "-u", $usuario,
    "--database=$schema",
    "--default-character-set=utf8mb4",
    "--batch",
    "--raw",
    "--skip-column-names"
)

# =====================================================
# 2. Executar Preflight
# =====================================================

Write-Host ""
Write-Host "BioHealth | Preflight" -ForegroundColor Cyan

$resultado = @(
    Get-Content -LiteralPath $preflight -Raw |
        & $MysqlExe @mysqlArgs
)

$codigoSaida = $LASTEXITCODE

$resultado | ForEach-Object {
    Write-Host $_
}

if ($codigoSaida -ne 0) {
    throw "Falha na execucao do Preflight."
}

$aprovados = @(
    $resultado | Where-Object {
        $_ -match '^PF-\d{2}\t[^\t]+\tPASS$'
    }
)

$reprovados = @(
    $resultado | Where-Object {
        $_ -match '\tFAIL$'
    }
)

if ($aprovados.Count -ne 10 -or
    $reprovados.Count -gt 0 -or
    $resultado.Count -ne 10) {

    throw "Preflight reprovado. Testes interrompidos."
}

Write-Host "Preflight: 10/10 PASS" -ForegroundColor Green

# =====================================================
# 3. Validar estado inicial
# =====================================================

Write-Host ""
Write-Host "Verificando estado inicial..." -ForegroundColor Cyan

$sqlEstado = @"
SELECT
    (SELECT COUNT(*) FROM pessoa) +
    (SELECT COUNT(*) FROM usuario) +
    (SELECT COUNT(*) FROM usuario_papel) +
    (SELECT COUNT(*) FROM paciente) +
    (SELECT COUNT(*) FROM responsavel_legal) +
    (SELECT COUNT(*) FROM funcionario) +
    (SELECT COUNT(*) FROM profissional_saude) +
    (SELECT COUNT(*) FROM convenio) +
    (SELECT COUNT(*) FROM paciente_convenio) +
    (SELECT COUNT(*) FROM especialidade) +
    (SELECT COUNT(*) FROM profissional_especialidade) +
    (SELECT COUNT(*) FROM solicitacao_vinculo) +
    (SELECT COUNT(*) FROM paciente_responsavel) +
    (SELECT COUNT(*) FROM autorizacao_acesso_paciente) +
    (SELECT COUNT(*) FROM autorizacao_categoria) +
    (SELECT COUNT(*) FROM informacao_saude) +
    (SELECT COUNT(*) FROM servico) +
    (SELECT COUNT(*) FROM disponibilidade_profissional) +
    (SELECT COUNT(*) FROM bloqueio_agenda) +
    (SELECT COUNT(*) FROM agendamento) +
    (SELECT COUNT(*) FROM historico_status_agendamento);
"@

$estado = $sqlEstado | & $MysqlExe @mysqlArgs

if ($LASTEXITCODE -ne 0) {
    throw "Falha na verificacao do estado inicial."
}

if (($estado -join "").Trim() -ne "0") {
    throw "Existem registros operacionais. Testes interrompidos."
}

Write-Host "Estado inicial aprovado." -ForegroundColor Green

# =====================================================
# 4. Preparar teste transacional das fixtures
# =====================================================

$sqlFixtures = Get-Content -LiteralPath $fixtures -Raw

$sqlTeste = @"
START TRANSACTION;

$sqlFixtures

ROLLBACK;

SELECT
    'FX-02',
    'Rollback dos registros operacionais',
    IF(
        (SELECT COUNT(*) FROM pessoa) = 0
        AND (SELECT COUNT(*) FROM usuario) = 0
        AND (SELECT COUNT(*) FROM usuario_papel) = 0
        AND (SELECT COUNT(*) FROM paciente) = 0
        AND (SELECT COUNT(*) FROM responsavel_legal) = 0
        AND (SELECT COUNT(*) FROM funcionario) = 0
        AND (SELECT COUNT(*) FROM profissional_saude) = 0
        AND (SELECT COUNT(*) FROM convenio) = 0
        AND (SELECT COUNT(*) FROM especialidade) = 0
        AND (SELECT COUNT(*) FROM profissional_especialidade) = 0
        AND (SELECT COUNT(*) FROM servico) = 0
AND (SELECT COUNT(*) FROM solicitacao_vinculo) = 0,
        'PASS',
        'FAIL'
    );
"@

# =====================================================
# 5. Executar fixtures
# =====================================================

Write-Host ""
Write-Host "Validando fixtures..." -ForegroundColor Cyan

$resultadoFixtures = @(
    $sqlTeste | & $MysqlExe @mysqlArgs
)

$codigoSaida = $LASTEXITCODE

$resultadoFixtures | ForEach-Object {
    Write-Host $_
}

if ($codigoSaida -ne 0) {
    throw "Falha na execucao das fixtures."
}

$fixturesAprovadas = @(
    $resultadoFixtures | Where-Object {
        $_ -match '^FX-\d{2}\t[^\t]+\tPASS$'
    }
)

if ($fixturesAprovadas.Count -ne 2 -or
    $resultadoFixtures.Count -ne 2) {

    throw "Validacao das fixtures reprovada."
}

Write-Host "Fixtures: 2/2 PASS" -ForegroundColor Green

# =====================================================
# 6. Executar testes de identidade e perfis
# =====================================================

Write-Host ""
Write-Host "BioHealth | Identidade e perfis" -ForegroundColor Cyan

$casosIdentidade = @(
    Get-BioHealthTestCases -Path $arquivoIdentidade
)

if ($casosIdentidade.Count -ne 17) {
    throw "Quantidade inesperada de testes de identidade."
}

$resultadosIdentidade = @(

    foreach ($caso in $casosIdentidade) {

        # Parametros da funcao de assertions

        $parametrosCaso = @{
            Caso      = $caso
            MysqlExe  = $MysqlExe
            MysqlArgs = $mysqlArgs
            Fixtures  = $sqlFixtures
        }

        # Executar caso de teste

        $resultadoCaso = Invoke-BioHealthTestCase @parametrosCaso

        # Definir cor do resultado

        $cor = if ($resultadoCaso.Resultado -eq "PASS") {
            "Green"
        } else {
            "Red"
        }

        # Exibir resultado individual

        Write-Host (
            "{0} | Esperado: {1} | Obtido: {2} | {3}" -f
            $resultadoCaso.Id,
            $resultadoCaso.Esperado,
            $resultadoCaso.Obtido,
            $resultadoCaso.Resultado
        ) -ForegroundColor $cor

        # Exibir detalhes de falhas

        if ($resultadoCaso.Resultado -eq "FAIL") {

            Write-Host $resultadoCaso.Descricao -ForegroundColor Yellow
            Write-Host $resultadoCaso.Erro -ForegroundColor Yellow
        }

        # Retornar resultado para consolidacao

        $resultadoCaso
    }
)

# Contabilizar testes aprovados

$identidadeAprovados = @(
    $resultadosIdentidade | Where-Object {
        $_.Resultado -eq "PASS"
    }
).Count

$identidadeReprovados = @(
    $resultadosIdentidade | Where-Object {
        $_.Resultado -eq "FAIL"
    }
).Count


# =====================================================
# 7. Executar testes de solicitacoes de vinculo
# =====================================================

Write-Host ""
Write-Host "BioHealth | Solicitacoes de vinculo" -ForegroundColor Cyan



$todosCasosVinculos = @(
    Get-BioHealthTestCases -Path $arquivoVinculos
)

$casosVinculos = @(
    $todosCasosVinculos | Where-Object {
        $_.Id -match '^SV-\d{2}$'
    }
)

$casosPacienteResponsavel = @(
    $todosCasosVinculos | Where-Object {
        $_.Id -match '^PR-\d{2}$'
    }
)

$casosCategorias = @(
    $todosCasosVinculos | Where-Object {
        $_.Id -match '^CA-\d{2}$'
    }
)

$casosAutorizacoes = @(
    $todosCasosVinculos | Where-Object {
        $_.Id -match '^AU-\d{2}$'
    }
)

if ($todosCasosVinculos.Count -ne 65 -or
    $casosVinculos.Count -ne 18 -or
    $casosPacienteResponsavel.Count -ne 17 -or
    $casosCategorias.Count -ne 4 -or
    $casosAutorizacoes.Count -ne 26) {

    throw "Quantidade inesperada de casos de vinculos e autorizacoes."
}


$resultadosVinculos = @(

    foreach ($caso in $casosVinculos) {

        $parametrosCaso = @{
            Caso      = $caso
            MysqlExe  = $MysqlExe
            MysqlArgs = $mysqlArgs
            Fixtures  = $sqlFixtures
        }

        $resultadoCaso = Invoke-BioHealthTestCase @parametrosCaso

        $cor = if ($resultadoCaso.Resultado -eq "PASS") {
            "Green"
        } else {
            "Red"
        }

        Write-Host (
            "{0} | Esperado: {1} | Obtido: {2} | {3}" -f
            $resultadoCaso.Id,
            $resultadoCaso.Esperado,
            $resultadoCaso.Obtido,
            $resultadoCaso.Resultado
        ) -ForegroundColor $cor

        if ($resultadoCaso.Resultado -eq "FAIL") {

            Write-Host $resultadoCaso.Descricao -ForegroundColor Yellow
            Write-Host $resultadoCaso.Erro -ForegroundColor Yellow
        }

        $resultadoCaso
    }
)

$vinculosAprovados = @(
    $resultadosVinculos | Where-Object {
        $_.Resultado -eq "PASS"
    }
).Count

$vinculosReprovados = @(
    $resultadosVinculos | Where-Object {
        $_.Resultado -eq "FAIL"
    }
).Count


# =====================================================
# 8. Executar testes de paciente e responsavel
# =====================================================

Write-Host ""
Write-Host "BioHealth | Paciente e responsavel" -ForegroundColor Cyan

# Carregar fixtures especificas.

$sqlFixturesVinculos = Get-Content -LiteralPath $arquivoFixturesVinculos -Raw

# Combinar fixtures base e especificas.

$sqlFixturesPR = @"
$sqlFixtures

$sqlFixturesVinculos
"@

# Executar casos de paciente_responsavel.

$resultadosPacienteResponsavel = @(

    foreach ($caso in $casosPacienteResponsavel) {

        $parametrosCaso = @{
            Caso              = $caso
            MysqlExe          = $MysqlExe
            MysqlArgs         = $mysqlArgs
            Fixtures          = $sqlFixturesPR
            FixturesEsperadas = @("FX-01", "FX-PR")
        }

        $resultadoCaso = Invoke-BioHealthTestCase @parametrosCaso

        $cor = if ($resultadoCaso.Resultado -eq "PASS") {
            "Green"
        } else {
            "Red"
        }

        Write-Host (
            "{0} | Esperado: {1} | Obtido: {2} | {3}" -f
            $resultadoCaso.Id,
            $resultadoCaso.Esperado,
            $resultadoCaso.Obtido,
            $resultadoCaso.Resultado
        ) -ForegroundColor $cor

        if ($resultadoCaso.Resultado -eq "FAIL") {

            Write-Host $resultadoCaso.Descricao -ForegroundColor Yellow
            Write-Host $resultadoCaso.Erro -ForegroundColor Yellow
        }

        $resultadoCaso
    }
)

$pacienteResponsavelAprovados = @(
    $resultadosPacienteResponsavel | Where-Object {
        $_.Resultado -eq "PASS"
    }
).Count

$pacienteResponsavelReprovados = @(
    $resultadosPacienteResponsavel | Where-Object {
        $_.Resultado -eq "FAIL"
    }
).Count


# =====================================================
# 9. Executar categorias e autorizacoes
# =====================================================

$sqlFixturesAutorizacoes = Get-Content `
    -LiteralPath $arquivoFixturesAutorizacoes `
    -Raw

$sqlFixturesAU = @"
$sqlFixturesPR

$sqlFixturesAutorizacoes
"@

$gruposAutorizacao = @(
    @{
        Nome = "Categorias de acesso"
        Casos = $casosCategorias
        Fixtures = $sqlFixtures
        FixturesEsperadas = @("FX-01")
    }

    @{
        Nome = "Autorizacoes de acesso"
        Casos = $casosAutorizacoes
        Fixtures = $sqlFixturesAU
        FixturesEsperadas = @(
            "FX-01",
            "FX-PR",
            "FX-AU"
        )
    }
)

$resultadosNovos = @(

    foreach ($grupo in $gruposAutorizacao) {

        Write-Host ""
        Write-Host (
            "BioHealth | " + $grupo.Nome
        ) -ForegroundColor Cyan

        foreach ($caso in $grupo.Casos) {

            $parametrosCaso = @{
                Caso = $caso
                MysqlExe = $MysqlExe
                MysqlArgs = $mysqlArgs
                Fixtures = $grupo.Fixtures
                FixturesEsperadas = $grupo.FixturesEsperadas
            }

            $resultadoCaso = Invoke-BioHealthTestCase @parametrosCaso

            $cor = if (
                $resultadoCaso.Resultado -eq "PASS"
            ) {
                "Green"
            } else {
                "Red"
            }

            Write-Host (
                "{0} | Esperado: {1} | Obtido: {2} | {3}" -f
                $resultadoCaso.Id,
                $resultadoCaso.Esperado,
                $resultadoCaso.Obtido,
                $resultadoCaso.Resultado
            ) -ForegroundColor $cor

            if ($resultadoCaso.Resultado -eq "FAIL") {

                Write-Host $resultadoCaso.Descricao `
                    -ForegroundColor Yellow

                Write-Host $resultadoCaso.Erro `
                    -ForegroundColor Yellow
            }

            $resultadoCaso
        }
    }
)

$categoriasAprovadas = @(
    $resultadosNovos | Where-Object {
        $_.Id -match '^CA-' -and
        $_.Resultado -eq "PASS"
    }
).Count

$autorizacoesAprovadas = @(
    $resultadosNovos | Where-Object {
        $_.Id -match '^AU-' -and
        $_.Resultado -eq "PASS"
    }
).Count



# =====================================================
# 10. Validar estado final
# =====================================================

Write-Host ""
Write-Host "Verificando estado final..." -ForegroundColor Cyan

$estadoFinal = $sqlEstado | & $MysqlExe @mysqlArgs

if ($LASTEXITCODE -ne 0) {
    throw "Falha na verificacao do estado final."
}

if (($estadoFinal -join "").Trim() -ne "0") {
    throw "Registros operacionais permaneceram apos os testes."
}

Write-Host "Estado final aprovado." -ForegroundColor Green


$sqlCategorias = @"
SELECT IF(
    COUNT(*) = 3
    AND SUM(
        codigo IN (
            'DADOS_CADASTRAIS',
            'AGENDAMENTOS',
            'INFORMACOES_SAUDE'
        )
    ) = 3,
    'PASS',
    'FAIL'
)
FROM categoria_acesso;
"@

$estadoCategorias = $sqlCategorias | & $MysqlExe @mysqlArgs

if ($LASTEXITCODE -ne 0 -or
    ($estadoCategorias -join "").Trim() -ne "PASS") {

    throw "Catalogo de categorias inconsistente."
}

Write-Host "Catalogo de categorias preservado." `
    -ForegroundColor Green



# =====================================================
# 11. Relatorio final
# =====================================================


$resumo = @(
    @{
        Nome = "Preflight"
        Aprovados = $aprovados.Count
        Total = 10
    }
    @{
        Nome = "Fixtures"
        Aprovados = $fixturesAprovadas.Count
        Total = 2
    }
    @{
        Nome = "Identidade"
        Aprovados = $identidadeAprovados
        Total = 17
    }
    @{
        Nome = "Solicitacoes"
        Aprovados = $vinculosAprovados
        Total = 18
    }
    @{
        Nome = "Paciente e responsavel"
        Aprovados = $pacienteResponsavelAprovados
        Total = 17
    }
    @{
        Nome = "Categorias de acesso"
        Aprovados = $categoriasAprovadas
        Total = 4
    }
    @{
        Nome = "Autorizacoes de acesso"
        Aprovados = $autorizacoesAprovadas
        Total = 26
    }
)

$totalAprovados = 0
$totalTestes = 0

Write-Host ""
Write-Host "========================================"
Write-Host "BioHealth | Resultado da validacao"
Write-Host "========================================"

foreach ($grupo in $resumo) {

$totalAprovados += $grupo.Aprovados
    $totalTestes += $grupo.Total

$cor = if (
        $grupo.Aprovados -eq $grupo.Total
    ) {
        "Green"
    } else {
        "Red"
    }

Write-Host (
        "{0}: {1}/{2} PASS" -f
        $grupo.Nome,
        $grupo.Aprovados,
        $grupo.Total
    ) -ForegroundColor $cor
}

$totalReprovados = $totalTestes - $totalAprovados

Write-Host "----------------------------------------"
Write-Host "Total de testes: $totalTestes"
Write-Host "Aprovados: $totalAprovados"
Write-Host "Reprovados: $totalReprovados"
Write-Host "Total: $totalAprovados/$totalTestes PASS"
Write-Host "========================================"

if ($totalTestes -ne 94 -or
    $totalAprovados -ne $totalTestes) {

    Write-Host "SUITE REPROVADA" -ForegroundColor Red

exit 1
}

Write-Host "SUITE APROVADA" -ForegroundColor Green

exit 0