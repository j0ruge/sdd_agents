---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: DOCS
status: done
sessao: 01a2b545-b17c-79e2-a0d8-99e498972656
data: 2026-12-26 23:23
gate: '`nice -n 10 bash tests/run-all.sh` no SHA limpo `f20c473f5f7237a4c72483eb543864aff55a15f3`, rc 0 em 460 s, `suite green`, 23 passos e uma aprovação para cada uma das dez sondas do checkpoint. Saída em `/tmp/sdd-l9c-docs.MY3Cxx/suite.log`.'
---

# Handoff — DOCS — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os manuais explicam quando o `--green` usa a saída da suíte e como diagnosticar um passo que excedeu o prazo.
O guia do kit remete à regra de admissão. A ADR 0039 esclarece o modo mutante e o kaizen registra o par de 464 s e 1 s.
A publicação deve levar o texto proposto para a regra protegida e o limite F3 registrado pela QA.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit verificado na suíte** `f20c473f5f7237a4c72483eb543864aff55a15f3`, com a árvore limpa na abertura.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 460 s, 23 passos. Saída em `/tmp/sdd-l9c-docs.MY3Cxx/suite.log`.
- **E2E** `E2E_CMD` vazio. A [QA](30-handoff-qa.md) revalidou cinco jornadas CLI em fixtures.

## O que foi feito

