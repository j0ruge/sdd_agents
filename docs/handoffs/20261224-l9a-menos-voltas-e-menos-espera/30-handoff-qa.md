---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ab86-008b-7323-a55b-39a96c013df7
data: 2026-12-25 01:50
gate: Em 2c7e6c6a98ecb473b0f7654dab3edb507cef8d32, `bash tests/check-checkpoint.sh` saiu com rc 0 e o Check do F1 deu `1`. No bloco F1, `"$kit/bin/sdd" boot "$mission" REVIEW` retornou 0, imprimiu o aviso de suíte verde e gravou o recibo com o HEAD da fixture. `bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission"` e a mesma chamada com `--suite-log "$log"` para o log parcial deram `1 1`, `decision=executed` e testemunha `a b`. Com log cobrindo os dois sensores contíguos, a chamada com `--suite-log "$log"` deu `1 1`, `decision=suite` e testemunha vazia. `bash tests/run-all.sh` do gate do EXEC nesse mesmo SHA terminou com `suite green` em 23 passos e 1.081 âncoras de mutação válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-013913-XUXNjW.log.
qa_tested_head: 2c7e6c6a98ecb473b0f7654dab3edb507cef8d32
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas, com um defeito confirmado e corrigido (`F1`).
O Check e o novo percurso do F1 passaram. Zero specs de navegador e zero decisões novas para o humano.
A REVIEW recebe o reteste e a medição da primeira passagem para comparar com a execução sem log.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `2c7e6c6a98ecb473b0f7654dab3edb507cef8d32`, `docs(missao): registra o conserto F1 para o reteste da QA`.
- A árvore de trabalho estava limpa durante o reteste.
- **Suíte** `bash tests/run-all.sh` do gate do EXEC concluiu com `suite green` em 23 passos e 1.081 âncoras de mutação válidas. [Log da suíte](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-013913-XUXNjW.log)
- **E2E** A configuração tem `E2E_CMD=""` e `APP_URL` ausente. A QA percorreu as jornadas pelo terminal.

## O que foi feito

As quatro jornadas da primeira passagem usaram a árvore de `7a15916591c6162729a844afc3ab3c6bb2d44441`.

1. **Teto do Codex (`d97fe224`).** Em um Git temporário, `<worktree>/bin/sdd status --no-gates x` retornou 1 e `CODEX_MAX_TURN_SECONDS must be between 1 and 14400` com `CODEX_MAX_TURN_SECONDS=0` no arquivo. Com o arquivo vazio, as chamadas com a chave ausente e com `CODEX_MAX_TURN_SECONDS=0` só no ambiente tiveram saídas idênticas, ambas com rc 1 e `PROJECT_NAME is empty`.
2. **Recibo de aprovação (`d97fe224`).** `python3 -B bin/sdd-plan-readback.py check <cópia>` retornou 0 na cópia original, 0 com uma linha em branco e `F1` acrescentadas ao fim e 0 com a `F1` entre a linha em branco existente e o título seguinte. A edição de uma célula de Check retornou 1 com `the receipt does not attest to this version of the plan`.
3. **Aviso de suíte no boot (`85e840c1`, `ff563bf3`).** `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` retornou 0 em árvore limpa, com `Read-only file system` no `mktemp` de `.sdd/logs`. O boot da fixture de F1 executou um único passo, imprimiu o aviso de suíte verde com o SHA e o log, e escreveu `<log>.head` com o mesmo SHA. O log do gate do EXEC contém as sondas verdes `the REVIEW session reads the green suite note too` e `a green suite leaves its commit beside its log`.
4. **Checks com o log (`ff563bf3`).** O ensaio `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log /tmp/sdd-l9a-qa.sTRf5O/baseline.log` durou **8 min 42,19 s**. A medição usou uma cópia do log verde do gate do EXEC e um recibo de ensaio com o SHA fornecido pelo gate. O leitor respondeu I1, I2, I4 e I5 pelo log e executou I3, que inclui o sensor condicional `check-checkpoint.sh`. Os cinco Checks imprimiram os valores esperados. A fixture de F1 expôs a cobertura parcial incorreta descrita adiante.

