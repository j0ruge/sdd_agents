---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a29e4d-c2a4-7b31-8b24-fc8d00120879
data: 2026-12-22 13:02
gate: "No SHA 3fbaf2c1a66dc97961f27b81f82a0986a3ff0270, tests/run-all.sh retornou rc 0 (suite green, 23 etapas). bash tests/check-gates.sh confirmou a r10 no checkout literal, o delta com junções oficiais e a rodada integral por merge alheio. bash tests/check-worker.sh confirmou o briefing com os SHAs, a navegação do guia, o aviso de cota sem disposição, o bloqueio da DOCS parcial, o PR e o awk preservados e o lançamento da missão selecionada. python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup retornou rc 0 antes e depois da retirada simulada do TODO. python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py retornou rc 0 com 50 casos e 12 controles inventariados. bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md confirmou oito Checks. O bloco de reprodução do F1 retornou rc 1 e registrou a recusa indevida de pr-ready com o trecho aplicado."
qa_tested_head: 3fbaf2c1a66dc97961f27b81f82a0986a3ff0270
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A QA percorreu nove jornadas e verificações locais, confirmou um defeito de lógica em `pr-ready` e abriu o `F1` para o executor.
A suíte e os oito Checks da entrega passaram. O reteste do `F1` fica para a volta da QA.
Foram produzidos zero specs Playwright e encaminhadas zero decisões ao humano. A #533 segue aberta pelas lacunas nas saídas originais.

## Estado do repo

- **Branch:** `codex/l8a-os-reincidentes`, sem upstream configurado neste checkout.
- **Último commit avaliado:** `3fbaf2c1a66dc97961f27b81f82a0986a3ff0270` `docs(exec): entrega as provas da L8a à QA`.
- **Working tree:** sem alterações versionadas no início da avaliação.
- **Suíte:** `tests/run-all.sh` → rc 0, `suite green`, 23 etapas, 149 sondas do worker e 3 casos nativos do Codex pulados porque `SDD_TEST_NATIVE_CODEX` não estava definido.
- **E2E:** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas foram exercitadas com Git e dublês locais.

## O que foi feito

Todos os comandos desta seção rodaram no SHA indicado em `qa_tested_head`. O comando
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`
retornou rc 0 com os oito Checks `done` verdes.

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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Oito entregas verificadas e `F1` em `pending`. |
| [record-I2.md](record-I2.md) | Cobertura dos casos e controles da R8 e relação das lacunas originais. |
| [30-handoff-qa.md](30-handoff-qa.md#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Reprodução terminal do `F1`. |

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

**Reteste.** Pendente. EXEC integra a regressão em `tests/check-worker.sh` e demonstra a falha
antes do conserto. Na volta, QA executa o Check e repete as variantes pelo verbo público.

## Boot da próxima fase

EXEC lê [checkpoint.md](checkpoint.md) e a reprodução do [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos).
O Check exige uma asserção para a aplicação comprovada e outra para a recusa do trecho ainda pendente.
Depois do reteste de QA, REVIEW confere a decisão de base e os diffs de junção com `git show --remerge-diff <merge>`,
além de conferir os trechos da DOCS no SHA do PR.

Para a L7e, os dois títulos do TODO apontam para
`b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`. As provas são `rendered worker preserves PR arguments and awk input`
e `rendered run passes the selected mission`, ambas em `bash tests/check-worker.sh`.

## Pendências / Decisions for a Human

Nenhuma decisão humana surgiu nas jornadas.

## Riscos e não-feitos

- O `F1` aguarda conserto e reteste no terminal.
- A #533 continua aberta. A rodada final de mutação recebe os IDs com lacunas listados em [record-I2.md](record-I2.md).
- A adequação de `.claude/rules/anatomia-do-agente.md` segue para proposta em DOCS, conforme o plano.
- As sondas do worker usaram dublês locais de GitHub e da renderização do comando. A suíte manteve o opt-in dos casos nativos do Codex.

## Achados fora de escopo

Nenhum achado fora do escopo confirmado nesta sessão.
