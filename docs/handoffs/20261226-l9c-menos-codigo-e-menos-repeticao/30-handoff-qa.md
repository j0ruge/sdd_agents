---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b3f7-593a-7e31-a270-f2de48df922a
data: 2026-12-26 17:12
gate: 'Em 520c2cd454f9e69f4769279bbbffcd1e97f9dbc0, com árvore limpa, tests/run-all.sh do gate EXEC deu rc 0 e suite green em 23 passos (.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-165952-xUFoXz.log). nice -n 10 bash tests/check-health.sh deu rc 0 em 179 s. O replay verde manteve o veredito a frio, chamou zero sensores no controle elegível e executou de novo o sensor afetado em cada um dos quatro recuos. Um estouro recuperável causou duas tentativas e um aviso. No replay, o sensor repetido voltou a rodar e a célula que exigia a saída parcial ficou vermelha. O vizinho ficou verde sem nova chamada. nice -n 10 bash /tmp/sdd-l9c-qa-close.KdxMaf/replay-f1.sh completou em 7 s com rc 0 do roteiro. Na CLI sob teste, o 124 por conta própria antes de 1 s deu rc 1, uma tentativa e zero avisos em série, em paralelo e em mutante. O Check de F1 deu 0 1.'
qa_tested_head: 520c2cd454f9e69f4769279bbbffcd1e97f9dbc0
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Percorri duas jornadas de terminal e conferi os sete pontos de entrada de achados.
O reúso e os recuos mantiveram os vereditos esperados. O reteste de F1 passou nos três modos.
O único achado virou um incremento de fix. Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `520c2cd454f9e69f4769279bbbffcd1e97f9dbc0` — fechamento de F1 pelo executor.
- **Árvore de trabalho** limpa durante os testes.
- **Suíte** `tests/run-all.sh` no gate que abriu a fase → rc 0, `suite green`, 23 passos. Log em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-165952-xUFoXz.log`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas foram percorridas pela CLI.

## O que foi feito

- `520c2cd4` — A jornada de reúso em `nice -n 10 bash tests/check-health.sh` comparou os mesmos vereditos a frio e com reúso. Cada um dos dois sensores rodou uma vez a frio e zero vezes com reúso. Commit diferente, árvore suja e suíte vermelha fizeram ambos rodar de novo. Saída individual ausente fez rodar só o sensor afetado. A célula com expectativa errada ficou vermelha usando a saída guardada.
- `0cfb81fd` — Na medição pareada da execução, os dez Checks da L9a deram os mesmos resultados em 464 s a frio e 1 s com reúso. Quatro sensores evitaram nova execução. A suíte entre as levas levou 466 s. A referência histórica da r9 da L9a era 446 s.
- `520c2cd4` — Na jornada de prazo, a recuperação em paralelo levou 4 s, com duas tentativas, um aviso e uma chamada do vizinho. Após a recuperação, só o repetido voltou a rodar e a célula que exigia a testemunha parcial ficou vermelha. Após falha comum da suíte, ambos rodaram no replay. Dois estouros e estouro seguido de falha comum deram rc 1 após duas tentativas e um aviso. O estouro real em mutante manteve rc 124 inconclusivo.
- `4520c280` — A leitura cobriu quatro chapéus e sete pontos de entrada. Os quatro papéis orientam procurar uma solução ou sonda existente, provar o risco com protótipo descartável, manter a menor mudança e redesenhar antes do terceiro conserto. Os sete pontos orientam aplicar a regra comum e localizar a primeira ocorrência nas notas da campanha ou no handoff. Um achado sem impacto em projeto real é descartado, ressalvados falhas de segurança, perda de dados e falso verde. O incidente contornado sem parada ou erro de veredito ganha `RECURRED` na volta. Um passo que voltará a cobrar trabalho de outro projeto entra na primeira ocorrência. A sonda de I2 teve uma aprovação na suíte de `520c2cd4`. Os dois `RESOLVED by` em `TODO.md` apontam para `4520c280` e `0cfb81fd`.
- `75c5a4a8` — F1 verifica a expiração pelo diagnóstico do GNU timeout. Em `520c2cd4`, o Check e a reprodução da CLI passaram.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | I1 a I3 e F1 em `done`. F1 aponta para a reprodução abaixo. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-165952-xUFoXz.log` | Suíte do gate EXEC no SHA avaliado, com a aprovação das quatro sondas. |
| `/tmp/sdd-l9c-qa-close.KdxMaf/check-health.log` | Reúso e recuos, recuperação seletiva, mutante e aprovação de F1. |
| `/tmp/sdd-l9c-qa-close.KdxMaf/replay-f1.log` | Reteste de F1 pela CLI em série, em paralelo e em mutante. |
| `/tmp/sdd-l9c-qa.JoPBxF/f1.log` | Reprodução de F1 antes do conserto. |
| `/tmp/sdd-l9c-i1.z4TR3c/bench.log` | Medição pareada da execução em I1. |

