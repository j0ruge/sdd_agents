---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ab64-712b-76f0-abea-d79d1835bb60
data: 2026-12-25 01:20
gate: Em 7a15916591c6162729a844afc3ab3c6bb2d44441, `./bin/sdd status --no-gates x` na fixture recusou o teto 0 no arquivo e ignorou o valor no ambiente. `python3 -B bin/sdd-plan-readback.py check <cópia>` aceitou as duas inserções de F1 e recusou a mudança de Check. `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` retornou 0 com erro de escrita em .sdd/logs. O boot REVIEW em fixture gravável produziu aviso, log verde e recibo com o HEAD. `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log /tmp/sdd-l9a-qa.sTRf5O/baseline.log` confirmou os cinco Checks em 8 min 42,19 s. A reprodução de F1 demonstrou que o Check misturou a saída da suíte com execução ao vivo. `bash tests/run-all.sh` retornou suite green em 23 passos no log .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-010234-tvBgiv.log.
qa_tested_head: 7a15916591c6162729a844afc3ab3c6bb2d44441
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas, com um defeito confirmado no reúso dos Checks.
Zero specs de navegador, um conserto pendente (`F1`) e zero decisões novas para o humano.
O EXEC recebe a reprodução do F1 abaixo. A QA volta a percorrer a jornada após o conserto.

## Estado do repo

- **Branch:** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado:** `7a15916591c6162729a844afc3ab3c6bb2d44441`, `docs(missao): fecha a execução do I5`.
- **Working tree:** limpa durante a avaliação do commit.
- **Suíte:** `bash tests/run-all.sh` → `suite green`, 23 passos e 1.081 âncoras de mutação válidas. Evidência do gate do EXEC em `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-010234-tvBgiv.log`.
- **E2E:** a configuração tem `E2E_CMD=""` e não define `APP_URL`. As jornadas foram percorridas pelo terminal.

## O que foi feito

As quatro jornadas abaixo usaram o kit de `7a15916591c6162729a844afc3ab3c6bb2d44441`.

1. **Teto do Codex (`d97fe224`).** Em um Git temporário, `<worktree>/bin/sdd status --no-gates x` retornou 1 e `CODEX_MAX_TURN_SECONDS must be between 1 and 14400` com `CODEX_MAX_TURN_SECONDS=0` no arquivo. Com o arquivo vazio, as chamadas com a chave ausente e com `CODEX_MAX_TURN_SECONDS=0` só no ambiente tiveram saídas idênticas, ambas com rc 1 e `PROJECT_NAME is empty`.
2. **Recibo de aprovação (`d97fe224`).** `python3 -B bin/sdd-plan-readback.py check <cópia>` retornou 0 na cópia original, 0 com uma linha em branco e `F1` acrescentadas ao fim e 0 com a `F1` entre a linha em branco existente e o título seguinte. A edição de uma célula de Check retornou 1 com `the receipt does not attest to this version of the plan`.
3. **Aviso de suíte no boot (`85e840c1`, `ff563bf3`).** `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` retornou 0 em árvore limpa, com `Read-only file system` no `mktemp` de `.sdd/logs`. O boot da fixture de F1 executou um único passo, imprimiu o aviso de suíte verde com o SHA e o log, e escreveu `<log>.head` com o mesmo SHA. O log do gate do EXEC contém as sondas verdes `the REVIEW session reads the green suite note too` e `a green suite leaves its commit beside its log`.
4. **Checks com o log (`ff563bf3`).** O ensaio `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log /tmp/sdd-l9a-qa.sTRf5O/baseline.log` durou **8 min 42,19 s**. Usei uma cópia do log verde do gate do EXEC e um recibo de ensaio com o SHA fornecido pelo gate. O leitor respondeu I1, I2, I4 e I5 pelo log e executou I3, que inclui o sensor condicional `check-checkpoint.sh`. Os cinco Checks imprimiram os valores esperados. A fixture de F1 expôs a cobertura parcial incorreta descrita adiante.

`bash tests/check-todo.sh --check TODO.md` aceitou as 47 âncoras e `bash tests/check-todo.sh --resolved TODO.md` listou os sete títulos previstos no plano. Os dois censos do I1 deram zero para o mecanismo antigo no runner e no chapéu do revisor. A suíte do gate registrou verdes as sondas de revalidação da QA do I5, o aviso de consertos repetidos e a prova geradora do I4.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 pendente, com o Check composto pela regressão e pelo novo percurso da jornada. |
| [30-handoff-qa.md](30-handoff-qa.md#f1--reúso-parcial-em-uma-célula-com-dois-sensores) | Reprodução do F1 e critérios de reteste. |

### F1 — Reúso parcial em uma célula com dois sensores

Na jornada de `--green --suite-log`, o Check de fixture captura a saída do sensor A,
conta sua asserção e só então captura a saída do sensor B, que fica fora da suíte.
`red_asks` para na contagem intermediária e devolve apenas A. `red_suite` substitui A
pelo trecho do log e executa o restante da célula, que chama B. [Leitura das chamadas](../../../tests/check-checkpoint.sh#L2265) · [Reúso do log](../../../tests/check-checkpoint.sh#L2345)

- **Observado.** O controle sem log registrou `decision=executed`, imprimiu `1 1` e executou A e B. Com o log verde do mesmo HEAD, o Check também imprimiu `1 1`, mas a testemunha registrou só B, o leitor disse que A respondeu I1 e o registro saiu com `decision=suite`.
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

**Reteste pendente.** O executor inclui no selftest de `tests/check-checkpoint.sh` uma
sonda que percorra o comando público, confira a execução de ambos os sensores e
verifique o registro `executed`. A QA roda o Check do F1 e repete o bloco acima
no commit do conserto.

## Boot da próxima fase

O checkpoint devolve a missão ao EXEC com `F1` pendente. Comece pela reprodução
deste handoff e pela sonda de cobertura parcial em `suite_log_fixture` no
`tests/check-checkpoint.sh`. O caso novo põe a contagem entre as duas chamadas.
Depois do reteste da QA, a REVIEW pode usar a medida acima como ensaio do leitor.
A comparação com a chamada sem log fica na rodada da REVIEW, como previsto no plano.

## Pendências / Decisions for a Human

- Nenhuma decisão nova surgiu nas jornadas.

## Riscos e não-feitos

- A escrita de log no worktree avaliado depende do ambiente que abre o boot. A fixture gravável cobriu a emissão do aviso e do recibo. A duração em `--green` vem do ensaio com o log da suíte do gate.
- O F1 aguarda o conserto e o reteste. A medida de campo continua prevista para a primeira missão sobre o kit mergeado.

## Achados fora de escopo

- Nenhum achado de produto fora de escopo confirmado.
