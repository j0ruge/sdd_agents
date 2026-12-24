---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 9
status: done
sessao: 8ac5c499-3417-49af-a4ad-ab67f7320f8e
data: "2026-12-24 20:44"
gate: "Em 7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2, o worker executou a suíte `tests/run-all.sh`, rc 0 e `suite green`, com zero linhas FAIL (443 s). O worker executou `tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes`, rc 0 nos 24 Checks em done (490 s). O revisor leu os dois logs, o HEAD e a árvore limpa depois das corridas, e não repetiu nenhuma delas."
reviewed_head: 7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2
---

# Review — rodada r9 — Os reincidentes, limpeza pós-merge

## TL;DR

Rodada inteira sobre o PR #647, a limpeza depois do merge do #646. A base é a `main` em `741855fc`.
Saíram 42 itens do `TODO.md` e entraram oito, de 81 para 47. Todos os que saíram têm destino.
A regra de entrada é fiel ao texto C, e nenhuma lógica mudou em `tests/`.
A #533 vale no registro decidido e volta a reprovar quando some sem ele.
A suíte e os 24 Checks passaram em `7ed130c8`. Os oito critérios ficam em A.
Três achados LOW, nenhum pede incremento.

## Nota da rodada

`sdd review-base` pediu a rodada inteira porque a branch nasceu fora da cadeia da missão.
A skill `codereview` recebeu `base=741855fc4728b9668ec0fc7c9a5f1b6d916ce752`. O escopo tem um commit, 17 arquivos, 348 linhas a mais e 319 a menos.
O único código com lógica alterada é o `check-r8-record.py`, então a análise foi feita na própria sessão, sem agentes.

### Medições

A suíte e os Checks foram **executados pelo worker** no HEAD revisado. O revisor leu os logs e não repetiu as corridas.

