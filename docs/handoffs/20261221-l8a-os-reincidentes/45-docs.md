---
missao: 20261221-l8a-os-reincidentes
fase: DOCS
status: done
sessao: 01a2a9f9-83e6-7480-8d69-8063d864bb4c
data: 2026-12-24 18:43
gate: "Em `9259a8585c8d3ce26525f5982c58b0ed7a5a6678`, `bash tests/run-all.sh` retornou rc 0 em 23 etapas. `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --anchors TODO.md` retornaram rc 0 com 80 âncoras. `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` retornou rc 0 com 50 casos, 12 controles e a #533 aberta."
---

# Handoff — DOCS — Os reincidentes

## TL;DR

O guia do worker e o glossário explicam a checklist e a prova de aplicação no HEAD do PR.
O Kaizen registra os resultados do lote. A proposta para a regra protegida segue para aplicação no PR.
A #533 permanece aberta. A QA precisa revalidar a árvore com a documentação antes de publicar.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Último commit anterior ao handoff** `9259a858` — registra as provas e alinha a orientação para o merge.
- **Árvore de trabalho durante a verificação** limpa.
- **Suíte** `bash tests/run-all.sh` deu rc 0 em 23 etapas. Três casos nativos do Codex ficaram `skipped` sem opt-in.
- **E2E** `E2E_CMD` vazio. QA exercitou os verbos com Git local e PR simulado.

## Drift checklist

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| I1 · #545 · Seleção da última rodada em `bin/sdd` | — | n/a | Os comandos e a ordem das rodadas permanecem os mesmos. O Check em `47ae0d69` garante o checkout literal com o vizinho concorrente. |
| I2, R2 e R4 · #533 · Inventário e verificador da R8 | Handoff de EXEC da L5b, [record-I2.md](record-I2.md) | ✅ | `24f1523f` liga 50 casos e 12 controles ao relato. `d5761ae1` e `877409a1` mantêm a issue aberta enquanto faltar prova original. |
| I3 · #534 · Extração do guia e migração de navegação | `README.md`, `docs/pipeline.md`, `docs/worker.md`, `CONTEXT.md`, `config/schema.md` | ✅ | `01d30f06` move o guia, atualiza os destinos e verifica as âncoras pelo Check I3. |
| I4 · #553 · Escopo da REVIEW e junções no briefing | `docs/adr/0023-the-next-round-reviews-the-delta.md`, `docs/adr/0037-review-scope-and-merge-evidence.md`, `CONTEXT.md`, `docs/pipeline.md`, `docs/worker.md`, `commands/sdd-worker.md` | ✅ | `d6235043` aloca a ADR 0037. `2b2d1743` atualiza os consumidores e comprova o delta após merge oficial e a rodada integral para origem alheia ou incerta. |
| I5 · #554 · Aviso de cota nos dois verbos do worker | `docs/worker.md` | ✅ | `c97aeab9` documenta o aviso informativo e verifica que achados genuínos e a ausência do recibo Codex continuam a bloquear. |
| I6 e F1 · #555 · Prova das propostas da DOCS no PR | `agents/sdd-docs.md`, `.claude/agents/sdd-docs.md`, `agents/sdd-publisher.md`, `commands/sdd-worker.md`, `templates/pr-body.md`, `docs/pipeline.md`, `docs/worker.md`, `CONTEXT.md` | ✅ | `dec93431` documenta o trecho e o local no HEAD publicado. `6e3cdbf9` aceita a aplicação em checklist mista e recusa trecho pendente. `9259a858` atualiza o verbete e o guia. |
| R1, R3, F2, R5–R9, F3–F6 e R10 · Leitor compartilhado de DOCS e prontidão | `docs/pipeline.md`, `docs/worker.md`, `agents/sdd-docs.md`, `.claude/agents/sdd-docs.md` | ✅ | `7f52e8a5` fecha a forma da tabela marcada, `c2eb0ac6` recusa marca em duas linhas e `f12c243d` lê toda tabela com coluna `Status`. A regra final está nos manuais e no agente. |
| I7 · #567 e título da L7e · Renderização do comando do worker | `commands/sdd-worker.md`, `skills/sdd-worker/CHANGELOG.md` | ✅ | `b2b7cafb` muda a grafia dos argumentos e registra as provas independentes para PR e awk e para a missão de `sdd run`. |
| I8 · #618 · Check de fechamento do TODO | `agents/sdd-planner.md`, `docs/pipeline.md` | ✅ | `bb7fceb1` publica a receita, o vínculo histórico e o teste antes e depois da retirada. |
| I4, I6 e I8 · Convenções de revisão, merge e fechamento | `.claude/rules/anatomia-do-agente.md` | ⛔ | Seções 3 e 4. As três propostas atualizam a regra para junções da base, prova de aplicação e persistência do Check. |
| Suíte, sensores e catraca · `tests/check-gates.sh`, `tests/check-worker.sh`, `tests/check-mutation.sh`, `tests/test_planner_contract.py`, `tests/run-all.sh`, `tests/health-baseline.txt` | — | n/a | As asserções exercitam os contratos cobertos nas linhas anteriores. A edição de `run-all.sh` da missão atualiza o comentário dos caminhos usados pelo sensor. A catraca de mutação da campanha tem etapa própria. |
| Integração da base oficial #643 · Suíte e Checks em paralelo | `.claude/rules/anatomia-do-agente.md`, `CLAUDE.md`, `docs/failure-modes.md`, `templates/checkpoint.md`, `KAIZEN_LOG.md` | ✅ | O merge `38256810` traz as mudanças da base já documentadas. `cd3a99e3` e `a97355ff` descrevem o regime dos Checks. `49bf5797` registra as medidas. |
| Registros de execução, QA e REVIEW, checkpoint e TODO | Handoffs da missão, `TODO.md` | ✅ | `3fbaf2c1` documenta o vínculo dos oito títulos resolvidos com suas provas. `7c0dec21` registra a decisão do F7. `1d036265` fecha a REVIEW r7. |
| Medidas da missão | `KAIZEN_LOG.md` | ✅ | `9259a858` registra os Checks, a cobertura do inventário incompleto e o diferencial do leitor. |