- `1d6bbb6e` — Documenta elegibilidade, recuo e repetição local, delimita a invalidação na ADR e alinha o princípio 5 à regra vigente.
- `f20c473f` — Registra as medições, marca a correção da ADR no backlog e propõe reduzir o guia de entrada em lote próprio.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Manual da REVIEW](../../pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose) | Reúso da saída individual e replay a frio. |
| [Diagnóstico de timeout](../../failure-modes.md#a-suite-step-exceeds-its-timeout) | Aviso, segunda tentativa, saída própria 124 ou 137 e mutante inconclusivo. |
| [ADR 0039](../../adr/0039-reuse-green-suite-sensor-output.md) | Escopo da invalidação, captura única e exceção dos mutantes. |
| [KAIZEN_LOG.md](../../../KAIZEN_LOG.md) | Medição pareada, cobertura dos chapéus e provas de QA e REVIEW. |
| [Checkpoint](checkpoint.md) | Dez incrementos concluídos com os commits de implementação. |

## Checklist de drift

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| Reúso de sensor em `tests/check-checkpoint.sh` e isolamento em `tests/pool.sh` | `docs/pipeline.md`, `docs/adr/0039-reuse-green-suite-sensor-output.md` | ✅ | `1d6bbb6e` registra checkout, commit, árvore limpa, captura única e execução do sensor quando faltar prova. |
| Publicação, invalidação e prazo em `tests/run-all.sh` | `docs/pipeline.md`, `docs/failure-modes.md`, `docs/adr/0039-reuse-green-suite-sensor-output.md` | ✅ | `1d6bbb6e` documenta suíte normal, modo mutante, repetição por expiração confirmada e perda de elegibilidade do passo repetido. |
| Sondas em `tests/check-health.sh` e `tests/check-hat.sh` | — | n/a | Fixtures, sabotagens e prazos das barreiras medem o contrato interno da suíte. As jornadas e seus resultados estão em QA e REVIEW. |
| Simplicidade nos chapéus planner, executor, QA e revisor | `agents/sdd-planner.md`, `agents/sdd-executor.md`, `agents/sdd-qa.md`, `agents/sdd-reviewer.md` | ✅ | `4520c280` inclui reaproveitamento, protótipo para risco sem prova, menor alteração e redesenho antes do terceiro conserto. |
| Admissão nos sete pontos, incluindo DOCS, kaizen e comando de planejamento | `agents/`, `commands/sdd-plan.md`, `templates/todo.md`, `templates/todo.pt-BR.md`, `CLAUDE.md` | ✅ | `4520c280` alinha os pontos de entrada e os modelos. `1d6bbb6e` alinha o princípio 5 e aponta ao modelo em pt-BR. |
| Espelhos dos seis chapéus em `.claude/agents/` | `.claude/agents/` | ✅ | `4520c280` sincroniza os espelhos pela instalação. |
| Reúso entre a suíte e o replay verde | `.claude/rules/anatomia-do-agente.md` | ⛔ | Complementar a descrição do compartilhamento de sensores no núcleo de verificação. Texto para o responsável pelo PR abaixo. |
| Decisão da saída individual da suíte | `docs/adr/0039-reuse-green-suite-sensor-output.md` | ✅ | `1d6bbb6e` explicita o alcance da decisão. A emenda à ADR 0038 está registrada na própria ADR 0039. |
| Backlog, reancoragens e catraca | `TODO.md`, `tests/health-baseline.txt` | ✅ | `4520c280` e `0cfb81fd` entregam as duas resoluções de escopo. `f20c473f` registra a resolução da ADR, a proposta para o guia e a contagem de 46. |
| Medições de custo e cobertura | `KAIZEN_LOG.md` | ✅ | `f20c473f` registra o par frio e quente e as provas de encerramento. |
| Missão, plano, leitura independente, âncoras, aceite, checkpoint, notas, EXEC, QA e REVIEW | `docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/` | ✅ | `1100cfc7` fecha a implementação de R4. `b5549094` consolida F2 e R5 na tabela, `7460fe51` revalida a QA e `cbdf83d0` encerra a REVIEW. |
| Instalação, interface pública, vocabulário e changelog do worker | `README.md`, `CONTEXT.md`, `skills/sdd-worker/CHANGELOG.md` | n/a | Os comandos e opções existentes continuam a atender o mesmo fluxo. A elegibilidade e o diagnóstico pertencem às seções operacionais já indexadas no README. A missão usa os termos existentes e altera a suíte interna do kit. |

## Boot da próxima fase

Leia este relatório, a [REVIEW final](40-review-r5.md) e o [fechamento da QA](30-handoff-qa.md).
Confira `bin/sdd why 20261226-l9c-menos-codigo-e-menos-repeticao DOCS`. Use as medidas do kaizen
para relatar o ganho e leve ao PR o trecho da regra protegida. Cite a decisão do dono sobre F3
pela seção correspondente da QA.

## Pendências / Decisions for a Human

- Aplicar o trecho proposto na regra protegida antes da mescla, pelo responsável com escrita nesse caminho.

## Riscos e não-feitos

- F3 é o limite aceito para mudança provocada de permissões durante a execução. A [QA](30-handoff-qa.md#f3--a-reserva-e-a-invalidação-falham-na-mesma-suíte) preserva a reprodução e a decisão.

## Achados fora de escopo

- A proposta para reduzir o guia de entrada está no [TODO.md](../../../TODO.md#comentário-e-registro).

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `o kit não tem como saber.`:
>
> No kit, o `--green` também pode aproveitar a saída individual da suíte verde do mesmo checkout
> e commit limpos. A célula continua avaliando sua expressão. A elegibilidade e o recuo estão
> no [manual da REVIEW](../../docs/pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose).

## Achados de TODO.md conferidos

- Repetição dos sensores e admissão incompleta, com `RESOLVED by` em `0cfb81fd` e `4520c280`.
- Invalidação no modo mutante, com âncora atualizada e `RESOLVED by 1d6bbb6e`.
- Âncoras revalidadas para o exemplo F de QA, a leitura do plano, o recibo de fechamento do planner e a nota de sabotagem do EXEC.
- Proposta de separar os detalhes do guia, com origem nesta fase. O princípio 5 reúne a convenção, o histórico e o inventário de portas. O leitor do guia precisa carregar esse material antes de saber qual porta é relevante.

Em `f20c473f`, `bash tests/check-todo.sh --check TODO.md`, `bash tests/check-todo.sh --anchors TODO.md`,
`bash tests/check-todo.sh --resolved TODO.md` e `bash tests/check-todo.sh --findings-baseline TODO.md tests/health-baseline.txt`
deram rc 0. Foram medidos 46 itens e nenhuma âncora fora do alvo.
