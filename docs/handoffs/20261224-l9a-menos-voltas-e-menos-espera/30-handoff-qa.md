---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ac3d-7148-7663-99bc-0704bff9a59e
data: 2026-12-25 05:13
gate: 'Em 8a1a922844c9b4234de2a531bc6b2dc0ba16be3c, bash tests/run-all.sh no gate EXEC terminou com suite green, 23 passos e 1081 âncoras válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-045932-jLMyNU.log. Em repositórios temporários, "$kit/bin/sdd" status --no-gates x rejeitou teto 0 no arquivo e ignorou a chave só no ambiente. python3 -B bin/sdd-plan-readback.py check "$copia" aceitou a linha de fix em duas posições e recusou a edição de um Check. "$kit/bin/sdd" boot "$mission" REVIEW imprimiu o aviso e gravou o recibo da suíte parcial. bash tests/check-checkpoint.sh terminou com rc 0 e as contagens deram F1=1, R1=1, R2=1 1, F2=1, R3=1 e R4=1. bash "$kit/bin/sdd-worker" review-suite "$dir" "$(git rev-parse HEAD)" produziu os recibos das demais suítes de teste. SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission", com e sem --suite-log "$log", confirmou F1 e F2 e preservou a ordem no R3. Com SDD_TEST_JOBS=2, o mesmo Check confirmou no R4 duas células divergentes com 0, decisão executed, rc agregado 1 e só uma chamada a A com e sem o log. A terceira célula manteve suite com o log.'
qa_tested_head: 8a1a922844c9b4234de2a531bc6b2dc0ba16be3c
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal revalidadas após R4. Os dois achados da QA seguem corrigidos em F1 e F2.
R3 preservou a ordem dos sensores e R4 voltou a fazer uma única chamada ao sensor partilhado com dois slots.
Os onze Checks devolveram os valores esperados. Zero achados novos, specs de navegador ou decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Commit avaliado** `8a1a922844c9b4234de2a531bc6b2dc0ba16be3c`, `docs(missao): registra o encerramento do R4`.
- A árvore de trabalho estava limpa durante os retestes.
- **Suíte** `bash tests/run-all.sh` do gate EXEC terminou com `suite green`, 23 passos e 1.081 âncoras de mutação válidas. [Log do gate](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-045932-jLMyNU.log)
- **E2E** `E2E_CMD` está vazio e `APP_URL` está ausente. As jornadas foram percorridas no terminal.

## O que foi feito

1. **Teto do Codex (`d97fe224`).** Num Git temporário, `"$kit/bin/sdd" status --no-gates x`
   retornou rc 1 e `CODEX_MAX_TURN_SECONDS must be between 1 and 14400` ao ler `0` do arquivo.
   Com o arquivo vazio, `CODEX_MAX_TURN_SECONDS=0` no ambiente e o controle sem a variável
   retornaram rc 1 e a mesma mensagem `PROJECT_NAME is empty`.
2. **Recibo do plano (`d97fe224`).** `python3 -B bin/sdd-plan-readback.py check "$copia"`
   retornou rc 0 para a cópia original, para uma linha em branco seguida de `F98` ao fim do
   checkpoint e para `F98` antes do título seguinte, após a linha em branco existente.
   A edição do valor esperado de I1 retornou rc 1 com `the receipt does not attest to this version of the plan`.
3. **Aviso e recibo no boot (`85e840c1`, `c9ffc12c`).** `"$kit/bin/sdd" boot "$mission" REVIEW`
   imprimiu o aviso e o caminho do log verde na fixture de F1. O recibo continha o HEAD limpo
   da fixture e o produtor `tests/run-all.sh`. Apenas A rodou na suíte parcial.
4. **Leitura do log e execução ao vivo (`5f0bd15b`, `c9ffc12c`, `7ec3d723`, `7d058128`, `15f4f006`, `60398543`).**
   `bash tests/check-checkpoint.sh` retornou rc 0. As contagens ancoradas deram F1 `1`,
   R1 `1`, R2 `1 1`, F2 `1`, R3 `1` e R4 `1`. Os percursos de F1, F2, R3 e R4
   confrontaram a saída da célula, a decisão registrada e a testemunha de execução.

