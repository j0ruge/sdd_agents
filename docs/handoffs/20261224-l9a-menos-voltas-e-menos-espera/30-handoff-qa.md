---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ad2e-c3a4-7862-9e08-5a4ca739b766
data: 2026-12-25 09:34
gate: 'Em 5c03996b39389fc69cf238b0abc356ff88382891, tests/run-all.sh do gate EXEC deu rc 0, suite green em 23 passos e 1080 âncoras válidas, log .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-092316-eelbRF.log. Com os binários desse commit e a fixture limpa 7d929bb624ce9b992e46ca470b128086e057a255, "$kit/bin/sdd" boot "20261224-l9a-menos-voltas-e-menos-espera" REVIEW e "$kit/bin/sdd-worker" review-suite "$dir" "7d929bb624ce9b992e46ca470b128086e057a255" deram rc 0 e citaram o SHA da fixture e logs verdes existentes. "$kit/bin/sdd" boot "20261224-l9a-menos-voltas-e-menos-espera" DOCS deu rc 0 sem aviso. "$kit/bin/sdd" status --no-gates x recusou 0, 14401 e abc no arquivo com rc 1 e nomeou CODEX_MAX_TURN_SECONDS. Com 1 ou 14400 no arquivo, chegou à validação de PROJECT_NAME. Com 0 só no ambiente, a saída foi idêntica à saída sem a variável. python3 -B bin/sdd-plan-readback.py check "$plan" deu 0 0 0 1 1 na matriz do recibo aprovado de I2 e na reprodução de F5. bash tests/check-codex-runner.sh deu rc 0 e o Check de F5 imprimiu 1. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x recusou o argumento com rc 96. Evidências dos percursos em /tmp/sdd-qa-l9a-close.Qd7P8l/.'
qa_tested_head: 5c03996b39389fc69cf238b0abc356ff88382891
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal verificadas. O único achado ativo do ciclo virou F5 e passou no reteste.
A suíte de abertura passou. Zero achados novos, zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `5c03996b39389fc69cf238b0abc356ff88382891` (`docs(exec): registra o reteste de F5 para a QA`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → `suite green` em 23 passos, com 1080 âncoras válidas no log do gate EXEC.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. Os percursos foram pelo terminal.

## O que foi feito

- `85e840c1` · I1. Em um alvo Git isolado com `TEST_CMD="echo suite green"`, `sdd boot` em REVIEW
  e `sdd-worker review-suite` indicaram o HEAD limpo `7d929bb624ce9b992e46ca470b128086e057a255` e logs verdes existentes.
  O boot de DOCS omitiu o aviso. As quatro asserções de I1 no log de abertura e a contagem da proposta dão `1 1 1 1 1`.
- `d97fe224` · I2. `sdd status --no-gates x` recusou os três valores inválidos no arquivo e
  aceitou os limites `1` e `14400` até a validação de `PROJECT_NAME`. O ambiente sozinho teve a
  mesma saída que a configuração sem a chave. `check` aceitou o recibo aprovado, um F5 com
  separação nova no fim e um F5 colado ao título após a separação aprovada. Recusou a linha
  em branco isolada e a alteração do Check. A sonda direcionada e a contagem da proposta dão `1 1 1`.
- `c67c3b67` e `4eff86fd` · I4 e I5. As asserções no log do gate EXEC e as contagens de arquivos
  do checkpoint dão, respectivamente, `1 1 1 1 1` e `1 1 1`.
- `0839c968` · R8. A chamada com `--suite-log x` recusou o argumento com rc 96. O Check de R8
  imprimiu `0 0 0 1`. O histórico das reproduções de F1 a F4 está no handoff em `b6a25805`.
- `93b70039` · F5. A mesma reprodução deu `0 0 1 1 1` no leitor anterior e `0 0 0 1 1` no
  commit avaliado. O sensor saiu com rc 0 e a asserção do Check apareceu uma vez.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, I4, I5, R8 e F5 em `done`. |
| `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-092316-eelbRF.log` | Suíte do gate EXEC no commit avaliado. |
| `/tmp/sdd-qa-l9a-close.Qd7P8l/jornada-review.log` | Avisos da REVIEW e do worker e controle de DOCS. |
| `/tmp/sdd-qa-l9a-close.Qd7P8l/teto.log` e `/tmp/sdd-qa-l9a-close.Qd7P8l/i2-readback.log` | Validação do teto do Codex e controles do recibo de I2. |
| `/tmp/sdd-qa-l9a-close.Qd7P8l/suite-log-recusado.log` | Recusa de `--suite-log`. |
| `/tmp/sdd-qa-l9a-close.Qd7P8l/check-codex-runner.log` | Sensor executado pela QA, com a asserção de F5. |
| `/tmp/sdd-qa-l9a-close.Qd7P8l/replay-f5-red.log` e `/tmp/sdd-qa-l9a-close.Qd7P8l/replay-f5.log` | Reprodução antes do conserto e reteste no commit avaliado. |
| [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) | Reprodução e reteste do achado encaminhado ao EXEC pelo checkpoint. |

### F5 — O recibo recusa um fix após uma linha em branco já aprovada

O checkpoint de entrada tinha uma linha em branco aprovada no fim. Com uma segunda linha
em branco e um único F5 acrescentados, `check` devolvia rc 1 com
`the receipt does not attest to this version of the plan`. O esperado era rc 0, preservando
a separação original e aceitando a nova junto com o conserto. A normalização tentava conservar
todas as linhas em branco anteriores ao F5 ou descartar todas, inclusive a já aprovada.

Execute na raiz do kit. O bloco fixa a entrada do checkpoint original e usa o leitor da árvore
corrente, inclusive no reteste.

```bash
bash <<'BASH'
set -euo pipefail
source_dir=docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera
plan=$(mktemp -d)
readback="$PWD/bin/sdd-plan-readback.py"
cp -- "$source_dir/00-missao.md" "$source_dir/01-plano.md" "$plan/"
checkpoint="$plan/checkpoint.md"
base=a0d9961546e29ac61e152d7c66d61ab05066783e
git show "$base:$source_dir/checkpoint.md" > "$checkpoint"
printf '\n' >> "$checkpoint"
fingerprint=$(python3 -B "$readback" snapshot "$plan" |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["fingerprint"])')
printf 'APTO\nConferi o plano e o checkpoint da fixture.\n' |
  python3 -B "$readback" record "$plan" "$fingerprint"
cp -- "$checkpoint" "$plan/checkpoint.original"

check() {
  local rc=0
  python3 -B "$readback" check "$plan" || rc=$?
  printf '%s: rc=%s\n' "$1" "$rc"
}

row='| F5 | Sonda de QA | `echo 1` → `1` | pending | — |'
check 'Recibo recém-gravado'
printf '%s\n' "$row" >> "$checkpoint"
check 'Apenas F5 após a linha aprovada'
cp -- "$plan/checkpoint.original" "$checkpoint"
printf '\n%s\n' "$row" >> "$checkpoint"
check 'F5 após as linhas aprovada e nova'
sed -i '0,/1 1 1 1 1/s//1 1 1 1 0/' "$checkpoint"
check 'F5 com Check alterado'
cp -- "$plan/checkpoint.original" "$checkpoint"
printf '\n' >> "$checkpoint"
check 'Apenas a linha em branco nova'
BASH
```

**Reteste.** Com `bin/sdd-plan-readback.py` de `42ce7f45bc3774077a875869cc9eb581e57eb461`,
o bloco deu `0 0 1 1 1`. Após `93b70039`, no SHA `5c03996b39389fc69cf238b0abc356ff88382891`, deu
`0 0 0 1 1`. A nova separação seguida de F5 passou. As alterações do Check e a linha em branco
isolada continuaram recusadas. `bash tests/check-codex-runner.sh` deu rc 0, com uma ocorrência
de `  ok    plan readback accepts a fix after one approved and one added blank line`.
A reprodução é vinculada ao checkpoint por esta seção.

## Boot da próxima fase

Leia a [decisão 11](00-missao.md#decisões-do-grill-não-re-litigar) e o [checkpoint](checkpoint.md).
A REVIEW confere os seis Checks ativos com `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`.
Use [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) para reproduzir a entrada corrigida em `93b70039` e os controles negativos.
As instruções da r4 para R6 e R7 e as reproduções de F1 a F4 são históricas após R8.

## Pendências / Decisions for a Human

- O aceite do PR segue as [pendências da missão](00-missao.md#pendências-para-o-humano).
  A QA não abriu decisão nova.

## Riscos e não-feitos

- O boot foi testado em um repositório isolado com uma suíte curta. O log do gate EXEC registra
  a suíte completa do kit no SHA avaliado.
- A ordem do ato `review` do worker ficou pelo sensor de I1. O teste não publicou PR nem esperou
  bots reais. I4 e I5 foram conferidos nas asserções da suíte de abertura.
- Blocos distintos de conserto com espaçamentos mistos podem exigir a retirada da linha em branco
  acrescentada ou um novo recibo, conforme `docs/plan-only.md` e o handoff de EXEC.
- A medida de campo fica para a primeira missão sobre o kit mergeado, conforme o plano.

## Achados fora de escopo

- Nenhum achado novo fora de escopo nesta rodada.
