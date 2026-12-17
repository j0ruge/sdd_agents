---
missao: 20261216-l7b-sensores-e-provas
titulo: Sensores e provas de aceitação do L7b
data: 2026-12-16
versao:
branch: codex/l7b-sensores-e-provas
aprovacao: humano-2026-12-16
risk_links: v1
adr: docs/adr/0035-serialize-adr-allocation-across-worktrees.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7b
---

# Missão — Sensores e provas de aceitação do L7b

## Problema (Gemba)

No HEAD `ab3730a8`, cinco títulos da fila L7b continuam abertos em `TODO.md`, nas linhas 79, 86, 129, 453 e 460. A fixture de `TEST_CMD` publica o PID antes de confirmar que o filho executa `sleep`. A fixture de `close` descarta o diagnóstico do preparo do remoto. Dois leitores de caminhos deixam a detecção de rename esconder a origem. O alocador de ADR consulta os worktrees, mas dois escritores podem ler o mesmo máximo antes da reserva. No L5, uma resolução alheia mudou a contagem do I18 de 17 para 18, embora os 17 pares previstos continuassem presentes.

A sexta entrada da fila, #521, tem correção em `a951f1e2`, prova registrada na L6a, integração em #574 e baixa em #575. Os três guias continuam na cópia do catálogo.

## Métrica

- #520 e #522 distinguem, respectivamente, prontidão de mero lançamento e erro de preparo de erro do `close`.
- #471 tem duas guardas exercitadas por rename real de arquivos de texto inofensivos. Cada guarda considera origem e destino.
- #525 tem duas chamadas válidas concorrentes com dois sucessos e números distintos. Quando a primeira falha na declaração da spec, a segunda pode obter o número liberado.
- #526 confere 17 de 17 pares exatos antes e depois da baixa. A prova recusa título ou hash trocado mesmo com contagem 17.
- Cinco itens da L7b recebem marcadores verificáveis. O Check passa com os itens abertos e depois da baixa legítima. Desaparecimento prematuro reprova. A #521 conserva sua baixa.

## Resultado esperado

Uma falha identifica a operação e o estado que a produziram. As duas guardas recebem a mudança completa de caminho. Duas sessões podem reservar ADRs no mesmo repositório sem colisão. Quem reexecutar a própria célula I18 consegue demonstrar quais itens o L5 resolveu. A recepção vincula a revisão Codex e o CI independente ao SHA publicado.

## Fora de escopo

Preservar a fila assinada, a resolução da #521 e os relatórios históricos do L5. O catálogo integral fica para o fechamento da campanha. A baixa dos itens, a projeção da catraca e a atualização do espelho pertencem ao pós-merge. A coordenação de reservas abrange worktrees ligados ao mesmo repositório Git local.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill encerrado | ✅ | Três respostas registradas nas decisões abaixo. |
| b | Kaizen e DDD | ✅ | K1–K8 contemplados no plano. DDD justificado abaixo. |
| c | Autocontenção comprovada por sessão nova | ✅ | Uma sessão Codex nova leu os três artefatos materializados e identificou a fixture, o controle com atraso, a prova pelo executável do PID e a limpeza no I1. |
| d | Checks executáveis, vermelhos no HEAD e riscos validados | ✅ | `--check`, `--red` e `--risks-required` retornaram 0 em `ab3730a8`. As seis linhas ficaram vermelhas. Em I6, o código 127 confirma que a prova ainda não foi entregue. |
| e | Versão | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | Decisão de ADR alocada | ✅ | ADR 0035 proposto e vinculado. `bin/sdd adr check --mission 20261216-l7b-sensores-e-provas --phase plan` retornou 0. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Base, TODO, fixtures, merges e pares históricos conferidos. |
| K2 | Métrica | ✅ | Duas guardas, duas reservas concorrentes, 17 pares históricos e cinco marcadores novos. |
| K3 | Desperdício | ✅ | A #521 já tem prova integrada. Reaproveitar leitores, fixtures e sensores. |
| K4 | Incrementos | ✅ | Cada comportamento fecha com sensor e commit. O fecho usa os hashes dos cinco commits já existentes. |
| K5 | Artefato | ✅ | PID e executável, diagnóstico Git, decisões das guardas, arquivos de ADR, pares do TODO e recibos por SHA. |
| K6 | Jidoka | ✅ | Falha do controle, sabotagem inconclusiva, suíte vermelha ou recibo ausente interrompe o ato correspondente. |
| K7 | Padrão | ✅ | Asserções nos sensores do kit e correção da própria célula histórica. |
| K8 | Registro | ✅ | DOCS registra em `KAIZEN_LOG.md` a missão, a prova antes/depois e os sensores entregues. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. A exclusão mútua muda a coordenação técnica de uma operação existente. ADR, spec, resolução e worktree conservam seus significados.

