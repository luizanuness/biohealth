
-- =====================================================
-- BioHealth | Fixtures especificas de autorizacoes
-- Dependencias:
-- 01_fixtures.sql
-- 03_fixtures_vinculos.sql
-- =====================================================


-- 1. Recuperar categorias existentes

SELECT id INTO @fx_categoria_cadastral
FROM categoria_acesso
WHERE codigo = 'DADOS_CADASTRAIS';

SELECT id INTO @fx_categoria_agendamentos
FROM categoria_acesso
WHERE codigo = 'AGENDAMENTOS';

SELECT id INTO @fx_categoria_saude
FROM categoria_acesso
WHERE codigo = 'INFORMACOES_SAUDE';


-- 2. Criar segundo ADMIN, inicialmente inativo

INSERT INTO pessoa (nome)
VALUES ('Fixture Admin Inativo');

SET @fx_pessoa_admin_inativo = LAST_INSERT_ID();

INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash,
    ativo
)
VALUES (
    @fx_pessoa_admin_inativo,
    'fixture.admin.inativo@biohealth.invalid',
    'HASH_FICTICIO_TESTE',
    FALSE
);

SET @fx_usuario_admin_inativo = LAST_INSERT_ID();

INSERT INTO usuario_papel (
    usuario_id,
    papel_id
)
VALUES (
    @fx_usuario_admin_inativo,
    @fx_papel_admin
);


-- 3. Criar segundo vinculo ativo independente

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel,
    @fx_solicitacao_disponivel
);

SET @fx_vinculo_autorizacao_livre = LAST_INSERT_ID();


-- 4. Criar autorizacao em rascunho sem categoria

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin
);

SET @fx_autorizacao_sem_categoria = LAST_INSERT_ID();


-- 5. Criar rascunho com categoria

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin
);

SET @fx_autorizacao_rascunho = LAST_INSERT_ID();

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_rascunho,
    @fx_categoria_cadastral
);


-- 6. Criar autorizacao ativa

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_ativo,
    @fx_usuario_admin
);

SET @fx_autorizacao_ativa = LAST_INSERT_ID();

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_ativa,
    @fx_categoria_agendamentos
);

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_ativa;


-- 7. Criar segundo rascunho para vinculo
-- que ja possui autorizacao ativa

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_ativo,
    @fx_usuario_admin
);

SET @fx_autorizacao_duplicada = LAST_INSERT_ID();

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_duplicada,
    @fx_categoria_saude
);


-- 8. Criar autorizacao historica

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin
);

SET @fx_autorizacao_encerrada = LAST_INSERT_ID();

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_encerrada,
    @fx_categoria_saude
);

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_encerrada;

UPDATE autorizacao_acesso_paciente
SET
    status = 'ENCERRADA',
    encerrada_em = GREATEST(
        CURRENT_TIMESTAMP(6),
        concedida_em
    ),
    motivo_encerramento = 'REVOGACAO_ADMINISTRATIVA',
    encerrada_por_usuario_id = @fx_usuario_admin,
    justificativa_encerramento = 'Revogacao ficticia'
WHERE id = @fx_autorizacao_encerrada;


-- 9. Validar fixtures especificas

SELECT
    'FX-AU' AS caso,
    'Fixtures especificas de autorizacoes' AS descricao,
    IF(
        @fx_categoria_cadastral IS NOT NULL
        AND @fx_categoria_agendamentos IS NOT NULL
        AND @fx_categoria_saude IS NOT NULL

        AND EXISTS (
            SELECT 1
            FROM usuario u
            JOIN usuario_papel up
                ON up.usuario_id = u.id
            JOIN papel p
                ON p.id = up.papel_id
            WHERE u.id = @fx_usuario_admin_inativo
              AND u.ativo = FALSE
              AND p.codigo = 'ADMIN'
        )

        AND (
            SELECT COUNT(*)
            FROM paciente_responsavel
            WHERE encerrado_em IS NULL
        ) = 2

        AND (
            SELECT COUNT(*)
            FROM autorizacao_acesso_paciente
        ) = 5

        AND (
            SELECT COUNT(*)
            FROM autorizacao_acesso_paciente
            WHERE status = 'RASCUNHO'
        ) = 3

        AND EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = @fx_autorizacao_ativa
              AND status = 'ATIVA'
        )

        AND EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = @fx_autorizacao_encerrada
              AND status = 'ENCERRADA'
              AND motivo_encerramento =
                  'REVOGACAO_ADMINISTRATIVA'
        )

        AND (
            SELECT COUNT(*)
            FROM autorizacao_categoria
        ) = 4

        AND NOT EXISTS (
            SELECT 1
            FROM autorizacao_categoria
            WHERE autorizacao_id =
                @fx_autorizacao_sem_categoria
        ),

        'PASS',
        'FAIL'
    ) AS resultado;
