---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2acd3-e166-79f3-b2ac-ae63f131d40b
data: 2026-12-25 07:56
gate: 'Em f8c38fa9ca870e857e1a9a885917e93f3b48cc7b, tests/run-all.sh do gate EXEC deu rc 0, suite green, 23 passos e 1.081 âncoras válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-074405-161VGS.log. bash tests/check-checkpoint.sh deu rc 0, com F1, F2, R5, F3, R6 e R7 igual a 1 cada em /tmp/sdd-qa-l9a-r7.WL9XpipD/check-checkpoint.log. Nos blocos de F3, R6/R7 e F4, bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha" emitiu recibos genuínos para SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission", repetido com --suite-log "$log". R5 e F3 executaram ao vivo após preparo, com rc 1, e reutilizaram o log no controle, com rc 0. R7 reutilizou a suíte serial depois das duas verificações de sintaxe. No caso paralelo, executou o sensor. O preparo em auxiliar auditado fez a execução ao vivo devolver 0, rc 1. F4 reproduziu dois falsos verdes, com 1, rc 0 e suite, frente a 0, rc 1 e executed ao vivo. Os controles de F4 reutilizaram a saída genuína do sensor. Saídas em /tmp/sdd-qa-l9a-r7.WL9XpipD/f3.log, /tmp/sdd-qa-l9a-r7.WL9XpipD/r7.log e /tmp/sdd-qa-l9a-r7.WL9XpipD/f4.log.'
qa_tested_head: f8c38fa9ca870e857e1a9a885917e93f3b48cc7b
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A jornada de terminal da REVIEW foi percorrida 22 vezes, comparando execução ao vivo e leitura do log.
A suíte de abertura e os retestes de R5, F3, R6 e R7 passaram.
Um novo falso verde virou F4, pendente para o EXEC. F1, F2 e F3 já têm conserto.
Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Commit avaliado** `f8c38fa9ca870e857e1a9a885917e93f3b48cc7b`, `docs(missao): registra a prova e o encerramento do R7`.
- **Árvore de trabalho** limpa durante os retestes.
- **Suíte** `tests/run-all.sh` do gate EXEC deu rc 0, `suite green`, 23 passos e 1.081 âncoras de mutação válidas no commit avaliado. [Log da abertura](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-074405-161VGS.log)
- **E2E** com `E2E_CMD` vazio e `APP_URL` ausente, o percurso foi por linha de comando.

## O que foi feito

- `523baa6e` e `36ce44fe` — F3 e R5 passaram em oito percursos com uma e duas capturas.
  Ajustei o prólogo da fixture no bloco F3 à forma literal aceita pelo leitor atual. [Saída](/tmp/sdd-qa-l9a-r7.WL9XpipD/f3.log)
- `f4875715` e `5b8fe362` — R6 e R7 passaram em seis percursos com o despachante
  do kit, os auxiliares reais e sensores substituídos na fixture. [Saída](/tmp/sdd-qa-l9a-r7.WL9XpipD/r7.log)
- `f8c38fa9` — `bash tests/check-checkpoint.sh` deu rc 0. As contagens ancoradas
  de F1, F2, R5, F3, R6 e R7 deram `1` cada. A suíte de abertura também contém
  os resultados dos demais sensores. [Saída](/tmp/sdd-qa-l9a-r7.WL9XpipD/check-checkpoint.log)
- `f8c38fa9` — F4 reproduziu dois falsos verdes na mesma jornada.
  Os dois controles com a asserção dentro do sensor passaram. [Saída](/tmp/sdd-qa-l9a-r7.WL9XpipD/f4.log)
- `d92bc24a` — A QA anterior conferiu o teto do Codex, o recibo do plano e o boot da
  REVIEW na fixture. F1 a F3 preservam suas reproduções e os retestes anteriores.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Quinze incrementos em `done` e F4 em `pending`. |