## Decisões do grill (não re-litigar)

1. Question d7c160aba71448c19395dc1ebf64a30f
   - question: Na #525, quando dois worktrees chamarem \`sdd adr new\` ao mesmo tempo, qual resultado deve passar no teste de aceitação?&#10;&#10;A (recomendada) — A segunda chamada aguarda a primeira concluir e recalcula o próximo número. Se ambas forem válidas, as duas terminam com sucesso e cada uma recebe um número distinto. Se a primeira falhar ao vincular a spec, ela libera a reserva antes de a segunda prosseguir.&#10;&#10;B — A segunda chamada termina imediatamente com um diagnóstico de reserva em andamento. O chamador precisa repetir o comando para obter seu número.&#10;&#10;Recomendo A porque preserva o uso atual do comando por sessões headless e permite provar a correção com duas chamadas concorrentes, sem exigir uma retentativa do operador.
   - answer: (other: A segunda chamada aguarda a primeira concluir e recalcula o próximo número. Se ambas forem válidas, as duas terminam com sucesso e cada uma recebe um número distinto. Se a primeira falhar ao vincular a spec, ela libera a reserva antes de a segunda prosseguir.)

2. Question 7417571bce54499f943999929642e2ff
   - question: Na #526, onde deve ficar a correção do Check I18? O commit \`a033008c\` registrou os 17 pares de título e hash do L5. A REVIEW confirmou os 17 em \`1591328e\`, mas a célula do checkpoint passou a contar 18 ao incluir uma resolução de fora da missão.&#10;&#10;A (recomendada) — Corrigir a célula I18 no checkpoint do L5. Ao reexecutá-la, ela deve conferir cada título e seu hash no histórico Git, inclusive depois da baixa no TODO. O status \`done\`, o hash de entrega \`a033008\` e os relatórios de REVIEW ficam preservados.&#10;&#10;B — Preservar também a expressão original da célula e colocar a conferência dos 17 pares apenas na L7b. Nesse caso, quem reexecutar o checkpoint do L5 continuará usando a contagem global.
   - answer: (other: Corrigir a célula I18 no checkpoint do L5. Ao reexecutá-la, ela deve conferir cada título e seu hash no histórico Git, inclusive depois da baixa no TODO. O status \`done\`, o hash de entrega \`a033008\` e os relatórios de REVIEW ficam preservados.)

3. Question 6966072aaa444066851ce8c0199be539
   - question: Quais dois recibos independentes devem autorizar o merge da L7b no SHA publicado?&#10;&#10;A (recomendada) — O recibo de revisão do Codex, concluído e sem achados abertos, e o recibo de CI independente, com \`tests/run-all.sh\` executada em checkout limpo, SHA registrado e código de saída zero. Esse foi o par conferido no fluxo de merge da L7a. A REVIEW também executa os Checks e a suíte do host.&#10;&#10;B — Os recibos de revisão do Codex e do CodeRabbit, ambos concluídos no SHA publicado e com os achados tratados. Nessa opção, o CI independente continua obrigatório e seu resultado é conferido à parte.
   - answer: (other: O recibo de revisão do Codex, concluído e sem achados abertos, e o recibo de CI independente, com \`tests/run-all.sh\` executada em checkout limpo, SHA registrado e código de saída zero. Esse foi o par conferido no fluxo de merge da L7a. A REVIEW também executa os Checks e a suíte do host.)

## Pendências para o humano

Grill encerrado. A aprovação segue pelo gate regular após alocação do ADR e validação dos arquivos materializados. Publicação e pós-merge seguem a delegação vigente da campanha.
