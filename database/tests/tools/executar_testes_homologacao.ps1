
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
$moduloAssertions = Join-Path $PSScriptRoot "assertions_mysql.ps1"

# Verificar arquivos necessarios

$arquivosObrigatorios = @(
    $MysqlExe
    $preflight
    $fixtures
    $arquivoIdentidade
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
        AND (SELECT COUNT(*) FROM servico) = 0,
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
# 7. Validar estado final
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

# =====================================================
# 8. Relatorio final
# =====================================================

$totalAprovados = $aprovados.Count +
                  $fixturesAprovadas.Count +
                  $identidadeAprovados

$totalTestes = 10 + 2 + $casosIdentidade.Count

$totalReprovados = $totalTestes - $totalAprovados

Write-Host ""
Write-Host "========================================"
Write-Host "BioHealth | Resultado da validacao"
Write-Host "========================================"

Write-Host "Preflight: 10/10 PASS" -ForegroundColor Green
Write-Host "Fixtures:   2/2 PASS" -ForegroundColor Green

$corIdentidade = if ($identidadeReprovados -eq 0 -and
                     $identidadeAprovados -eq 17) {
    "Green"
} else {
    "Red"
}

Write-Host "Identidade: $identidadeAprovados/17 PASS" -ForegroundColor $corIdentidade

Write-Host "----------------------------------------"
Write-Host "Total de testes: $totalTestes"
Write-Host "Aprovados: $totalAprovados" -ForegroundColor Green

$corReprovados = if ($totalReprovados -eq 0) {
    "Green"
} else {
    "Red"
}

Write-Host "Reprovados: $totalReprovados" -ForegroundColor $corReprovados
Write-Host "Total: $totalAprovados/$totalTestes PASS"

Write-Host "========================================"

if ($totalAprovados -ne $totalTestes) {

    Write-Host "SUITE REPROVADA" -ForegroundColor Red

    exit 1
}

Write-Host "SUITE APROVADA" -ForegroundColor Green

exit 0
