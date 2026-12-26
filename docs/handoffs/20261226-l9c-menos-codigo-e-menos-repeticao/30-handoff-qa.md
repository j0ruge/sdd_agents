---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b436-5609-7c70-be04-518b8b683a9c
data: 2026-12-26 18:23
gate: 'Em 758bf22ab9e5092b0289e2f78dd65dbd732337a3 limpo, `tests/run-all.sh` do runner deu rc 0 e `suite green` em 23 passos (.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-180834-UYtHdm.log). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deu rc 0 em 1 s, seis Checks em `0 1` e duas saídas de sensor reaproveitadas. `nice -n 10 bash tests/check-health.sh` deu rc 0 em 197 s. O reúso elegível evitou as duas chamadas e os quatro recuos voltaram a executar os sensores afetados. O estouro recuperável fez duas tentativas e um aviso, e só o passo repetido voltou a rodar no replay. Em R1, as suítes deram rc 0 e rc 1, e cada replay deu rc 1 com uma chamada de cada sensor. Em R2, a origem deu rc 0 com zero chamadas e o segundo checkout deu rc 1 com uma chamada de cada sensor. `nice -n 10 bash /tmp/sdd-l9c-qa-r2.unc3JN/replay-f1.sh` deu rc 0 em 7 s. Em série, em paralelo e em mutante, a CLI deu rc 1, uma tentativa e zero avisos.'
qa_tested_head: 758bf22ab9e5092b0289e2f78dd65dbd732337a3
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal passaram no SHA revisado após R2. Os seis Checks deram `0 1`.
O único achado de QA da missão virou `F1` e passou no reteste. Os dois achados da REVIEW seguem resolvidos em `R1` e `R2`.
Nesta volta houve zero achados novos, zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `758bf22ab9e5092b0289e2f78dd65dbd732337a3`, que registra as provas de R2.
- **Árvore de trabalho** limpa durante as medições.
- **Suíte** `tests/run-all.sh` do runner deu rc 0 e `suite green` em 23 passos. Log em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-180834-UYtHdm.log`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram a CLI.

## O que foi feito

- `0cfb81fd` — I1. Na medição pareada da execução, os dez Checks da L9a tiveram o mesmo resultado em 464 s a frio e 1 s com reúso, com quatro sensores evitados. A suíte entre as duas levas durou 466 s. No reteste da fixture de I1, os dois sensores rodaram uma vez a frio e zero vezes com reúso. Commit diferente, árvore suja e suíte vermelha fizeram ambos rodar. Saída individual ausente fez rodar só o sensor afetado. A célula com expectativa errada ficou vermelha mesmo com a saída guardada.
- `4520c280` — I2. Conferi os quatro chapéus e os sete pontos de entrada. A orientação pede uma solução ou sonda existente, protótipo para risco sem prova, a menor mudança e redesenho antes do terceiro conserto. A regra comum encaminha falhas de segurança, perda de dados e falso verde desde a primeira ocorrência. O incidente contornado sem parada ou veredito errado ganha `RECURRED` na volta. Um passo que voltará a cobrar trabalho de outro projeto entra na primeira ocorrência. Os dois `RESOLVED by` em `TODO.md` apontam para `4520c280` e `0cfb81fd`.
- `d7844c12` — I3. Na fixture paralela, a recuperação deu rc 0 em 5 s, duas tentativas, um aviso e uma chamada do vizinho. No replay, só o sensor repetido voltou a rodar e a célula que exigia a saída parcial ficou vermelha. Após falha comum da suíte, ambos os sensores rodaram no replay. Dois estouros e estouro seguido de falha comum deram rc 1 após duas tentativas. Em mutante, a expiração real manteve rc 124 inconclusivo.
- `75c5a4a8` — F1. A CLI tratou a saída própria com código 124 antes do prazo como falha comum em série, em paralelo e em mutante. A reprodução e o reteste estão abaixo.
- `2bb0a4a1` — R1. No reteste concorrente, a suíte anterior terminou verde com rc 0 e a mais recente terminou vermelha com rc 1. O replay paralelo e o replay a frio deram rc 1, executaram cada sensor uma vez e mostraram a divergência programada em I1.
- `c53dc75d` — R2. Com duas árvores limpas no mesmo SHA e com o mesmo diretório comum do Git, a origem aprovou com rc 0 e zero novas chamadas. O segundo checkout executou os dois sensores uma vez cada. I1 revelou a falha programada e I2 ficou verde. O leitor deu rc 1.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Seis Checks em `done`. F1 aponta para a reprodução abaixo. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-180834-UYtHdm.log` | Suíte do gate EXEC no SHA avaliado, com 23 passos e as seis marcas de aprovação. |
| `/tmp/sdd-l9c-qa-r2.unc3JN/checkpoint.log` | Replay dos seis Checks e reúso de dois sensores. |
| `/tmp/sdd-l9c-qa-r2.unc3JN/check-health.log` | Retestes pela CLI de reúso, prazo, F1, R1 e R2. |
| `/tmp/sdd-l9c-qa-r2.unc3JN/replay-f1.log` | Reteste independente de F1 nas três formas de despacho. |
| `/tmp/sdd-l9c-qa.JoPBxF/f1.log` | Reprodução de F1 antes do conserto. |
| `/tmp/sdd-l9c-i1.z4TR3c/bench.log` | Medição pareada da execução em I1. |