- **Suíte.** `tests/run-all.sh`, rc 0, 443 s, zero linhas `FAIL`. O log é o `suite-chore.log` do worker, sha256 `f62890f7d115bd63de7904102ca6af9bc57a49f12e4c4153d9bbf52574321325`.
- **Checks.** O comando do `gate:` deu rc 0, com 24 de 24 verdes, 490 s. Todos executaram nesta rodada. Nenhum foi reaproveitado, porque a cobertura dos insumos não foi declarada.
- **Riscos.** A limpeza não toca as asserções ligadas a I1–I8. Vale a leitura da [r7](40-review-r7.md#medições).

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R7","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F4","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R8","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R9","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F5","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F6","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R10","head":"7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos examinados | Ocorrências | Erros |
|---|---:|---:|---:|
| PASS | 17 | 0 | 0 |

Regex e Gitleaks examinaram 348 linhas adicionadas.

### Pontos conferidos

**1. `TODO.md`.** Um script comparou os títulos abertos nas duas pontas: 81 e 47, com 42 saídas e oito entradas.

| Destino | Itens | Conferência |
|---|---:|---|
| Consertados | 11 | Nove tinham `RESOLVED by`, com oito hashes distintos. Esses oito, `4edda894` (#506) e `596a543a` (#564) são ancestrais de `741855fc`. |
| Decididos | 18 | 15 registros novos. Um deles reúne quatro itens da L8a. |
| Notas da campanha | 13 | 12 com o corpo idêntico ao do item. O outro só teve a linha da âncora atualizada, de 1816 para 1820. |

Os 11 itens da regra nova são os da aprovação de 22/12 às 23:39. Os oito que ela manda manter, #507, #536, #538, #568, #609, #614, #617 e #620, continuam abertos.
O #639 ganhou a linha `RECURRED`. Fora isso, só duas âncoras de itens mantidos mudaram. As 47 âncoras passam no `check-todo.sh --check`.

Os oito itens novos foram lidos contra o código:

| Item | Conferência |
|---|---|
| Recibo do plano e linha em branco | `normalized_checkpoint` pula a linha F ou R e conserva as linhas em volta. |
| Reúso da suíte com o Codex | `review_suite_context` recusa um `HOME` temporário que não esteja vazio. As contagens vêm da medida do worker. |
| Duas tabelas em itens seguidos | O marcador de lista é retirado antes da leitura, e a coluna só zera numa linha que não é de tabela. |
| QA reaberta pelo registro | `qa_review_ahead_of` compara a árvore e exclui só a pasta da missão. |
| Proposta na primeira linha e título sublinhado | `parse_proposals` só aceita `after` e `section`. A seção termina no próximo título que o leitor vê. |
| Receita de fechamento do planner | Com o item ausente, `require_resolution` retorna sem olhar os commits depois do recibo. |
| Delta sem prova das junções | O briefing pede o registro, e `pr-ready` não o lê. |
| "Fixed in" num adiamento | `review_reply_body` tem um texto só. A r8 traz os três adiados. |

**2. Regra de entrada.** O parágrafo do `CLAUDE.md` é o último de `regra-C.md`. Os dois modelos trazem o mesmo sentido.
Eles omitem só a frase final, "Contornar uma vez não conserta o passo", que é justificativa e não muda o critério.

**3. Cabeçalhos dos sensores.** As linhas mudadas nos `tests/*.sh` são todas comentário. No `check-codex-adapter.py` só mudou a docstring.
O limite do `<pre>` foi reproduzido: uma linha a mais dentro do bloco leva a contagem de 24 para 25.
Os do `tomllib` e do link em `templates/` conferem com o `import` e com o `cp -r`. O do `--baseline` confere com o texto do item.
Os três vermelhos falsos e o do temporário vêm dos itens de origem e da triagem, e não foram reproduzidos.

**4. `check-r8-record.py`.** O verificador rodou numa cópia, sobre variantes do `TODO.md` real:

| Variante | Resposta |
|---|---|
| Como está | aceita, `decidida` |
| Sem o registro | reprova |
| Registro sem o inventário | reprova |
| Registro com outro número de issue | reprova |
| Registro repetido | reprova |
| Registro só na seção aberta | reprova |

**5. `KAIZEN_LOG.md` e `notas.md`.** 81, 47, 42, 11, 18, 9, 13 e 8 batem com a contagem acima. A catraca foi para 47 no mesmo commit.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A única lógica nova é um ramo curto no verificador da #533, e o resto de `tests/` só ganhou comentário. |
| Type Safety | A | `verify_open_issue` passou a devolver `aberta` ou `decidida`, e o único chamador que usa o valor trata os dois casos. |
| Error Handling | A | O registro ausente, repetido ou sem o inventário continua reprovando com mensagem própria. |
| Security | A | A varredura de 348 linhas adicionadas não achou segredo, e nenhuma permissão mudou. |
| Performance | A | O verificador só ganhou uma passada pelas linhas decididas, e nenhum sensor mudou de custo. |
| Test Coverage | A | A suíte e os 24 Checks passaram no HEAD, e o autoteste cobre o registro aceito e o registro sem inventário. |
| Documentation | A | Os números, a regra e os destinos conferem, e só restam imprecisões LOW que não mandam fazer nada errado. |
| **Overall** | **A** | Nenhum item se perdeu na limpeza e nenhum achado pede conserto antes do merge. |

## Achados da rodada

| # | Severidade | Achado | Onde | Conserto mínimo |
|---|---|---|---|---|
| 1 | LOW (forma) | O registro "Quatro registros da L8a" aponta a r8, que não descreve os quatro itens. Ele também diz que o do F3 ficou "sem a saída original", e o defeito era a receita aceitar outro motivo de recusa. | `TODO.md:438` | Apontar `40-review-r2.md` (F1 e r1) e `40-review-r4.md` (F3, R5 e R6), e dizer "sem prova completa". |
| 2 | LOW | Com a #533 decidida, o verificador ainda imprime "item aberto sem resolução", a frase que o Check do R2 procura. A linha seguinte informa a decisão. | `check-r8-record.py:186` | Imprimir uma frase que valha para os dois estados e ajustar o Check do R2 junto. |
| 3 | LOW (forma) | O cabeçalho diz que cada nota traz o texto do achado no dia em que saiu, com as âncoras. A sonda de HUP nunca esteve no `TODO.md`, e a nota dela perdeu a linha 2202. | `notas.md:5` e `notas.md:184` | Repor `:2202` e dizer que essa nota veio direto da QA. |

Os três preservam as notas. No 1 e no 3 o texto original segue no histórico e nos handoffs. No 2 a recusa continua certa em todas as variantes, e só a frase é imprecisa.

## Incrementos de conserto (R<n>)

Nenhum.

## O que virou incremento

Nada nesta rodada.

## O que foi refutado

- **"O teste gerador para leitores de markdown ficou sem destino."** É o item 8 dos achados do worker e não está no `TODO.md` nem nas notas. A regra está escrita no `campaign.md` da campanha, no checkout principal, ainda sem commit.
- **"Faltam os itens dos Checks e da suíte em paralelo."** São os itens 3 e 4 dos achados do worker. O #643 já entregou os dois, com medida no `KAIZEN_LOG.md`.
- **"A marca com espaço no fim ficou de fora."** É o item 5. `docs_checklist_rows` já aceita espaço e tabulação depois da marca.
- **"`config/schema.md` não sustenta os registros da #497 e da #498."** A linha 128 diz que as skills são donas do que escrevem em `docs/qa`.

## Achados fora de escopo

Nenhum.

## Pendências / Decisions for a Human

Nenhuma.

## Disposições

Pela régua do dono, só HIGH ou MEDIUM com confiança abre rodada. Os três LOW ficam para a próxima limpeza pós-merge:

1. Registro decidido dos quatro itens da L8a: apontar as rodadas r2 e r4 e dizer "sem prova completa".
2. `check-r8-record.py`: frase que valha para a #533 aberta e decidida, com o Check do R2 junto.
3. `notas.md`: repor a linha da sonda de HUP e dizer que a nota veio direto da QA.

Achados dos bots, chegados depois do parecer. Todos menores. Dois pontos do CodeRabbit sobre a regra de entrada, que
estão só no corpo da revisão dele, também vão para a L9a: dizer onde a próxima missão procura a primeira ocorrência
(as notas da campanha), e incluir o passo escrito do kit na régua de admissão e na triagem do `sdd-kaizen`.

review-disposition review 6502034292 365448a0146fb2792abe3e316b43c2fd93f1bf29 7ed130c82c30ab42d16b31a529e0f1f2eccdd9b2 Aviso de cota do Copilot. O corpo inteiro diz que o bot não revisou, e não traz achado.

review-disposition review 6502150125 85fca7538d39b557f643b37377e2264625fdbf8e 11aee6051acb6fc2901c9d47f30bb7c3d665e01c Quatro achados. O da citação foi consertado neste commit, com autoteste. Os outros três, sobre a regra de entrada nos chapéus, na busca da primeira ocorrência e na triagem, procedem, não foram consertados aqui e vão para a missão L9a.

review-disposition thread PRRT_kwDOT4v71c7IwttZ 2e016ec9d11ea8735b8f3772d009329ab9ab7ffe 11aee6051acb6fc2901c9d47f30bb7c3d665e01c Procede e não foi consertado aqui. Os chapéus do executor e da QA serão alinhados na missão L9a. Registrado em checkpoint-notas.md neste commit, item a.

review-disposition thread PRRT_kwDOT4v71c7Iwttb 9aeda2bc2fad09154ae4bcbf946690b9fed5365f 11aee6051acb6fc2901c9d47f30bb7c3d665e01c O verificador passou a exigir uma linha de registro, começando por "- **". O autoteste com a citação reprovava antes do conserto e passa depois.

## Boot da próxima fase

1. Commitar esta rodada sem tocar caminho fora da pasta da missão, ou o `pr-ready` deixa de aceitar o `reviewed_head:`.
2. Consertar os achados 1 e 3 agora muda arquivos fora da pasta e pede outra rodada. Eles podem ir na próxima limpeza.
3. Conferir no HEAD publicado o recibo do Codex, os threads, o `local/ci` e o `pr-ready`.
4. Commitar o `campaign.md` do checkout principal, que guarda a regra do teste gerador.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Achado 2.

**Deferred (form)**

- Achados 1 e 3.

_Custo da revisão: skill `codereview` 2.30.7, análise na própria sessão, zero agentes. A varredura de símbolos órfãos se limitou ao único arquivo com lógica alterada, sem achado._
