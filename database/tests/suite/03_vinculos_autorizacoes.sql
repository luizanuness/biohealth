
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



-- =====================================================
-- Etapa 03 - Categorias de acesso
-- =====================================================

-- CASE CA-01 | Cadastrar categoria valida
-- EXPECT 0

INSERT INTO categoria_acesso (codigo, descricao)
VALUES ('CATEGORIA_TESTE', 'Categoria ficticia');

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1 FROM categoria_acesso
            WHERE codigo = 'CATEGORIA_TESTE'
        ),
        'PASS', 'FAIL'
    );


-- CASE CA-02 | Duplicar codigo de categoria
-- EXPECT 1062

INSERT INTO categoria_acesso (codigo, descricao)
VALUES ('DADOS_CADASTRAIS', 'Categoria duplicada');


-- CASE CA-03 | Cadastrar codigo vazio
-- EXPECT 3819

INSERT INTO categoria_acesso (codigo, descricao)
VALUES ('', 'Categoria ficticia');


-- CASE CA-04 | Cadastrar descricao vazia
-- EXPECT 3819

INSERT INTO categoria_acesso (codigo, descricao)
VALUES ('CATEGORIA_TESTE', '');


-- =====================================================
-- Etapa 04 - Autorizacoes de acesso
-- =====================================================

-- CASE AU-01 | Criar autorizacao em rascunho
-- EXPECT 0

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin
);

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = LAST_INSERT_ID()
              AND status = 'RASCUNHO'
              AND encerrada_em IS NULL
        ),
        'PASS', 'FAIL'
    );


-- CASE AU-02 | Criar autorizacao diretamente ativa
-- EXPECT 1644

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id,
    status
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin,
    'ATIVA'
);


-- CASE AU-03 | Conceder autorizacao sem papel ADMIN
-- EXPECT 1644

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_paciente
);


-- CASE AU-04 | Conceder autorizacao com ADMIN inativo
-- EXPECT 1644

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_autorizacao_livre,
    @fx_usuario_admin_inativo
);


-- CASE AU-05 | Conceder autorizacao para vinculo encerrado
-- EXPECT 1644

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    @fx_vinculo_encerrado,
    @fx_usuario_admin
);


-- CASE AU-06 | Conceder autorizacao para vinculo inexistente
-- EXPECT 1644

INSERT INTO autorizacao_acesso_paciente (
    paciente_responsavel_id,
    concedida_por_usuario_id
)
VALUES (
    0,
    @fx_usuario_admin
);


-- CASE AU-07 | Ativar autorizacao sem categoria
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_sem_categoria;


-- CASE AU-08 | Ativar autorizacao com categoria
-- EXPECT 0

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_rascunho;

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = @fx_autorizacao_rascunho
              AND status = 'ATIVA'
        )
        AND EXISTS (
            SELECT 1
            FROM autorizacao_categoria
            WHERE autorizacao_id = @fx_autorizacao_rascunho
              AND categoria_id = @fx_categoria_cadastral
        ),
        'PASS', 'FAIL'
    );


-- CASE AU-09 | Ativar segunda autorizacao para mesmo vinculo
-- EXPECT 1062

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_duplicada;



-- CASE AU-10 | Adicionar categoria ao rascunho
-- EXPECT 0

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_sem_categoria,
    @fx_categoria_cadastral
);

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1
            FROM autorizacao_categoria
            WHERE autorizacao_id =
                @fx_autorizacao_sem_categoria
              AND categoria_id =
                @fx_categoria_cadastral
        ),
        'PASS', 'FAIL'
    );


-- CASE AU-11 | Duplicar categoria na autorizacao
-- EXPECT 1062

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_rascunho,
    @fx_categoria_cadastral
);


-- CASE AU-12 | Adicionar categoria a autorizacao ativa
-- EXPECT 1644

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_ativa,
    @fx_categoria_saude
);


-- CASE AU-13 | Adicionar categoria a autorizacao encerrada
-- EXPECT 1644

INSERT INTO autorizacao_categoria (
    autorizacao_id,
    categoria_id
)
VALUES (
    @fx_autorizacao_encerrada,
    @fx_categoria_cadastral
);


-- CASE AU-14 | Alterar categoria concedida
-- EXPECT 1644

UPDATE autorizacao_categoria
SET categoria_id = @fx_categoria_saude
WHERE autorizacao_id = @fx_autorizacao_ativa
  AND categoria_id = @fx_categoria_agendamentos;


-- CASE AU-15 | Excluir categoria concedida
-- EXPECT 1644

DELETE FROM autorizacao_categoria
WHERE autorizacao_id = @fx_autorizacao_ativa
  AND categoria_id = @fx_categoria_agendamentos;



