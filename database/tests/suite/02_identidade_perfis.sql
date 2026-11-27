
-- =====================================================
-- BioHealth | Suite automatizada de testes
-- 02 - Identidade, CPF e perfis
-- MySQL 8.4 LTS
--
-- Metadados interpretados pelo executor.
-- EXPECT 0: sucesso.
-- EXPECT > 0: codigo de erro MySQL esperado.
--
-- Depende das fixtures compartilhadas.
-- Nao executar diretamente.
-- =====================================================

-- CASE ID-01 | Cadastrar pessoa com CPF
-- EXPECT 0
INSERT INTO pessoa (nome, cpf)
VALUES ('Teste ID-01', '90000000001');

-- CASE ID-02 | Cadastrar pessoa sem CPF
-- EXPECT 0
INSERT INTO pessoa (nome, cpf)
VALUES ('Teste ID-02', NULL);

-- CASE ID-03 | CPF duplicado
-- EXPECT 1062
INSERT INTO pessoa (nome, cpf)
VALUES ('Teste ID-03', '52998224725');

-- CASE ID-04 | CPF com formato invalido
-- EXPECT 3819
INSERT INTO pessoa (nome, cpf)
VALUES ('Teste ID-04', '123ABC78901');

-- CASE ID-05 | Nome vazio
-- EXPECT 3819
INSERT INTO pessoa (nome)
VALUES ('   ');

-- CASE ID-06 | Paciente sem CPF
-- EXPECT 1644
INSERT INTO paciente (pessoa_id)
VALUES (@fx_pessoa_funcionario);

-- CASE ID-07 | Responsavel sem CPF
-- EXPECT 1644
INSERT INTO responsavel_legal (pessoa_id)
VALUES (@fx_pessoa_funcionario);

-- CASE ID-08 | Alterar paciente para pessoa sem CPF
-- EXPECT 1644
UPDATE paciente
SET pessoa_id = @fx_pessoa_funcionario
WHERE id = @fx_paciente_a;

-- CASE ID-09 | Alterar responsavel para pessoa sem CPF
-- EXPECT 1644
UPDATE responsavel_legal
SET pessoa_id = @fx_pessoa_funcionario
WHERE id = @fx_responsavel;

-- CASE ID-10 | Remover CPF de paciente
-- EXPECT 1644
UPDATE pessoa
SET cpf = NULL
WHERE id = @fx_pessoa_paciente_a;

-- CASE ID-11 | Remover CPF de responsavel
-- EXPECT 1644
UPDATE pessoa
SET cpf = NULL
WHERE id = @fx_pessoa_responsavel;

-- CASE ID-12 | Duplicar perfil de paciente
-- EXPECT 1062
INSERT INTO paciente (pessoa_id)
VALUES (@fx_pessoa_paciente_a);

-- CASE ID-13 | Duplicar email de usuario
-- EXPECT 1062
INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    @fx_pessoa_paciente_b,
    'fixture.paciente@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

-- CASE ID-14 | Duplicar usuario da mesma pessoa
-- EXPECT 1062
INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    @fx_pessoa_paciente_a,
    'teste.id14@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

-- CASE ID-15 | Usuario com pessoa inexistente
-- EXPECT 1452
INSERT INTO usuario (
    pessoa_id,
    email,
    senha_hash
)
VALUES (
    0,
    'teste.id15@biohealth.invalid',
    'HASH_FICTICIO_TESTE'
);

-- CASE ID-16 | Funcionario sem CPF
-- EXPECT 0
INSERT INTO funcionario (
    pessoa_id,
    cargo
)
VALUES (
    @fx_pessoa_profissional,
    'Cargo ficticio de teste'
);

-- CASE ID-17 | Profissional sem CPF
-- EXPECT 0
INSERT INTO profissional_saude (
    pessoa_id,
    registro_profissional
)
VALUES (
    @fx_pessoa_funcionario,
    'REG-TESTE-ID17'
);
