---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: EXEC
status: done
sessao: 01a2be59-f2c9-7d91-b92c-9c4cc3ea4d68
data: 2026-12-28 17:53
gate: "Na árvore do conserto `dd5c0593715ae4131a532efe441b8a848d6eb5b3`, `tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas. `bash tests/check-gates.sh` retornou rc 0. O Check de F1 retornou `0 1 1`."
---

# Handoff — EXEC — Runner, sensores e chapéus

## TL;DR

Os seis incrementos do plano e F1 passaram. No checkout atrasado, `sdd close` encontrou a missão exata
na base recém-obtida, consultou o PR correto e avançou a base por fast-forward. QA deve repetir o Check
e a jornada de F1 e atualizar o SHA testado.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`
- **Conserto de F1** `dd5c0593` e árvore avaliada `dd5c0593715ae4131a532efe441b8a848d6eb5b3`
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 etapas
- **E2E** `E2E_CMD` vazio. As jornadas do runner foram exercitadas por fixtures locais.

## O que foi feito

- `1ad2a1ff` · I1 mede a âncora histórica no blob do baseline e detecta perda do símbolo.
- `8f0dc94e` · I2 separa descarte de mescla e documenta os limites da marca de aprovação.
- `e675830a` · I3 admite retomadas comprovadas e alerta sobre cópias Claude defasadas em Codex.
- `1320e41c` · I4 confere e aceita todos os ADRs da lista declarada.
- `341938bf` · I5 lê as resoluções no commit recém-obtido quando a base está ocupada.
- `6e18dadf` · I6 entrega a mesma lista de reincidências a EXEC, REVIEW e QA, alinha seus procedimentos e
  avisa quando a conferência de versões vence ou não pode ser datada. O Check foi de `1 0 1 0` a `0 1 0 1`.
  O alvo da simplificação continua sendo um defeito confirmado. Cada lugar sadio fica fora do checkpoint.

## Retorno da QA — F1

- `dd5c0593` · A busca de `sdd close` verifica a missão local exata, depois a missão exata
  na base recém-obtida e por fim as abreviações locais. A regressão mede código de saída,
  avanço do HEAD e a URL da única consulta ao PR.
- O Check passou de `1 0 1` a `0 1 1`. Na reprodução de QA, o checkout atrasado deixou de consultar
  o PR 7 em estado `OPEN` e consultou apenas o PR 8 em estado `MERGED`. O comando retornou rc 0 e
  avançou a base até o commit remoto. Os controles de fetch recusado e de fechamento entre
  worktrees passaram. A abreviação única selecionou seu PR, e a ambígua foi recusada antes da consulta.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Sete Checks executáveis e os SHAs funcionais. |
| `TODO.md` | Marcadores de resolução conferidos por título. |
| `anatomy-proposal.md` | Texto para DOCS encaminhar à publicação da rule protegida. |

Os 13 títulos retornaram `resolved` na árvore corrente e na simulação de remoção autorizada.
A receita do planner conferiu a ancestralidade, o marcador no título exato, o recibo e o Check da linha.
Os controles de I6 recusaram remoção sem recibo, marcador no vizinho, SHA inexistente, conserto fora da história
e reabertura sem resolução.

| Incremento | Título literal | Conserto | Recibo | Check funcional |
|---|---|---|---|---|
| I6 | O EXEC Codex não consegue repetir o TEST_CMD que usa loopback | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I3 | O `sdd preflight` trava o relançamento de uma missão que já rodou fases | `e675830a` | `c146cd99` | `0 1 0 1` |
| I4 | O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão | `1320e41c` | `66b1ba4a` | `0 1` |
| I5 | O `sdd close` não lista as resoluções quando a base mora noutro worktree | `341938bf` | `d263afe6` | `0 1` |
| I3 | Campanha em Codex acumula cópias de agente defasadas sem aviso | `e675830a` | `c146cd99` | `0 1 0 1` |
| I6 | Ninguém confere de tempos em tempos se o que usamos de terceiros tem versão nova | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I1 | O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora | `1ad2a1ff` | `1b9be41a` | `0 1` |
| I1 | O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo | `1ad2a1ff` | `1b9be41a` | `0 1` |
| I2 | O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca | `8f0dc94e` | `ee494534` | `0 1` |
| I2 | Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê | `8f0dc94e` | `ee494534` | `0 1` |
| I6 | O teste de autocontenção lê "só os três arquivos", e a sessão nova acusa o que o kit já garante | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I6 | A nota de sabotagem de um `R<n>` de segredo repete o literal que ele tirou | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I6 | O exemplo de F no chapéu de QA passa no lint e falha ao executar o Check | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |

## Boot da próxima fase

Em QA, leia a seção F1 de `30-handoff-qa.md`. Rode o Check de F1 em `checkpoint.md` e execute
o bloco de reprodução do handoff de QA a partir da raiz do kit. Nos casos `stale` e `control`,
confira rc 0, uma única consulta a `pull/8` e o HEAD final no tip remoto. Atualize o reteste de F1
e `qa_tested_head` em `30-handoff-qa.md`. A reprodução usa fixtures Git descartáveis e stubs locais.

Em REVIEW, confira os controles negativos dos seis Checks planejados e a correspondência literal dos 13 recibos.
Em DOCS, leve a proposta de anatomia para `45-docs.md` e registre a medição em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Nenhuma decisão em aberto para o EXEC.

## Riscos e não-feitos

- Uma regressão de socket pode aparecer só no gate do último incremento com `CODEX_TEST_LOOPBACK=on`.
- Cabeçalhos de hunk sugerem o local da reincidência. Confirme a parte nos dois commits.
- A conferência real de versões continua no fluxo do operador. O lembrete apenas consulta o histórico do kit.
- A repetição da suíte em um clone sob `/tmp` reprovou o controle do ledger que exige um caminho fora dos diretórios temporários e dois probes do worker que tentaram gravar em `/var/tmp`, onde o sandbox só permite leitura. O replay isolado dos Checks usa um clone sob a área ignorada do checkout.
- A mutação integral fica para o fim da campanha. Nesta fase foram conferidas as 1.080 âncoras de mutação.
- A remoção dos itens do TODO segue a prova pós-integração da ADR 0025.

## Achados fora de escopo

Nenhum achado fora de escopo admitido durante o I6.