`bash tests/check-checkpoint.sh --check docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`
validou as onze linhas e suas âncoras. Aplicando as contagens de I1 a I5 às saídas dos respectivos
passos do gate e aos arquivos versionados, os valores foram I1 `1 1 1 1 1`, I2 `1 1 1`,
I3 `1 1 1 1 1`, I4 `1 1 1 1 1` e I5 `1 1 1`.
As contagens de F1, F2 e R1 a R4 vieram da execução avulsa do sensor.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Onze incrementos em `done`, com R3 em `15f4f006` e R4 em `60398543`. |
| [Sensor de regressão](../../../tests/check-checkpoint.sh) | Asserções de F1, F2, R1 a R4 e fixtures dos percursos. |
| [F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) | Reprodução da cobertura parcial e reteste com cobertura parcial e integral. |
| [F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) | Reprodução do falso verde e reteste com o log genuíno e ao vivo. |
| [R3 e R4](#retestes-de-r3-e-r4) | Resultados das comparações de ordem e partilha com e sem o log. |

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

**Reteste no SHA deste fechamento.** O Check de F2 imprimiu `1`. O recibo do worker
conferiu com o HEAD da fixture e com `tests/run-all.sh`. Nos dois caminhos, o verificador
registrou `executed`, leu `1 0`, retornou rc agregado 1 e deixou `a` na testemunha e
`stale` em `proof.txt`. A comparação confirma o conserto de `7d058128`.

### Retestes de R3 e R4

Os dois percursos usaram recibos reais de `bash "$kit/bin/sdd-worker" review-suite "$dir" "$(git rev-parse HEAD)"`.
O comando verificado foi `SDD_TEST_JOBS=<slots> bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"`,
também com `--suite-log "$log"`. A testemunha registra as chamadas ao vivo após a produção do log.

| Caso | Slots | Sem o log | Com o log |
|---|---:|---|---|
| R3. Check A→B sobre suíte B→A, ou sobre A→reset→B | 1 | `1 0`, rc 1, `executed`, testemunha `a b` | `1 0`, rc 1, `executed`, testemunha `a b` |
| R3. Check B→A e suíte serial B→A em passos adjacentes | 1 | `1 1`, rc 0, `executed`, testemunha `b a` | `1 1`, rc 0, `suite`, testemunha vazia |
| R4. Duas células esperam rótulos ausentes e uma terceira espera a contagem zero de A | 2 | `0` nas três, rc agregado 1, todas `executed`, testemunha `a` | `0` nas três, rc agregado 1, duas `executed` e terceira `suite`, testemunha `a` |
| R4. As mesmas três células, com execução serial explícita | 1 | — | `0` nas três, rc agregado 1, duas `executed` e terceira `suite`, testemunha `a a` |

Em R3, A escreve `stale` e B só imprime a linha esperada se ler `ready`. O passo
intermediário da suíte restaura `ready`. O sensor de regressão também cobre o log
de passos cuja saída foi impressa posteriormente na ordem declarada.
Em R4, A imprime apenas `  ok    first` e as duas células divergentes contam `absent` e
`other`, ambas com esperado `1`. O rc agregado 1 confirma a rejeição das células divergentes.

As fixtures permanentes estão em `suite_sensor_order_fixture` e
`suite_projection_sharing_fixture` no sensor de checkpoint. A execução avulsa do sensor
e as medições desta sessão estão em `/tmp/sdd-qa-l9a.Orzk9Q/`.

## Boot da próxima fase

Leia o [checkpoint](checkpoint.md) e a [rodada r2](40-review-r2.md). Comece pelos diffs
de `15f4f006` e `60398543` em `tests/check-checkpoint.sh` e pelo [reteste](#retestes-de-r3-e-r4).
Para repetir as asserções de ordem e de partilha, rode `bash tests/check-checkpoint.sh` e confira
as linhas `suite replay preserves sensor order with dependent captures` e
`suite projection mismatches share a live sensor run`. O gate da REVIEW fornece a prova da
suíte para a árvore que a próxima sessão receber.

## Pendências / Decisions for a Human

- Nenhuma decisão nova nas jornadas. As decisões delegadas para aceite no PR estão na missão.
  [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- O log de abertura veio sem `.head`. Ele sustenta a evidência de suíte no SHA avaliado.
  As decisões de reúso foram verificadas com recibos que o próprio kit produziu nas fixtures.
- As contagens de I1 a I5 usaram a saída do gate. Os percursos com `--green` usaram
  checkpoints isolados para observar a decisão e as chamadas aos sensores.
- A primeira QA mediu 8 min 42,19 s com log e a r1 mediu 7 min 33,49 s sem log, em árvores
  diferentes. A comparação de campo depende da primeira missão sobre o kit mergeado.
  [Métrica](00-missao.md#métrica)

## Achados fora de escopo

- Nenhum achado fora de escopo confirmado.
