---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 8
status: done
sessao: 8ac5c499-3417-49af-a4ad-ab67f7320f8e
data: "2026-12-24 19:56"
gate: "Em 26e2dd3200010b2a5c3c88289730a4bd6cb0cb01, o worker executou a suíte configurada `tests/run-all.sh` por `sdd-worker review-suite`, rc 0 e `suite green` em 23 etapas (488 s), log em .sdd/logs/20261221-l8a-os-reincidentes/worker-review-test-20261224-193928-qL3uSh.log. O worker executou `tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes`, rc 0 nos 24 Checks em done (475 s). O revisor conferiu os dois registros, o sha256 do log da suíte, o HEAD e a árvore limpa depois das corridas."
reviewed_head: 26e2dd3200010b2a5c3c88289730a4bd6cb0cb01
---

# Review — rodada r8 — Os reincidentes

## TL;DR

Rodada delta sobre a prosa da DOCS e os espelhos dos agentes, sem mudança em código, testes ou templates.
O motivo do B da r7 foi corrigido: o handoff de QA já não encaminha o F7 para a EXEC.
Os três trechos da regra estão no local indicado e os oito espelhos são idênticos às fontes.
A suíte e os 24 Checks passaram em `26e2dd32`. Os oito critérios ficam em A.
Zero achados que peçam incremento. Dois LOW de forma ficam registrados. O `verified_head:` do `50-pr.md` precisa ser atualizado antes do merge.

## Nota da rodada

`sdd review-base 20261221-l8a-os-reincidentes` devolveu `base=7c0dec214de11fa8f6b27bb50827e515438e6b31`.
A skill `codereview` recebeu esse argumento. O delta até `26e2dd3200010b2a5c3c88289730a4bd6cb0cb01` tem sete commits, nenhum merge e 12 arquivos.

| Commit | Efeito no escopo |
|---|---|
| `1d036265` | Registrou a r7. |
| `9259a858` | DOCS em `CONTEXT.md`, `KAIZEN_LOG.md` e `docs/worker.md`. |
| `4b6d699b` | Escreveu o `45-docs.md` com a checklist e a proposta para a regra. |
| `7be0c575` | Revalidou a QA e corrigiu o roteiro do F7. |
| `997ac771` | Aplicou os três trechos em `.claude/rules/anatomia-do-agente.md`. |
| `2c22b93a` | Registrou o PR #646. |
| `26e2dd32` | Sincronizou os espelhos do planner e do publisher, em resposta ao thread PRRT_kwDOT4v71c7Iv3i7 do Codex. |

`git diff --name-only 7c0dec21 26e2dd32` não lista nada em `bin/`, `tests/`, `agents/`, `templates/`, `config/` ou `commands/`.

### Medições

A suíte e os Checks foram **executados pelo worker** no HEAD revisado e **conferidos pelo revisor**, que não os repetiu.

