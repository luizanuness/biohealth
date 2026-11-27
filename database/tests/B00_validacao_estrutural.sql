
-- BioHealth | Pacote B
-- Validacao estrutural consolidada
-- MySQL 8.4 LTS
-- Somente consultas. Nao altera dados ou estrutura.

SET @schema_alvo = 'biohealth';

-- 1. Informacoes do ambiente

SELECT
    VERSION() AS versao_mysql,
    @schema_alvo AS schema_validado,
    @@SESSION.foreign_key_checks AS verificacao_fk,
    @@SESSION.sql_mode AS modo_sql;

-- 2. Inventario de objetos

SELECT
    'Tabelas' AS objeto,
    COUNT(*) AS quantidade,
    23 AS esperado,
    IF(COUNT(*) = 23, 'OK', 'REVISAR') AS resultado
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = @schema_alvo
  AND TABLE_TYPE = 'BASE TABLE'

UNION ALL

SELECT
    'Triggers',
    COUNT(*),
    16,
    IF(COUNT(*) = 16, 'OK', 'REVISAR')
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = @schema_alvo

UNION ALL

SELECT
    'Stored procedures',
    COUNT(*),
    2,
    IF(COUNT(*) = 2, 'OK', 'REVISAR')
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = @schema_alvo
  AND ROUTINE_TYPE = 'PROCEDURE';

-- 3. Inventario das tabelas

SELECT
    TABLE_NAME,
    ENGINE,
    TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = @schema_alvo
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- 4. Colunas das tabelas do Pacote B

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_DEFAULT,
    EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @schema_alvo
  AND TABLE_NAME IN (
      'servico',
      'agendamento',
      'disponibilidade_profissional',
      'bloqueio_agenda',
      'historico_status_agendamento'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 5. Constraints CHECK e suas expressoes

SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    cc.CHECK_CLAUSE,
    tc.ENFORCED
FROM information_schema.TABLE_CONSTRAINTS tc
JOIN information_schema.CHECK_CONSTRAINTS cc
    ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
    AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.TABLE_SCHEMA = @schema_alvo
  AND tc.CONSTRAINT_TYPE = 'CHECK'
  AND tc.TABLE_NAME IN (
      'servico',
      'agendamento',
      'disponibilidade_profissional',
      'bloqueio_agenda',
      'historico_status_agendamento'
  )
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- 6. Integridade referencial

SELECT
    k.TABLE_NAME,
    k.CONSTRAINT_NAME,
    k.COLUMN_NAME,
    k.REFERENCED_TABLE_NAME,
    k.REFERENCED_COLUMN_NAME,
    r.DELETE_RULE,
    r.UPDATE_RULE
FROM information_schema.KEY_COLUMN_USAGE k
JOIN information_schema.REFERENTIAL_CONSTRAINTS r
    ON r.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA
    AND r.CONSTRAINT_NAME = k.CONSTRAINT_NAME
    AND r.TABLE_NAME = k.TABLE_NAME
WHERE k.TABLE_SCHEMA = @schema_alvo
  AND k.REFERENCED_TABLE_NAME IS NOT NULL
  AND k.TABLE_NAME IN (
      'servico',
      'agendamento',
      'disponibilidade_profissional',
      'bloqueio_agenda',
      'historico_status_agendamento'
  )
ORDER BY
    k.TABLE_NAME,
    k.CONSTRAINT_NAME,
    k.ORDINAL_POSITION;

-- 7. Indices

SELECT
    TABLE_NAME,
    INDEX_NAME,
    NON_UNIQUE,
    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
        SEPARATOR ', '
    ) AS colunas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = @schema_alvo
  AND TABLE_NAME IN (
      'servico',
      'agendamento',
      'disponibilidade_profissional',
      'bloqueio_agenda',
      'historico_status_agendamento'
  )
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;
