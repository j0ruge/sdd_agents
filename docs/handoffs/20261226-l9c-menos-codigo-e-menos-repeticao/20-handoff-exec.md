---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: EXEC
status: done
sessao: 01a2b41e-53cc-7e22-a8d8-198c70be9e88
data: 2026-12-26 18:07
gate: "`nice -n 10 bash tests/run-all.sh` na árvore `29ca61ac16cb6e6ea38d0453456f4edf9c8089ff` do commit `c53dc75d6b58da6f8e35abbb5babdc634038c099`, rc 0 em 431 s, `suite green`, 23 passos e uma aprovação em cada uma das seis sondas. O replay de isolamento deu rc 0 no checkout de origem e rc 1 no outro. Saídas em `/tmp/sdd-l9c-r2.UmiZ2y`."
---

# Handoff — EXEC — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A suíte verde fornece aos Checks a saída elegível do mesmo checkout e commit.
Quatro chapéus orientam mudanças simples e sete pontos de entrada aplicam a regra de admissão.
O F1 restringiu a repetição à expiração comprovada. R3 trocou o ponteiro e a trava de R1 por uma captura única, e R2 mede o isolamento entre checkouts limpos de mesmo SHA.
A suíte integrada passou com as seis sondas em R2. A de R3 roda no preflight do relançamento. O reteste seguinte parte do checkpoint.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`.
- **Último commit de implementação** `88ca5fb9`, captura única no lugar do ponteiro e da trava.
- **Working tree** com a mudança de R2 no índice durante a suíte. A árvore testada corresponde à do commit de R2.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 431 s, 23 passos.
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

### Consertos após a REVIEW r1

- `2bb0a4a1` — R1 serializa a troca do ponteiro e a invalidação da publicação anterior por checkout. Na fixture concorrente, a suíte anterior terminou com rc 0 e a posterior com rc 1. Os replays paralelo e a frio devolveram rc 1 e chamaram cada sensor uma vez.
- `c53dc75d` — R2 roda a suíte no checkout de origem e avalia os mesmos Checks em dois checkouts limpos de mesmo SHA e diretório comum do Git. A origem deu rc 0 sem novas chamadas. O segundo deu rc 1, chamou cada sensor uma vez e mostrou a falha programada de I1. I2 permaneceu verde.
- Na base `fb8cf799`, a suíte deu rc 0 e a contagem da aprovação de R2 foi zero. Na cópia com a chave de reúso baseada no diretório comum do Git, o segundo checkout deu rc 0 sem chamadas e a nova sonda reprovou.

### Redesenho após a REVIEW r2

- `88ca5fb9` — R3 substitui o mecanismo de R1. A suíte nova apaga as capturas anteriores antes de começar, e duas capturas juntas não respondem. O diff tira 22 linhas líquidas de três arquivos, com a sonda nova incluída. Os roteiros de falha da trava de `40-review-r2.md` perdem o alvo, porque a trava saiu. A QA deve repetir a jornada concorrente de `40-review-r1.md` e a captura dupla da sonda.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Seis Checks `done` com os commits dos incrementos. |
| `checkpoint-notas.md` | Tempos, controles e códigos registrados por incremento. |
| `tests/check-health.sh` | Sondas de reúso, concorrência, isolamento entre checkouts, repetição seletiva e saída 124 antes do prazo. |
| `tests/run-all.sh` | Diagnóstico de expiração capturado à parte da saída do sensor. |
| `/tmp/sdd-l9c-f1.9AuQHo/` | Vermelho de F1, replay da CLI, controles isolados e suíte do conserto. |
| `/tmp/sdd-l9c-r2.UmiZ2y/` | Suíte de base, replay da revisão, controles de R2 e suíte integrada. |
| `tests/check-hat.sh` | Sondas da orientação dos quatro chapéus e da admissão nos sete pontos. |
| `/tmp/sdd-l9c-i3.zijhaF/` | Saídas da base, da sonda vermelha, da sonda verde, da suíte integrada e dos três Checks. |

## Boot da próxima fase

Na raiz, rode `nice -n 10 bash tests/run-all.sh` no HEAD limpo e confira a aprovação das sondas de R1 e R2. A jornada de concorrência e a de isolamento usam Bash e Git em fixtures de terminal. Em R2, a linha de diagnóstico deve mostrar rc 0 e contagem `0 0` na origem, seguida de rc 1 e contagem `1 1` no outro checkout.

O reteste de F1 está na seção F1 de `30-handoff-qa.md`. Para conferir as seis células, rode `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` e espere `0 1` em cada Check. Os achados que motivaram os dois consertos estão em `40-review-r1.md`.

## Pendências / Decisions for a Human

Nenhuma pendência funcional identificada na execução.

## Riscos e não-feitos

- A duração de uma falha persistente pode incluir dois prazos do mesmo passo. As duas tentativas ficam no log humano.
- A repetição e o veredito de mutante foram exercitados em fixtures. O catálogo completo ficou reservado ao fim da campanha.
- A DOCS tem as atualizações de `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` e `KAIZEN_LOG.md` previstas no plano.

## Achados fora de escopo

Nenhum achado fora do escopo durante F1.
