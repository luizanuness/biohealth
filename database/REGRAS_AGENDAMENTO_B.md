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

## Máquina de estados do agendamento

### Status existentes

- AGENDADO: reserva registrada no sistema.
- CONFIRMADO: reserva confirmada.
- CANCELADO: reserva cancelada.
- REALIZADO: atendimento concluído.

### Regras propostas

- RN-AG-15: novos agendamentos devem iniciar
  com status AGENDADO.

- RN-AG-16: agendamentos podem ser confirmados
  ou cancelados.

- RN-AG-17: agendamentos confirmados podem
  ser realizados ou cancelados.

- RN-AG-18: agendamentos cancelados e realizados
  possuem estados terminais.

- RN-AG-19: uma remarcação deve cancelar a
  reserva anterior e criar uma nova reserva
  com status AGENDADO.

- RN-AG-20: transições inválidas devem ser
  rejeitadas pelo backend.

### Estado de implementação

- ENUM de status: implementado no MySQL.
- Histórico de remarcação: estrutura B04 aplicada.
- Controle de transições: planejado.
- Testes de transições: pendentes.

## Auditoria de agendamentos

### Decisão aprovada

Manter o histórico completo de alterações
de status dos agendamentos.

### Regras propostas

- RN-AG-28: registrar a criação de cada novo
  agendamento no histórico.

- RN-AG-29: registrar todas as transições
  de status dos agendamentos.

- RN-AG-30: identificar o usuário responsável
  pela operação.

- RN-AG-31: registrar a data e hora da
  operação em UTC.

- RN-AG-32: preservar os eventos de histórico,
  impedindo alterações e exclusões indevidas.

- RN-AG-33: atualizar o status e inserir
  o histórico na mesma transação.

- RN-AG-34: não fabricar eventos retroativos
  para agendamentos legados.

### Estado de implementação

- Migração B05: aplicada no MySQL.
- Estrutura da tabela: validada.
- Chaves estrangeiras: confirmadas.
- Constraints e índices: confirmados.
- Registro automático pelo backend: pendente.
- Proteção contra alterações e exclusões
  do histórico: pendente.
- Testes comportamentais: pendentes.
- Testes de integração: pendentes.
