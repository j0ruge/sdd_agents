---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2abfb-8e89-7f52-80e8-efcb00d17774
data: 2026-12-25 04:00
gate: 'Em 4c1f42dba6260604084b9edb54f035b30d9b1faa, bash tests/run-all.sh no gate EXEC terminou com suite green, 23 passos e 1.081 âncoras válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-034737-AibY23.log. Na fixture, "$kit/bin/sdd" status --no-gates x rejeitou o teto 0 no arquivo e ignorou a chave no ambiente. python3 -B bin/sdd-plan-readback.py check "$copia" aceitou a nova linha F e recusou a edição do Check. "$kit/bin/sdd" boot "$mission" REVIEW imprimiu o aviso e gravou o recibo com HEAD e produtor. bash tests/check-checkpoint.sh retornou rc 0. As contagens deram F1=1, R1=1, R2=1 1 e F2=1. Na fixture F2, bash "$kit/bin/sdd-worker" review-suite "$dir" "$(git rev-parse HEAD)" produziu o log do mesmo HEAD. SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission", com e sem --suite-log "$log", deu 1 0, rc agregado 1, executed, testemunha a e prova stale. O controle integral de F1 com --suite-log deu 1 1, rc 0, suite e testemunha vazia.'
qa_tested_head: 4c1f42dba6260604084b9edb54f035b30d9b1faa
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas. Os dois achados da QA viraram os consertos F1 e F2.
O Check de F2 imprimiu `1` e a célula reprovou como esperado com e sem o log.
O controle integral de F1 continuou respondendo pelo log. Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Commit avaliado** `4c1f42dba6260604084b9edb54f035b30d9b1faa`, `docs(missao): registra a conclusão de F2`.
- A árvore de trabalho estava limpa durante os retestes.
- **Suíte** `bash tests/run-all.sh` do gate EXEC terminou com `suite green`, 23 passos e 1.081 âncoras de mutação válidas. [Log do gate](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-034737-AibY23.log)
- **E2E** `E2E_CMD` está vazio e `APP_URL` está ausente. As jornadas foram percorridas no terminal.

## O que foi feito

1. **Teto do Codex (`d97fe224`).** Num Git temporário, `"$kit/bin/sdd" status --no-gates x`
   retornou rc 1 e `CODEX_MAX_TURN_SECONDS must be between 1 and 14400` com valor `0` no arquivo.
   Com a chave ausente no arquivo, o valor `0` no ambiente e o controle retornaram rc 1 e a mesma
   mensagem `PROJECT_NAME is empty`.
2. **Recibo do plano (`d97fe224`).** `python3 -B bin/sdd-plan-readback.py check "$copia"`
   retornou rc 0 para a cópia original, para uma linha em branco seguida de `F98` ao fim do
   checkpoint e para `F98` após a linha em branco existente antes do título seguinte.
   Alterar o valor esperado de I1 retornou rc 1 com `the receipt does not attest to this version of the plan`.
3. **Aviso e recibo no boot (`85e840c1`, `c9ffc12c`).** `"$kit/bin/sdd" boot "$mission" REVIEW`
   imprimiu o aviso e o caminho do log verde na fixture de F1. O recibo continha
   `<HEAD da fixture> tests/run-all.sh` e a suíte parcial deixou `a` na testemunha.
4. **Reúso dos Checks (`5f0bd15b`, `c9ffc12c`, `7ec3d723`, `7d058128`).**
   `bash tests/check-checkpoint.sh` devolveu rc 0. As contagens ancoradas do checkpoint
   deram F1 `1`, R1 `1`, R2 `1 1` e F2 `1`. Os percursos de F1 e F2 abaixo confirmaram a
   decisão registrada, a saída da célula e os efeitos observáveis.

Na QA sobre `d40a56d21e2fbb4ae2d5efc07d3a78c61c09a985`, o reteste de R1 com o produtor incompatível
deu `0`, rc 1, `executed` e testemunha `a`. Em R2, o caso de ordem e o de fallback deram
`1 0`, rc 1 e `executed`, com testemunhas `a` e `a fim`. O caminho indireto com cobertura parcial
deu `1 1`, rc 0, `executed` e testemunha `a b`. Os resultados foram iguais com e sem log.
Os Checks de R1 e R2 também passaram no SHA deste fechamento.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Nove incrementos em `done`, incluindo F2 em `7d058128`. |
| [Sensor de regressão](../../../tests/check-checkpoint.sh) | Asserção ancorada de F2 e controles de F1, R1 e R2. |
| [F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) | Reprodução da cobertura parcial e reteste com cobertura parcial e integral. |
| [F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) | Reprodução do falso verde e reteste com o log genuíno e ao vivo. |

F1 e F2 usam as reproduções deste handoff como registro dos achados.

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

**Reteste no SHA deste fechamento.** O boot executou apenas A. Sem log e com o log parcial,
a célula imprimiu `1 1`, retornou rc 0, registrou `executed` e deixou a testemunha `a b`.
O controle integral imprimiu `1 1`, retornou rc 0, registrou `suite` e deixou a testemunha vazia.

Para repetir o controle integral, na fixture mova `x=…` para depois de `b=…` na célula e
acrescente `run "second" "$ROOT/tests/check-b.sh"` após o primeiro passo em `tests/run-all.sh`.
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

**Reteste no SHA deste fechamento.** O Check de F2 imprimiu `1`. O recibo do worker
conferiu com o HEAD da fixture e com `tests/run-all.sh`. Nos dois caminhos, o verificador
registrou `executed`, leu `1 0`, retornou rc agregado 1 e deixou `a` na testemunha e
`stale` em `proof.txt`. A comparação confirma o conserto de `7d058128`.

## Boot da próxima fase

Leia o [checkpoint](checkpoint.md), o [reteste de F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza)
e a [rodada r1](40-review-r1.md). Comece pelo diff de `7d058128` em `tests/check-checkpoint.sh`.
Compare a contagem em arquivo, que precisa ler a prova atualizada ao vivo, com o controle integral
de F1, que conta apenas linhas da saída dos sensores. Para repetir os dois percursos, use as
fixtures deste handoff. A `REVIEW` recebe a evidência de sua própria árvore pelo gate.

## Pendências / Decisions for a Human

- Nenhuma decisão nova nas jornadas. As decisões delegadas para aceite no PR estão na missão.
  [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- O log do gate de abertura sustenta a evidência da suíte no SHA avaliado. O recibo para medir
  a decisão de reúso veio das suítes das fixtures, pois o log de abertura chegou sem `.head`.
- Os tempos históricos de 8 min 42,19 s com log na primeira QA e 7 min 33,49 s sem log na r1
  medem árvores diferentes. A comparação de campo cabe à primeira missão sobre o kit mergeado.
  [Métrica](00-missao.md#métrica)

## Achados fora de escopo

- Nenhum achado fora de escopo confirmado.
