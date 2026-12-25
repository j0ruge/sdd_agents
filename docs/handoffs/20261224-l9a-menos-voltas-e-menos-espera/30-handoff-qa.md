---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: QA
status: done
sessao: 01a2ad10-d053-71d2-b512-3b68dcbf8bb4
data: 2026-12-25 09:04
gate: 'Em a0d9961546e29ac61e152d7c66d61ab05066783e, tests/run-all.sh do gate EXEC deu rc 0, suite green em 23 passos e 1.080 âncoras válidas em .sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-085037-9UEgKI.log. No alvo temporário limpo, "$kit/bin/sdd" boot "$mission" REVIEW e "$kit/bin/sdd-worker" review-suite "$dir" "$head" deram rc 0, nomearam o HEAD do alvo e indicaram logs verdes existentes. O boot com DOCS omitiu o aviso. "$kit/bin/sdd" status --no-gates x recusou 0, 14401 e abc no config com rc 1 e nomeou CODEX_MAX_TURN_SECONDS. Com 0 só no ambiente, deu a mesma saída que sem a variável. python3 -B bin/sdd-plan-readback.py check "$folder" deu rc 0 para o recibo original e para os dois posicionamentos de F5 do plano, rc 1 para a alteração de Check e para uma linha em branco isolada. A jornada de F5 deu rc 1 ao incluir uma linha em branco nova antes de um único F5, com outra linha em branco já aprovada. bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log x deu rc 96 por argumento inválido. Evidências locais em /tmp/sdd-qa-l9a.KLU73UEo.'
qa_tested_head: a0d9961546e29ac61e152d7c66d61ab05066783e
---

# Handoff — QA — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal percorridas após R8. A suíte de abertura passou.
Um achado no recibo do plano virou F5, pendente para o EXEC.
Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Commit avaliado** `a0d9961546e29ac61e152d7c66d61ab05066783e`, aprovação do plano emendado.
- **Árvore de trabalho** limpa durante os percursos. A sessão anterior deixou o stream ignorado
  `QA-20261225-082725-6e5ab1d9.stream.jsonl` sem fechamento no diário. Sem alterações de trabalho
  pendentes ou arquivos `.bak` na pasta da missão.
- **Suíte** `tests/run-all.sh` → `suite green`, 23 passos e 1.080 âncoras válidas.
- **E2E** `E2E_CMD` vazio e sem `APP_URL` no config. A interface da missão é o terminal.

## O que foi feito

- `85e840c1` · I1. O `boot` de REVIEW e o `review-suite` do worker nomearam o
  commit limpo da fixture `1cc2a59bad66ec41cef19d318b61772714b4bd9d` e deram o caminho
  de um log com `suite green`. O `boot` de DOCS não trouxe o aviso. Os dois logs não têm
  recibo `.head`. O censo do runner e do chapéu não encontrou o mecanismo antigo.
- `d97fe224` · I2. `status --no-gates x` recusou `0`, `14401` e `abc` no arquivo
  antes de conferir `PROJECT_NAME`. Com `1` ou `14400` no arquivo, chegou à validação
  de `PROJECT_NAME`. O `0` só no ambiente produziu a mesma saída que a configuração sem
  a chave. No recibo emendado da missão, `check` aceitou o original, F5 após uma linha em
  branco nova no final e F5 após a separação existente, colada ao título seguinte. Recusou
  uma linha em branco acrescentada sozinha e a edição de uma célula de Check. A variação que
  combina uma linha em branco aprovada com uma nova antes de um único F5 falhou.
- `c67c3b67` e `4eff86fd` · I4 e I5. Os rótulos dos sensores da suíte de abertura
  e as contagens dos arquivos citados no checkpoint dão `1 1 1 1 1` e `1 1 1`.
  Pelo mesmo método, I1 dá `1 1 1 1 1` e I2 dá `1 1 1`.
