
-- BioHealth | Pacote B
-- B05 - Historico de status dos agendamentos
-- MySQL 8.4 LTS
-- Migracao incremental e nao destrutiva.

USE biohealth;

CREATE TABLE historico_status_agendamento (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    agendamento_id BIGINT UNSIGNED NOT NULL,
    usuario_id BIGINT UNSIGNED NOT NULL,

    status_anterior ENUM(
        'AGENDADO',
        'CONFIRMADO',
        'CANCELADO',
        'REALIZADO'
    ) NULL,

    status_novo ENUM(
        'AGENDADO',
        'CONFIRMADO',
        'CANCELADO',
        'REALIZADO'
    ) NOT NULL,

    alterado_em DATETIME(6) NOT NULL
        DEFAULT (UTC_TIMESTAMP(6)),

    motivo VARCHAR(255) NULL,

    CONSTRAINT pk_historico_status_agendamento
        PRIMARY KEY (id),

    CONSTRAINT fk_historico_status_agendamento
        FOREIGN KEY (agendamento_id)
        REFERENCES agendamento(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_historico_status_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_historico_status_transicao
        CHECK (
            (
                status_anterior IS NULL
                AND status_novo = 'AGENDADO'
            )
            OR
            (
                status_anterior IS NOT NULL
                AND (
                    (
                        status_anterior = 'AGENDADO'
                        AND status_novo IN (
                            'CONFIRMADO',
                            'CANCELADO'
                        )
                    )
                    OR
                    (
                        status_anterior = 'CONFIRMADO'
                        AND status_novo IN (
                            'CANCELADO',
                            'REALIZADO'
                        )
                    )
                )
            )
        ),

    CONSTRAINT chk_historico_status_motivo
        CHECK (
            motivo IS NULL
            OR CHAR_LENGTH(TRIM(motivo)) > 0
        ),

    INDEX idx_historico_status_agendamento_data (
        agendamento_id,
        alterado_em,
        id
    )

) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