-- CASE AU-16 | Alterar identidade da concessao
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET paciente_responsavel_id =
    @fx_vinculo_autorizacao_livre
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-17 | Alterar data da concessao
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET concedida_em = DATE_SUB(
    concedida_em,
    INTERVAL 1 SECOND
)
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-18 | Retornar autorizacao ativa para rascunho
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET status = 'RASCUNHO'
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-19 | Revogar autorizacao como ADMIN
-- EXPECT 0

UPDATE autorizacao_acesso_paciente
SET
    status = 'ENCERRADA',
    encerrada_em = GREATEST(
        CURRENT_TIMESTAMP(6),
        concedida_em
    ),
    motivo_encerramento = 'REVOGACAO_ADMINISTRATIVA',
    encerrada_por_usuario_id = @fx_usuario_admin,
    justificativa_encerramento = 'Revogacao de teste'
WHERE id = @fx_autorizacao_ativa;

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = @fx_autorizacao_ativa
              AND status = 'ENCERRADA'
              AND encerrada_em >= concedida_em
              AND motivo_encerramento =
                  'REVOGACAO_ADMINISTRATIVA'
              AND encerrada_por_usuario_id =
                  @fx_usuario_admin
              AND justificativa_encerramento =
                  'Revogacao de teste'
        )
        AND EXISTS (
            SELECT 1
            FROM autorizacao_categoria
            WHERE autorizacao_id = @fx_autorizacao_ativa
              AND categoria_id = @fx_categoria_agendamentos
        ),
        'PASS', 'FAIL'
    );


-- CASE AU-20 | Revogar autorizacao sem papel ADMIN
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET
    status = 'ENCERRADA',
    encerrada_em = CURRENT_TIMESTAMP(6),
    motivo_encerramento = 'REVOGACAO_ADMINISTRATIVA',
    encerrada_por_usuario_id = @fx_usuario_paciente,
    justificativa_encerramento = 'Revogacao indevida'
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-21 | Revogar autorizacao sem justificativa
-- EXPECT 3819

UPDATE autorizacao_acesso_paciente
SET
    status = 'ENCERRADA',
    encerrada_em = CURRENT_TIMESTAMP(6),
    motivo_encerramento = 'REVOGACAO_ADMINISTRATIVA',
    encerrada_por_usuario_id = @fx_usuario_admin,
    justificativa_encerramento = NULL
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-22 | Encerrar autorizacao por vinculo ainda ativo
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET
    status = 'ENCERRADA',
    encerrada_em = CURRENT_TIMESTAMP(6),
    motivo_encerramento = 'ENCERRAMENTO_VINCULO',
    encerrada_por_usuario_id = NULL,
    justificativa_encerramento = NULL
WHERE id = @fx_autorizacao_ativa;


-- CASE AU-23 | Reativar autorizacao encerrada
-- EXPECT 1644

UPDATE autorizacao_acesso_paciente
SET
    status = 'ATIVA',
    encerrada_em = NULL,
    motivo_encerramento = NULL,
    encerrada_por_usuario_id = NULL,
    justificativa_encerramento = NULL
WHERE id = @fx_autorizacao_encerrada;


-- CASE AU-24 | Excluir autorizacao
-- EXPECT 1644

DELETE FROM autorizacao_acesso_paciente
WHERE id = @fx_autorizacao_ativa;



-- CASE AU-25 | Encerrar automaticamente autorizacao ao encerrar vinculo
-- EXPECT 0

UPDATE paciente_responsavel
SET encerrado_em = CURRENT_TIMESTAMP(6)
WHERE id = @fx_vinculo_ativo;

-- POST
SELECT 'BIOHEALTH_POST',
    IF(
        EXISTS (
            SELECT 1
            FROM paciente_responsavel
            WHERE id = @fx_vinculo_ativo
              AND encerrado_em IS NOT NULL
        )

        AND EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE id = @fx_autorizacao_ativa
              AND status = 'ENCERRADA'
              AND encerrada_em >= concedida_em
              AND motivo_encerramento =
                  'ENCERRAMENTO_VINCULO'
              AND encerrada_por_usuario_id IS NULL
              AND justificativa_encerramento IS NULL
        )

        AND NOT EXISTS (
            SELECT 1
            FROM autorizacao_acesso_paciente
            WHERE paciente_responsavel_id =
                @fx_vinculo_ativo
              AND status = 'ATIVA'
        )

        AND EXISTS (
            SELECT 1
            FROM autorizacao_categoria
            WHERE autorizacao_id = @fx_autorizacao_ativa
              AND categoria_id = @fx_categoria_agendamentos
        ),

        'PASS', 'FAIL'
    );


-- CASE AU-26 | Ativar autorizacao apos encerramento do vinculo
-- EXPECT 1644

-- SETUP

UPDATE paciente_responsavel
SET encerrado_em = CURRENT_TIMESTAMP(6)
WHERE id = @fx_vinculo_autorizacao_livre;

-- SQL

UPDATE autorizacao_acesso_paciente
SET status = 'ATIVA'
WHERE id = @fx_autorizacao_rascunho;
