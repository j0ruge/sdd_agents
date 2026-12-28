---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: EXEC
status: done
sessao: 01a2bdc9-6584-79f3-916e-eaa6f793b969
data: 2026-12-28 15:47
gate: "`nice -n 10 bash tests/run-all.sh` no checkout da missão em `051059d0d99a63c45f02cfc9b42668cea7b5b8d3` retornou rc 0 e `suite green` em 23 etapas. O Check de I6 retornou `0 1 0 1`. As saídas da suíte confirmaram os códigos de retorno e as contagens esperadas dos seis Checks."
---

# Handoff — EXEC — Runner, sensores e chapéus

## TL;DR

Os seis incrementos passaram. O runner retoma pelo estado em disco, os sensores medem a árvore e a saída corretas,
e o aceite e o fechamento usam os vínculos comprovados. Os três chapéus recebem a evidência de reincidência.
O health lembra a conferência de versões. Em QA, reproduza as jornadas com fixtures locais.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`
- **Conserto de I6** `6e18dadf` e recibo `ee8df1e0`
- **Árvore avaliada** `051059d0d99a63c45f02cfc9b42668cea7b5b8d3`.
  Esse commit se perdeu quando a sessão estourou o prazo. Os commits foram refeitos com o mesmo conteúdo.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → rc 0, `suite green`, 23 etapas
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Seis Checks executáveis e os SHAs funcionais. |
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

Leia `00-missao.md`, `01-plano.md` e `checkpoint.md`. Em `tests/check-preflight.sh`, reproduza a
retomada suja, o vermelho com F/R em aberto e a segunda falha real. Em `tests/check-gates.sh`,
reproduza o aceite dos dois ADRs e o fechamento quando a base está em outro worktree.
Rode `nice -n 10 bash tests/check-autonomy.sh` para comparar os três boots e
`nice -n 10 bash tests/check-health.sh` para a fronteira de 30 dias. As fixtures montam tudo em
diretórios temporários e usam comandos stub no lugar de sessões e serviços reais.
Em `tests/check-codex-runner.sh`, confira o perfil de loopback ligado e desligado. A fixture do boot
com incrementos abertos mede zero execuções de `TEST_CMD`. O probe com o exemplo de QA confirmou
que `--green` executa regressão e jornada, preservando a falha de cada comando.
A leitura independente Codex foi exercitada com adaptador simulado em modo somente leitura.
O probe entregou o contrato integral do executor e os três artefatos e gravou o recibo que o leitor valida.
O ensaio de segredo usou marcador sintético com o arquivo e a nota no escopo do scanner.

Em REVIEW, confira os controles negativos dos seis Checks e a correspondência literal dos recibos.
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