## O que foi feito

- `9259a858` — Documentou a verificação de cada proposta no glossário, apontou do guia do
  worker para a forma marcada e a legada, e registrou o antes e o depois no `KAIZEN_LOG.md`.
- `01d30f06`, `2b2d1743`, `c97aeab9`, `dec93431`, `bb7fceb1` e `f12c243d` — A
  checklist abaixo identifica a documentação que EXEC já sincronizou e os Checks que a acompanham.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Comandos, saídas esperadas e commits dos 24 Checks. |
| [Handoff de EXEC](20-handoff-exec.md#artefatos) | Vínculo dos títulos do TODO com o conserto, o registro e o Check. |
| [Inventário da R8](record-I2.md#pendências-para-a-rodada-final-de-mutação) | As lacunas dos 50 casos e 12 controles da #533. |
| [Guia do worker](../../worker.md#pull-request-readiness) | Como o worker confere a prontidão do HEAD publicado. |
| [Kaizen](../../../KAIZEN_LOG.md) | Medidas do antes e do depois da missão. |

## Boot da próxima fase

Comece pelo [checkpoint](checkpoint.md) e pela [REVIEW r7](40-review-r7.md). O comando
`bin/sdd why 20261221-l8a-os-reincidentes QA` em `9259a858` pediu revalidação após R10 porque a
DOCS alterou arquivos fora da pasta da missão. A QA registra a prova na árvore revisada em
`30-handoff-qa.md`. A decisão de `7c0dec21` prevalece sobre o roteiro de F7 daquele handoff.
Após a QA, use `bin/sdd phase 20261221-l8a-os-reincidentes` para confirmar a fase. Na publicação,
carregue a proposta abaixo com seus três locais e seus trechos no corpo do PR. Se houver merge
delegado, o responsável aplica a proposta e o worker confere o HEAD publicado, inclusive as
notas da rodada sobre esse HEAD, antes do merge. O conserto compartilhado com L7e é `b2b7cafb`
e as duas provas ficam na célula I7.

## Pendências / Decisions for a Human

- Aplicar os três trechos em `.claude/rules/anatomia-do-agente.md` no PR, nos locais indicados
  em [Texto proposto](#texto-proposto). Conservar a proposta e as localizações no corpo do PR.
- Levar à rodada final de mutação as [lacunas da #533](record-I2.md#pendências-para-a-rodada-final-de-mutação).
  M01–M50 e C01–C05/C07–C11 carecem de comando completo, SHA executado, rc e saída. C06 e C12
  têm o comando relatado e carecem de SHA executado, rc e saída. Registrar qualquer nova execução
  como evidência nova.

## Riscos e não-feitos

- A consulta direta `bin/sdd why 20261221-l8a-os-reincidentes DOCS` aprovou a checklist
  commitada e nomeou a regra protegida. Nesta sessão, `bin/sdd phase 20261221-l8a-os-reincidentes`
  parou em EXEC porque o sandbox impediu a criação do log do gate em `.sdd/logs/`.
  A suíte direta passou, e a consulta direta de QA ainda exige revalidação após R10.
- O F7 segue como limite aceito. A regra considera todas as tabelas com coluna `Status`, inclusive em
  exemplos. Para o relatório da missão, use a tabela fechada marcada.
- A REVIEW r7 atribuiu B a Documentation e Overall pelo boot desatualizado da QA. O worker
  exige A em todos os critérios no HEAD que avalia para merge delegado.

## Achados fora de escopo

- O worker leva o F7, a sonda intermitente de HUP e a atualização do roteiro de QA para
  a limpeza pós-merge, conforme a [REVIEW r7](40-review-r7.md) e a decisão `7c0dec21`.
  A [reprodução do F7](30-handoff-qa.md#f7--duas-tabelas-completas-em-itens-consecutivos-bloqueiam-a-docs)
  permanece no handoff de QA.

## Texto proposto

Na seção 3, substitua as quatro linhas entre a âncora do primeiro trecho e “passa ao subagente”
pelo primeiro trecho. A âncora e a linha que começa com “passa ao subagente” ficam no destino.
Na seção 4, insira o segundo trecho após a âncora do `--red` e substitua o parágrafo sobre merge
delegado pelo terceiro trecho.

### Trechos para aplicar
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after ``/codereview:codereview base=<sha>` sobre o `reviewed_head:` da rodada anterior, com essa rodada nomeada`:
> como a lista dos achados abertos. Sem rodada anterior, com status Git inconclusivo, rodada fora
> do commit ou `reviewed_head:` ausente ou inválido, o prompt pede rodada inteira e diz por quê.
> Pela [ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), o delta exige o HEAD revisado
> na cadeia de primeiro pai e que cada merge nela tenha dois pais, com o pai integrado no histórico
> da base oficial configurada. Origem alheia ou incerta exige rodada inteira. O briefing informa os
> SHAs das junções elegíveis. A rodada lê `git show --remerge-diff <merge>` para cada SHA e registra
> o resultado, inclusive quando vazio. O argumento da skill impõe o delta (r7 do #414).
> O mesmo juízo responde por `sdd review-base <missão>`, que o ato `review` do worker

In `.claude/rules/anatomia-do-agente.md`, after `fica verde no instante em que o I1 fecha. Prova "não verde", não "vermelho pelo motivo certo".`:
>
> Para fechar um item do TODO, o Check liga o título exato ao hash do conserto e à prova funcional.
> Com o item presente, exige a resolução no próprio item. Depois da retirada, exige o vínculo no
> registro histórico e o conserto como ancestrais de HEAD. A ausência do título sozinha deixa o Check
> vermelho. [Receita do planner](../../agents/sdd-planner.md#check-for-closing-a-todo-item).

In `.claude/rules/anatomia-do-agente.md`, after `→ 28).`:
> Desde `20261117-o-worker-orquestrador` (ADR 0022 §5) o merge delegado também é gate por artefato,
> fora do runner. `sdd-worker pr-ready` exige as provas no mesmo HEAD publicado e nomeia o primeiro
> item que falha. A rodada mais nova exige A em todos os critérios. Pela
> [ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), cada trecho para um documento
> marcado com ⛔ na checklist da DOCS deve constar no local indicado do documento nesse HEAD.
> Se a redação aprovada mudar, atualize a proposta. Conserve-a no corpo do PR depois de aplicar.
> [Requisitos do merge delegado](../../docs/worker.md#pull-request-readiness).

## Conferência do TODO

A conferência abrange as entradas sobre o teto do turno Codex e a seleção depois do preflight,
a sonda de fechamento que perdeu a sessão DOCS, o roteiro de EXEC que
admitia a segunda marca, o motivo de recusa do F3, as saídas individuais de R5 e R6, a rota de
reteste offline no README da QA, a consulta de bugs do F1 e a varredura de símbolos da r1.
O roteiro de EXEC já tem registro de resolução em `f12c243d`. Os títulos resolvidos pelo lote
mantêm o vínculo histórico até a retirada pós-merge, conforme o [handoff de EXEC](20-handoff-exec.md#artefatos).
O [comando e a saída vazia da consulta de F1](30-handoff-qa.md#L48) já constam do reteste.
A #533 segue na seção aberta sem resolução, como verifica `check-r8-record.py`.