### F1 — Uma saída 124 antes do prazo era tratada como estouro

**Jornada.** Rodar `tests/run-all.sh` e ler o veredito de um passo que sai por conta própria com código 124, em série, em paralelo e em mutante.

**Reprodução.** Na raiz, `nice -n 10 bash /tmp/sdd-l9c-qa-close.KdxMaf/replay-f1.sh`. A fixture copia a CLI da árvore corrente, define prazo de 1 s para `template contract` e faz `check-templates.sh` sair com 124 após cerca de 0,5 s. O roteiro varia o instante de início e usa a amostra que cruza a virada do segundo. Para reproduzir o núcleo em série e em mutante sem depender do roteiro, use o bloco abaixo.

```bash
nice -n 10 bash <<'BASH'
set -uo pipefail
source <(sed -n '/^run() {/,/^}/p' tests/run-all.sh)
SDD_TEST_STATE=$(mktemp -d /tmp/sdd-l9c-f1-state.XXXXXX) || exit 1
LIST_ONLY=0
PASS=all
step_timeout() { printf '1\n'; }
for mode in normal mutant; do
  rc=0
  (
    unset SDD_MUTANT
    if [ "$mode" = mutant ]; then export SDD_MUTANT=1; fi
    fails=0
    SECONDS=0
    while (( SECONDS == 0 )); do sleep 0.01; done
    sleep 0.75
    run sample bash -c 'echo attempt; sleep 0.5; echo self_exit=124; exit 124'
    exit "$fails"
  ) || rc=$?
  printf 'mode=%s rc=%s\n' "$mode" "$rc"
  [ "$rc" -eq 1 ] || exit 1
done
BASH
```

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, a saída 124 ocorreu em cerca de 0,5 s. A suíte repetiu o passo em série e em paralelo e declarou o mutante inconclusivo com rc 124. A diferença inteira `SECONDS - started` chegava a 1 na virada de segundo, antes do prazo efetivo.

**Esperado.** Uma tentativa, nenhum aviso de repetição, nenhuma mensagem de estouro e rc 1 nos três modos. Com expiração real, o passo repete uma vez em modo normal e o mutante continua inconclusivo com rc 124.

**Reteste após `75c5a4a8`.** Em `520c2cd454f9e69f4769279bbbffcd1e97f9dbc0`, `nice -n 10 bash /tmp/sdd-l9c-qa-close.KdxMaf/replay-f1.sh` terminou com rc 0 em 7 s. Cada modo da CLI deu rc 1, uma tentativa, zero avisos e nenhuma mensagem de estouro ou de inconclusivo, com saídas próprias a cerca de 0,502 s. O bloco isolado deu rc 1 em série e em mutante. `nice -n 10 bash tests/check-health.sh` deu rc 0 em 179 s e uma aprovação ancorada para F1 (`0 1`). F1 nasceu neste handoff e o vínculo está na linha F1 do checkpoint.

## Boot da próxima fase

Comece pelo reteste da seção F1 deste handoff e pelas quatro linhas `done` de `checkpoint.md`.
Na raiz, rode `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md`.
O esperado é `0 1` em I1, I2, I3 e F1. Para repetir a jornada de F1, use `nice -n 10 bash /tmp/sdd-l9c-qa-close.KdxMaf/replay-f1.sh`.

## Pendências / Decisions for a Human

Nenhuma decisão para o humano.

## Riscos e não-feitos

- O catálogo completo de mutação segue reservado ao fim da campanha. O reteste percorreu o modo mutante em fixture.
- A leitura de I2 confirmou as instruções e seus casos de admissão. A aplicação das instruções em sessões futuras depende da conduta dos agentes.

## Achados fora de escopo

Nenhum achado fora do escopo.
