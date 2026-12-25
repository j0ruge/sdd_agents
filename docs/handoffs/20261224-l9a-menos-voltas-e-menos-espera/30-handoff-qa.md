---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ae4c-3d1c-7e83-b23b-3e1471d12757
data: 2026-12-25 14:51
gate: "Em 5b97cc57cfa20ede63dad82eed94033e2f341ddd, com árvore limpa, tests/run-all.sh do gate EXEC terminou com suite green em 23 passos e 1080 âncoras válidas, conforme .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-143443-Ai6TqZ.log. bash tests/check-worker.sh deu rc 0 e o Check de F6 deu 1. bin/sdd-worker review-suite <pasta-da-missão> <head> deu rc 0 e checkout limpo nos dois alvos externos. Com a pasta de logs ignorada publicou o SHA e um log com SUITE_OK. Com só review-test.log ignorado deixou stdout vazia e imprimiu SUITE_OK em stderr. bash tests/check-codex-runner.sh deu rc 0 e os Checks F5, R9 e R10 deram 1 cada. python3 -B bin/sdd-plan-readback.py check <cópia> deu 0 0 0 1 1 em F5, 0 1 para F5 e R8 em R9, e 0 0 em R10. bin/sdd status --no-gates x recusou 0, 14401 e abc na configuração e manteve a saída e o rc sem a chave quando 0 foi passado só no ambiente. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x recusou a opção com rc 96."
qa_tested_head: 5b97cc57cfa20ede63dad82eed94033e2f341ddd
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal retestadas. O único achado da rodada anterior virou F6 e passou no Check e no reteste.
F5, R9 e R10 também passaram. Zero novos achados, specs de navegador, consertos ou decisões para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `5b97cc57cfa20ede63dad82eed94033e2f341ddd` (`docs(exec): registra o desbloqueio de F6`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → `suite green` em 23 passos, com 1080 âncoras válidas. [Log do gate EXEC](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-143443-Ai6TqZ.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente na configuração. A jornada do kit usa o terminal.

## O que foi feito

- `822105a1` corrigiu F6 e `6958b9ef` deu identidade ao commit da fixture. A jornada pública e o Check passaram no reteste. [F6](#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde)
- `93b70039`, `1f539c8d` e `17fc305b` cobrem o recibo. Os três Checks deram `1`. Em R9, `snapshot` e `record` aprovaram a entrada com F5 ou R8. `python3 -B bin/sdd-plan-readback.py check` deu rc 0 no original e rc 1 depois de inserir só um separador antes do conserto já aprovado. [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) · [R9](40-review-r5.md#reprodução-de-r9) · [R10](#r10--reteste-do-recibo-anterior-ao-inventário)
- `85e840c1`, `c67c3b67` e `4eff86fd`. As asserções da suíte de abertura e as contagens dos arquivos do checkpoint confirmaram I1, I4 e I5. O percurso de boot da rodada anterior observou o aviso só em REVIEW, no alvo isolado `4b4107b6332aca99da5de91aca3c91dcc7b68f34`. Registro no handoff de `8aaf4931`.
- `d97fe224`. `bin/sdd status --no-gates x` recusou `0`, `14401` e `abc` no arquivo. `1` e `14400` passaram pela validação do teto e chegaram à validação de `PROJECT_NAME`. Com `0` só no ambiente, o rc e a saída foram iguais aos do config sem a chave.
- `0839c968`. O Check de R8 deu `0 0 0 1`. `bash tests/check-checkpoint.sh --green` sobre o checkpoint com `--suite-log x` recusou a opção com rc 96. As reproduções de F1 a F4 estão no histórico do handoff em `b6a25805`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Nove incrementos em `done`. F5 e F6 apontam para as reproduções neste handoff, sem vínculo com um registro BUG. |
| `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-143443-Ai6TqZ.log` | Suíte de abertura no SHA avaliado, incluindo as asserções de I1, I4 e I5. |
| [check-worker.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/check-worker.log) e [check-codex-runner.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/check-codex-runner.log) | Sensores dirigidos de F6, F5, R9 e R10. |
| [f6.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/f6.log) e [f6-fixture.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/f6-fixture.log) | Percurso de F6 e sonda em ambiente sem identidade Git pessoal. |
| [Reprodução de F6](/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6.log) e [controle na base](/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6-base.log) | Falha em `5b716549` e controle em `27063132`. |
| [f5.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/f5.log), [r9.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/r9.log) e [r10.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/r10.log) | Retestes do recibo. |
| [teto.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/teto.log) e [suite-log-recusado.log](/tmp/sdd-qa-l9a-close.E2FgMhz3/suite-log-recusado.log) | Controle da configuração do teto e recusa da opção retirada por R8. |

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

No fechamento de F6, em `5b97cc57cfa20ede63dad82eed94033e2f341ddd`, o percurso manteve `0 0 0 1 1`.
`bash tests/check-codex-runner.sh` deu rc 0 e o Check deu `1`. [Saída](/tmp/sdd-qa-l9a-close.E2FgMhz3/f5.log)

### R10 — Reteste do recibo anterior ao inventário

Execute na raiz do kit. Em `5b97cc57cfa20ede63dad82eed94033e2f341ddd`, o Check de R10 imprimiu
`1` e cada chamada abaixo devolveu rc 0.
O recibo da amostra foi emitido pelo leitor de `1cb63dc0` e foi reaproveitado nos dois passos.

```bash
plan=$(mktemp -d)
cp -R tests/fixtures/plan-readback-before-inventory/. "$plan/"
python3 -B bin/sdd-plan-readback.py check "$plan"
printf '\n| F1 | Conserto da amostra | true | pending | — |\n' >> "$plan/checkpoint.md"
python3 -B bin/sdd-plan-readback.py check "$plan"
```

`cmp` confirmou que o recibo da cópia continuou idêntico ao da amostra. [Saída](/tmp/sdd-qa-l9a-close.E2FgMhz3/r10.log)

### F6 — O log do review-suite suja o checkout e reprova uma suíte verde

A jornada é a abertura da rodada com `bin/sdd-worker review-suite <pasta-da-missão> <head>`
num alvo externo limpo. No cenário `legacy_filename`, a única regra de exclusão cobre
`review-test.log`. O teste imprime `SUITE_OK` e dá rc 0. Na reprodução em `5b716549`, o verbo
devolveu rc 1 com `review checkout requires a clean checkout`. O comando
`git status --porcelain --untracked-files=all` listou apenas o `worker-review-test-*.log`
criado pela própria execução.

A guarda de `review_suite_produce` consultava `review-test.log` e o produtor gravava
com o rótulo `worker-review-test`, que gera outro nome. Em `27063132`, a execução devolveu rc 0
e deixou o mesmo alvo limpo. Na reprodução original, o controle `directory` devolveu rc 0,
preservou a árvore limpa e publicou o aviso com o SHA do alvo e um log com `SUITE_OK`.
[Chamada corrigida do produtor](../../../bin/sdd#L15466) · [Contrato do verbo](../../worker.md#L292)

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

**Reteste no kit `5b97cc57cfa20ede63dad82eed94033e2f341ddd`.** `bash tests/check-worker.sh`
terminou com rc 0 e a contagem exata da asserção de F6 foi `1`. A função
`review_suite_log_paths`, extraída do sensor e executada
com `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` e sem identidade Git pessoal
no ambiente, passou nos três cenários. O commit `6958b9ef` fornece a identidade à fixture.
[Sensor](/tmp/sdd-qa-l9a-close.E2FgMhz3/check-worker.log) · [Sonda isolada](/tmp/sdd-qa-l9a-close.E2FgMhz3/f6-fixture.log)

O bloco acima passou nos dois alvos, também sem configuração Git pessoal. Em `directory`,
`review-suite` devolveu rc 0 e publicou o SHA do alvo com o caminho do log. O arquivo existia e
continha `SUITE_OK`. Em `legacy_filename`, devolveu rc 0 com stdout vazia e `SUITE_OK` em stderr.
`git status --porcelain --untracked-files=all --ignore-submodules=none` ficou vazio nos dois alvos.
[Saída do percurso](/tmp/sdd-qa-l9a-close.E2FgMhz3/f6.log)

## Boot da próxima fase

REVIEW parte do checkpoint com os nove incrementos em `done` e do SHA avaliado neste handoff.
Confira o delta de F6 em `822105a1` e da fixture em `6958b9ef`. Para refazer o percurso, execute
o bloco de F6 e confira o rc 0, a árvore limpa e o destino de `SUITE_OK` em ambos os alvos.
O Check aponta para `bash tests/check-worker.sh`. [Checkpoint](checkpoint.md) · [F6](#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde)

Use os retestes de F5, R9 e R10 como referência para a compatibilidade do recibo.
A decisão 11 da missão define o escopo após a retirada de I3. [Decisão 11](00-missao.md#decisões-do-grill-não-re-litigar)

## Pendências / Decisions for a Human

O aceite do PR segue as pendências já registradas na missão. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- A ordem do ato `review` foi conferida na suíte. A medição com bots e PR reais fica para a operação da campanha.
- Recibos antigos seguem a regra anterior de espaçamento. Combinações mistas podem exigir retirar a nova linha em branco ou obter nova leitura. [Contrato do recibo](../../plan-only.md)
- A medida de campo fica para a primeira missão sobre o kit mergeado. [Métrica](00-missao.md#métrica)

## Achados fora de escopo

O exemplo de Check no chapéu da QA segue no backlog em «Contrato e configuração», conforme a r5. [TODO.md](../../../TODO.md)
