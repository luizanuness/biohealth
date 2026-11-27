
-- BioHealth | Pacote B
-- B06 - Integridade dos agendamentos
-- MySQL 8.4 LTS
-- Migracao incremental.
--
-- Pre-condicoes:
-- B02 aplicada.
-- Backup atualizado.
-- Ausencia de registros com servico ou duracao nulos.
-- Executar uma unica vez.

USE biohealth;

ALTER TABLE agendamento

    DROP CHECK chk_agendamento_servico_duracao,

    DROP CHECK chk_agendamento_duracao,

    MODIFY COLUMN servico_id
        BIGINT UNSIGNED NOT NULL,

    MODIFY COLUMN duracao_minutos
        SMALLINT UNSIGNED NOT NULL,

    ADD CONSTRAINT chk_agendamento_duracao
        CHECK (duracao_minutos BETWEEN 1 AND 1440);
