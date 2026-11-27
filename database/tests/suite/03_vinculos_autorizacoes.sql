
-- =====================================================
-- BioHealth | Suite automatizada de testes
-- Modulo 03 - Vinculos e autorizacoes
-- Etapa 01 - Solicitacoes de vinculo
-- MySQL 8.4 LTS
-- =====================================================


-- CASE SV-01 | Criar solicitacao pendente
-- EXPECT 0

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


-- CASE SV-02 | Duplicar solicitacao pendente
-- EXPECT 1062

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel,
    @fx_usuario_paciente
);


-- CASE SV-03 | Solicitar vinculo para outro paciente
-- EXPECT 0

INSERT INTO solicitacao_vinculo (
    paciente_id,
    responsavel_id,
    solicitada_por_usuario_id
)
SELECT
    @fx_paciente_b,
    responsavel_id,
    @fx_usuario_admin
FROM solicitacao_vinculo
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-04 | Informar status invalido
-- EXPECT 3819

UPDATE solicitacao_vinculo
SET status = 'INVALIDO'
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-05 | Aprovar sem dados da analise
-- EXPECT 3819

UPDATE solicitacao_vinculo
SET status = 'APROVADA'
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-06 | Rejeitar sem dados da analise
-- EXPECT 3819

UPDATE solicitacao_vinculo
SET status = 'REJEITADA'
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-07 | Informar analise em solicitacao pendente
-- EXPECT 3819

UPDATE solicitacao_vinculo
SET
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-08 | Informar analise anterior a solicitacao
-- EXPECT 3819

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = DATE_SUB(
        solicitada_em,
        INTERVAL 1 SECOND
    ),
    analisada_por_usuario_id = @fx_usuario_admin
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-09 | Aprovar solicitacao pendente
-- EXPECT 0

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Aprovacao de teste'
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-10 | Rejeitar solicitacao pendente
-- EXPECT 0

UPDATE solicitacao_vinculo
SET
    status = 'REJEITADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Rejeicao de teste'
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-11 | Alterar paciente da solicitacao
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET paciente_id = @fx_paciente_b
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-12 | Alterar responsavel da solicitacao
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET responsavel_id = @fx_responsavel_b
WHERE id = @fx_solicitacao_pendente;


-- CASE SV-13 | Reabrir solicitacao aprovada
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET
    status = 'PENDENTE',
    analisada_em = NULL,
    analisada_por_usuario_id = NULL,
    justificativa_decisao = NULL
WHERE id = @fx_solicitacao_aprovada;


-- CASE SV-14 | Reabrir solicitacao rejeitada
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET
    status = 'PENDENTE',
    analisada_em = NULL,
    analisada_por_usuario_id = NULL,
    justificativa_decisao = NULL
WHERE id = @fx_solicitacao_rejeitada;


-- CASE SV-15 | Alterar justificativa de decisao
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET justificativa_decisao = 'Justificativa alterada'
WHERE id = @fx_solicitacao_aprovada;


-- CASE SV-16 | Alterar analista de decisao
-- EXPECT 1644

UPDATE solicitacao_vinculo
SET analisada_por_usuario_id = @fx_usuario_paciente
WHERE id = @fx_solicitacao_aprovada;


-- CASE SV-17 | Criar nova solicitacao apos rejeicao
-- EXPECT 0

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


-- CASE SV-18 | Criar nova solicitacao apos aprovacao
-- EXPECT 0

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



-- =====================================================
-- Etapa 02 - Integridade de paciente_responsavel
-- =====================================================


-- CASE PR-01 | Criar vinculo com solicitacao aprovada
-- EXPECT 0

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


-- CASE PR-02 | Criar vinculo com solicitacao pendente
-- EXPECT 1644

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel,
    @fx_solicitacao_pendente
);


-- CASE PR-03 | Criar vinculo com solicitacao rejeitada
-- EXPECT 1644

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_solicitacao_rejeitada
);


-- CASE PR-04 | Criar vinculo com paciente divergente
-- EXPECT 1644

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel,
    @fx_solicitacao_disponivel
);


-- CASE PR-05 | Criar vinculo com responsavel divergente
-- EXPECT 1644

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_solicitacao_disponivel
);


-- CASE PR-06 | Criar vinculo inicialmente encerrado
-- EXPECT 1644

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id,
    iniciado_em,
    encerrado_em
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel,
    @fx_solicitacao_disponivel,
    CURRENT_TIMESTAMP(6),
    CURRENT_TIMESTAMP(6)
);


-- CASE PR-07 | Reutilizar solicitacao aprovada
-- EXPECT 1062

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


-- CASE PR-08 | Duplicar vinculo ativo com outra solicitacao
-- EXPECT 1062

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_a,
    @fx_responsavel_b,
    @fx_solicitacao_segunda_aprovada
);


-- CASE PR-09 | Alterar paciente do vinculo
-- EXPECT 1644

UPDATE paciente_responsavel
SET paciente_id = @fx_paciente_b
WHERE id = @fx_vinculo_ativo;


-- CASE PR-10 | Alterar responsavel do vinculo
-- EXPECT 1644

UPDATE paciente_responsavel
SET responsavel_id = @fx_responsavel
WHERE id = @fx_vinculo_ativo;


-- CASE PR-11 | Alterar solicitacao de origem
-- EXPECT 1644

UPDATE paciente_responsavel
SET solicitacao_vinculo_id = @fx_solicitacao_segunda_aprovada
WHERE id = @fx_vinculo_ativo;


-- CASE PR-12 | Alterar data de inicio
-- EXPECT 1644

UPDATE paciente_responsavel
SET iniciado_em = DATE_SUB(
    iniciado_em,
    INTERVAL 1 SECOND
)
WHERE id = @fx_vinculo_ativo;


-- CASE PR-13 | Encerrar vinculo ativo
-- EXPECT 0

UPDATE paciente_responsavel
SET encerrado_em = CURRENT_TIMESTAMP(6)
WHERE id = @fx_vinculo_ativo;


-- CASE PR-14 | Encerrar antes da data de inicio
-- EXPECT 1644

UPDATE paciente_responsavel
SET encerrado_em = DATE_SUB(
    iniciado_em,
    INTERVAL 1 SECOND
)
WHERE id = @fx_vinculo_ativo;


-- CASE PR-15 | Reativar vinculo encerrado
-- EXPECT 1644

UPDATE paciente_responsavel
SET encerrado_em = NULL
WHERE id = @fx_vinculo_encerrado;


-- CASE PR-16 | Excluir vinculo
-- EXPECT 1644

DELETE FROM paciente_responsavel
WHERE id = @fx_vinculo_ativo;


-- CASE PR-17 | Criar novo vinculo apos encerramento
-- EXPECT 0

INSERT INTO paciente_responsavel (
    paciente_id,
    responsavel_id,
    solicitacao_vinculo_id
)
VALUES (
    @fx_paciente_b,
    @fx_responsavel_b,
    @fx_solicitacao_novo_vinculo
);