`bash tests/check-todo.sh --check TODO.md` aceitou as 47 âncoras e `bash tests/check-todo.sh --resolved TODO.md` listou os sete títulos previstos no plano. Os dois censos do I1 deram zero para o mecanismo antigo no runner e no chapéu do revisor. A suíte do gate registrou verdes as sondas de revalidação da QA do I5, o aviso de consertos repetidos e a prova geradora do I4.

A QA repetiu a jornada do F1 com o kit de `2c7e6c6a98ecb473b0f7654dab3edb507cef8d32`.
A entrada abaixo conserva a reprodução e registra o Check e o reteste.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1 a I5 e F1 em `done`. O F1 aponta para o conserto em `5f0bd15b` e para a reprodução abaixo. |
| [30-handoff-qa.md](#f1--reúso-parcial-em-uma-célula-com-dois-sensores) | Reprodução do F1, Check e reteste de terminal. |
| [tests/check-checkpoint.sh](../../../tests/check-checkpoint.sh) | A sonda `partial suite coverage reruns the whole Check and records execution`. |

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
test "$(cat "$log.head")" = "$(git rev-parse HEAD)"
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

**Reteste aprovado.** Conserto em `5f0bd15b`, avaliado em `2c7e6c6a98ecb473b0f7654dab3edb507cef8d32`.
O Check do [checkpoint](checkpoint.md) capturou a saída de `bash tests/check-checkpoint.sh`
(rc 0) e a contagem ancorada da asserção de cobertura parcial deu `1`. No bloco acima,
o boot da REVIEW na fixture imprimiu o aviso, encerrou o log com `suite green` e gravou
`<log>.head` com o HEAD da fixture. A testemunha do boot registrou apenas `a`.

| Entrada do Check da fixture | Saída | Decisão | Testemunha do Check |
|---|---|---|---|
| Sem `--suite-log` | `1 1`, rc 0 | `executed` | `a b` |
| Log do mesmo HEAD com cobertura só de A e contagem entre as chamadas | `1 1`, rc 0 | `executed` | `a b` |
| Log do mesmo HEAD com cobertura de A e B e chamadas contíguas | `1 1`, rc 0 | `suite` | vazia |

Para reproduzir o último controle, torne as chamadas a A e B contíguas na célula,
movendo a contagem `x=…` para depois da captura `b=…`. Acrescente
`run "second" "$ROOT/tests/check-b.sh"` ao `tests/run-all.sh` da fixture, antes da linha
`suite green`. Commite os dois arquivos na fixture e repita o boot, a conferência do
recibo, a limpeza da testemunha e o Check com o novo `--suite-log`.

## Boot da próxima fase

Leia o [checkpoint](checkpoint.md) e o [reteste do F1](#f1--reúso-parcial-em-uma-célula-com-dois-sensores).
O log parcial fez a célula inteira rodar. O controle integral confirmou o reúso em `suite`.
Na rodada da REVIEW, cronometre `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`
sem log, como previsto no plano. A referência com log é o ensaio de 8 min 42,19 s da primeira passagem
da QA, anterior ao F1, com quatro células respondidas pelo log e I3 executado.

## Pendências / Decisions for a Human

- Nenhuma decisão nova surgiu nas jornadas.

## Riscos e não-feitos

- O log do gate do EXEC sustenta a evidência da suíte. A prova da criação do recibo e do reúso com log veio dos boots em fixtures graváveis.
- A medida de campo fica para a primeira missão sobre o kit mergeado, conforme a [métrica da missão](00-missao.md#métrica).

## Achados fora de escopo

- Nenhum achado fora de escopo confirmado.
