---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b3d7-7793-7e63-b925-64d5af9aa6ee
data: 2026-12-26 16:38
gate: 'Em ce27fffd2bc0eb6924271f97be300d207deda97e, com árvore limpa, tests/run-all.sh do gate EXEC deu rc 0 e suite green em 23 passos (.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-162502-g3nEcd.log). nice -n 10 bash tests/check-health.sh deu rc 0 em 171 s. O replay manteve o veredito a frio e evitou as duas novas chamadas no controle elegível. Após um estouro recuperável, o passo repetiu uma vez com um aviso. No replay, o Check que exigia a saída parcial ficou vermelho e o vizinho ficou verde sem nova chamada. nice -n 10 bash tests/check-hat.sh deu rc 0 em 9 s. A leitura confirmou quatro chapéus e sete pontos de entrada. nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md deu rc 0, com I1, I2 e I3 em 0 1 e reúso de check-health.sh e check-hat.sh. nice -n 10 bash /tmp/sdd-l9c-qa.JoPBxF/replay-f1.sh confirmou F1 no mesmo SHA. A saída 124 por conta própria antes de 1 s causou repetição em série e em paralelo e rc 124 no mutante. Logs em /tmp/sdd-l9c-qa.JoPBxF.'
qa_tested_head: ce27fffd2bc0eb6924271f97be300d207deda97e
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Percorri duas jornadas de terminal e conferi os sete pontos de entrada de achados.
O reúso e os recuos produziram os vereditos esperados. A sonda atual de repetição e mutante passou.
Em uma janela que ela não cobre, uma saída 124 antes do prazo foi confundida com estouro.
Um achado, um incremento de fix (`F1`), zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch:** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado:** `ce27fffd2bc0eb6924271f97be300d207deda97e` — entrega da execução para QA.
- **Working tree:** limpo durante as medições.
- **Suíte:** `tests/run-all.sh` → rc 0 e `suite green` em 23 passos no gate EXEC. Log em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-162502-g3nEcd.log`.
- **E2E:** a configuração tem `E2E_CMD` vazio e não declara `APP_URL`. A QA percorreu a CLI.

## O que foi feito

- `ce27fffd` — O `--green` do checkpoint reutilizou `check-health.sh` e `check-hat.sh` da suíte do gate e retornou `0 1` em I1, I2 e I3. A sonda independente de I1 comparou os mesmos vereditos a frio e com reúso. Os dois sensores da fixture foram chamados uma vez cada a frio e zero vezes com reúso. Novo commit, árvore suja e suíte vermelha causaram uma chamada de cada sensor. Saída individual ausente causou uma chamada do sensor afetado e zero do vizinho. Com a expectativa deliberadamente errada, a célula ficou vermelha com a saída guardada.
- `0cfb81fd` — Na medição pareada do EXEC, os dez Checks da L9a levaram 464 s a frio e 1 s com reúso, com os mesmos dez resultados e quatro sensores evitados. A suíte entre as duas levas levou 466 s. Referência histórica da r9 da L9a de 446 s. Evidência em `/tmp/sdd-l9c-i1.z4TR3c/bench.log`.
- `ce27fffd` — A sonda de I3 registrou, na ordem rc, tentativas e avisos, verde `0 1 0`, recuperado `0 2 1`, dois estouros e estouro seguido de falha comum `1 2 1`, falha comum e 124 imediato `1 1 0` cada. No mutante, o estouro deu rc 124 e o 124 imediato deu rc 1, ambos com uma tentativa e sem aviso de repetição. No caminho paralelo, a recuperação levou 5 s, com uma chamada do vizinho. O replay voltou a chamar o repetido uma vez e deixou o Check que exigia a testemunha parcial vermelho. O vizinho ficou verde sem rodar. Após falha comum da suíte, os dois sensores rodaram no replay.
- `ce27fffd` — I2 passou na sonda e na leitura dos sete pontos. Os quatro chapéus orientam procurar solução ou sonda existente, provar risco com protótipo descartável, manter a menor mudança sem generalizar funções e redesenhar antes do terceiro conserto. Planner, executor, QA, reviewer, DOCS, kaizen e `commands/sdd-plan.md` remetem à regra comum e apontam para as notas da campanha ou, fora dela, para o handoff. Pelos dois templates, um incômodo sem impacto em projeto real é descartado. Falha de segurança, perda de dados e falso verde entram na primeira ocorrência. Um incidente contornado em projeto real, sem parada ou veredito errado, fica registrado no primeiro relato e ganha `RECURRED` no retorno. Um passo escrito que voltará a cobrar trabalho de outro projeto entra já na primeira ocorrência. Os dois `RESOLVED by` do TODO apontam para `4520c280` e `0cfb81fd`. A checagem mediu 44 âncoras, todas no alvo.
- `ce27fffd` — A reprodução adicional variou a fase do relógio para um 124 por conta própria antes do prazo. Confirmou o defeito F1 na jornada de I3.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | I1 a I3 em `done` e F1 em `pending`, com Check e referência à reprodução abaixo. |
| `/tmp/sdd-l9c-qa.JoPBxF/check-health.log` | Contagens da sonda de reúso, matriz de repetição e veredito do mutante. |
| `/tmp/sdd-l9c-qa.JoPBxF/check-hat.log` | Sonda dos quatro chapéus e dos sete pontos de entrada. |
| `/tmp/sdd-l9c-qa.JoPBxF/checkpoint-green.log` | Os três Checks verdes e os dois sensores reaproveitados. |
| `/tmp/sdd-l9c-qa.JoPBxF/f1.log` | Reprodução de F1 pela CLI real em fixture, nos três modos. |

### F1 — Uma saída 124 antes do prazo pode ser tratada como estouro

**Jornada.** Rodar `tests/run-all.sh` e ler o veredito de um passo que sai por conta própria com código 124. Cobertura em série, em paralelo e dentro de mutante.

**Comando.** Na raiz, `nice -n 10 bash /tmp/sdd-l9c-qa.JoPBxF/replay-f1.sh`. A fixture roda uma cópia de `bash tests/run-all.sh` com stubs, prazo de 1 s para `template contract` e saída 124 explícita de `check-templates.sh` cerca de 0,5 s após iniciar. O script varia a fase de início e usa a amostra que cruza a virada de segundo. Para reproduzir o núcleo a partir da árvore, sem a fixture temporária:

```bash
bash <<'BASH'
set -uo pipefail
source <(sed -n '/^run() {/,/^}/p' tests/run-all.sh)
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
done
BASH
```

**Observado.** Em série e em paralelo, o sensor imprimiu `self_exit=124` na primeira tentativa após cerca de 0,501 s e 0,502 s, respectivamente. A suíte imprimiu `retrying (2/2)`, executou o sensor de novo e saiu com rc 1. Em mutante, o sensor saiu por conta própria após cerca de 0,502 s e a suíte declarou `inconclusive (rc 124)`, com uma tentativa. A reprodução isolada apresentou os mesmos vereditos. Com início e fim no mesmo segundo, o controle de 124 por conta própria fez uma tentativa sem aviso.

**Causa.** `tests/run-all.sh:155` compara a diferença inteira `SECONDS - started` com o prazo. Cruzar a virada de segundo pode produzir diferença `1` em um intervalo de aproximadamente meio segundo. I3 passou a repetir esse caso no modo normal.

**Esperado e reteste.** Uma tentativa, nenhum aviso de repetição, nenhuma mensagem de estouro, rc 1 nos três modos. O controle com estouro real continua com uma repetição fora de mutante e rc 124 inconclusivo dentro de mutante. O executor deve acrescentar a regressão à fixture de prazo em `tests/check-health.sh` e observar o vermelho antes do conserto. A marca do Check em F1 exige que o sensor exercite a jornada pela CLI. Reteste pendente.

## Boot da próxima fase

O executor começa pela seção F1 deste handoff e pela linha `F1` do `checkpoint.md`. Reproduza com `nice -n 10 bash /tmp/sdd-l9c-qa.JoPBxF/replay-f1.sh` ou use o bloco autônomo da entrada. Após o conserto, a QA deve repetir a jornada da CLI e rodar `nice -n 10 bash tests/check-health.sh` no novo SHA limpo. A REVIEW pode começar pelo resultado desse reteste e pelas células I1 a I3 e F1, seguindo o `--green` do checkpoint.

## Pendências / Decisions for a Human

Nenhuma decisão para o humano.

## Riscos e não-feitos

- F1 aguarda regressão, conserto e reteste. As sondas verdes de I3 usam um 124 imediato e um estouro real. O caso que cruza o segundo antes do prazo exige cobertura própria.
- O catálogo completo de mutação está reservado ao fim da campanha. A QA percorreu o caminho de mutante em fixture.
- A leitura de I2 verificou as instruções e seus casos de admissão. O comportamento futuro das sessões depende da aplicação dessas instruções.

## Achados fora de escopo

Nenhum achado fora de escopo nesta rodada.
