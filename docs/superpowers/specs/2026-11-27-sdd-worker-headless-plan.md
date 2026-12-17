# Worker SDD em modo headless

## Entrega

Uma campanha assinada continua em Linux sem terminal interativo, sessão gráfica ou conversa aberta. O worker usa o `sdd-plan` para escolher as opções recomendadas pela delegação e conduz a execução, o PR, a revisão, o merge pelo SHA conferido e o pós-merge. Assim que confirma o EXEC de um lote, começa o plano do próximo em outro worktree. A campanha encerra quando a fila elegível termina ou registra o motivo de uma parada prevista.

O teste do piloto confere o estado real do TODO e das issues após o merge. Itens fora da delegação e atos reservados ao mantenedor continuam visíveis no relatório da campanha.

## Decisão de planejamento

A [Ponytail original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md) orienta o fatiamento. As tarefas são dois incrementos com provas independentes. Cada teste negativo fica junto do incremento cujo contrato ele verifica.

A proposta usa uma sessão Codex não interativa como orquestradora. Ela segue o [comando do worker](../../../commands/sdd-worker.md), consulta `budget`, `next`, `allows` e `pr-ready` e usa o [relay de planejamento](../../../bin/sdd-plan-codex) e o `sdd run`. O estado da campanha vem do diário, dos handoffs, do Git e do GitHub. Essa forma mantém a divisão de responsabilidades da [ADR 0022](../../adr/0022-the-worker-is-a-session-orchestrator.md). A premissa é que o host permanece ligado e autenticado.

Antes de materializar o `sdd-plan`, conferir L5b e L5c integradas e aproveitar toda prova já presente na base. O que estiver comprovado sai do checkpoint novo. O plano deve identificar cada Check e sua evidência, sem abrir uma tarefa separada para cada comando.

## Dois incrementos

### I1 — Lançar e retomar a campanha sem terminal

Iniciar o orquestrador por um ponto de entrada não interativo e separar sua vida do terminal que o chamou. Usar as primitivas de coordenação do kit para identificar o processo e impedir duas sessões para a mesma campanha. Na retomada, ler o estado persistido e localizar o dono do worktree antes de iniciar outro ato. O diário e o log precisam permitir identificar lote, etapa e motivo de parada. O aviso da campanha precisa chegar por transporte que funcione sem sessão gráfica.

**Check.** Em fixture com delegação assinada, fechar o processo que fez o lançamento e confirmar que a campanha avança com `stdin` fechado e sem `DISPLAY` ou `WAYLAND_DISPLAY`. Tentar um segundo lançamento e comprovar que ele preserva o primeiro dono. Interromper o orquestrador durante um ato e retomar do ponto persistido, sem repetir o ato já concluído nem disputar o checkout de um runner vivo.

### I2 — Provar dois lotes completos e planejamento antecipado

Executar uma campanha de dois lotes em worktrees independentes. Usar o relay para selecionar as opções recomendadas e manter as provas de plano, preflight, suíte, revisão, recibo no SHA, merge e pós-merge. Iniciar o plano do lote seguinte assim que o EXEC do anterior estiver confirmado. Quando o lote anterior integrar, revalidar a base do plano seguinte e seguir com a delegação vigente.

**Check.** Em um remoto de teste, obter evidência temporal de que o planejamento do segundo lote começou durante o EXEC do primeiro. Conferir um único PR e um único merge por lote, a prova do SHA revisado e os totais finais do TODO e das issues. No mesmo cenário, provocar expiração da delegação ou falta de recibo e exigir parada com registro e aviso. A prova negativa deve deixar o GitHub simulado sem mutação após o bloqueio. Fazer um piloto real apenas em campanha com escopo e teto assinados.
