---
missao: 20261211-l6a-carimbo-por-mutante
titulo: O health repete somente os mutantes que precisam de medição
data: 2026-12-11
branch: feat/sdd-mutation-delta
aprovacao: humano-2026-12-11
risk_links: v1
adr: docs/adr/0030-reuse-proven-mutation-verdicts.md
ddd: n/a
kaizen_log: skipped
campaign: 20261117-zerar-as-issues
lot: L6a
---

# Missão — O health repete somente os mutantes que precisam de medição

## Problema (Gemba)

O health reaproveita uma rodada verde inteira quando a chave de conteúdo coincide. Qualquer
mudança rastreada em `agents/` muda a chave do carimbo. O caso real do PR #337 mudou o agente
de execução e o sensor de chapéu. O catálogo da época foi relançado e interrompido pelo dono
após mais de três horas, conforme o relato na [issue #340](https://github.com/j0ruge/sdd_agents/issues/340).
O mapa de matadores atual guarda nome e tempo e só orienta a ordem.

## Métrica

Sobre o mesmo candidato, controles e versão de ferramentas, o piloto compara todos os
vereditos por slug com `sdd health --full`. A rodada seletiva deve executar menos suítes
de mutante, ter menor tempo de parede no caso de prosa e preservar a decisão do carimbo.
A medição usa uma mudança real quando ainda aplicável, ou registra o recorte equivalente.
Um sensor ou runner alterado, uma prova indisponível e um sobrevivente têm cenários próprios.
O relatório traz contagens, tempo, resultados e qualquer diferença observada. O piloto da L5e
na REVIEW mede os Checks, as chamadas de TEST_CMD e o tempo restante até o merge à parte.

## Resultado esperado

O catálogo usa uma execução anterior que provou a morte do mutante quando os insumos
do mesmo testemunho continuam equivalentes. Um mutante novo, sobrevivente, inconclusivo
ou com prova incerta roda pelo caminho integral. Os controles da rodada continuam verdes
antes de qualquer score. O health integral continua sendo a referência da comparação.

Por decisão de 2026-12-15, a entrega integra essa capacidade como piloto opt-in.
O catálogo integral continua como padrão e a issue #340 permanece aberta até a
validação final da campanha demonstrar paridade e ganho.

## Fora de escopo

Redistribuição da fila, worker headless, cache remoto, troca do pool, mudança de heurística
do mapa, reuso de CI e mudanças na política de integração.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas | ✅ | Decisões abaixo e delegação da campanha |
| b | Kaizen e DDD avaliados | ✅ | K1–K8 e justificativa abaixo |
| c | Autocontenção | ✅ | Plano, artefatos, Check por incremento e caminhos de recuperação na pasta |
| d | Forma, riscos e vermelho no HEAD | ✅ | `--check` e `--risks` rc 0, `--red` 3 de 3 com saída 0 ante o esperado 1 |
| e | Versão aplicável | ✅ | `JIRA_ENABLED=false` |
| f | Decisão de arquitetura | ✅ | `sdd adr check --mission 20261211-l6a-carimbo-por-mutante --phase plan` verificou o vínculo da ADR 0030 |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Chave, sandbox, rodada de controle e caso #337 no plano |
| K2 | Métrica | ✅ | Mesmo mapa de vereditos, menos execuções e menor tempo |
| K3 | Desperdício | ✅ | Cortar repetição de prova válida |
| K4 | Fatiamento | ✅ | Equivalência, integração, ensaio |
| K5 | Check por artefato | ✅ | Três comandos no checkpoint |
| K6 | Jidoka | ✅ | Divergência de prova ou score bloqueia habilitar o reúso por padrão |
| K7 | SDCA | ✅ | Contrato do health, fixtures e ADR |
| K8 | Kaizen Log | ✗ | Registrar o ganho após a medição pareada da rodada final |

## Checklist DDD (`ddd`) — condicional

`n/a` — a mudança diz respeito à prova produzida por um sensor. A decisão entre
os programas Bash que a consomem fica no ADR. O kit continua com o mesmo modelo de missão.

## Decisões do grill (não re-litigar)

Decisões pela opção recomendada em condução direta, com a delegação escrita da campanha.

1. Usar uma prova positiva por slug e com dependências verificáveis, começando pelos
   sensores de menor superfície. Preservar a execução integral para qualquer outro caso.
   - answer: (recommended)
2. Manter o carimbo de conteúdo do PR e os controles do catálogo. O modo integral força
   execução nova. Um acerto por mutante depende de uma execução original, com controles válidos.
   - answer: (recommended)
3. Comparar com o catálogo integral no mesmo candidato, sem fechar a issue se o piloto
   não provar a redução com vereditos iguais. Registrar a medida da L5e em separado.
   - answer: (recommended)
4. Integrar com `SDD_MUTATION_REUSE=1` explícito e usar a rodada final da campanha para
   medir o catálogo. O fluxo padrão continua integral, a issue permanece aberta e a
   entrada de desempenho no Kaizen Log aguarda a medição.
   - answer: (recommended) · ordem do dono em 2026-12-15

## Pendências para o humano

Nenhuma decisão de execução em aberto. Ganho, vereditos e limites entram no PR.
