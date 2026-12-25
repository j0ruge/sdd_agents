---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2abd9-7db6-7322-9b34-5e4a90b319ae
data: 2026-12-25 03:25
gate: 'Em d40a56d21e2fbb4ae2d5efc07d3a78c61c09a985, bash tests/run-all.sh no gate EXEC terminou com suite green, 23 passos e 1.081 âncoras em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-031023-ADrE5t.log. Na fixture, "$kit/bin/sdd" status --no-gates x rejeitou o teto 0 no arquivo e ignorou a chave no ambiente. python3 -B bin/sdd-plan-readback.py check "$copia" aceitou a nova linha F e recusou a edição do Check. "$kit/bin/sdd" boot "$mission" REVIEW imprimiu o aviso e gravou o recibo com HEAD e produtor. bash tests/check-checkpoint.sh retornou rc 0. As contagens deram F1=1, R1=1 e R2=1 1. Os retestes com bash "$kit/bin/sdd-worker" review-suite "$dir" "$head" e SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission" com e sem --suite-log "$log" preservaram os resultados de F1, R1 e R2. F2 retornou 1 0/rc 1 ao vivo e 1 1/rc 0 com o log. O checkpoint encaminha o conserto ao EXEC.'
qa_tested_head: d40a56d21e2fbb4ae2d5efc07d3a78c61c09a985
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas. Os retestes de F1, R1 e R2 passaram.
Um novo falso verde virou F2, pendente para o EXEC. O reúso omite a atualização da prova pelo sensor.
Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `d40a56d21e2fbb4ae2d5efc07d3a78c61c09a985`, `docs(missao): registra a conclusão do R2`.
- A árvore de trabalho estava limpa durante as medições.
- **Suíte** `bash tests/run-all.sh` do gate EXEC terminou com `suite green`, 23 passos e 1.081 âncoras de mutação válidas. [Log do gate](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-031023-ADrE5t.log)
- **E2E** `E2E_CMD` está vazio e `APP_URL` está ausente. A QA percorreu as jornadas pelo terminal.

## O que foi feito

1. **Teto do Codex (`d97fe224`).** Num Git temporário, `"$kit/bin/sdd" status --no-gates x` retornou rc 1 e `CODEX_MAX_TURN_SECONDS must be between 1 and 14400` com valor `0` no arquivo. Com a chave ausente no arquivo, o valor `0` no ambiente e o controle retornaram rc 1 e a mesma mensagem `PROJECT_NAME is empty`.
2. **Recibo do plano (`d97fe224`).** `python3 -B bin/sdd-plan-readback.py check "$copia"` retornou rc 0 para a cópia da missão e para a mesma cópia com uma linha em branco e uma linha `F98` ao fim do checkpoint. Alterar o valor esperado de uma célula de Check retornou rc 1 com `the receipt does not attest to this version of the plan`.
3. **Aviso e recibo no boot (`85e840c1`, `c9ffc12c`).** `"$kit/bin/sdd" boot "$mission" REVIEW` imprimiu o aviso com SHA e caminho do log verde na fixture do F1. O recibo conferiu com `<HEAD da fixture> tests/run-all.sh`. A suíte de um sensor deixou `a` na testemunha.
4. **Reúso dos Checks (`5f0bd15b`, `c9ffc12c`, `7ec3d723`).** `bash tests/check-checkpoint.sh` retornou rc 0. As contagens ancoradas do checkpoint deram F1 `1`, R1 `1` e R2 `1 1`. `bash "$kit/bin/sdd-worker" review-suite "$dir" "$head"` produziu logs genuínos, e `SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"` repetiu as células sem log e com `--suite-log "$log"`. O quadro registra os resultados.

| Entrada | Sem log | Com o log do mesmo HEAD |
|---|---|---|
| F1, caminho literal e cobertura parcial | `1 1`, rc 0, `executed`, testemunha `a b` | Mesmo resultado |
| R1, suíte de `bash tests/ci.sh` com cabeçalho de A e execução de B | `0`, rc 1, `executed`, testemunha `a` | Mesmo resultado. O recibo traz só o SHA. |
| R2, linha anterior muda o estado | `1 0`, rc 1, `executed`, testemunha `a` | Mesmo resultado |
| R2, fallback com efeito na célula | `1 0`, rc 1, `executed`, testemunha `a fim` | Mesmo resultado |
| R2, caminho indireto com cobertura parcial | `1 1`, rc 0, `executed`, testemunha `a b` | Mesmo resultado |
| Controle integral, dois sensores contíguos com contagens da saída | — | `1 1`, rc 0, `suite`, testemunha vazia |
| F2, contagem de arquivo atualizado pelo próprio sensor | `1 0`, rc 1, `executed`, testemunha `a` | `1 1`, rc 0, `suite`, testemunha vazia |

