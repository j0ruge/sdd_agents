---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ad7b-0b4a-79d1-af3c-fc3ded62ba67
data: 2026-12-25 10:59
gate: 'Em e1478b58d7a4eed14625350c6d39651e90cd3f95, tests/run-all.sh do gate EXEC deu rc 0, suite green em 23 passos e 1080 âncoras válidas, conforme .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-104643-ijyZKl.log. bash tests/check-codex-runner.sh deu rc 0 e os Checks de F5 e R9 imprimiram 1 cada. python3 -B bin/sdd-plan-readback.py check "$plan" deu 0 1 em R9 para F5 e R8 já registrados, 0 0 0 1 1 na matriz F5 e rc 0 no recibo legado da missão. Na fixture limpa 7d929bb624ce9b992e46ca470b128086e057a255, "$kit/bin/sdd" boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW e "$kit/bin/sdd-worker" review-suite "$dir" "$head" deram rc 0 e citaram o SHA da fixture e os logs verdes existentes. "$kit/bin/sdd" boot 20261224-l9a-menos-voltas-e-menos-espera DOCS deu rc 0 sem o aviso. "$kit/bin/sdd" status --no-gates x deu rc 1 e nomeou CODEX_MAX_TURN_SECONDS para 0, 14401 e abc no arquivo. Para 1 e 14400 chegou à validação de PROJECT_NAME. Com 0 só no ambiente, a saída foi igual à da configuração sem a chave. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x recusou a opção com rc 96. Evidências em /tmp/sdd-qa-l9a-r9.xhBc2j8M/.'
qa_tested_head: e1478b58d7a4eed14625350c6d39651e90cd3f95
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal verificadas. R9 passou com F5 e R8 já registrados, e F5 manteve os cinco resultados esperados.
Os sete resultados conferem com o checkpoint e a suíte de abertura passou no SHA avaliado.
Zero achados novos, zero specs de navegador, zero novos incrementos de fix e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit avaliado** `e1478b58d7a4eed14625350c6d39651e90cd3f95` (`docs(exec): registra a recuperação do gate da suíte`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → `suite green` em 23 passos, com 1080 âncoras válidas no log do gate EXEC.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. Os percursos foram pelo terminal.

## O que foi feito

- `85e840c1` · I1. Em um repositório isolado com `TEST_CMD="echo suite green"`, `sdd boot` em REVIEW
  e `sdd-worker review-suite` deram rc 0 e indicaram o HEAD limpo `7d929bb624ce9b992e46ca470b128086e057a255` e os logs verdes.
  Em DOCS, o boot deu rc 0 sem o aviso. As quatro asserções da suíte e a contagem da proposta deram `1 1 1 1 1`.
- `d97fe224` · I2. `sdd status --no-gates x` recusou os três valores inválidos. Os dois limites
  válidos chegaram à validação de `PROJECT_NAME`, e a saída com a variável só no ambiente foi
  idêntica à de uma configuração sem a chave. O recibo legado da missão deu rc 0 em uma cópia
  temporária. As duas asserções do sensor e a contagem da proposta deram `1 1 1`.
- `c67c3b67` e `4eff86fd` · I4 e I5. As asserções do gate EXEC e as contagens dos arquivos
  do checkpoint deram `1 1 1 1 1` e `1 1 1`, respectivamente.
- `0839c968` · R8. `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x` recusou o argumento com rc 96.
  O Check deu `0 0 0 1`. As reproduções de F1 a F4 estão no histórico do handoff em `b6a25805`.
- `93b70039` · F5. O Check imprimiu `1` e a matriz no código avaliado deu `0 0 0 1 1`. [Reprodução de F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)
- `1f539c8d` · R9. O Check imprimiu `1`. Depois de gravar o recibo com um conserto presente,
  `check` deu rc 0 no original e rc 1 após acrescentar só uma linha em branco antes desse
  conserto. O diff de cada fixture tem uma única linha nova. A sequência foi `0 1` para F5 e R8.
  [Reprodução de R9](40-review-r5.md#reprodução-de-r9)
- `c0da4c4f` · A suíte de abertura passou com a fixture de aprovação delegada corrigida.
  [Handoff do EXEC](20-handoff-exec.md#reteste-do-gate-exec-após-r9)

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Sete incrementos em `done`, com Check e commit. |
| `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-104643-ijyZKl.log` | Suíte do gate EXEC no SHA avaliado, incluindo as asserções de I1, I4 e I5. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/check-codex-runner.log` | `bash tests/check-codex-runner.sh`, rc 0, com I2, F5, R9 e o caso de recibos legados. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/checks.log` | Sete resultados a partir das asserções da suíte, do sensor dirigido e das contagens de arquivos. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/retest-r9.sh` e `/tmp/sdd-qa-l9a-r9.xhBc2j8M/r9.log` | Script e diff do reteste de R9 para um F e um R já aprovados. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/retest-f5.sh` e `/tmp/sdd-qa-l9a-r9.xhBc2j8M/f5.log` | Bloco da reprodução de F5 e os cinco resultados no SHA avaliado. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/boot-review.log`, `/tmp/sdd-qa-l9a-r9.xhBc2j8M/worker-review.log` e `/tmp/sdd-qa-l9a-r9.xhBc2j8M/boot-docs.log` | Avisos de REVIEW e do worker, com controle em DOCS. |
| `/tmp/sdd-qa-l9a-r9.xhBc2j8M/teto.log` e `/tmp/sdd-qa-l9a-r9.xhBc2j8M/suite-log-recusado.log` | Validação do teto configurável e recusa da opção removida. |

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

## Boot da próxima fase

Comece pela decisão 11 da missão e pelo checkpoint. A REVIEW executa os sete Checks com
`bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`. [Decisão 11](00-missao.md#decisões-do-grill-não-re-litigar) · [Checkpoint](checkpoint.md)

Para o recibo, confira a recusa de R9 com F5 e R8 já presentes e a matriz de F5. O commit avaliado
já inclui a correção da fixture de aprovação delegada em `c0da4c4f`. As reproduções de F1 a F4 e as
instruções da r4 para R6 e R7 são históricas após R8. [R9](40-review-r5.md#reprodução-de-r9) · [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)

## Pendências / Decisions for a Human

- O aceite do PR segue as pendências da missão. Zero decisões novas na QA. [Pendências para o humano](00-missao.md#pendências-para-o-humano)

## Riscos e não-feitos

- A jornada de boot e do worker usou um alvo Git isolado com uma suíte curta. A ordem do ato
  `review` foi verificada pela asserção de I1 na suíte de abertura, sem publicação de PR ou bots reais.
- Recibos antigos seguem a regra anterior de espaçamento. Blocos com espaçamentos mistos podem
  exigir retirar a linha acrescentada ou obter nova leitura. [Contrato do recibo](../../plan-only.md)
- A medida de campo fica para a primeira missão sobre o kit mergeado. [Métrica](00-missao.md#métrica)

## Achados fora de escopo

- O exemplo de Check no chapéu de QA já está registrado sob «Contrato e configuração», conforme a r5. [TODO.md](../../../TODO.md)
