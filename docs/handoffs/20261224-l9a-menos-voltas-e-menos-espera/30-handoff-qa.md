---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2adaa-8ade-7663-a401-9306b81dd614
data: 2026-12-25 11:52
gate: "Em 5b716549123310f39333170848223e2e1f66ebdc, tests/run-all.sh do gate EXEC terminou com suite green em 23 passos e 1080 âncoras válidas, conforme .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-113756-2yXOn6.log. bash tests/check-codex-runner.sh deu rc 0 e F5, R9 e R10 deram 1 cada. python3 -B bin/sdd-plan-readback.py check em cópias temporárias deu 0 0 0 1 1 em F5, 0 1 em R9 para cada F5 e R8, e 0 0 em R10 no recibo fixo antes e depois de acrescentar separador e F1. No alvo limpo 4b4107b6332aca99da5de91aca3c91dcc7b68f34, bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW e DOCS deram rc 0 e só REVIEW citou o log verde. Em alvo isolado, bin/sdd-worker review-suite <pasta-da-missão> <head> deu rc 0 com o diretório de logs ignorado e rc 1 com apenas review-test.log ignorado, apesar de TEST_CMD verde. F6 registra o erro. bin/sdd status --no-gates x recusou os três valores fora da faixa e ignorou CODEX_MAX_TURN_SECONDS só no ambiente. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x recusou a opção com rc 96."
qa_tested_head: 5b716549123310f39333170848223e2e1f66ebdc
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas. F5, R9 e R10 passaram e a suíte de abertura ficou verde.
Um achado no `review-suite` virou F6 e segue para o executor.
Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Commit avaliado** `5b716549123310f39333170848223e2e1f66ebdc` (`docs(exec): registra a verificação do recibo legado`).
- **Árvore de trabalho** limpa durante os retestes.
- **Suíte** `tests/run-all.sh` → `suite green` em 23 passos, com 1080 âncoras válidas no log do gate EXEC.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A interface do kit é o terminal.

## O que foi feito

