
# BioHealth | Pacote B
# Gerador de instalacao isolada
# Nao executa comandos no MySQL.
# Nao modifica os scripts oficiais.

$ErrorActionPreference = "Stop"

$databaseDir = (
    Resolve-Path (Join-Path $PSScriptRoot "../..")
).Path

$schema = "biohealth_homologacao"

$arquivos = @(
    "scripts/00_criar_banco.sql",
    "scripts/01_pessoa.sql",
    "scripts/02_identidade.sql",
    "scripts/03_perfis.sql",
    "scripts/04_integridade_cpf.sql",
    "scripts/05_convenios_especialidades.sql",
    "scripts/06_solicitacoes_vinculo.sql",
    "scripts/06_ajuste_protecao_historico.sql",
    "scripts/07_paciente_responsavel.sql",
    "scripts/08_preparacao_papel_admin.sql",
    "scripts/08_autorizacao_acesso_paciente.sql",
    "scripts/09_agendamentos.sql",
    "scripts/10_informacoes_saude.sql",
    "migrations/B02_servicos_duracao_agendamentos.sql",
    "migrations/B03_disponibilidade_profissional.sql",
    "migrations/B04_historico_remarcacao.sql",
    "migrations/B05_historico_status_agendamento.sql",
    "migrations/B06_integridade_agendamento.sql"
)

$blocos = @(
    "-- BioHealth | Instalacao de homologacao"
    "-- Arquivo gerado automaticamente."
    "-- Executar somente em schema vazio."
    "-- B01 e scripts legados excluidos."
    ""
)

foreach ($arquivo in $arquivos) {

    $caminho = Join-Path $databaseDir $arquivo

    if (-not (Test-Path -LiteralPath $caminho -PathType Leaf)) {
        throw "Arquivo nao encontrado: $arquivo"
    }

    $sql = [System.IO.File]::ReadAllText($caminho)

    # Adaptar comandos USE.
    $sql = $sql -replace `
        '(?im)^(\s*USE\s+)biohealth\s*;', `
        ('${1}' + $schema + ';')

    # Adaptar criacao do banco.
    $sql = $sql -replace `
        '(?im)(CREATE\s+DATABASE\s+IF\s+NOT\s+EXISTS\s+)biohealth\b', `
        ('${1}' + $schema)

    # Adaptar consultas de metadados.
    $sql = $sql -replace `
        "(?i)((?:TRIGGER_SCHEMA|ROUTINE_SCHEMA|TABLE_SCHEMA|CONSTRAINT_SCHEMA|SCHEMA_NAME)\s*=\s*)'biohealth'", `
        ('${1}' + "'" + $schema + "'")

    
# Verificar referencias residuais ao banco principal.
# Permitir o nome BioHealth em comentarios e descricoes.

$padroesProibidos = @(
    '(?i)\bUSE\s+`?biohealth`?\s*;',
    '(?i)\b(?:CREATE|DROP|ALTER)\s+(?:DATABASE|SCHEMA)\s+(?:IF\s+(?:NOT\s+)?EXISTS\s+)?`?biohealth`?(?![\w])',
    '(?i)(?<![\w])`?biohealth`?\s*\.',
    "(?i)'biohealth'"
)

foreach ($padrao in $padroesProibidos) {
    if ($sql -match $padrao) {
        throw "Referencia residual ao schema principal: $arquivo"
    }
}


    $blocos += "-- ===================================="
    $blocos += "-- Origem: $arquivo"
    $blocos += "-- ===================================="
    $blocos += $sql
    $blocos += ""

    Write-Host "[OK] $arquivo" -ForegroundColor Green
}

$blocos += "-- Conferencia do schema ao final"
$blocos += "SELECT DATABASE() AS schema_instalado;"

$saida = Join-Path `
    ([System.IO.Path]::GetTempPath()) `
    "biohealth_instalacao_homologacao.sql"

$utf8 = [System.Text.UTF8Encoding]::new($false)

[System.IO.File]::WriteAllText(
    $saida,
    ($blocos -join "`r`n"),
    $utf8
)

Write-Host ""
Write-Host "Geracao concluida." -ForegroundColor Green
Write-Host "Arquivos processados: $($arquivos.Count)"
Write-Host "Schema de destino: $schema"
Write-Host "Arquivo gerado: $saida"
