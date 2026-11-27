
-- BioHealth | Pacote B
-- B04 - Historico de remarcacoes
-- MySQL 8.4 LTS
-- Migracao incremental e nao destrutiva.

USE biohealth;

ALTER TABLE agendamento
    ADD COLUMN agendamento_origem_id
        BIGINT UNSIGNED NULL,

    ADD CONSTRAINT fk_agendamento_origem
        FOREIGN KEY (agendamento_origem_id)
        REFERENCES agendamento(id)
        ON DELETE RESTRICT,

    ADD CONSTRAINT chk_agendamento_origem_diferente
        CHECK (
            agendamento_origem_id IS NULL
            OR agendamento_origem_id <> id
        );

CREATE UNIQUE INDEX uq_agendamento_origem
    ON agendamento (agendamento_origem_id);
