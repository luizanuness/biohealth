
-- =====================================================
-- BioHealth | Suite automatizada de testes
-- 01 - Fixtures compartilhadas
-- Executar somente apos aprovacao do Preflight.
-- Executar na mesma sessao dos testes dependentes.
-- A transacao sera controlada pelo executor.
-- =====================================================

-- 1. Paciente A

INSERT INTO pessoa (nome, cpf)
VALUES ('Fixture Paciente A', '52998224725');

SET @fx_pessoa_paciente_a = LAST_INSERT_ID();

INSERT INTO paciente (pessoa_id)
VALUES (@fx_pessoa_paciente_a);

SET @fx_paciente_a = LAST_INSERT_ID();

-- 2. Paciente B

INSERT INTO pessoa (nome, cpf)
VALUES ('Fixture Paciente B', '11144477735');

SET @fx_pessoa_paciente_b = LAST_INSERT_ID();

INSERT INTO paciente (pessoa_id)
VALUES (@fx_pessoa_paciente_b);

SET @fx_paciente_b = LAST_INSERT_ID();

-- 3. Responsavel legal

INSERT INTO pessoa (nome, cpf)
VALUES ('Fixture Responsavel', '12345678909');

SET @fx_pessoa_responsavel = LAST_INSERT_ID();

INSERT INTO responsavel_legal (pessoa_id)
VALUES (@fx_pessoa_responsavel);

SET @fx_responsavel = LAST_INSERT_ID();

-- 4. Usuario paciente

INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    @fx_pessoa_paciente_a,
    'fixture.paciente@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

SET @fx_usuario_paciente = LAST_INSERT_ID();

-- 5. Funcionario administrativo

INSERT INTO pessoa (nome)
VALUES ('Fixture Funcionario');

SET @fx_pessoa_funcionario = LAST_INSERT_ID();

INSERT INTO funcionario (pessoa_id, cargo)
VALUES (
    @fx_pessoa_funcionario,
    'Administrativo de teste'
);

SET @fx_funcionario = LAST_INSERT_ID();

INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    @fx_pessoa_funcionario,
    'fixture.admin@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

SET @fx_usuario_admin = LAST_INSERT_ID();

-- 6. Papel administrativo

SELECT id INTO @fx_papel_admin
FROM papel
WHERE codigo = 'ADMIN';

INSERT INTO usuario_papel (usuario_id, papel_id)
VALUES (@fx_usuario_admin, @fx_papel_admin);

-- 7. Profissional de saude

INSERT INTO pessoa (nome)
VALUES ('Fixture Profissional');

SET @fx_pessoa_profissional = LAST_INSERT_ID();

INSERT INTO profissional_saude (
    pessoa_id,
    registro_profissional
)
VALUES (
    @fx_pessoa_profissional,
    'REG-TESTE-001'
);

SET @fx_profissional = LAST_INSERT_ID();

INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    @fx_pessoa_profissional,
    'fixture.profissional@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

SET @fx_usuario_profissional = LAST_INSERT_ID();

-- 8. Especialidades

INSERT INTO especialidade (nome)
VALUES ('Especialidade Fixture A');

SET @fx_especialidade_a = LAST_INSERT_ID();

INSERT INTO especialidade (nome)
VALUES ('Especialidade Fixture B');

SET @fx_especialidade_b = LAST_INSERT_ID();

-- 9. Associacao profissional-especialidade

INSERT INTO profissional_especialidade (
    profissional_id,
    especialidade_id
)
VALUES (
    @fx_profissional,
    @fx_especialidade_a
);

-- 10. Convenio

INSERT INTO convenio (nome)
VALUES ('Convenio Fixture');

SET @fx_convenio = LAST_INSERT_ID();

-- 11. Servico da especialidade A

INSERT INTO servico (
    especialidade_id,
    nome,
    descricao,
    duracao_minutos
)
VALUES (
    @fx_especialidade_a,
    'Servico Fixture A',
    'Servico exclusivo para testes',
    30
);

SET @fx_servico_a = LAST_INSERT_ID();

-- 12. Servico da especialidade B

INSERT INTO servico (
    especialidade_id,
    nome,
    descricao,
    duracao_minutos
)
VALUES (
    @fx_especialidade_b,
    'Servico Fixture B',
    'Servico para teste de incompatibilidade',
    60
);

SET @fx_servico_b = LAST_INSERT_ID();


-- =====================================================
-- Fixtures complementares: vinculos
-- =====================================================

-- Segundo responsavel legal

INSERT INTO pessoa (
    nome,
    cpf
)
VALUES (
    'Fixture Responsavel B',
    '98765432100'
);

SET @fx_pessoa_responsavel_b = LAST_INSERT_ID();

INSERT INTO responsavel_legal (
    pessoa_id
)
VALUES (
    @fx_pessoa_responsavel_b
);

SET @fx_responsavel_b = LAST_INSERT_ID();


-- Solicitacao pendente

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

SET @fx_solicitacao_pendente = LAST_INSERT_ID();


-- Solicitacao aprovada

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

SET @fx_solicitacao_aprovada = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'APROVADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Aprovacao ficticia'
WHERE id = @fx_solicitacao_aprovada;


-- Solicitacao rejeitada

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

SET @fx_solicitacao_rejeitada = LAST_INSERT_ID();

UPDATE solicitacao_vinculo
SET
    status = 'REJEITADA',
    analisada_em = CURRENT_TIMESTAMP(6),
    analisada_por_usuario_id = @fx_usuario_admin,
    justificativa_decisao = 'Rejeicao ficticia'
WHERE id = @fx_solicitacao_rejeitada;


-- 13. Inventario das fixtures


SELECT
    'FX-01' AS caso,
    'Fixtures compartilhadas' AS descricao,
    IF(
        @fx_paciente_a IS NOT NULL
        AND @fx_paciente_b IS NOT NULL
        AND @fx_responsavel IS NOT NULL
        AND @fx_responsavel_b IS NOT NULL
        AND @fx_usuario_admin IS NOT NULL
        AND @fx_profissional IS NOT NULL
        AND @fx_servico_a IS NOT NULL
        AND @fx_servico_b IS NOT NULL
        AND EXISTS (
            SELECT 1
            FROM solicitacao_vinculo
            WHERE id = @fx_solicitacao_pendente
              AND status = 'PENDENTE'
        )
        AND EXISTS (
            SELECT 1
            FROM solicitacao_vinculo
            WHERE id = @fx_solicitacao_aprovada
              AND status = 'APROVADA'
        )
        AND EXISTS (
            SELECT 1
            FROM solicitacao_vinculo
            WHERE id = @fx_solicitacao_rejeitada
              AND status = 'REJEITADA'
        ),
        'PASS',
        'FAIL'
    ) AS resultado;
