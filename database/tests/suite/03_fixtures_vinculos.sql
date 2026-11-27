
-- =====================================================
-- BioHealth | Fixtures especificas de vinculos
-- Complemento das fixtures compartilhadas
-- =====================================================


-- 1. Criar vinculo ativo

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel_b,
    @fx_solicitacao_aprovada
);

SET @fx_vinculo_ativo = LAST_INSERT_ID();


-- 2. Criar segunda solicitacao aprovada
-- para o mesmo par que possui vinculo ativo

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel_b,
    @fx_usuario_paciente
);

SET @fx_solicitacao_segunda_aprovada = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Segunda aprovacao ficticia'
WHERE id = @fx_solicitacao_segunda_aprovada;


-- 3. Criar solicitacao para vinculo historico

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_usuario_admin
);

SET @fx_solicitacao_historica = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Aprovacao historica ficticia'
WHERE id = @fx_solicitacao_historica;


-- 4. Criar e encerrar vinculo historico

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_solicitacao_historica
);

SET @fx_vinculo_encerrado = LAST_INSERT_ID();

UPDATE paciente_responsavel
SET encerrado_em = CURRENT_TIMESTAMP(6)
WHERE id = @fx_vinculo_encerrado;


-- 5. Criar nova solicitacao aprovada
-- para o par com vinculo encerrado

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_usuario_admin
);

SET @fx_solicitacao_novo_vinculo = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Nova aprovacao ficticia'
WHERE id = @fx_solicitacao_novo_vinculo;


-- 6. Criar solicitacao aprovada independente
-- para testes de criacao de vinculo

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel,
    @fx_usuario_admin
);

SET @fx_solicitacao_disponivel = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Aprovacao para novo vinculo'
WHERE id = @fx_solicitacao_disponivel;


-- 7. Validar fixtures especificas

SELECT
    'FX-PR' AS caso,
    'Fixtures especificas de vinculos' AS descricao,
    IF(
        (SELECT COUNT(*) FROM paciente_responsavel) = 2

        AND EXISTS (
            SELECT 1
            FROM paciente_responsavel
            WHERE id = @fx_vinculo_ativo
              AND encerrado_em IS NULL
        )

        AND EXISTS (
            SELECT 1
            FROM paciente_responsavel
            WHERE id = @fx_vinculo_encerrado
              AND encerrado_em IS NOT NULL
        )

        AND (
            SELECT COUNT(*)
            FROM solicitacao_vinculo
            WHERE id IN (
                @fx_solicitacao_segunda_aprovada,
                @fx_solicitacao_historica,
                @fx_solicitacao_novo_vinculo,
                @fx_solicitacao_disponivel
            )
            AND status = 'APROVADA'
        ) = 4,

        'PASS',
        'FAIL'
    ) AS resultado;