| [Sensor de regressão](../../../tests/check-checkpoint.sh) | Checks dos consertos concluídos, com os controles do produtor serial e paralelo. |
| [F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) e [F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) | Reproduções e retestes offline anteriores. |
| [R5](#reteste-de-r5) e [F3](#f3--falso-verde-com-uma-captura-após-preparo-da-suíte) | Reproduções e retestes com uma e duas capturas. |
| [R6 e R7](#reteste-de-r6-e-r7) | Reteste do despachante auditado e dos caminhos de execução ao vivo. |
| [F4](#f4--falso-verde-ao-contar-saída-do-produtor-depois-do-sensor) | Reprodução entregue ao EXEC, com dois casos vermelhos e dois controles. |

F1 a F4 usam as entradas deste handoff como registro dos achados.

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
ROOT="$PWD"
echo "sdd:suite-order-v1 serial"
run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }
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

**Revalidação após R7 em `f8c38fa9ca870e857e1a9a885917e93f3b48cc7b`.** Os quatro cenários mantiveram os
resultados das tabelas de R5 e F3, com e sem recibo. O sensor de regressão
imprimiu uma asserção ancorada para cada conserto. [Saída](/tmp/sdd-qa-l9a-r7.WL9XpipD/f3.log)

### Reteste de R6 e R7

Em `f8c38fa9ca870e857e1a9a885917e93f3b48cc7b`, copiei `tests/run-all.sh`, `tests/pool.sh` e
`tests/isolate-git.sh` para um Git temporário. A célula capturou
`bash tests/check-checkpoint.sh 2>&1` e esperou contar `1` asserção.
O sensor da fixture registrou cada chamada e só imprimiu a asserção quando
`proof.txt` continha `ready`. Produzi cada log com
`SDD_TEST_JOBS="$jobs" bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha"`,
conferi o recibo e repeti
`SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"`
com e sem `--suite-log "$log"`.

| Cenário | Sem o log | Com o log |
|---|---|---|
| Suíte serial com as duas checagens de sintaxe e prova `ready` | `1`, rc 0, `executed`, testemunha `checkpoint` | `1`, rc 0, `suite`, testemunha vazia |
| Suíte paralela com prova `ready` | `1`, rc 0, `executed`, testemunha `checkpoint` | `1`, rc 0, `executed`, testemunha `checkpoint` |
| Suíte serial com preparo em `isolate-git.sh` e prova restaurada para `stale` | `0`, rc 1, `executed`, testemunha `checkpoint` | `0`, rc 1, `executed`, testemunha `checkpoint` |

O selftest também conferiu o preparo fora dos passos declarados, a alteração nos
outros dois arquivos auditados e os cabeçalhos de sintaxe ausente, duplicado ou
extra. [Percursos](/tmp/sdd-qa-l9a-r7.WL9XpipD/r7.log) · [Selftest](/tmp/sdd-qa-l9a-r7.WL9XpipD/check-checkpoint.log)

### F4 — Falso verde ao contar saída do produtor depois do sensor

O produtor serial roda A e, ao voltar de A, confere seu próprio insumo e imprime
`  ok    ready`. A célula espera essa linha na saída de A. Isso ocorre tanto no
epílogo quanto entre A e o cabeçalho de outro sensor. Nos controles, a linha sai de A.

A classe em comum com F2, R5, F3 e R6 é uma diferença entre o que a suíte mede e
o que a célula lê ao vivo. Aqui o estado que faltava era a origem da saída **após**
o sensor. Em `suite_ranges`, o comando de produtor fora da forma reconhecida
torna os passos seguintes inelegíveis, mas o trecho de A já foi aceito. Ele só
fecha no próximo cabeçalho ou em `suite green` e absorve a linha do produtor.

| Entrada | Sem log em `f8c38fa9` | Com o log em `f8c38fa9` | Esperado com o log |
|---|---|---|---|
| `produtor-final` e `produtor-entre` | `0`, rc 1, `executed`, testemunha `a` | `1`, rc 0, `suite`, testemunha vazia | `0`, rc 1, `executed`, testemunha `a` |
| `sensor-final` e `sensor-entre` | `1`, rc 0, `executed`, testemunha `a` | `1`, rc 0, `suite`, testemunha vazia | `1`, rc 0, `suite`, testemunha vazia |

Rode o bloco na raiz do kit. Ele usa o recibo criado pelo worker e mantém a
árvore da fixture limpa. Confira os campos `got` e `decision` no registro,
o rc agregado e a testemunha. [Saída original](/tmp/sdd-qa-l9a-r7.WL9XpipD/f4.log)

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
fixture=$(mktemp -d)
cd "$fixture"
git init -q -b main
git config user.name Fixture
git config user.email fixture@example.invalid
git config core.hooksPath /dev/null
mission=20260101-qa-trailer
dir="docs/handoffs/$mission"
table="$dir/checkpoint.md"
mkdir -p "$dir" tests .sdd/logs
printf '%s\n' '/.sdd/logs/' > .gitignore
printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' \
  'TEST_CMD="bash tests/run-all.sh"' > .sdd/config.sh
printf '# Missão de teste\n' > "$dir/00-missao.md"
printf 'ready\n' > producer-input.txt
export SDD_STATE_DIR="$fixture/.sdd/logs/state"
cat > "$table" <<'MD'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Conta a validação do sensor | `o=$(bash tests/check-a.sh 2>&1); grep -c '^  ok    ready$' <<< "$o"` → `1` | done | abc1234 |
MD
printf '%s\n' ':' > tests/check-b.sh
for scenario in produtor-final produtor-entre sensor-final sensor-entre; do
  cat > tests/check-a.sh <<'SH'
echo a >> .sdd/logs/witness
echo '  info  o sensor rodou'
SH
  cat > tests/run-all.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$PWD"
echo "sdd:suite-order-v1 serial"
run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }
run "first" "$ROOT/tests/check-a.sh"
SH
  if [[ "$scenario" == produtor-* ]]; then
    printf '%s\n' 'test "$(cat producer-input.txt)" = ready' \
      'echo "  ok    ready"' >> tests/run-all.sh
  else
    printf '%s\n' 'echo "  ok    ready"' >> tests/check-a.sh
  fi
  if [[ "$scenario" == *-entre ]]; then
    printf '%s\n' 'run "second" "$ROOT/tests/check-b.sh"' >> tests/run-all.sh
  fi
  printf '%s\n' 'printf "\n\033[32m\033[1msuite green\033[0m\n"' >> tests/run-all.sh
  git add -A
  git commit -qm "Prepara o cenário $scenario"
  sha=$(git rev-parse HEAD)
  : > .sdd/logs/witness
  note=$(bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha")
  log=$(sed -n 's/^  its output: //p' <<< "$note")
  test "$(cat "$log.head")" = "$sha tests/run-all.sh"
  test "$(cat .sdd/logs/witness)" = a
  test -z "$(git status --porcelain --untracked-files=all --ignore-submodules=none)"
  printf '%s: recibo=[%s] log=%s\n' "$scenario" "$(cat "$log.head")" "$log"
  for mode in live suite; do
    : > .sdd/logs/witness
    args=()
    if [[ "$mode" == suite ]]; then args=(--suite-log "$log"); fi
    rc=0
    SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" \
      --green "$table" --review "$mission" "${args[@]}" || rc=$?
    printf '%s/%s: rc=%d testemunha=[%s]\n' "$scenario" "$mode" "$rc" "$(cat .sdd/logs/witness)"
  done
done
BASH
```

O comando `bash tests/check-checkpoint.sh --red docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --only F4`
confirmou que a célula nova imprime `0` e espera `1` no código avaliado.
[Check vermelho](/tmp/sdd-qa-l9a-r7.WL9XpipD/f4-check-red.log)

Para concluir F4, o EXEC deve registrar a regressão em
`bash tests/check-checkpoint.sh`, vê-la vermelha antes da correção e repetir
esta jornada com as quatro entradas. Os casos com saída do produtor precisam
executar A ao vivo. Os controles precisam manter o reúso. O reteste da QA
fica pendente.

## Boot da próxima fase

O checkpoint encaminha F4 ao EXEC. Rode primeiro o bloco de F4 para comparar
a origem da asserção com e sem log. Preserve os controles do produtor auditado
de R7 e os de R6/F3. Quando F4 voltar em `done`, o reteste de QA deve repetir
o bloco e confirmar que o Check de regressão imprime `1`.
[Checkpoint](checkpoint.md) · [Reprodução de F4](#f4--falso-verde-ao-contar-saída-do-produtor-depois-do-sensor)

Para a próxima REVIEW, o delta de `f4875715` e `5b8fe362` está
validado na jornada. Use o handoff mais novo após F4 para o veredito de QA e
o aviso da suíte de abertura do SHA avaliado. [Handoff de EXEC](20-handoff-exec.md)

## Pendências / Decisions for a Human

- Zero decisões novas na QA. As decisões delegadas seguem para o aceite no PR. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- O log de abertura fornece a prova da suíte para o commit avaliado. Ele veio sem
  `.head` e sem marcador de execução serial. Os recibos válidos da jornada
  foram produzidos pelo worker nas fixtures. [Log da abertura](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-074405-161VGS.log)
- O reteste usa sensores substituídos na fixture para distinguir execução de reúso.
  A medida de campo depende da primeira missão sobre o kit mergeado. [Métrica](00-missao.md#métrica)

## Achados fora de escopo

- Zero achados fora de escopo confirmados neste fechamento.