### F1 — Uma saída 124 antes do prazo era tratada como estouro

**Jornada.** Rodar `tests/run-all.sh` e ler o veredito de um passo que sai por conta própria com código 124, em série, em paralelo e em mutante.

**Reprodução.** Na raiz, `nice -n 10 bash /tmp/sdd-l9c-qa-r2.unc3JN/replay-f1.sh` e conferir as três linhas `rc=1 attempts=1 warnings=0` acompanhadas das saídas `self_exit=124`. A fixture copia a CLI da árvore corrente, define prazo de 1 s para `template contract` e faz `check-templates.sh` sair com 124 após cerca de 0,5 s. O roteiro varia o instante de início até obter uma amostra que cruza a virada do segundo. O núcleo em série e em mutante também pode ser reproduzido com o bloco abaixo.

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

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, a saída própria com código 124 ocorreu em cerca de 0,5 s. A suíte repetiu em série e em paralelo e declarou o mutante inconclusivo com rc 124. A contagem inteira `SECONDS - started` chegava a 1 na virada do segundo ainda dentro do prazo.

**Esperado.** Uma tentativa, zero avisos de repetição, zero diagnósticos de estouro e rc 1 nos três modos. Com expiração real, o passo repete uma vez em modo normal e o mutante continua inconclusivo com rc 124.

**Reteste após `75c5a4a8`.** Em `758bf22ab9e5092b0289e2f78dd65dbd732337a3`, o roteiro terminou com rc 0 em 7 s. Cada modo da CLI retornou rc 1, uma tentativa, zero avisos e zero diagnósticos de estouro ou de inconclusivo. As três saídas com código 124 ocorreram entre 0,501 s e 0,503 s. `nice -n 10 bash tests/check-health.sh` deu rc 0 em 197 s e uma aprovação ancorada de F1. A célula deu `0 1`. O registro do achado é esta seção, vinculada pelo checkpoint.

## Boot da próxima fase

Leia os achados 1 e 2 de `40-review-r1.md` e os retestes acima. R1 preservou o vermelho da suíte mais recente e R2 comprovou o recuo no segundo checkout. F1 voltou a passar em série, em paralelo e em mutante.

Na raiz, `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deve dar `0 1` em I1, I2, I3, F1, R1 e R2. O SHA de QA é `758bf22ab9e5092b0289e2f78dd65dbd732337a3` e as saídas das jornadas estão na tabela de artefatos.

## Pendências / Decisions for a Human

Nenhuma decisão para o humano.

## Riscos e não-feitos

- O catálogo completo de mutação segue reservado ao fim da campanha. O reteste de QA percorreu a CLI em modo mutante na fixture.
- A leitura de I2 verificou as orientações e seus casos de admissão. A aplicação em sessões futuras depende da conduta dos agentes.

## Achados fora de escopo

Nenhum achado fora do escopo nesta rodada.
