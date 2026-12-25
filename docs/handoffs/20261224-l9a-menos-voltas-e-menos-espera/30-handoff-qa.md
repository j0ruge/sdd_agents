---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ac91-5428-76b3-8c34-f03eee9f3b6c
data: 2026-12-25 06:42
gate: 'Em a3fc6fcd03c17a391f373d6f15369452c83e6f0e, tests/run-all.sh no gate EXEC deu rc 0, suite green, 23 passos e 1.081 âncoras de mutação válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-063121-N8oomW.log. bash tests/check-checkpoint.sh deu rc 0 e os Checks de F3 e R5 imprimiram 1 cada em /tmp/sdd-qa-l9a-check.q1gwnCBw/check-checkpoint.log. No bloco F3, bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha" produziu os recibos para SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission", com e sem --suite-log "$log". prep-one deu 0, rc agregado 1, executed e testemunha b nos dois modos. Com o log, clean-one deu 1, rc 0, suite e testemunha vazia. Em R5, prep-two deu 1 0, rc agregado 1, executed e testemunha a b nos dois modos. Com o log, clean-two deu 1 1, rc 0, suite e testemunha vazia. Oito percursos conferidos em /tmp/sdd-qa-l9a-close.ZU5Cffwr/replay.log.'
qa_tested_head: a3fc6fcd03c17a391f373d6f15369452c83e6f0e
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Uma jornada de terminal repetida em quatro cenários, com e sem o log.
F3 passou no reteste após `523baa6e`. R5 também passou. A suíte de abertura já estava verde.
Os três achados de QA (F1, F2 e F3) viraram consertos. Zero novos achados, specs de navegador ou decisões humanas neste fechamento.
A REVIEW recebe o reteste e o checkpoint com 13 incrementos em `done`.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `a3fc6fcd03c17a391f373d6f15369452c83e6f0e`, `docs(missao): registra o encerramento do F3`.
- **Árvore de trabalho** limpa durante os retestes.
- **Suíte** `tests/run-all.sh` do gate EXEC deu rc 0, `suite green`, 23 passos e 1.081 âncoras de mutação válidas. [Log do gate](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-063121-N8oomW.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A jornada do kit é de terminal.

## O que foi feito

- `523baa6e` — F3 passou a exigir que a primeira captura corresponda ao primeiro passo
  declarado e registrado da suíte serial. Executei o bloco da jornada F3 com as ferramentas
  do commit avaliado. As oito combinações de cenário e modo deram a saída da célula, o rc
  agregado, a decisão e a testemunha esperados. [F3](#f3--falso-verde-com-uma-captura-após-preparo-da-suíte)
- `36ce44fe` — R5 foi retestado no mesmo bloco para duas capturas, que executaram ao vivo após
  o preparo e usaram o log no controle sem preparo. [R5](#reteste-de-r5)
- `5f0bd15b`, `7d058128`, `15f4f006`, `60398543`, `36ce44fe` e `523baa6e` — `bash tests/check-checkpoint.sh`
  terminou com rc 0. Os Checks de F1, F2, R3, R4, R5 e F3 imprimiram `1` cada. [Saída do sensor](/tmp/sdd-qa-l9a-check.q1gwnCBw/check-checkpoint.log)
- `a3fc6fcd` — `bash tests/check-checkpoint.sh --check docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`
  validou 13 linhas ancoradas. F1, F2 e F3 têm reprodução neste handoff. [Checkpoint](checkpoint.md)
- `d92bc24a` — A QA anterior, sobre `b49dbaee`, percorreu quatro jornadas.
  `sdd status --no-gates x` recusou o teto 0 no arquivo e ignorou a chave só no ambiente.
  `python3 -B bin/sdd-plan-readback.py check "$copia"` aceitou a linha de fix em duas
  posições e recusou a alteração do Check de I1. Na fixture de F1, `sdd boot "$mission" REVIEW`
  imprimiu o aviso e emitiu o recibo do produtor. Os percursos de leitura do log estão em F1 e F2.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Treze incrementos em `done`, incluindo F3 em `523baa6e`. |
| [Sensor de regressão](../../../tests/check-checkpoint.sh) | Regressão para a captura única e controles de reúso. |
| [F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) e [F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) | Reproduções e retestes offline da QA anterior. |
| [R5](#reteste-de-r5) e [F3](#f3--falso-verde-com-uma-captura-após-preparo-da-suíte) | Reproduções e reteste de uma e duas capturas com e sem o recibo. |

F1, F2 e F3 usam as entradas deste handoff como registro dos achados.

### F1 — Reúso parcial em uma célula com dois sensores

Na reprodução original, registrada em `c22a733e`, a célula captura a saída de A, conta a
asserção e só então captura a de B. A suíte contém apenas A. Antes de `5f0bd15b`, o leitor
substituía A pelo trecho do log e executava somente B. A célula imprimia `1 1` e era registrada
como `suite`. Sem o log, A e B executavam uma vez cada e a decisão era `executed`.

O resultado esperado com cobertura parcial é `1 1`, rc 0, `executed` e testemunha `a b`.
Rode o bloco a partir da raiz do kit para percorrer o boot e comparar os dois caminhos.

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR SDD_TEST_JOBS
fixture=$(mktemp -d)
cd "$fixture"
git init -q -b main
test "$(git rev-parse --show-toplevel)" = "$fixture"
git config user.name Fixture
git config user.email fixture@example.invalid
git config core.hooksPath /dev/null
mkdir -p .sdd tests
mission=20260101-fixture
directory="docs/handoffs/$mission"
mkdir -p "$directory"
printf '%s\n' '/.sdd/logs/' > .gitignore
cat > .sdd/config.sh <<'CFG'
PROJECT_NAME=fixture
DEFAULT_BRANCH=main
TEST_CMD='bash tests/run-all.sh'
JIRA_ENABLED=false
CFG
cat > "$directory/00-missao.md" <<'MD'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Missão de teste
MD
printf '# Plano\n' > "$directory/01-plano.md"
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$directory/20-handoff-exec.md"
cat > tests/check-a.sh <<'SH'
printf 'a\n' >> "$WITNESS"
printf '  ok    first\n'
SH
cat > tests/check-b.sh <<'SH'
printf 'b\n' >> "$WITNESS"
printf '  ok    second\n'
SH
chmod +x tests/check-a.sh tests/check-b.sh
cat > tests/run-all.sh <<'SH'
set -e
ROOT=$PWD
run() {
  printf '\n\033[1m▸ %s\033[0m\n' "$1"
  shift
  "$@"
}
run "first" "$ROOT/tests/check-a.sh"
printf '\n\033[32m\033[1msuite green\033[0m\n'
SH
git add -A
git commit -qm 'Cria a fixture da QA'
sha=$(git rev-parse --short HEAD)
checkpoint="$directory/checkpoint.md"
cat > "$checkpoint" <<'MD'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | A e B | `a=$(bash tests/check-a.sh 2>&1); x=$(grep -c '^  ok    first$' <<< "$a"); b=$(bash tests/check-b.sh 2>&1); y=$(grep -c '^  ok    second$' <<< "$b"); echo "$x $y"` → `1 1` | done | SHA |
MD
sed -i "s/SHA/$sha/" "$checkpoint"
git add -- "$checkpoint"
git commit -qm 'Registra o Check que consulta dois sensores'
export WITNESS="$fixture.witness"
export SDD_STATE_DIR="$fixture/.sdd/logs/state"
test -z "$(git status --porcelain --untracked-files=all --ignore-submodules=none)"
"$kit/bin/sdd" boot "$mission" REVIEW > "$fixture.boot"
log=$(sed -n 's/^  its output: //p' "$fixture.boot")
test -n "$log"
test "$(cat "$log.head")" = "$(git rev-parse HEAD) tests/run-all.sh"
printf 'fixture=%s\n' "$fixture"
rg -n '^TEST_CMD already ran green|^  its output:' "$fixture.boot"
tail -1 "$log"
printf 'testemunha do boot: '; xargs < "$WITNESS"
: > "$WITNESS"
bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission"
printf 'testemunha sem log: '; xargs < "$WITNESS"
: > "$WITNESS"
bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission" --suite-log "$log"
printf 'testemunha com log: '; xargs < "$WITNESS"
BASH
```

**Reteste após R5 em `b49dbaee`.** O boot executou apenas A. Sem log e com o log parcial,
a célula imprimiu `1 1`, retornou rc 0, registrou `executed` e deixou a testemunha `a b`.
O controle integral imprimiu `1 1`, retornou rc 0, registrou `suite` e deixou a testemunha vazia.

Para repetir o controle integral, na fixture mova `x=…` para depois de `b=…` na célula e
acrescente `run "second" "$ROOT/tests/check-b.sh"` após o primeiro passo em `tests/run-all.sh`.
Imprima `sdd:suite-order-v1 serial` antes do primeiro cabeçalho de passo. A ordem serial
e a ausência de um passo intermediário permitem a projeção das duas capturas.
Commite os dois arquivos na fixture, produza o novo log com
`bash "$kit/bin/sdd-worker" review-suite "$directory" "$(git rev-parse HEAD)"`, confira o recibo
e zere a testemunha antes de rodar o Check com o novo `--suite-log`.

### F2 — Falso verde ao contar a prova que o sensor atualiza

A célula conta a asserção na saída mesclada de A e a linha `ready` no arquivo rastreado
`proof.txt`. O sensor A grava `stale` antes de imprimir a asserção. A suíte restaura a prova após o passo
e termina com `suite green`. O recibo vincula o log ao HEAD e ao produtor, e cada medição
começa com a árvore da fixture limpa.

- **Antes do conserto (`c350ab9a`).** Ao vivo, a célula devolveu `1 0`, rc agregado 1,
  `executed`, testemunha `a` e prova `stale`. Com o log, a célula leu `ready` e devolveu
  `1 1`, rc 0, `suite` e testemunha vazia. A projeção substituía a execução de A pelo trecho
  do log e a atualização de `proof.txt` era omitida.
- **Esperado.** Os dois caminhos devem executar A uma vez e ler a prova após a atualização.
  A célula deve devolver `1 0`, rc agregado 1, `executed`, testemunha `a` e prova `stale`.

Rode o bloco a partir da raiz do kit. O rc agregado 1 indica que o verificador rejeitou a
saída `1 0` em uma célula que exigia `1 1`.

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR SDD_TEST_JOBS
fixture=$(mktemp -d)
cd "$fixture"
git init -q -b main
test "$(git rev-parse --show-toplevel)" = "$fixture"
git config user.name Fixture
git config user.email fixture@example.invalid
git config core.hooksPath /dev/null
mission=20260101-f2
dir="docs/handoffs/$mission"
table="$dir/checkpoint.md"
mkdir -p .sdd tests "$dir"
printf '%s\n' '/.sdd/logs/' > .gitignore
cat > .sdd/config.sh <<'CFG'
PROJECT_NAME=fixture
DEFAULT_BRANCH=main
TEST_CMD='bash tests/run-all.sh'
JIRA_ENABLED=false
CFG
printf '# Missão de teste\n' > "$dir/00-missao.md"
printf 'ready\n' > proof.txt
cat > tests/check-a.sh <<'SH'
printf 'a\n' >> "$WITNESS"
printf 'stale\n' > proof.txt
printf '  ok    first\n'
SH
cat > tests/run-all.sh <<'SH'
set -e
ROOT=$PWD
run() {
  printf '\n\033[1m▸ %s\033[0m\n' "$1"
  shift
  bash "$@"
}
run "first" "$ROOT/tests/check-a.sh"
git restore -- proof.txt
printf '\n\033[32m\033[1msuite green\033[0m\n'
SH
cat > "$table" <<'MD'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Verifica a prova que A gravou | `o=$(bash tests/check-a.sh 2>&1); n=$(grep -c '^  ok    first$' <<< "$o"); m=$(grep -c '^ready$' proof.txt); echo "$n $m"` → `1 1` | done | abc1234 |
MD
git add -A
git commit -qm 'Cria a fixture com um sensor que atualiza a prova'
export WITNESS="$fixture/.sdd/logs/witness"
export SDD_STATE_DIR="$fixture/.sdd/logs/state"
note=$(bash "$kit/bin/sdd-worker" review-suite "$dir" "$(git rev-parse HEAD)")
log=$(sed -n 's/^  its output: //p' <<< "$note")
test "$(cat "$log.head")" = "$(git rev-parse HEAD) tests/run-all.sh"
test "$(cat "$WITNESS")" = a
for mode in live suite; do
  git restore -- proof.txt
  test -z "$(git status --porcelain --untracked-files=all --ignore-submodules=none)"
  : > "$WITNESS"
  args=()
  if [ "$mode" = suite ]; then args=(--suite-log "$log"); fi
  rc=0
  SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission" "${args[@]}" || rc=$?
  printf '%s: rc=%d testemunha=[%s] prova=[%s]\n' "$mode" "$rc" "$(cat "$WITNESS")" "$(cat proof.txt)"
done
BASH
```

**Reteste após R5 em `b49dbaee`.** O Check de F2 imprimiu `1`. O recibo do worker
conferiu com o HEAD da fixture e com `tests/run-all.sh`. Nos dois caminhos, o verificador
registrou `executed`, leu `1 0`, retornou rc agregado 1 e deixou `a` na testemunha e
`stale` em `proof.txt`. A comparação confirma o conserto de `7d058128`.

### Reteste de R5

**Reteste em `a3fc6fcd03c17a391f373d6f15369452c83e6f0e`.**

`bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha"` emitiu os recibos da
fixture. `SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"`
e o mesmo comando com `--suite-log "$log"` confirmaram os seguintes resultados.

| Jornada | Sem o log | Com o log |
|---|---|---|
| `prep-two`. Preparo antes de A e B | `1 0`, rc agregado 1, `executed`, testemunha `a b` | `1 0`, rc agregado 1, `executed`, testemunha `a b` |
| `clean-two`. A e B abrem a suíte serial | `1 1`, rc agregado 0, `executed`, testemunha `a b` | `1 1`, rc agregado 0, `suite`, testemunha vazia |

A testemunha durante a produção do log de `prep-two` foi `prepare a b`.
O bloco de reprodução de F3 também percorre esses dois cenários.

### F3 — Falso verde com uma captura após preparo da suíte

O cenário `prep-one` tem dois passos seriais. `prepare` muda o arquivo rastreado
`proof.txt` de `stale` para `ready`. B lê esse arquivo e só imprime a asserção
`  ok    second` diante de `ready`. A suíte restaura a prova após B. O Check
captura apenas B e espera contar uma asserção. O recibo produzido pelo worker
nomeia o HEAD limpo e `tests/run-all.sh`.

- **Observado em `b49dbaee`.** Ao vivo, B lê `stale`. A célula devolve `0`, com
  rc agregado 1, decisão `executed` e testemunha `b`. Com `--suite-log`, devolve
  `1`, rc agregado 0, decisão `suite` e testemunha vazia. [Saída original](/tmp/sdd-qa-l9a-r5.TPrZM6/replay.log)
- **Esperado após o fix.** No cenário `prep-one`, ambos os caminhos devem
  devolver `0`, rc agregado 1, `executed` e testemunha `b`. No controle `clean-one`,
  com B no início da suíte e prova `ready`, o log deve continuar dando `1`,
  rc agregado 0, `suite` e testemunha vazia.
- **Causa técnica em `b49dbaee`.** Em `red_suite`, a verificação do início da suíte só se
  aplicava quando `RED_ASKS` tem mais de uma captura. A fatia de B bastava para a
  projeção de uma captura, embora tenha sido produzida com um insumo diferente.

Execute o bloco na raiz do kit. Ele também repete R5 com A e B. As linhas
`sdd:check-evidence` mostram a contagem em `got` e a decisão em `decision`.
O `rc` na linha de cada percurso é o do verificador.

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR SDD_TEST_JOBS
fixture=$(mktemp -d)
printf 'fixture=%s\n' "$fixture"
cd "$fixture"
git init -q -b main
git config user.name Fixture
git config user.email fixture@example.invalid
git config core.hooksPath /dev/null
mission=20260101-qa-replay
dir="docs/handoffs/$mission"
table="$dir/checkpoint.md"
mkdir -p "$dir" tests .sdd
printf '%s\n' '/.sdd/logs/' > .gitignore
printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' \
  'TEST_CMD="bash tests/run-all.sh"' > .sdd/config.sh
printf '# Missão de teste\n' > "$dir/00-missao.md"
export WITNESS="$fixture/.sdd/logs/witness"
export SDD_STATE_DIR="$fixture/.sdd/logs/state"
cat > tests/prepare.sh <<'SH'
printf 'prepare\n' >> "$WITNESS"
printf 'ready\n' > proof.txt
SH
cat > tests/check-a.sh <<'SH'
printf 'a\n' >> "$WITNESS"
printf '  ok    first\n'
SH
cat > tests/check-b.sh <<'SH'
printf 'b\n' >> "$WITNESS"
if grep -qx ready proof.txt; then
  printf '  ok    second\n'
else
  printf '  ok    other\n'
fi
SH
a='a=$(bash tests/check-a.sh 2>&1)'
b='b=$(bash tests/check-b.sh 2>&1)'
count_a='x=$(grep -c "^  ok    first$" <<< "$a")'
count_b='grep -c "^  ok    second$" <<< "$b"'
for scenario in prep-two clean-two prep-one clean-one; do
  printf 'ready\n' > proof.txt
  if [[ "$scenario" == prep-* ]]; then printf 'stale\n' > proof.txt; fi
  {
    cat <<'SH'
set -euo pipefail
ROOT=$PWD
printf '%s\n' 'sdd:suite-order-v1 serial'
run() {
  printf '\n\033[1m▸ %s\033[0m\n' "$1"
  bash "$2"
}
SH
    if [[ "$scenario" == prep-* ]]; then
      printf '%s\n' 'run "prepare" "$ROOT/tests/prepare.sh"'
    fi
    if [[ "$scenario" == *-two ]]; then
      printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"'
    fi
    printf '%s\n' 'run "second" "$ROOT/tests/check-b.sh"' \
      'git restore -- proof.txt' 'printf "\n\033[32m\033[1msuite green\033[0m\n"'
  } > tests/run-all.sh

  cell="$b; $count_b"
  expected=1
  if [[ "$scenario" == *-two ]]; then
    cell="$a; $b; $count_a; y=\$($count_b); echo \"\$x \$y\""
    expected='1 1'
  fi
  {
    printf '%s\n' '| ID | Incremento | Check (comando → esperado) | Status | Commit |' \
      '|---|---|---|---|---|'
    printf '| I1 | Consulta as provas | `%s` → `%s` | done | abc1234 |\n' "$cell" "$expected"
  } > "$table"
  git add -A
  git commit -qm "Prepara o cenário $scenario"
  sha=$(git rev-parse HEAD)
  mkdir -p .sdd/logs
  : > "$WITNESS"
  test -z "$(git status --porcelain --untracked-files=all --ignore-submodules=none)"
  note=$(bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha")
  log=$(sed -n 's/^  its output: //p' <<< "$note")
  test -n "$log"
  test "$(cat "$log.head")" = "$sha tests/run-all.sh"
  test -z "$(git status --porcelain --untracked-files=all --ignore-submodules=none)"
  printf '%s: log=%s recibo=%s prova=%s suíte=[%s]\n' \
    "$scenario" "$log" "$(cat "$log.head")" "$(cat proof.txt)" "$(xargs < "$WITNESS")"
  for mode in live suite; do
    : > "$WITNESS"
    args=()
    if [ "$mode" = suite ]; then args=(--suite-log "$log"); fi
    rc=0
    SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" \
      --green "$table" --review "$mission" "${args[@]}" || rc=$?
    printf '%s/%s: rc=%d testemunha=[%s]\n' "$scenario" "$mode" "$rc" "$(xargs < "$WITNESS")"
  done
done
BASH
```

**Reteste em `a3fc6fcd03c17a391f373d6f15369452c83e6f0e`, após `523baa6e`.**
O worker produziu recibos com o SHA e o produtor de cada fixture. A suíte de
`prep-one` deixou a testemunha `prepare b` e restaurou `proof.txt` para
`stale` antes da comparação.

| Jornada | Sem o log | Com o log |
|---|---|---|
| `prep-one`. Preparo antes de B | `0`, rc agregado 1, `executed`, testemunha `b` | `0`, rc agregado 1, `executed`, testemunha `b` |
| `clean-one`. B abre a suíte serial | `1`, rc agregado 0, `executed`, testemunha `b` | `1`, rc agregado 0, `suite`, testemunha vazia |

O verificador rejeitou o falso verde de `prep-one` e preservou o reúso do
controle. O Check de F3 imprimiu `1` e o reteste de R5 confirmou os dois
cenários com duas capturas. [Saída da jornada](/tmp/sdd-qa-l9a-close.ZU5Cffwr/replay.log)

## Boot da próxima fase

Leia a missão, o plano e o checkpoint. Parta do achado de R5 na r3 e confira o
delta de `523baa6e`, que estende a regra de início da suíte serial à captura
única. A jornada F3 documenta o falso verde original e o reteste da QA.
[Rodada r3](40-review-r3.md) · [Reprodução F3](#f3--falso-verde-com-uma-captura-após-preparo-da-suíte)

Para refazer a prova focada, rode `bash tests/check-checkpoint.sh` e execute o
bloco F3 na raiz do kit. Confira `executed` e rc agregado 1 após o preparo e
`suite` e rc 0 no controle com recibo. Use a evidência da suíte de abertura
para o SHA deste handoff. A régua da REVIEW exige A em Code Quality (Zen),
Error Handling e Test Coverage.

## Pendências / Decisions for a Human

- Zero decisões novas no reteste. As decisões delegadas seguem para aceite no PR. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- A abertura forneceu a saída verde da suíte sem arquivo `.head`. A jornada de
  reúso usou recibos genuínos produzidos pelo worker nas fixtures.
- O primeiro passo da suíte do kit é a checagem de sintaxe do runner. Os Checks
  que capturam sensores posteriores rodam ao vivo sob a regra verificada em F3.
  [Handoff de EXEC](20-handoff-exec.md#riscos-e-não-feitos)
- As rodadas anteriores registraram 8 min 42,19 s com log na primeira QA e 7 min
  33,49 s sem log na r1, em árvores diferentes. Este reteste usou checkpoints
  isolados para F3 e R5.
- A medida de campo depende da primeira missão sobre o kit mergeado. [Métrica](00-missao.md#métrica)

## Achados fora de escopo

- Zero achados fora de escopo confirmados neste reteste.
