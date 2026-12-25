---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ae97-2733-7a41-a971-68cb37426e88
data: 2026-12-25 16:14
gate: "Em 88862c1581981fc761e5cc551d0936a33488ecf6, com árvore limpa, tests/run-all.sh do gate EXEC deu rc 0 e suite green em 23 passos, com 1080 âncoras válidas, conforme .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-155654-fOhr3h.log. bash tests/check-worker.sh deu rc 0, com F6 = 1 e R11 = 1 1. bin/sdd-worker review-suite com a pasta da missão e o SHA do alvo deu rc 0 e checkout limpo nos quatro alvos. Publicou SHA e log com SUITE_OK quando o Git ignorava o log, e enviou SUITE_OK a stderr nos outros dois. Durante a primeira chamada, git status ficou vazio e a segunda recebeu CHECKOUT-BUSY, rc 75. Após a liberação, a repetição deu rc 0. bash tests/check-codex-runner.sh deu rc 0, com F5, R9 e R10 = 1 cada. python3 -B bin/sdd-plan-readback.py check nas cópias deu 0 0 0 1 1 em F5, 0 1 para cada conserto já aprovado em R9 e 0 0 em R10. bin/sdd status --no-gates x recusou 0, 14401 e abc no arquivo de configuração e ignorou 0 passado só no ambiente. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x recusou a opção com rc 96."
qa_tested_head: 88862c1581981fc761e5cc551d0936a33488ecf6
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro percursos de terminal retestados após R11. F6 e R11 passaram nos Checks e no verbo público.
F5, R9 e R10 passaram no Check e no reteste do recibo. Zero novos achados, specs, consertos ou decisões para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `88862c1581981fc761e5cc551d0936a33488ecf6` (`docs(exec): registra o fechamento de R11`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte de abertura** `tests/run-all.sh` deu rc 0 e `suite green` em 23 passos, com 1080 âncoras válidas. [Log do gate EXEC](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-155654-fOhr3h.log)
- **E2E** `E2E_CMD` está vazio e `APP_URL` está ausente na configuração. A QA percorreu o terminal.

## O que foi feito

- `f2c5de1f` corrigiu R11 e substituiu a implementação de F6 em `822105a1`. O Check de F6 deu `1` e o de R11 deu `1 1`. A fixture conserva a identidade Git local dada por `6958b9ef`. [F6](#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde) · [R11](#r11--destino-do-log-e-concorrência)
- `93b70039`, `1f539c8d` e `17fc305b` cobrem o recibo. Em `88862c1581981fc761e5cc551d0936a33488ecf6`, os três Checks deram `1`. Em R9, `snapshot` e `record` aprovaram a entrada com F5 ou R8. `python3 -B bin/sdd-plan-readback.py check` deu rc 0 no original e rc 1 depois de inserir um separador antes do conserto já aprovado. [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) · [R9](40-review-r5.md#reprodução-de-r9) · [R10](#r10--reteste-do-recibo-anterior-ao-inventário)
- `85e840c1`, `c67c3b67` e `4eff86fd`. A suíte de abertura confirmou as asserções de I1, I4 e I5 no SHA avaliado. O percurso anterior do boot observou o aviso só em REVIEW no alvo isolado `4b4107b6332aca99da5de91aca3c91dcc7b68f34`, registrado no handoff de `8aaf4931`.
- `d97fe224`. Em alvos temporários, `bin/sdd status --no-gates x` recusou `0`, `14401` e `abc` no arquivo. `1` e `14400` chegaram à validação de `PROJECT_NAME`. Com `0` só no ambiente, a saída e o rc coincidiram com o caso sem a chave.
- `0839c968`. Os padrões do Check de R8 deram `0 0 0 1`. `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x` recusou a opção com rc 96. As reproduções de F1 a F4 estão no histórico do handoff em `b6a25805`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Dez incrementos em `done`. F5 e F6 apontam para as reproduções neste handoff. O registro `docs/qa/bugs/` tinha zero itens em `open` e nenhum vínculo com esses dois consertos. |
| [Log do gate EXEC](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-155654-fOhr3h.log) | Suíte completa de abertura no SHA avaliado. |
| [check-worker.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/check-worker.log) e [check-codex-runner.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/check-codex-runner.log) | Execuções dirigidas dos Checks F5, F6, R9, R10 e R11. |
| [review-suite.sh](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite.sh), [review-suite.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite.log) e [review-suite-negative.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite-negative.log) | Percurso por `review-suite` após R11, incluindo sobreposição e controle de suíte vermelha. |
| [f5.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/f5.log) e [plan-verify.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/plan-verify.log) | Retestes de F5, R9 e R10. |
| [teto.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/teto.log) e [suite-log-recusado.log](/tmp/sdd-qa-l9a-r11.obvtJ4CB/suite-log-recusado.log) | Configuração do teto e recusa da opção retirada por R8. |
| [Reprodução original de F6](/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6.log) e [controle na base](/tmp/sdd-qa-l9a-r10.Tn6kZcZa/f6-base.log) | Falha em `5b716549` e controle em `27063132`. |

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

**Reteste após R11.** Em `88862c1581981fc761e5cc551d0936a33488ecf6`, o bloco manteve `0 0 0 1 1` e o Check deu `1`. [Saída](/tmp/sdd-qa-l9a-r11.obvtJ4CB/f5.log)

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

**Reteste após R11.** Em `88862c1581981fc761e5cc551d0936a33488ecf6`, ambas as chamadas deram rc 0, `cmp` confirmou o recibo preservado e o Check deu `1`. [Saída](/tmp/sdd-qa-l9a-r11.obvtJ4CB/plan-verify.log)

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
[Função `review_suite_produce`](../../../bin/sdd#L15438) · [Contrato do verbo](../../worker.md#L292)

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

**Reteste após R11.** Em `88862c1581981fc761e5cc551d0936a33488ecf6`, `bash tests/check-worker.sh` deu rc 0 com uma ocorrência da asserção de F6. Pelo verbo público, `directory`, `legacy_filename` e `worker_filename` deram rc 0 com o checkout limpo. Com a pasta inteira ou só `worker-review-test-*.log` ignorado, o aviso publicou o SHA do alvo e o log continha `SUITE_OK`. Com só `review-test.log` ignorado, a stdout ficou vazia e a suíte imprimiu `SUITE_OK` em stderr. Nos controles com uma suíte de rc 7, tanto com a pasta ignorada quanto sem regra de exclusão, o verbo preservou o rc 7, com stdout vazia e árvore limpa. [Percurso](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite.log) · [Controle vermelho](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite-negative.log)

### R11 — Destino do log e concorrência

No mesmo SHA, o Check de R11 deu `1 1`. Com `.sdd/logs` como arquivo versionado, `bin/sdd-worker review-suite` recebeu a pasta da missão e o SHA desse alvo, rodou a suíte e deu rc 0. A stdout ficou vazia, `SUITE_OK` chegou a stderr e a árvore continuou limpa.

No alvo sem regra de exclusão, a primeira chamada foi pausada na consulta `git check-ignore`. Durante a pausa, `git status --porcelain --untracked-files=all --ignore-submodules=none` ficou vazio. A segunda chamada, feita por um processo independente, devolveu rc 75 com `CHECKOUT-BUSY`. A primeira chamada terminou com rc 0. Após a liberação, a segunda passou ao ser repetida. Ambas as execuções admitidas imprimiram `SUITE_OK` em stderr e deixaram a árvore limpa. O rc 75 observado é o retorno de admissão previsto para concorrência no mesmo checkout. [Script do reteste](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite.sh) · [Resultado](/tmp/sdd-qa-l9a-r11.obvtJ4CB/review-suite.log) · [Contrato de admissão](../../pipeline.md#checkout-ownership)

## Boot da próxima fase

REVIEW parte dos dez incrementos em `done` e do veredito para `88862c1581981fc761e5cc551d0936a33488ecf6`. Leia os retestes de F6 e R11 neste handoff e o delta de `f2c5de1f` em `bin/sdd` e `tests/check-worker.sh`. No reteste de sobreposição, chamadas independentes usam o lock do checkout. O cenário da regressão mede o estado da árvore durante a consulta de exclusão. [Checkpoint](checkpoint.md) · [R11](#r11--destino-do-log-e-concorrência)

O resultado de abertura é da suíte desse SHA. Para o escopo, vale a decisão 11. A medida de campo fica para a primeira missão que rodar com o kit mergeado. [Missão](00-missao.md)

## Pendências / Decisions for a Human

O aceite do PR segue as pendências registradas na missão. A QA fechou o reteste com zero novas decisões para o humano. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- A ordem do ato `review` foi conferida pela suíte de abertura. A medição com bots e PR reais fica para a campanha. [Métrica](00-missao.md#métrica)
- Recibos antigos seguem a regra anterior de espaçamento. Combinações mistas podem exigir retirar a nova linha em branco ou obter uma nova leitura. [Contrato do recibo](../../plan-only.md)
- A sessão EXEC interrompida deixou `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/EXEC-20261225-151341-392b6054.stream.jsonl` sem fechamento no diário, conforme a abertura da fase. O Git também lista `.sdd-tmpguard-sJroWj/` e `.sdd-tmpguard-v9Hlz9/` como ignorados. São resíduos locais e ficaram fora do commit.

## Achados fora de escopo

O exemplo de Check do chapéu da QA permanece registrado em «Contrato e configuração», conforme a r5. [TODO.md](../../../TODO.md#contrato-e-configuração)