- **Suíte.** `tests/run-all.sh`, produtor `worker`, rc 0 em 23 etapas. O log tem zero linhas `FAIL` e o sha256 dele confere com o bloco `sdd:review-suite` do produtor.
- **Checks.** O comando do `gate:` deu rc 0, com 24 de 24 verdes. Todos executaram nesta rodada. Nenhum foi reaproveitado, porque a cobertura dos insumos não foi declarada.
- **Riscos.** `bash tests/check-checkpoint.sh --risks docs/handoffs/20261221-l8a-os-reincidentes` deu rc 0 numa cópia no mesmo sha. O delta não toca as asserções ligadas a I1–I8, e vale a leitura da [r7](40-review-r7.md#medições).

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R7","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F4","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R8","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R9","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F5","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F6","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R10","head":"26e2dd3200010b2a5c3c88289730a4bd6cb0cb01","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos examinados | Ocorrências | Erros |
|---|---:|---:|---:|
| PASS | 12 | 0 | 0 |

Regex e Gitleaks examinaram 613 linhas adicionadas.

### Pontos conferidos

**1. Roteiro do F7.** O índice do `30-handoff-qa.md` (linhas 80 e 82) diz 24 Checks em `done` e trata o F7 como limite aceito.
O boot (linhas 1036 a 1043) manda consultar `sdd phase` e seguir para a publicação. A proposta original do F7 está marcada
como anterior à retirada em `7c0dec21`. Nenhum outro texto do delta manda a próxima sessão executar trabalho retirado.

**2. Prosa contra o código.**

| Afirmação | Conferida em |
|---|---|
| O delta exige primeiro pai, merges de dois pais e pai integrado na base oficial. Fora disso, rodada inteira com motivo. | `review_base_line`, `bin/sdd:15158-15230` |
| O briefing informa os SHAs das junções. | `bin/sdd:15228` |
| `pr-ready` exige cada trecho dos documentos com ⛔ no local indicado do HEAD. | item 9 de `docs/worker.md` e Check I6 |
| A forma fechada e a legada da checklist estão no manual. | `docs/pipeline.md:671-689`, destino do link novo de `docs/worker.md` |
| 50 casos, 12 controles e a #533 aberta. | `check-r8-record.py`, rc 0, e `record-I2.md` |
| 27 pendências escapavam em 16 mil relatórios e nenhuma depois. | nota do R10 em `checkpoint-notas.md:496`. O gerador não foi repetido. |
| Os commits citados na checklist da DOCS. | 23 SHAs, todos ancestrais do HEAD |

Os links relativos e as âncoras de título dos sete documentos conferidos resolvem.

**3. Trechos propostos.** Uma comparação exata deu uma única ocorrência de cada linha âncora e o trecho inteiro logo abaixo:
linhas 177, 281 e 367 da regra. O primeiro trecho conserva os motivos de rodada inteira e troca "qualquer merge" pela regra da ADR 0037.
O terceiro resume a lista antiga de cinco itens. Recibo do Codex, threads, `MERGEABLE`, `HEAD` local e o limite da pasta da missão
seguem inteiros em `docs/worker.md`, *Pull request readiness*, que lista nove itens e é o destino do link. A contagem antiga já estava defasada.
O resto da regra não contradiz os trechos.

**4. Espelhos.** `diff -r agents .claude/agents` não devolveu diferença nos oito arquivos.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta não muda código, e os oito espelhos dos agentes são idênticos às fontes. |
| Type Safety | A | Os registros trocados entre o runner e o worker são os mesmos avaliados em A na r7. |
| Error Handling | A | As recusas da checklist e do escopo de revisão não mudaram, e a prosa nova as descreve como o código as faz. |
| Security | A | A varredura de 613 linhas adicionadas não achou segredo, e nenhuma permissão mudou. |
| Performance | A | O leitor da checklist não mudou, e a sonda repetida leu 6.000 linhas em 113 ms. |
| Test Coverage | A | A suíte passou em 23 etapas e os 24 Checks passaram no HEAD revisado. |
| Documentation | A | O roteiro do F7 foi corrigido, a prosa nova confere com o código e só restam dois LOW de forma. |
| **Overall** | **A** | O achado que segurava a r7 está fechado e o delta não trouxe achado que peça conserto. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | LOW (forma) | "A checklist abaixo" aponta para a tabela que está acima. | `45-docs.md:51` |
| 2 | LOW (forma) | A atualização do roteiro de QA ainda consta para a limpeza pós-merge, e `7be0c575` já a fez. | `45-docs.md:97` |

Nenhum dos dois manda fazer algo errado. Eles preservam Documentation e Overall.

O achado 1 da r7 está fechado por `7be0c575`. O achado 2 da r7, o F7, segue como limite aceito pelo dono e vai ao `TODO.md` na limpeza pós-merge.

## Incrementos de conserto (R<n>)

Nenhum.

## O que virou incremento

Nada nesta rodada. O conserto do achado do Codex entrou em `26e2dd32` e se prova pela comparação dos espelhos.

## O que foi refutado

- **"O `gate:` do `50-pr.md` nomeia um head que não é mais o do PR"**, apontado como MEDIUM por um verificador.
  O registro é de 19:35 e era verdadeiro em `2c22b93a`. O `verified_head: 997ac771` também é verdadeiro, porque a suíte rodou nesse sha.
  Não é defeito de prosa. É um passo pendente, descrito no boot abaixo.
- **"Os tempos da sonda na r7 não têm saída salva"**, LOW de outro verificador. Repeti
  `bin/sdd _docs-proof-input proposals` com 60, 600 e 6.000 linhas: 35, 41 e 113 ms, contra 37, 39 e 125 ms na r7.

## Achados fora de escopo

- O F7 e a sonda de HUP seguem para o `TODO.md` na limpeza pós-merge, como a r7 registrou.
- `sdd why 20261221-l8a-os-reincidentes QA` neste HEAD responde que a QA não foi revalidada depois do R10, porque a regra e os espelhos
  mudaram depois de `4b6d699b`. Nenhum desses arquivos muda os verbos testados. O corpo do PR já lista esse comportamento do gate para o pós-merge.
- O trecho citado no corpo do PR #646 começa com "n `.claude/rules" em vez de "In". O erro está no GitHub, fora do repositório.

## Pendências / Decisions for a Human

Nenhuma.

## Disposições

Seção escrita pelo worker depois do parecer. Os achados do CodeRabbit chegaram durante a rodada e o
revisor não os avaliou. O worker conferiu cada um no código. Todos são menores, e a régua do dono só abre
rodada para HIGH, ou MEDIUM com confiança. Os consertos e registros estão em `707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da`,
que só toca a pasta da missão.

review-disposition review 6501685042 9e5751ac829525cb3dbf7161542ba1842b3a88e3 26e2dd3200010b2a5c3c88289730a4bd6cb0cb01 Aviso de cota do Copilot. O corpo inteiro diz que o bot não revisou, e não traz achado.

review-disposition review 6501701471 87c37d7e6e37a9717af80e0463e1831125ae182a 26e2dd3200010b2a5c3c88289730a4bd6cb0cb01 O corpo remete ao único achado do Codex, os espelhos atrasados do planner e do publisher. O commit os sincronizou com sdd install --force, e os oito espelhos são idênticos a agents/.

review-disposition review 6501756061 efc53b919a43b0c99c9ee1781afe18ab2b3b78d0 707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da O corpo traz um achado de arquitetura e remete a quatro comentários. O de arquitetura, pr-ready aceitar rodada delta sem prova da leitura das junções, é menor, foi conferido e está registrado em checkpoint-notas.md neste commit, item d, para o TODO.md na limpeza pós-merge. Os quatro comentários têm disposição própria.

review-disposition thread PRRT_kwDOT4v71c7Iv3i7 0d3650545e7d5037be5c3879e6373b2d3c9910c8 26e2dd3200010b2a5c3c88289730a4bd6cb0cb01 Os espelhos do planner e do publisher foram regerados por sdd install --force neste commit. A comparação byte a byte dos oito arquivos com agents/ não acha diferença.

review-disposition thread PRRT_kwDOT4v71c7Iv-NT e74e57853e68f1d87e08c6ea80af7624e4005c2b 707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da Confirmado em destination_issue de bin/sdd-worker. O caso recusa a mais e nunca aprova trecho ausente. Menor, registrado em checkpoint-notas.md neste commit, item a, para o TODO.md na limpeza pós-merge.

review-disposition thread PRRT_kwDOT4v71c7Iv-NX 1fb3a56ac0ff7dbd1ab8bc0f99c1fba1bb4e5f6b 707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da Confirmado na receita de agents/sdd-planner.md. Exige reabrir e apagar o mesmo título sem registro. Menor, registrado em checkpoint-notas.md neste commit, item c, para o TODO.md na limpeza pós-merge.

review-disposition thread PRRT_kwDOT4v71c7Iv-Nc fbaea1e5f4eb74f2b4ef55017114f440b2ff5f85 707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da Confirmado no modo headings de docs_proof_input em bin/sdd. A varredura dos documentos do repo fora dos handoffs não achou título Setext. Menor, registrado em checkpoint-notas.md neste commit, item b, para o TODO.md na limpeza pós-merge.

review-disposition thread PRRT_kwDOT4v71c7Iv-Ne 15490afa2af27a7d6f1e8fb6a8aa862058a521fd 707c7dcd7c9fbc6e2800bed8b333e4d0b227d1da O 30-handoff-qa.md ganhou neste commit a nota com a regra atual e o resultado certo dos casos com pend no exemplo, rc 1 e not-ready docs. Os roteiros ficam como registro das medições nos commits citados.

## Boot da próxima fase

1. Commitar esta rodada sem tocar caminho fora da pasta da missão, ou o `pr-ready` deixa de aceitar o `reviewed_head:`.
2. No `50-pr.md`, trocar `verified_head:` para `26e2dd3200010b2a5c3c88289730a4bd6cb0cb01`, com a suíte desta rodada como prova, e refazer a projeção do TODO.
   O `gate_PR` recusa o valor atual, porque `26e2dd32` mudou `.claude/agents/` depois de `997ac771`.
3. Conferir no HEAD publicado o recibo do Codex, os threads, o `local/ci` e o `pr-ready`.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

Nenhum.

**Deferred (form)**

- `45-docs.md:51` e `45-docs.md:97`, descritos nos achados 1 e 2.
- `30-handoff-qa.md:998` liga a causa do F7 a `bin/sdd#L2575`. O trecho que carrega a coluna está em 2586–2596. A linha é anterior ao delta.

**Outside scope (tracker)**

- F7 e a sonda de HUP, no pós-merge.

_Custo da revisão: skill `codereview` 2.30.7. Zero arquivos de código, então a varredura de símbolos não rodou. Dois verificadores em `sonnet` leram 230 unidades de prosa, com 33 chamadas informadas._
