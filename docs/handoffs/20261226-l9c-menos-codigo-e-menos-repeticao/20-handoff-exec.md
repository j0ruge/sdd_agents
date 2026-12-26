---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: EXEC
status: done
sessao: 01a2b3e4-5555-7b12-9a6b-fd09928b3faf
data: 2026-12-26 16:59
gate: "`nice -n 10 bash tests/run-all.sh` em `75c5a4a83d7a08e6f28880c5e30ec2ba56d2b7db`, árvore limpa, rc 0 em 463 s, `suite green`, 23 passos. A sonda de F1 emitiu uma aprovação. O replay `nice -n 10 bash /tmp/sdd-l9c-qa.JoPBxF/replay-f1.sh` deu rc 1 no comando sob teste em série, em paralelo e em mutante, com uma tentativa e zero avisos por modo. Saídas em /tmp/sdd-l9c-f1.9AuQHo."
---

# Handoff — EXEC — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A suíte verde fornece aos Checks a saída elegível do mesmo checkout e commit.
Quatro chapéus orientam mudanças simples e sete pontos de entrada aplicam a regra de admissão.
O F1 confirmou que a CLI só repete um passo quando o timeout sinaliza o processo e retorna 124 ou 137.
A suíte integrada passou. A QA começa pelo reteste de F1 no novo SHA limpo.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`.
- **Último commit de implementação** `75c5a4a8`, classificação de saída 124 da suíte.
- **Working tree** limpa no Git do harness durante a suíte integrada.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 463 s, 23 passos.
- **E2E** `E2E_CMD` vazio. As jornadas usam as fixtures da suíte.

## O que foi feito

- `0cfb81fd` — I1 reutiliza saídas individuais elegíveis. Na medição pareada do mesmo SHA, os dez Checks da L9a passaram a frio em 464 s e com reúso em 1 s. A suíte entre as duas levas durou 466 s. Quatro sensores evitaram uma nova execução.
- `4520c280` — I2 cobre quatro de quatro chapéus e sete de sete pontos de entrada. Os seis espelhos foram sincronizados pela instalação. Os controles em cópia rejeitaram a retirada da orientação, da referência e de cada exceção.
- `d7844c12` — I3 repete somente o passo que excede o prazo, com um aviso e no máximo duas tentativas. A recuperação paralela levou 4 s na fixture. O replay executou o sensor repetido uma vez e o vizinho zero vezes. A célula que esperava a testemunha parcial ficou vermelha. Em mutante, a primeira expiração continuou inconclusiva com rc 124.
- `f752474c` — Fecha I3 no checkpoint e registra as medições de base, vermelho e verde nas notas.

### Conserto após a QA

- `75c5a4a8` — F1 usa o diagnóstico do GNU timeout para comprovar a expiração. A CLI em fixture trata a saída 124 antes do prazo como falha comum em série, em paralelo e em mutante.
- `nice -n 10 bash tests/check-health.sh` com a regressão sobre a implementação de `29ebf417` deu rc 1 em 180 s. Série e paralelo fizeram duas tentativas e o mutante devolveu rc 124. A mesma sonda passou na suíte do conserto.
- Controles isolados em `/tmp/sdd-l9c-f1.9AuQHo/deadline-paths.log` deram rc 1 para saídas próprias 124 e 137 e rc 124 inconclusivo depois de SIGKILL por prazo. O testemunho isolado da entrada manteve o ambiente fixo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Quatro Checks `done` com os commits dos incrementos. |
| `checkpoint-notas.md` | Tempos, controles e códigos registrados por incremento. |
| `tests/check-health.sh` | Sondas de reúso, repetição seletiva e saída 124 antes do prazo nos três modos. |
| `tests/run-all.sh` | Diagnóstico de expiração capturado à parte da saída do sensor. |
| `/tmp/sdd-l9c-f1.9AuQHo/` | Vermelho de F1, replay da CLI, controles isolados e suíte do conserto. |
| `tests/check-hat.sh` | Sondas da orientação dos quatro chapéus e da admissão nos sete pontos. |
| `/tmp/sdd-l9c-i3.zijhaF/` | Saídas da base, da sonda vermelha, da sonda verde, da suíte integrada e dos três Checks. |

## Boot da próxima fase

A QA começa pela seção F1 de `30-handoff-qa.md`. Na raiz do checkout, repetir `nice -n 10 bash /tmp/sdd-l9c-qa.JoPBxF/replay-f1.sh` ou usar o bloco autônomo do achado. Esperar uma tentativa, nenhum aviso, nenhuma mensagem de estouro e rc 1 nos três modos. Rodar `nice -n 10 bash tests/check-health.sh` no SHA limpo e confirmar as sondas de I1, I3 e F1. A jornada usa Bash e Git em fixture de terminal.

A REVIEW pode partir do reteste da QA e rodar `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` para conferir as quatro células.

## Pendências / Decisions for a Human

Nenhuma pendência funcional identificada na execução.

## Riscos e não-feitos

- A duração de uma falha persistente pode incluir dois prazos do mesmo passo. As duas tentativas ficam no log humano.
- A repetição e o veredito de mutante foram exercitados em fixtures. O catálogo completo ficou reservado ao fim da campanha.
- A DOCS tem as atualizações de `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` e `KAIZEN_LOG.md` previstas no plano.

## Achados fora de escopo

Nenhum achado fora do escopo durante F1.