A suíte do gate também registrou verdes as sondas de revalidação da QA, o aviso de consertos
repetidos e a prova geradora da DOCS. `bash tests/check-todo.sh --check TODO.md` aceitou 47
âncoras e `bash tests/check-todo.sh --resolved TODO.md` listou os sete itens previstos.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | F1, R1 e R2 em `done`. F2 em `pending` com o Check a medir. |
| [Rodada r1](40-review-r1.md#reprodução-dos-achados) | Entradas para retestar produtor, ordem, fallback e caminho indireto. |
| [F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) | Reprodução original e reteste no HEAD revisado. |
| [F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) | Reprodução e resultado esperado no reteste. |

### F1 — Reúso parcial em uma célula com dois sensores

Na reprodução original, registrada em `c22a733e`, o Check de fixture captura a saída do sensor A,
conta sua asserção e só então captura a saída do sensor B, que fica fora da suíte.
Antes de `5f0bd15b`, `red_asks` parava na contagem intermediária e devolvia apenas A.
`red_suite` substituía A pelo trecho do log e executava o restante da célula, que chamava B.

- **Observado antes do conserto.** O controle sem log registrou `decision=executed`, imprimiu `1 1` e executou A e B. Com o log verde do mesmo HEAD, o Check também imprimiu `1 1`, mas a testemunha registrou só B, o leitor disse que A respondeu I1 e o registro saiu com `decision=suite`.
- **Esperado.** Com o mesmo log, a célula inteira deve rodar. A testemunha deve registrar A e B uma vez cada, o Check deve imprimir `1 1` e o registro deve sair com `decision=executed`. Use também o controle em que todos os sensores estão cobertos para comprovar que o reúso integral continua funcionando.

Rode o bloco a partir da raiz do kit. Ele cria um repositório temporário, percorre o boot da REVIEW e compara os dois caminhos do Check.

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE SDD_TEST_JOBS
fixture=$(mktemp -d)
cd "$fixture"
git init -q -b main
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

**Reteste de F1 em `d40a56d21e2fbb4ae2d5efc07d3a78c61c09a985`.** O Check de `5f0bd15b` imprimiu `1`. O boot imprimiu o aviso,
encerrou o log com `suite green` e gravou o recibo no formato do R1. A testemunha do boot
parcial registrou apenas `a`.

| Entrada do Check da fixture | Saída | Decisão | Testemunha do Check |
|---|---|---|---|
| Sem `--suite-log` | `1 1`, rc 0 | `executed` | `a b` |
| Log do mesmo HEAD com cobertura só de A e contagem entre as chamadas | `1 1`, rc 0 | `executed` | `a b` |
| Log do mesmo HEAD com cobertura de A e B e chamadas contíguas | `1 1`, rc 0 | `suite` | vazia |

Para reproduzir o controle integral, mova `x=…` para depois da captura `b=…`. Acrescente
`run "second" "$ROOT/tests/check-b.sh"` ao `tests/run-all.sh` da fixture, antes de
`suite green`. Commite os dois arquivos na fixture e repita o boot, a conferência do
recibo e o Check com o novo `--suite-log`, depois de zerar a testemunha.

### F2 — Falso verde ao contar a prova que o sensor atualiza

A célula conta a asserção na saída mesclada de A e a linha `ready` no arquivo rastreado
`proof.txt`. A grava `stale` antes de imprimir a asserção. A suíte restaura o arquivo
após o passo. O log termina com `suite green`, o recibo genuíno vincula o resultado ao
HEAD e ao produtor compatível, e cada medição começa com a árvore limpa.

- **Observado.** Ao vivo, o Check imprime `1 0`, reprova com rc agregado 1, registra
  `executed` e deixa `a` na testemunha e `stale` na prova. Com o log, a contagem lê
  `ready`, imprime `1 1`, retorna rc 0 e registra `suite` com testemunha vazia.
- **Causa.** `suite_count_tail` admite a contagem em arquivo regular. `red_suite` troca
  a execução de A por uma leitura do log. A contagem perde a atualização que A faria
  durante a captura.
- **Esperado e reteste.** Com o log, a célula deve dar `1 0`, rc agregado 1 e `executed`,
  com uma única execução de A e `stale` na prova. O Check F2 deve comprovar esse
  resultado. Repita o percurso abaixo e o controle integral do F1, que deve dar
  `1 1`, `suite` e testemunha vazia.

Com F2 no checkpoint, `SDD_TEST_JOBS=1 bash tests/check-checkpoint.sh --red docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --only F2`
confirmou a célula vermelha (`0`, esperado `1`).

Rode a partir da raiz do kit. A reprodução cria um Git temporário.

```bash
bash -s -- "$PWD" <<'BASH'
set -euo pipefail
kit=$1
unset GIT_DIR GIT_WORK_TREE
fixture=$(mktemp -d)
cd "$fixture"
git init -q -b main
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

## Boot da próxima fase

Leia a [reprodução de F2](#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza) e o
[checkpoint](checkpoint.md). Faça a sonda de F2 em `tests/check-checkpoint.sh` e observe-a
reprovar antes do conserto. Depois, confirme a asserção ancorada do F2 e repita a jornada de
terminal. Preserve o controle integral do F1. O quadro desta QA registra o reteste de R1 e R2.
A [medição da rodada r1](40-review-r1.md#nota-da-rodada) guarda a referência histórica de tempo.

## Pendências / Decisions for a Human

- Nenhuma decisão nova nas jornadas.

## Riscos e não-feitos

- F2 mantém pendente o fechamento do reúso para células que contam a prova escrita pelo sensor.
- O log do gate de abertura sustenta a evidência da suíte deste SHA. Como veio sem arquivo
  `.head`, a validação do recibo com produtor e do reúso usou logs genuínos das fixtures graváveis.
- Os tempos de 8 min 42,19 s com log na primeira QA e 7 min 33,49 s sem log na r1 são
  históricos, em árvores diferentes. A [medida de campo](00-missao.md#métrica) cabe à primeira
  missão que rodar sobre o kit mergeado.

## Achados fora de escopo

- Nenhum achado fora de escopo confirmado.
