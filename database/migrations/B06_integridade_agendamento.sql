
-- BioHealth | Pacote B
-- B06 - Integridade dos agendamentos
-- MySQL 8.4 LTS
-- Migracao incremental.
--
-- Pre-condicoes:
-- B02 aplicada.
-- Backup atualizado.
-- Ausencia de registros incompativeis.
-- Ausencia de escritas concorrentes.
--
-- DDL possui commits implicitos.
-- Executar cada etapa separadamente.
-- Interromper em caso de erro.

USE biohealth;

-- ETAPA 1
-- Remover temporariamente a FK composta.

ALTER TABLE agendamento
    DROP FOREIGN KEY
        fk_agendamento_servico_especialidade;

-- ETAPA 2
-- Tornar servico e duracao obrigatorios.

ALTER TABLE agendamento
    DROP CHECK chk_agendamento_servico_duracao,
    DROP CHECK chk_agendamento_duracao,

    MODIFY COLUMN servico_id
        BIGINT UNSIGNED NOT NULL,

    MODIFY COLUMN duracao_minutos
        SMALLINT UNSIGNED NOT NULL,

    ADD CONSTRAINT chk_agendamento_duracao
        CHECK (duracao_minutos BETWEEN 1 AND 1440);

-- ETAPA 3
-- Restaurar a FK composta original da B02.

ALTER TABLE agendamento
    ADD CONSTRAINT fk_agendamento_servico_especialidade
        FOREIGN KEY (servico_id, especialidade_id)
        REFERENCES servico(id, especialidade_id)
        ON DELETE RESTRICT;
