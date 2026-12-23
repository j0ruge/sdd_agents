---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a2a0e1-98a3-7800-b76d-dd2a727f73ba
data: 2026-12-23 01:24
gate: "Em `c88053334ad0b17481e8911045a1c936fc566641`, `bash tests/run-all.sh` retornou rc 0 (`suite green`, 23 etapas, 152 sondas do worker e três casos nativos do Codex pulados pelo opt-in). `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` retornou rc 0 com 11 Checks verdes. F1 e R1 imprimiram `1 1` e R2 imprimiu `1`. `bash \"$qa_dir/repro.sh\"` no F1 devolveu rc 0, com `ready <sha>` nos casos de controle e aplicado e `not-ready docs` no trecho pendente. `bash tests/check-worker.sh` confirmou que `pr-ready` no PR simulado #412 devolveu `not-ready docs` para `45-docs.md` vazio e só com cabeçalho, e `ready <sha>` com todos os trechos aplicados. `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` devolveu rc 0 com 50 casos, 12 controles e a #533 aberta. Em cópia isolada, devolveu rc 1 para item retirado ou resolvido e rc 0 com resolução só no vizinho."
qa_tested_head: c88053334ad0b17481e8911045a1c936fc566641
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal revalidadas após R2 em `c8805333`.
No ciclo, um defeito de lógica virou o F1 e passou no reteste. Esta volta teve zero achados novos.
A suíte e os 11 Checks passaram, incluindo as duas correções da REVIEW.
Zero specs Playwright e zero decisões encaminhadas ao humano. A #533 segue aberta pelas lacunas da R8.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado neste checkout.
- **Último commit avaliado** `c88053334ad0b17481e8911045a1c936fc566641` (`docs(exec): registra o reteste e fecha os incrementos da L8a`).
- **Árvore de trabalho durante a avaliação** limpa.
- **Suíte** `bash tests/run-all.sh` → rc 0, `suite green`, 23 etapas e 152 sondas do worker.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram o terminal, Git local e um dublê do GitHub.

## O que foi feito

Em `c88053334ad0b17481e8911045a1c936fc566641`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` conferiu as 11 células `done`.
A QA repetiu a jornada de aplicação da DOCS no PR simulado #412 e a validação do inventário da R8.

| Incremento | Comando | Resultado no HEAD avaliado |
|---|---|---|
| F1 · `6e3cdbf9` e `dbac33da` | `bash tests/check-worker.sh` e o bloco do [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Check `1 1`. Controle e status mistos com tudo aplicado deram `ready <sha>`. Com o trecho ⛔ pendente, rc 1 e divergência em `operations.md`. |
| R1 · `89f5f7a5` | `bash tests/check-worker.sh` e `bin/sdd-worker pr-ready <diretório-da-missão> 412` na mesma fixture | Check `1 1`. Com redação antiga, rc 1 e os dois documentos listados. Com `45-docs.md` publicado vazio ou só com cabeçalho, rc 1 e `not-ready docs` com o caminho e `has no readable drift checklist`. Com os trechos nos locais indicados, rc 0 e `ready 3ace6bbb1abc8f55950b8db824b910d1a9a9d003`, o HEAD publicado na fixture. |
| R2 · `d5761ae1` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` na árvore avaliada e numa cópia dos arquivos lidos pelo verificador | Check `1`. O TODO original e a variante com resolução só no vizinho deram rc 0. Retirar a #533 deu rc 1 com `a #533 deve constar uma única vez como item aberto do TODO`. Inserir `RESOLVED by 24f1523f` no próprio item deu rc 1 com `a #533 tem marca de resolução no TODO`. |

`bash tests/check-todo.sh --anchors TODO.md` retornou rc 0, com 67 âncoras conferidas.

### Primeira passagem e reteste anterior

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
| [checkpoint.md](checkpoint.md) | Onze incrementos `done`, incluindo F1, R1 e R2 com suas provas. |
| [record-I2.md](record-I2.md) | Inventário de 50 casos, 12 controles e lacunas nas saídas originais da R8. |
| [check-r8-record.py](check-r8-record.py) | Validação dos vínculos e do estado aberto da #533. |
| [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Reprodução terminal e retestes do defeito. |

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

**Reteste após R1 e R2.** Em `c88053334ad0b17481e8911045a1c936fc566641`, o mesmo bloco retornou rc 0.
O controle e a variante aplicada devolveram `ready` com o SHA exato do PR simulado. Na variante
pendente, o worker retornou rc 1 e identificou o primeiro trecho de `operations.md` como divergente
no local publicado.

~~~text
controle: head=303ed0fd82388d88ab1600df7d33b6cd572416bf rc=0 ready 303ed0fd82388d88ab1600df7d33b6cd572416bf
aplicado: head=b95865a3980d536026e0f5654000b5d56150a726 rc=0 ready b95865a3980d536026e0f5654000b5d56150a726
pendente: head=a289879fc2635cc7e3c8e2d70a4fca3e0f66a62a rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on a289879fc2635cc7e3c8e2d70a4fca3e0f66a62a
~~~

A célula F1 voltou a imprimir `1 1`. O conserto em `6e3cdbf9` e o isolamento da fixture em
`dbac33da` passaram no reteste. O F1 está registrado nesta entrada e o cadastro de `docs/qa/bugs/`
tem zero bugs abertos vinculados a ele.

## Boot da próxima fase

A REVIEW começa por [checkpoint.md](checkpoint.md) e pelos resultados de F1, R1 e R2
neste handoff. Rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`.
O R1 deve recusar o relatório publicado vazio ou só com cabeçalho, mantendo o caso aplicado
verde. O R2 deve aceitar o inventário com a #533 aberta e recusar em cópia isolada a retirada do
item ou a marca de resolução no seu corpo. O [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos)
conserva a reprodução dos status mistos.

`bin/sdd review-base 20261221-l8a-os-reincidentes` retornou
`base=8df0bbe99443f59f813af9eca63cfffc6ef413b6` em `c8805333`.
Na próxima rodada, inspecione cada junção indicada com `git show --remerge-diff <merge>`.
Para a L7e, os dois títulos do TODO apontam para
`b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`. As duas provas em `bash tests/check-worker.sh`
são `rendered worker preserves PR arguments and awk input` e `rendered run passes the selected mission`.

## Pendências / Decisions for a Human

Nenhuma decisão humana surgiu nas jornadas revalidadas.

## Riscos e não-feitos

- A #533 continua aberta conforme o critério de prova original. A rodada final de mutação recebe
  os IDs e os campos que faltam no [inventário da R8](record-I2.md#pendências-para-a-rodada-final-de-mutação).
- A adequação de `.claude/rules/anatomia-do-agente.md` segue para proposta em DOCS, conforme o plano.
- Três casos nativos do Codex ficaram fora desta execução pelo opt-in de `SDD_TEST_NATIVE_CODEX`.

## Achados fora de escopo

Nenhum achado fora de escopo confirmado no ciclo de QA.
