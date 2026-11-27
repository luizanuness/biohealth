
-- =====================================================
-- BioHealth | Suite automatizada de testes
-- 00 - Preflight
-- MySQL 8.4 LTS
-- Somente consultas. Nao altera dados ou estruturas.
-- =====================================================

SELECT
    'PF-01' AS caso,
    'Schema de homologacao' AS descricao,
    IF(
        DATABASE() = 'biohealth_homologacao',
        'PASS', 'FAIL'
    ) AS resultado

UNION ALL

SELECT
    'PF-02',
    'Usuario exclusivo de testes',
    IF(
        CURRENT_USER() = 'biohealth_teste@localhost',
        'PASS', 'FAIL'
    )

UNION ALL

SELECT
    'PF-03',
    'Foreign keys habilitadas',
    IF(
        @@SESSION.foreign_key_checks = 1,
        'PASS', 'FAIL'
    )

UNION ALL

SELECT
    'PF-04',
    'Configuracao global de seguranca',
    IF(
        @@GLOBAL.log_bin_trust_function_creators = 0,
        'PASS', 'FAIL'
    )

UNION ALL

SELECT
    'PF-05',
    'Modo SQL estrito',
    IF(
        FIND_IN_SET(
            'STRICT_TRANS_TABLES',
            @@SESSION.sql_mode
        ) > 0
        OR FIND_IN_SET(
            'STRICT_ALL_TABLES',
            @@SESSION.sql_mode
        ) > 0,
        'PASS', 'FAIL'
    )

UNION ALL

SELECT
    'PF-06',
    'Inventario de tabelas',
    IF(COUNT(*) = 23, 'PASS', 'FAIL')
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'biohealth_homologacao'
  AND TABLE_TYPE = 'BASE TABLE'

UNION ALL

SELECT
    'PF-07',
    'Inventario de triggers',
    IF(COUNT(*) = 16, 'PASS', 'FAIL')
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'biohealth_homologacao'

UNION ALL

SELECT
    'PF-08',
    'Inventario de procedures',
    IF(COUNT(*) = 2, 'PASS', 'FAIL')
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'biohealth_homologacao'
  AND ROUTINE_TYPE = 'PROCEDURE'

UNION ALL

SELECT
    'PF-09',
    'Tabelas com engine InnoDB',
    IF(
        COUNT(*) = 23
        AND SUM(ENGINE = 'InnoDB') = 23,
        'PASS', 'FAIL'
    )
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'biohealth_homologacao'
  AND TABLE_TYPE = 'BASE TABLE'


UNION ALL

SELECT
    'PF-10',
    'Constraints CHECK ativas',
    IF(
        COUNT(*) = 29
        AND SUM(ENFORCED = 'YES') = 29,
        'PASS', 'FAIL'
    )
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'biohealth_homologacao'
  AND CONSTRAINT_TYPE = 'CHECK';
