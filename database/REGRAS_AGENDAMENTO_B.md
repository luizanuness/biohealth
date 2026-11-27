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

## Política de cancelamento e remarcação

### Decisão aprovada

- Antecedência mínima de 24 horas para
  cancelamento e remarcação pelo paciente.

### Regras complementares propostas

- RN-AG-35: permitir cancelamento de consultas
  agendadas ou confirmadas.

- RN-AG-36: preservar o registro original.

- RN-AG-37: liberar o intervalo cancelado.

- RN-AG-38: exigir motivo para cancelamento.

- RN-AG-39: registrar o usuário responsável
  no histórico de status.

- RN-AG-40: aplicar antecedência mínima de
  24 horas ao paciente e responsável autorizado.

- RN-AG-41: permitir exceções por funcionários
  autorizados, mediante justificativa.

- RN-AG-42: impedir cancelamento de consultas
  realizadas.

- RN-AG-43: permitir operações realizadas
  exatamente 24 horas antes da consulta.

- RN-AG-44: centralizar a configuração do
  prazo mínimo no backend.

- RN-AG-45: aplicar a mesma antecedência
  às operações de remarcação.

### Implementação

- Estrutura de banco: disponível.
- Política de antecedência: definida.
- Validação pelo backend: pendente.
- Controle de exceções: pendente.
- Testes unitários e de integração: pendentes.

Não será necessária uma nova migração SQL
para implementar esta política.

## Políticas operacionais de agendamento

### Decisões aprovadas

- Antecedência mínima para agendar: 2 horas.
- Horizonte máximo de agendamento: 60 dias.
- Antecedência mínima para cancelamento
  e remarcação: 24 horas.
- Exceções justificadas para funcionários
  autorizados.
- Motivo de cancelamento obrigatório.
- Intervalos de início a cada 30 minutos.

### Regras complementares

- RN-AG-46: exigir antecedência mínima
  de 2 horas para novos agendamentos.

- RN-AG-47: limitar novos agendamentos
  a 60 dias de antecedência.

- RN-AG-48: rejeitar horários passados.

- RN-AG-49: considerar os limites
  temporais inclusivos.

- RN-AG-50: aplicar a janela de agendamento
  à nova reserva de uma remarcação.

- RN-AG-51: exigir justificativa para
  exceções operacionais autorizadas.

- RN-AG-52: registrar obrigatoriamente
  o motivo do cancelamento no histórico.

- RN-AG-53: centralizar os parâmetros
  temporais na configuração do backend.

### Restrições das exceções operacionais

As exceções não dispensam a validação
de disponibilidade, duração, especialidade,
bloqueios e conflitos de horários.

### Estado de implementação

- Políticas operacionais: definidas.
- Estrutura de persistência: disponível.
- Validações temporais: pendentes.
- Controle de permissões: pendente.
- Testes automatizados: pendentes.

## Política temporal

### Decisões aprovadas

- Fuso operacional: America/Sao_Paulo.
- Disponibilidade e agenda em horário local.
- Bloqueios de agenda em horário local.
- Registros de auditoria em UTC.
- Serviço obrigatório nos agendamentos.
- Duração obrigatória nos agendamentos.

### Regras complementares

- RN-AG-54: utilizar o fuso operacional
  America/Sao_Paulo para a agenda.

- RN-AG-55: armazenar os registros de
  auditoria em UTC.

- RN-AG-56: comparar instantes temporais
  nas validações de antecedência.

- RN-AG-57: exigir serviço em todos
  os agendamentos.

- RN-AG-58: exigir duração em todos
  os agendamentos.

- RN-AG-59: preservar a duração registrada
  no momento da reserva, independentemente
  de alterações posteriores no serviço.

- RN-AG-60: garantir a compatibilidade
  entre serviço e especialidade.

### Estado de implementação

- Política temporal: definida.
- Auditoria UTC: estrutura disponível.
- Migração B06: preparada.
- Aplicação da B06: pendente.
- Conversões temporais no backend: pendentes.
- Validação integrada: pendente.

### Estado de implementação

- Política temporal: definida.
- Auditoria UTC: estrutura disponível.
- Migração B06: aplicada com sucesso.
- Serviço obrigatório: implementado.
- Duração obrigatória: implementada.
- Chave estrangeira composta: preservada.
- Integridade estrutural da B06: validada.
- Conversões temporais no backend: pendentes.
- Testes comportamentais: pendentes.
- Validação integrada: pendente.

### Registro técnico da migração B06

A primeira execução da B06 apresentou o erro
MySQL 1832, devido à tentativa de modificar
uma coluna participante de uma chave estrangeira.

A migração foi corrigida mediante:

1. Remoção temporária da chave estrangeira
   composta entre serviço e especialidade.
2. Alteração da nulabilidade das colunas
   e atualização das constraints CHECK.
3. Restauração da chave estrangeira original.
4. Validação estrutural e conferência dos dados.

A execução corrigida foi concluída com sucesso,
sem perda de registros e sem desativar as
verificações de integridade referencial.
