
-- BioHealth | Pacote B
-- B04 - Historico de remarcacoes
-- MySQL 8.4 LTS
-- Migracao incremental e nao destrutiva.

USE biohealth;

ALTER TABLE agendamento
    ADD COLUMN agendamento_origem_id
        BIGINT UNSIGNED NULL,

    ADD CONSTRAINT uq_agendamento_origem
        UNIQUE (agendamento_origem_id),

    ADD CONSTRAINT fk_agendamento_origem
        FOREIGN KEY (agendamento_origem_id)
        REFERENCES agendamento(id)
        ON DELETE RESTRICT;
