---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a29faf-8bf5-77b0-9aef-1b24bd4a2c04
data: 2026-12-22 19:35
gate: "No SHA 1e3ff426868ac52071950b96d84bca9e45041c57, `tests/run-all.sh` retornou rc 0 (`suite green`, 23 etapas, 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in). `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` retornou rc 0, com nove Checks verdes e `1 1` na célula F1 de `bash tests/check-worker.sh`. O bloco F1 (`bash \"$qa_dir/repro.sh\"`, que chama `bin/sdd-worker pr-ready` no PR simulado #412) retornou rc 0. O controle e o cenário aplicado devolveram `ready` com o SHA publicado. O cenário pendente devolveu rc 1 e `not-ready docs` com a divergência do trecho de `operations.md`."
qa_tested_head: 1e3ff426868ac52071950b96d84bca9e45041c57
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A QA cobriu nove jornadas e verificações locais e encaminhou um defeito de lógica, o F1, ao executor.
O reteste no terminal passou após o conserto. A suíte e os nove Checks também passaram.
Foram produzidos zero specs Playwright e encaminhadas zero decisões ao humano. A #533 segue aberta pelas lacunas nas saídas originais.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado neste checkout.
- **Último commit avaliado** `1e3ff426868ac52071950b96d84bca9e45041c57` (`docs(exec): registra as provas do F1 para a volta da QA`).
- **Working tree** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 etapas e 151 sondas do worker.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A jornada usou o terminal, Git local e um dublê do GitHub.

## O que foi feito

Primeira passagem da QA em `3fbaf2c1a66dc97961f27b81f82a0986a3ff0270`. A suíte
e os oito Checks da entrega passaram. A reprodução de `pr-ready` com status mistos revelou o F1.

| Incremento | Comando | Observação |
|---|---|---|
| I1 · `47ae0d69` | `bash tests/check-gates.sh` | `review-base` usou a r10 de `kit [a]`, com seu SHA, apesar da r11 no checkout vizinho. Sem rodada, retornou `full`. |
| I2 · `24f1523f` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` | rc 0. Conferiu o vínculo, 50 casos, 12 controles e sete controles negativos do verificador. O inventário distingue o resumo versionado da saída original indisponível. |
| I3 · `01d30f06` | `bash tests/check-worker.sh` | Os links ativos chegaram aos headings do guia, inclusive os de campanhas Codex e de prontidão. |
| I4 · `2b2d1743` | `bash tests/check-gates.sh` e `bash tests/check-worker.sh` | `review-base` manteve o delta com merges oficiais e deu `full` com o merge alheio identificado. O briefing do runner e o ato do worker levaram os SHAs de junção para inspeção. |
| I5 · `c97aeab9` | `bash tests/check-worker.sh` | `review-findings` conservou a revisão 6450909798 com `skipReason: quota`. A ausência de recibo Codex e os achados genuínos continuaram bloqueando `pr-ready`. |
| I6 · `dec93431` | `bash tests/check-worker.sh` | `pr-ready` listou os documentos pendentes, bloqueou aplicação parcial e relatório retirado, e liberou o SHA publicado com todos os trechos conferidos. A variante com ✅ e ⛔ misturados revelou o `F1`. |
| I7 · `b2b7cafb` (#567) | `bash tests/check-worker.sh` | O comando renderizado preservou o PR e a missão passados à função. O awk leu a saída real simulada de `sdd run stop`. |
| I7 · `b2b7cafb` (título da L7e) | `bash tests/check-worker.sh` | O lançamento renderizado chamou o dublê com `sdd run launch-mission`, a missão selecionada. |
| I8 · `bb7fceb1` | `python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup` | rc 0. A receita do planner aceitou os dois estados legítimos do TODO e recusou os oito controles do histórico. |

No reteste em `1e3ff426868ac52071950b96d84bca9e45041c57`, `tests/run-all.sh` e
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` retornaram rc 0.
Os nove Checks conferiram, inclusive as duas asserções do F1 (`1 1`).