- `0839c968` · R8. `bash tests/check-checkpoint.sh --green <checkpoint> --suite-log x`
  devolveu rc 96 e listou apenas as opções vigentes. O Check de R8 deu `0 0 0 1`.
  A decisão 11 retirou I3. O handoff anterior em `b6a25805` preserva o histórico de F1 a F4 e
  as reproduções antigas, que já não se aplicam ao código.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, I4, I5 e R8 em `done`, com F5 em `pending`. |
| `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-085037-9UEgKI.log` | Suíte do gate EXEC para o commit avaliado. |
| `/tmp/sdd-qa-l9a.KLU73UEo/boot-REVIEW.log`, `boot-DOCS.log` e `worker.log` | Aviso da suíte na fixture e controle de DOCS. |
| `/tmp/sdd-qa-l9a.KLU73UEo/arquivo-*.log`, `ambiente-0.log` e `readback.results` | Validação do teto, ambiente e controles do recibo. |
| `/tmp/sdd-qa-l9a.KLU73UEo/suite-log-recusado.log` | Recusa de `--suite-log`, rc 96. |
| `/tmp/sdd-qa-l9a.KLU73UEo/replay-f5.log` | Execução do bloco de F5, com rc `0 0 1 1 1`. |
| [F5](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) | Reprodução do recibo recusado, sem registro BUG vinculado. |

### F5 — O recibo recusa um fix após uma linha em branco já aprovada

Um checkpoint com uma linha em branco no fim foi aprovado com `snapshot` e `record`.
Acrescentar uma linha em branco e uma única linha F5 faz `check` retornar rc 1 com
`the receipt does not attest to this version of the plan`. O resultado esperado é rc 0,
pois a linha aprovada continua presente e a única adição é a separação do fix com sua linha.
O recibo passa antes da adição e ao escrever F5 logo depois da linha em branco aprovada.
Acrescentar só uma linha em branco, ou alterar um Check, deve continuar retornando rc 1.

Em `bin/sdd-plan-readback.py`, `normalized_checkpoint` conserva todas as linhas em branco
anteriores a F5 na primeira variante e descarta todas na segunda, inclusive a já aprovada.
As duas impressões divergem do recibo neste caso de um único fix.

Execute na raiz do kit. O script fixa a entrada do checkpoint original e usa o leitor
da árvore corrente, inclusive no reteste.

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

**Regressão e reteste.** Registre no sensor `tests/check-codex-runner.sh` a asserção da
célula F5, percorrendo `snapshot`, `record` e `check`. Observe a regressão falhar antes de
corrigir. Com o Check verde, repita o bloco acima e confira os rc `0 0 0 1 1`, nessa ordem.

## Boot da próxima fase

Leia [a decisão 11](00-missao.md#decisões-do-grill-não-re-litigar) e o
[checkpoint](checkpoint.md). O F5 devolve a missão ao EXEC. Comece pelo
[bloco do recibo](#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada).
Depois do conserto, QA retesta F5 e registra o novo SHA. A REVIEW usa o boot atualizado
e confere os incrementos ativos do checkpoint. As instruções sobre o I3 da r4 e do
handoff de EXEC são históricas após R8.

## Pendências / Decisions for a Human

- Nenhuma decisão nova da QA. O aceite do PR segue as
  [pendências da missão](00-missao.md#pendências-para-o-humano).

## Riscos e não-feitos

- O checkout da missão estava livre. Seu `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW`
  rodaria a suíte completa de novo. A jornada usou o mesmo `bin/sdd` em um alvo isolado
  com uma suíte curta, e o log do gate EXEC cobre a suíte completa do kit no SHA avaliado.
- I4 e I5 ficaram pelos Checks. A ordem do ato do worker foi coberta pelo Check de I1,
  sem publicação nem espera real por bots. O argumento do teto entregue ao adaptador teve
  cobertura na suíte de abertura.
- A medida de campo fica para a primeira missão no kit mergeado, conforme o plano.

## Achados fora de escopo

- Sem achado novo fora do escopo. O stream órfão ficou preservado no diretório de logs.