- `85e840c1` · I1. `bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` apontou um log que contém `suite green` no SHA `4b4107b6332aca99da5de91aca3c91dcc7b68f34` do alvo Git isolado. Em DOCS, o boot deu rc 0 sem o aviso. `bin/sdd-worker review-suite` ficou verde com a pasta de logs ignorada e revelou F6 com a regra de exclusão por nome.
- `d97fe224` · I2. `bin/sdd status --no-gates x` recusou `0`, `14401` e `abc` no arquivo. `1` e `14400` passaram pela validação do teto. Com `0` só no ambiente, rc e saída foram os mesmos do config sem a chave. O recibo legado da missão deu rc 0 em uma cópia dos três artefatos e do recibo.
- `c67c3b67` e `4eff86fd` · I4 e I5. As asserções da suíte de abertura e as contagens dos arquivos do checkpoint deram `1 1 1 1 1` e `1 1 1`.
- `0839c968` · R8. `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x` recusou a opção com rc 96. O Check deu `0 0 0 1`. As reproduções de F1 a F4 estão no histórico do handoff em `b6a25805`.
- `93b70039` · F5. Check `1` e matriz `0 0 0 1 1`. [Reprodução de F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)
- `1f539c8d` · R9. Check `1`. A jornada deu rc 0 com o recibo recém-gravado e rc 1 após inserir uma linha em branco antes do conserto aprovado. A sequência foi `0 1` para F5 e R8. [Reprodução de R9](40-review-r5.md#reprodução-de-r9)
- `17fc305b` · R10. Check `1`. A jornada deu rc 0 com a entrada histórica intacta e após acrescentar um separador e um F1 à cópia. A comparação dos arquivos confirmou que o recibo continuou idêntico. [Reprodução de R10](#r10--reteste-do-recibo-anterior-ao-inventário)

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Oito incrementos concluídos e F6 em `pending`. |
| `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-113756-2yXOn6.log` | Suíte de abertura no SHA avaliado, incluindo as asserções de I1, I4 e I5. |
| `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/check-codex-runner.log` e `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/checks.log` | Sensor dirigido e contagens dos oito Checks a partir das asserções, arquivos e suíte de abertura. |
| `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f5.log`, `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/r9.log` e `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/r10.log` | Resultados dos retestes do recibo. |
| `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/boot-review.log`, `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/boot-docs.log`, `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/teto.log` e `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/suite-log-recusado.log` | Controles de boot, teto e opção retirada pelo R8. |
| `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6.log` e `/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6-base.log` | Saídas da reprodução de F6 no SHA avaliado e na base `27063132`. |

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

Após R9, no SHA `e1478b58d7a4eed14625350c6d39651e90cd3f95`, o mesmo bloco
manteve `0 0 0 1 1`. `bash tests/check-codex-runner.sh` deu rc 0 e confirmou a asserção do Check.
No SHA `5b716549123310f39333170848223e2e1f66ebdc`, o reteste pós-R10 manteve `0 0 0 1 1`
e `bash tests/check-codex-runner.sh` deu rc 0 com uma ocorrência da asserção de F5.

### R10 — Reteste do recibo anterior ao inventário

Execute na raiz do kit. O Check de R10 imprimiu `1` e cada chamada abaixo devolveu rc 0.
O recibo da amostra foi emitido pelo leitor de `1cb63dc0` e foi reaproveitado nos dois passos.

```bash
plan=$(mktemp -d)
cp -R tests/fixtures/plan-readback-before-inventory/. "$plan/"
python3 -B bin/sdd-plan-readback.py check "$plan"
printf '\n| F1 | Conserto da amostra | true | pending | — |\n' >> "$plan/checkpoint.md"
python3 -B bin/sdd-plan-readback.py check "$plan"
```

### F6 — O log do review-suite suja o checkout e reprova uma suíte verde

A jornada é a abertura da rodada com `bin/sdd-worker review-suite <pasta-da-missão> <head>`
num alvo externo limpo. No cenário `legacy_filename`, a única regra de exclusão cobre
`review-test.log`. O teste imprime `SUITE_OK` e dá rc 0. O verbo devolve rc 1 com
`review checkout requires a clean checkout`, e `git status --porcelain --untracked-files=all`
mostra só o `worker-review-test-*.log` que a própria execução criou.

A guarda de `review_suite_produce` consulta `review-test.log` e o produtor grava
com o rótulo `worker-review-test`, que gera outro nome. Em `27063132`, o mesmo alvo externo
fica limpo e o verbo devolve rc 0. O cenário de controle `directory` no SHA avaliado devolve
rc 0, preserva a árvore limpa e dá o aviso com o SHA do alvo e um log que contém `SUITE_OK`.
[Guarda e chamada do produtor](../../../bin/sdd#L15459) · [Contrato do verbo](../../worker.md#L292)

**Resultado esperado.** `legacy_filename` dá rc 0, imprime `SUITE_OK` em stderr, termina
com árvore limpa e sem aviso de suíte reaproveitável. `directory` mantém rc 0 e o aviso com
SHA e log existente. O executor deve medir os dois resultados em `bash tests/check-worker.sh`
e repetir este percurso com o verbo público após o conserto.

Execute o bloco com Bash na raiz do kit. Os repositórios e as saídas ficam em uma pasta temporária.

```bash
set -euo pipefail
kit=$PWD
unset GIT_DIR GIT_WORK_TREE GIT_REFLOG_ACTION
scratch=$(mktemp -d)
mission=20261225-sonda-review
for scenario in directory legacy_filename; do
  repo="$scratch/$scenario"
  plan="$repo/docs/handoffs/$mission"
  git init -q -b develop --template= "$repo"
  mkdir -p "$repo/.sdd" "$plan"
  printf '%s\n' 'PROJECT_NAME=qa-review' 'DEFAULT_BRANCH=develop' 'TEST_CMD="echo SUITE_OK"' > "$repo/.sdd/config.sh"
  printf '# Missão de prova\n' > "$plan/00-missao.md"
  case "$scenario" in
    directory) printf '/.sdd/logs/\n' > "$repo/.gitignore" ;;
    legacy_filename) printf '/.sdd/logs/*/review-test.log\n' > "$repo/.gitignore" ;;
  esac
  git -C "$repo" add -A
  git -C "$repo" -c user.name=QA -c user.email=qa@example.invalid commit -qm 'Cria alvo isolado para o reteste'
  head=$(git -C "$repo" rev-parse HEAD)
  test -z "$(git -C "$repo" status --porcelain --untracked-files=all)"
  git -C "$repo" check-ignore -q -- ".sdd/logs/$mission/review-test.log"
  if git -C "$repo" check-ignore -q -- ".sdd/logs/$mission/worker-review-test-amostra.log"; then
    printf '%s: Git ignora a saída efetiva\n' "$scenario"
  else
    printf '%s: Git lista a saída efetiva\n' "$scenario"
  fi
  rc=0
  "$kit/bin/sdd-worker" review-suite "$plan" "$head" > "$scratch/$scenario.out" 2> "$scratch/$scenario.err" || rc=$?
  printf '%s: rc=%s\n' "$scenario" "$rc"
  printf 'Saída padrão:\n'
  cat "$scratch/$scenario.out"
  printf 'Diagnóstico:\n'
  cat "$scratch/$scenario.err"
  printf 'Estado Git:\n'
  git -C "$repo" status --porcelain --untracked-files=all
  if test -d "$repo/.sdd/logs/$mission"; then
    find "$repo/.sdd/logs/$mission" -type f -exec cat {} +
  fi
done
```

## Boot da próxima fase

O próximo passo é EXEC para F6. Leia a decisão 11 e o checkpoint, depois execute a reprodução
de F6 em alvos temporários. Inclua a asserção indicada no Check de F6 em `bash tests/check-worker.sh`,
observe a regressão e repita o percurso após o conserto. [Decisão 11](00-missao.md#decisões-do-grill-não-re-litigar) · [Checkpoint](checkpoint.md) · [F6](#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde)

Na volta da QA e da REVIEW, use os resultados de R10 como referência e rode os Checks do novo
commit. A lista atual está no checkpoint. [R10](#r10--reteste-do-recibo-anterior-ao-inventário)

## Pendências / Decisions for a Human

O aceite do PR segue as pendências da missão. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- O boot de REVIEW e o worker foram percorridos em alvos Git isolados com suítes curtas. A ordem do ato `review` foi conferida na suíte de abertura. A medição com bots e PR reais fica para a operação da campanha.
- Recibos antigos seguem a regra anterior de espaçamento. Combinações mistas podem exigir retirar a nova linha em branco ou obter nova leitura. [Contrato do recibo](../../plan-only.md)
- A medida de campo fica para a primeira missão sobre o kit mergeado. [Métrica](00-missao.md#métrica)

## Achados fora de escopo

O exemplo de Check no chapéu da QA continua registrado em «Contrato e configuração», conforme a r5. [TODO.md](../../../TODO.md)
