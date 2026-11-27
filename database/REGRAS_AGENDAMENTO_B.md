# BioHealth — Regras de Agendamento

## Estado

Modelagem aprovada parcialmente.
Implementação no backend: pendente.

## Decisões confirmadas

- Duração configurável por serviço.
- Agenda semanal configurável por profissional.
- Bloqueios excepcionais de agenda.
- Horários de início a cada 30 minutos.

## Regras propostas

- RN-AG-01: gerar horários em intervalos de 30 minutos.
- RN-AG-02: respeitar a duração do serviço.
- RN-AG-03: respeitar a disponibilidade semanal.
- RN-AG-04: impedir conflitos com consultas não canceladas.
- RN-AG-05: respeitar bloqueios de agenda.
- RN-AG-06: permitir atendimentos consecutivos.
- RN-AG-07: validar profissional e especialidade.
- RN-AG-08: preservar consultas canceladas.

## Modelo de dados

- servico
- agendamento
- disponibilidade_profissional
- bloqueio_agenda
- profissional_saude
- profissional_especialidade

## Backend

Tecnologia planejada: Java + Spring Boot.

A geração de horários, a confirmação transacional
e a prevenção de sobreposição ainda não foram
implementadas.

## Pendências

- Definir cancelamento e remarcação.
- Definir antecedência mínima para agendamento.
- Definir fuso horário operacional.
- Definir tratamento de agendamentos legados.
- Validar disponibilidade e concorrência.