- `6e3cdbf9` — O worker passou a aceitar propostas preservadas de documentos ✅ e a conferir o trecho ⛔ no local do SHA publicado.
- `dbac33da` — A fixture volta à base ao terminar o bloco do F1 para que os cenários seguintes partam do estado esperado.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Nove incrementos `done`, com o Check do F1 e seu commit. |
| [record-I2.md](record-I2.md) | Cobertura dos casos e controles da R8 e relação das lacunas originais. |
| [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Registro do defeito, reprodução terminal e evidência do reteste. |

### F1 — pr-ready com propostas de documentos com status mistos

**Jornada.** Um responsável conserva o texto proposto em `45-docs.md` como registro, marca
o primeiro documento com ✅ e deixa o segundo com ⛔ até o worker conferir seu trecho no HEAD.
O PR de teste é o #412, com Git local, revisão e recibo válidos e `gh` simulado.

**Comando e entrada.** Na raiz do kit, execute o bloco abaixo para reutilizar a fixture
de `pr-ready` de `tests/check-worker.sh` em uma cópia temporária. A variante muda apenas a
linha de `contract.md` na checklist para ✅, acrescenta o SHA da aplicação e preserva seus
dois blocos de proposta. O ponto de entrada exercitado é `bin/sdd-worker pr-ready <diretório-da-missão> 412`.

```bash
qa_dir="$(mktemp -d /tmp/l8a-f1.XXXXXXXX)" || exit
export L8A_QA_ROOT="$PWD"
{
  sed -e '/^# Check the complete set of documents/,$d' \
    -e 's|^\. .*isolate-git\.sh"$|. "$L8A_QA_ROOT/tests/isolate-git.sh"|' \
    -e 's|^ROOT=.*|ROOT="$L8A_QA_ROOT"|' tests/check-worker.sh
  cat <<'BASH'
docs_world f1-control "$docs_first" "$docs_second" "$docs_other"
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/f1-control" worker pr-ready "$MD" "$PRN"
printf 'controle: head=%s rc=%s %s\n' "$HEADNOW" "$W_RC" "$W_OUT"
[ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ] || exit 2

mix_statuses() {
  local applied
  applied="$(gitc rev-parse HEAD^)" || return
  sed "/^| Contract |/s/Two changes | \*\*⛔\*\*/Applied in $applied | ✅/" \
    "$docs_report" > "$MD/45-docs.md"
  grep -qF "Applied in $applied | ✅" "$MD/45-docs.md" || return
  land "$1"
}

docs_world f1-base-applied "$docs_first" "$docs_second" "$docs_other"
mix_statuses f1-applied || exit 2
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/f1-applied" worker pr-ready "$MD" "$PRN"
printf 'aplicado: head=%s rc=%s %s\n' "$HEADNOW" "$W_RC" "$W_OUT"
qa_red=0
[ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ] || qa_red=1

docs_world f1-base-pending "$docs_first" "$docs_second" "$docs_old_other"
mix_statuses f1-pending || exit 2
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/f1-pending" worker pr-ready "$MD" "$PRN"
printf 'pendente: head=%s rc=%s %s\n' "$HEADNOW" "$W_RC" "$W_OUT"
if [ "$W_RC" != 1 ] || [[ "$W_OUT" != "not-ready docs: $docs_b (excerpt 1 differs at its published location) on $HEADNOW" ]]; then
  qa_red=1
fi
exit "$qa_red"
BASH
} > "$qa_dir/repro.sh"
bash "$qa_dir/repro.sh"
```

**Observado** em `3fbaf2c1a66dc97961f27b81f82a0986a3ff0270`. O controle com os dois
documentos ⛔ e ambos aplicados deu rc 0 e `ready <sha>`. Quando a linha de `contract.md`
passou a ✅, os dois cenários deram rc 1 com
`not-ready docs: .claude/rules/operations.md (use explicit paths and locations in the proposed text) on <sha>`.
O primeiro descritor válido, de `contract.md`, interrompe `parse_proposals` porque o mapa
montado por `docs_issue` contém apenas documentos com ⛔. O worker deixa de comparar o
trecho de `operations.md` com o blob publicado. [Leitor de propostas](../../../bin/sdd-worker#L2481)

**Esperado.** Com `operations.md` aplicado, rc 0 e exatamente `ready <sha>` para o HEAD
publicado. Com a redação antiga em `operations.md`, rc 1 e
`not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on <sha>`.
O documento ✅ com proposta preservada deve permitir que o worker chegue à verificação do ⛔.

**Reteste.** Em `1e3ff426868ac52071950b96d84bca9e45041c57`, executei o mesmo bloco de reprodução e obtive rc 0.
Os SHAs abaixo são do PR simulado. O controle e a variante aplicada corresponderam exatamente ao SHA
da fixture. A variante pendente apontou `operations.md` e a divergência no primeiro trecho.

```text
controle: head=f4fdef93afd5c986acc3857c579c7c761a48654b rc=0 ready f4fdef93afd5c986acc3857c579c7c761a48654b
aplicado: head=3ca4792be3855bd21a151a15f84d4bd9c60292b5 rc=0 ready 3ca4792be3855bd21a151a15f84d4bd9c60292b5
pendente: head=a63958501b7d8ce839282e155e1b9fb144cc9737 rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on a63958501b7d8ce839282e155e1b9fb144cc9737
```

A célula F1 em [checkpoint.md](checkpoint.md) executou `bash tests/check-worker.sh` e retornou `1 1`.
As asserções passaram tanto para a aplicação comprovada quanto para a recusa específica do trecho pendente.

## Boot da próxima fase

REVIEW começa por [checkpoint.md](checkpoint.md) e pelo [reteste do F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos).
Confere a decisão de base com `bin/sdd review-base 20261221-l8a-os-reincidentes` e inspeciona
cada junção indicada com `git show --remerge-diff <merge>`. Confere também os trechos da DOCS
no local indicado do blob do documento no SHA publicado pelo PR.

Para a L7e, os dois títulos do TODO apontam para `b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`.
As provas são `rendered worker preserves PR arguments and awk input` e
`rendered run passes the selected mission`, ambas em `bash tests/check-worker.sh`.

## Pendências / Decisions for a Human

Nenhuma decisão humana surgiu nas jornadas.

## Riscos e não-feitos

- A #533 continua aberta. A rodada final de mutação recebe os IDs com lacunas. [Inventário da R8](record-I2.md)
- A adequação de `.claude/rules/anatomia-do-agente.md` segue para proposta em DOCS, conforme o plano.
- A suíte pulou três casos nativos do Codex pelo opt-in de `SDD_TEST_NATIVE_CODEX`.

## Achados fora de escopo

Nenhum achado fora do escopo confirmado no ciclo de QA.
