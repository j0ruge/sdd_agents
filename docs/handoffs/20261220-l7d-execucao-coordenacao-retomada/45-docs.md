---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: DOCS
status: done
sessao: 01a298a0-f646-7de0-925a-e3498b5789ad
data: 2026-12-21 10:34
gate: '`SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` e `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` retornaram 0 no SHA `519acc1aa4f36d60f635f78edb828a7bc6a17201`, com 23 etapas e dez Checks verdes. `bash tests/check-hat.sh` retornou 0 no SHA `4c74ba0508d6a75e669056ffd203c8e654dcb81d`.'
---

# Handoff — DOCS — Execução, coordenação e retomada

> Registro para a sessão de publicação da missão.

## TL;DR

Os guias foram sincronizados com as regras de retomada, orçamento, aprovação e leitura dos eventos.
A recuperação de um incremento bloqueado inclui a renovação do aceite quando o plano muda.
A suíte passou em 23 etapas e o checkpoint passou nos dez Checks.
A publicação começa pela matriz abaixo e pelas evidências de EXEC, QA e REVIEW.

## Estado do repo

- **Branch** `codex/l7d-execucao-coordenacao-retomada`, sem upstream configurado. A base do PR é `main` no remoto.
- **Último commit antes do handoff** `4c74ba05` · docs(pipeline): registra a precedência do handoff bloqueado de REVIEW.
- **Árvore de trabalho** limpa no SHA verificado.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` retornou 0 em 23 etapas em `519acc1a`. O sensor de documentação passou novamente em `4c74ba05`.
- **E2E** `E2E_CMD` está vazio. As jornadas de CLI foram verificadas com fixtures locais.

## O que foi feito

- `01db5292` — Registra a releitura independente, a renovação da aprovação e a validação de PLAN na retomada. Corrige a descrição das quatro portas de `handoff-blocked`, atualiza a orientação de aprovação e inclui rotas curtas no README.
- `519acc1a` — Documenta as medidas antes e depois da L7d e vincula os dois achados de documentação da r1 ao commit que os resolve.
- `4c74ba05` — Documenta a precedência do bloqueio de REVIEW sobre o teto de rodadas e vincula a renovação a planos com recibo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [`docs/failure-modes.md`](../../failure-modes.md) | Recuperação de incremento, decisão do operador, término do PR e diagnóstico da versão do kit. |
| [`docs/pipeline.md`](../../pipeline.md) | Admissão e aprovação, journal, logs por checkout e eventos de autonomia. |
| [`KAIZEN_LOG.md`](../../../KAIZEN_LOG.md) | Medidas dos nove achados e do controle R2. |
| [`checkpoint.md`](checkpoint.md) | Dez Checks técnicos e SHAs. |

## Checklist de divergências (drift)

| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| `bin/sdd` e `tests/check-autonomy.sh` · admissão de TICKET, QA, REVIEW e PR (I1, F1, R1) | `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` | ✅ | Guia e convenções em `68b5b41a`, `7a2bd771` e `8777bbc7`. A tabela de `kind` e as regras de TICKET e QA foram revistas em `01db5292`. A precedência do bloqueio sobre o teto de REVIEW consta em `4c74ba05`. |
| `bin/sdd` e `tests/check-hat.sh` · incremento bloqueado e execução interrompida (I2) | `docs/failure-modes.md`, `README.md` | ✅ | A receita e a retomada estão em `5f4359b5`. A renovação de PLAN e o link de retomada estão em `01db5292`, com a condição do recibo detalhada em `4c74ba05`. |
| `bin/sdd`, `tests/check-hat.sh` e `tests/check-dry-run.sh` · teto, intervenção e subtotal (I3) | `config/schema.md`, `docs/pipeline.md`, `README.md` | ✅ | `f697d3f7` documenta o limite e as condições de `LEFTOVER-COST`. `01db5292` referencia o flag no README e explicita a restrição de Codex e sessões delegadas no manual. |
| `bin/sdd` e `tests/check-autonomy.sh` · rechecagem após o gate de PR (I4, R3) | `docs/failure-modes.md` | ✅ | `c0575ee4` orienta aguardar o término antes de editar ou remover o worktree. `76aeedcb` orienta confirmar `CHECKOUT-FREE` após a espera pelo runner. |
| `bin/sdd` e `tests/check-gates.sh` · aprovação e branch da TICKET (I5) | `docs/pipeline.md`, `README.md`, `CONTEXT.md` | ✅ | `b356335d` documenta o aviso antes do prompt. `01db5292` ajusta o resumo de uso e o verbete das portas que commitam. |
| `bin/sdd` e `tests/check-preflight.sh` · atraso do kit (I6) | `docs/failure-modes.md`, `.claude/rules/anatomia-do-agente.md` | ✅ | `3ae3bafe` registra contagens e canais. A regra já foi atualizada no mesmo commit. |
| `.claude/rules/anatomia-do-agente.md` · bloqueio na fase selecionada | `.claude/rules/anatomia-do-agente.md` | ✅ | Alterações já presentes em `68b5b41a`, `7a2bd771` e `8777bbc7`. |
| `bin/sdd` e `tests/check-hat.sh` · logs da missão e `census` (I7) | `docs/pipeline.md` | ✅ | `537f1d57` registra a orientação para consultar no checkout da execução e a preservação do boot bill e do rc 0. |
| `tests/check-mutation.sh` · receita do mutante de ajuda | — | n/a | O ajuste troca a âncora do mutante pela receita atual. As instruções ao operador têm a linha de I2. |
| `docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/` · plano, aceite, checkpoint, diário, EXEC, QA e REVIEW | — | n/a | Evidência histórica da missão. R2 verifica os códigos de saída dos sensores complementares dentro da sonda de EXEC. |
| `TODO.md` e `tests/health-baseline.txt` · achados, resoluções e catraca | `TODO.md`, `tests/health-baseline.txt` | ✅ | `59c03ddc` registra os dois achados de REVIEW e a nova contagem. `01db5292` reancora as referências e `519acc1a` vincula o SHA de resolução. |
| Medidas de I1 a I7, F1, R1 e R2 | `KAIZEN_LOG.md` | ✅ | `519acc1a` registra o antes e depois com os sensores duráveis e o SHA técnico final. |
| Decisões de fase, coordenação, orçamento e persistência | ADRs 0006, 0014 e 0031 | n/a | A missão aplica a parada por handoff, os caminhos de comportamento e as fontes existentes de estado. O plano declara `adr: none`. |

## Boot da próxima fase

Leia `00-missao.md`, `01-plano.md`, `checkpoint.md` e a matriz deste handoff. Use
`20-handoff-exec.md`, `30-handoff-qa.md`, `40-review-r1.md` e `40-review-r2.md` para vincular
cada issue ao incremento, SHA e sensor. A partir da raiz, confira a porta com
`bash bin/sdd why 20261220-l7d-execucao-coordenacao-retomada DOCS` e compare a branch com
`git diff --stat origin/main...HEAD`. Prepare o PR técnico para `main` seguindo o plano e
preserve os marcadores `RESOLVED by` para a verificação pós-merge.

## Pendências / Decisions for a Human

- O operador autorizado conduz a baixa individual após comprovar o merge técnico e a integração do PR de limpeza. O roteiro e os critérios de conferência estão em `01-plano.md`.

## Riscos e não-feitos

- As provas da CLI usam fixtures locais. O teste de lançamento destacado observa um processo descartável. A orientação de recuperação abrange interrupções do processo e depende da evidência disponível no log da execução.
- As 1040 âncoras de mutação passaram na suíte. O catálogo integral fica para a rodada final da campanha, conforme o plano.
- O TODO conta 78 itens, incluindo os dois achados de REVIEW vinculados à correção de DOCS. A baixa dos nove registros do lote segue o rito pós-merge.

## Achados fora de escopo

A proposta de extrair o guia do worker do manual recebeu uma recorrência no item já aberto
**O manual do pipeline acumula o guia completo do worker**, em `TODO.md`. A extração fica
para o trabalho descrito nesse item.

## Registros de TODO conferidos

- Os nove itens do lote (#472, #479, #480, #483, #484, #485, #487, #503 e #508)
  têm os marcadores de resolução e a prova técnica apontada no handoff de EXEC.
- Os dois achados da r1 sobre renovação do recibo e portas de autonomia têm âncoras no guia e
  no manual, atribuição, fonte e `RESOLVED by 01db5292`.
- O item sobre o tamanho do guia do worker tem uma única entrada nova em `RECURRED`.
- `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --anchors TODO.md`
  conferiram 78 registros e nenhuma âncora fora do alvo em `519acc1a`.
