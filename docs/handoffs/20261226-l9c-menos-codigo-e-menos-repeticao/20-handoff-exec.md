---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: EXEC
status: done
sessao: 01a2b3b3-c53b-7e41-aff5-26ce26311a54
data: 2026-12-26 16:24
gate: "`nice -n 10 bash tests/run-all.sh` em `f752474c624a1163ac3c89d1bfd93fee3c76fae1`, rc 0 em 463 s, `suite green`. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` em `f752474c624a1163ac3c89d1bfd93fee3c76fae1`, rc 0 em 140 s, I1, I2 e I3 com `0 1`. O SHA identifica o conteúdo medido no Git do harness."
---

# Handoff — EXEC — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A suíte verde pode fornecer a saída individual elegível aos Checks do mesmo checkout e commit.
Os quatro chapéus orientam mudanças simples e os sete pontos de entrada aplicam a regra de admissão.
Um passo que excede o prazo pode ter mais uma tentativa. Se recuperado, só esse passo fica fora do reúso.
A QA começa pelas sondas de reúso, repetição e mutante e pela leitura dos sete pontos.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit antes deste handoff** `f752474c`, fechamento do checkpoint.
- **Working tree** limpa no Git do harness. Ao isolar `GIT_DIR`, o leitor viu as alterações acima da base nativa e executou os sensores no replay.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 463 s, 23 passos.
- **E2E** `E2E_CMD` vazio. As jornadas usam as fixtures da suíte.

## O que foi feito

- `0cfb81fd` — I1 reutiliza saídas individuais elegíveis. Na medição pareada do mesmo SHA, os dez Checks da L9a passaram a frio em 464 s e com reúso em 1 s. A suíte entre as duas levas durou 466 s. Quatro sensores evitaram uma nova execução.
- `4520c280` — I2 cobre quatro de quatro chapéus e sete de sete pontos de entrada. Os seis espelhos foram sincronizados pela instalação. Os controles em cópia rejeitaram a retirada da orientação, da referência e de cada exceção.
- `d7844c12` — I3 repete somente o passo que excede o prazo, com um aviso e no máximo duas tentativas. A recuperação paralela levou 4 s na fixture. O replay executou o sensor repetido uma vez e o vizinho zero vezes. A célula que esperava a testemunha parcial ficou vermelha. Em mutante, a primeira expiração continuou inconclusiva com rc 124.
- `f752474c` — Fecha I3 no checkpoint e registra as medições de base, vermelho e verde nas notas.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Três Checks `done` com os commits dos incrementos. |
| `checkpoint-notas.md` | Tempos, controles e códigos registrados por incremento. |
| `tests/check-health.sh` | Sondas de reúso, prazo, repetição seletiva e mutante. |
| `tests/check-hat.sh` | Sondas da orientação dos quatro chapéus e da admissão nos sete pontos. |
| `/tmp/sdd-l9c-i3.zijhaF/` | Saídas da base, da sonda vermelha, da sonda verde, da suíte integrada e dos três Checks. |

## Boot da próxima fase

Ler `00-missao.md`, `01-plano.md` (§ Verificação end-to-end), `checkpoint.md` e este handoff. A QA pode rodar `nice -n 10 bash tests/check-health.sh` na raiz, com Bash e Git e sem serviço externo. Conferir a sonda de I1, a sonda de I3 e a matriz de tentativas, aviso e rc. No replay após a recuperação, a célula com testemunha parcial deve falhar e a do vizinho deve ficar verde.

Rodar `nice -n 10 bash tests/check-hat.sh` e ler as sete fontes com os casos concretos do plano de I2. Usar uma suíte real por vez e registrar o SHA avaliado no handoff de QA.

## Pendências / Decisions for a Human

Nenhuma pendência funcional identificada na execução.

## Riscos e não-feitos

- A duração de uma falha persistente pode incluir dois prazos do mesmo passo. As duas tentativas ficam no log humano.
- A repetição e o veredito de mutante foram exercitados em fixtures. O catálogo completo ficou reservado ao fim da campanha.
- A DOCS tem as atualizações de `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` e `KAIZEN_LOG.md` previstas no plano.

## Achados fora de escopo

Nenhum achado registrado neste incremento.
