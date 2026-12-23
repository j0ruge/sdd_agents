---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a2a427-dffe-7fa0-9790-4e0e3cd34d08
data: 2026-12-23 16:55
gate: "Em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`, `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/run-all.sh` retornou rc 0 (`suite green`), 23 etapas, 155 sondas do worker, 1.040 âncoras válidas e três casos nativos do Codex pulados pelo opt-in de `SDD_TEST_NATIVE_CODEX`. `python3 -B /tmp/l8a-qa-close-journeys.h4Oka33m/check-fresh-suite.py docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md /tmp/l8a-qa-close-final.3fbMIzln` retornou rc 0 com 15 Checks verdes. F1, F2 e R5 imprimiram `1 1`. No PR simulado #412, `bash \"$qa_dir/repro.sh\"` (F1) e `bash \"$qa_dir/reproduzir-f2.sh\"` (F2) retornaram rc 0. O worker liberou o SHA publicado com todos os trechos aplicados, inclusive com o exemplo cercado, e recusou trecho divergente, relatório vazio, cabeçalho isolado e pendência real. `bash \"$qa_dir/reproduzir-r5.sh\"` retornou rc 0. As duas variantes com quatro espaços e o controle com três deram `ready <sha>` com o SHA exato publicado. Uma pendência real e um trecho divergente deram rc 1 com `not-ready docs`. `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` retornou rc 0, com 50 casos, 12 controles e a #533 aberta."
qa_tested_head: facf4e05ef0522d99e1d4ed75643aadb7ba4f931
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal passaram no HEAD revisado. A suíte e os 15 Checks ficaram verdes.
O R5 passou nas duas variantes da REVIEW e no controle com três espaços. F1 e F2 passaram novamente.
Zero defeitos novos nas jornadas, zero specs, zero novos incrementos de conserto e zero decisões para o humano.
Uma divergência documental foi para o TODO. A #533 segue aberta pelas lacunas nas provas originais da R8.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Último commit avaliado** `facf4e05ef0522d99e1d4ed75643aadb7ba4f931` (`docs(qa): registra a lacuna do README sobre o reteste offline`).
- **Árvore de trabalho durante a avaliação** limpa.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/run-all.sh` → rc 0 (`suite green`), 23 etapas, 155 sondas do worker, 1.040 âncoras válidas e três casos nativos do Codex pulados pelo opt-in de `SDD_TEST_NATIVE_CODEX`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram terminal, Git local e `gh` simulado.

## O que foi feito

Em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`, `python3 -B /tmp/l8a-qa-close-journeys.h4Oka33m/check-fresh-suite.py docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md /tmp/l8a-qa-close-final.3fbMIzln` conferiu as 15 células `done`. Cada contagem de marcas usou a saída nova de sua etapa em `tests/run-all.sh` no mesmo SHA. Os Checks em Python rodaram diretamente.
A QA percorreu a aplicação da DOCS no PR simulado #412 e a validação do inventário da R8.

| Incremento | Comando ou caso | Resultado no HEAD avaliado |
|---|---|---|
| F1 · `6e3cdbf9` e `dbac33da` | Bloco do [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Check `1 1`. As duas variantes aplicadas devolveram o SHA publicado. O trecho divergente de `operations.md` bloqueou o PR. |
| R1 · `89f5f7a5` | `q-empty` e `q-header` do F2 | Check `1 1`. O relatório vazio e a checklist só com cabeçalho deram rc 1 e `has no readable drift checklist`. |
| R2 · `d5761ae1` e R4 · `877409a1` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` e `verify_open_issue` com variantes do item real em memória | Check `1` em cada célula. O inventário conferiu 50 casos e 12 controles. O item aberto e a marca citada em código passaram. A resolução em prosa e a retirada do item foram recusadas. |
| R3 · `4c9f4089` | `q-applied`, `q-pend` e `q-cross` do F2 | Check `1 1`. A aplicação completa liberou o SHA. `pend` e `✗` na checklist publicada deram rc 1 com diagnóstico do status. |
| F2 · `ed8b6cf8` | Bloco do [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) | Check `1 1`. O exemplo cercado preservou o `ready`. O sensor também confirmou a recusa com trecho divergente, pendência real ou somente o exemplo. |
| R5 · `f2eefe97` | Bloco do [R5](#r5--pr-ready-com-delimitadores-recuados) | Check `1 1`. As duas variantes da REVIEW e o controle com três espaços devolveram `ready` com o SHA exato. Os controles de pendência real e de trecho divergente deram rc 1. |

`bash tests/check-todo.sh --anchors TODO.md` retornou rc 0 com 70 âncoras conferidas.

A consulta `git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' facf4e05ef0522d99e1d4ed75643aadb7ba4f931 -- docs/qa/bugs`
retornou rc 1 e saída vazia. As duas células F1 e F2 apontam para as reproduções deste
handoff. O cadastro conserva os registros históricos.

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
| [checkpoint.md](checkpoint.md) | Quinze incrementos `done` com seus Checks e commits. |
| [record-I2.md](record-I2.md) | Inventário de 50 casos, 12 controles e lacunas nas saídas originais da R8. |
| [check-r8-record.py](check-r8-record.py) | Validação dos vínculos e do estado aberto da #533. |
| [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Reprodução terminal e retestes do defeito. |
| [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) | Reprodução original e reteste do falso bloqueio no PR simulado #412. |
| [R5](#r5--pr-ready-com-delimitadores-recuados) | Reprodução e reteste da abertura e do fechamento recuados. |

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
`dbac33da` passaram no reteste. A consulta ao cadastro de bugs consta no reteste mais recente.

**Reteste após R3 e R4.** Em `fb315f9f0f4ef070d014c96457358f98eacb2538`, o mesmo bloco retornou rc 0 e a célula F1 imprimiu `1 1`.
O controle e os dois cenários de status mistos devolveram as respostas esperadas no PR simulado.

```text
controle: head=168aec7411daa57736f9027600d98609bbccbb5a rc=0 ready 168aec7411daa57736f9027600d98609bbccbb5a
aplicado: head=ea0ef72d451098690ccdb3567ad32add2f68756e rc=0 ready ea0ef72d451098690ccdb3567ad32add2f68756e
pendente: head=9cfe7a4198173fe09ecc64d98939d13f0a9c95ef rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on 9cfe7a4198173fe09ecc64d98939d13f0a9c95ef
```

A consulta ao cadastro de bugs no mesmo SHA, a partir da raiz do kit, foi
`git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' fb315f9f0f4ef070d014c96457358f98eacb2538 -- docs/qa/bugs`.
Ela devolveu rc 1 e saída vazia. O F1 conserva a reprodução neste handoff.

**Reteste após F2.** Em `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42`, `bash "$qa_dir/repro.sh"` retornou rc 0 e o Check F1 imprimiu `1 1`.
Os SHAs da saída pertencem ao PR simulado.

~~~text
controle: head=3a0d4baba4876c4dbbab4e41adc5e77a4384cc3a rc=0 ready 3a0d4baba4876c4dbbab4e41adc5e77a4384cc3a
aplicado: head=45b38ff9b792b27ae7d0ee878b644ea0df4d2e54 rc=0 ready 45b38ff9b792b27ae7d0ee878b644ea0df4d2e54
pendente: head=d5afe07414400488f65d63fa24895b72e304c6d6 rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on d5afe07414400488f65d63fa24895b72e304c6d6
~~~

A consulta ao cadastro de bugs do SHA avaliado foi
`git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' 466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42 -- docs/qa/bugs`.
O comando devolveu rc 1 e saída vazia. Os vínculos de F1 e F2 apontam para este handoff.

**Reteste após R5.** Em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`, `bash "$qa_dir/repro.sh"` retornou rc 0. O Check F1 imprimiu `1 1`.
Os SHAs abaixo pertencem ao PR simulado.

~~~text
controle: head=791b8f44bb53f5a43ab2a000dd0902196f0c381c rc=0 ready 791b8f44bb53f5a43ab2a000dd0902196f0c381c
aplicado: head=3e559b55d71125f50e4099cf850045268d56d4c6 rc=0 ready 3e559b55d71125f50e4099cf850045268d56d4c6
pendente: head=4e1d1c19f352282f4ff01e8bf7710200148adee8 rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on 4e1d1c19f352282f4ff01e8bf7710200148adee8
~~~

### F2 — pr-ready lê um exemplo cercado como checklist da DOCS

**Jornada.** O responsável publica `45-docs.md` com todos os trechos aplicados e um exemplo
de preenchimento em bloco de código antes da checklist real. O worker deve confirmar o
HEAD publicado do PR, com revisão e recibo já válidos.

**Comando e entrada.** Na raiz do kit, execute o bloco para montar o PR simulado #412
com Git local e `gh` dublê. O caso `q-applied-example` conserva o relatório do controle
`q-applied` e acrescenta apenas a seção ilustrativa antes de `## Drift checklist`.
O ponto de entrada é `bin/sdd-worker pr-ready <diretório-da-missão> 412`.

```bash
qa_dir="$(mktemp -d /tmp/l8a-f2.XXXXXXXX)" || exit
export L8A_QA_ROOT="$PWD"
{
  sed -e '/^# Check the complete set of documents/,$d' \
    -e 's|^\. .*isolate-git\.sh"$|. "$L8A_QA_ROOT/tests/isolate-git.sh"|' \
    -e 's|^ROOT=.*|ROOT="$L8A_QA_ROOT"|' tests/check-worker.sh
  cat <<'REPRO'
run_docs() {
  PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/$1" worker pr-ready "$MD" "$PRN"
  printf '%s: head=%s rc=%s %s\n' "$1" "$HEADNOW" "$W_RC" "$W_OUT"
}

docs_world q-applied "$docs_first" "$docs_second" "$docs_other"
run_docs q-applied
[ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ] || exit 2

for report in q-empty q-header q-pend q-cross; do
  case "$report" in
    q-empty) : > "$BOX/qa-docs.md" ;;
    q-header) printf '%s\n' '## Drift checklist' '' '| Area | Document | Evidence | Status |' '|---|---|---|---|' > "$BOX/qa-docs.md" ;;
    q-pend) sed '/^| Operations |/a\| Tests | README.md | Awaiting review | pend |' "$docs_report" > "$BOX/qa-docs.md" ;;
    q-cross) sed '/^| Operations |/a\| Tests | README.md | Awaiting review | ✗ |' "$docs_report" > "$BOX/qa-docs.md" ;;
  esac
  docs_world "$report" "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-docs.md"
  run_docs "$report"
  [ "$W_RC" = 1 ] && [[ "$W_OUT" == "not-ready docs: "*" on $HEADNOW" ]] || exit 2
done

{
  printf '%s\n' '## Exemplo de preenchimento' '' '~~~md' \
    '| Area | Document | Evidence | Status |' '|---|---|---|---|' \
    '| Example | README.md | Awaiting review | pend |' '~~~' ''
  cat "$docs_report"
} > "$BOX/qa-docs-example.md"
docs_world q-applied-example "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-docs-example.md"
run_docs q-applied-example
[ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ]
REPRO
} > "$qa_dir/reproduzir-f2.sh"
bash "$qa_dir/reproduzir-f2.sh"
```

**Observado** em `fb315f9f0f4ef070d014c96457358f98eacb2538`. A reprodução retornou rc 1 no exemplo cercado.
Os SHAs da saída pertencem ao PR simulado.

```text
q-applied: head=aa0555a03eeef705beeadbc822b1f03c6ec24ee1 rc=0 ready aa0555a03eeef705beeadbc822b1f03c6ec24ee1
q-empty: head=1645e76f589f5ccfa4dcd63ed266481298f4989c rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 1645e76f589f5ccfa4dcd63ed266481298f4989c
q-header: head=d9af7df1376f6bd5d9858fa7630667fa8a1129e2 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on d9af7df1376f6bd5d9858fa7630667fa8a1129e2
q-pend: head=d63bf77ea34ec80cc3fd2a4c6e10a36cbe6671e7 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on d63bf77ea34ec80cc3fd2a4c6e10a36cbe6671e7
q-cross: head=761666bab8fd23de972b816f2455230b52409592 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (✗) on 761666bab8fd23de972b816f2455230b52409592
q-applied-example: head=0c58d674ea1ab0ea1a78a53c2cab5e3347978d8d rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on 0c58d674ea1ab0ea1a78a53c2cab5e3347978d8d
```

O leitor `docs_checklist_rows` começa na primeira linha de tabela que contém `Status`,
inclusive dentro de uma cerca. A primeira linha fora da tabela encerra a leitura antes
da checklist real. Para isolar a causa, enviei pela entrada padrão de
`bin/sdd _docs-proof-input proposals` uma tabela cercada com `pend` seguida de uma
checklist real com `⛔`. A saída foi
`P|pend`. Ao enviar apenas a checklist real, a saída foi `B|.claude/rules/contract.md`. [Leitor da checklist](../../../bin/sdd#L2528)

**Esperado.** Com o exemplo cercado e todos os trechos aplicados, rc 0 e exatamente
`ready <sha>` para o HEAD publicado. O exemplo deve ser ignorado mesmo se trouxer o
cabeçalho `Status`. A linha `pend` ou `✗` da checklist real deve continuar produzindo
rc 1 e `not-ready docs`. Se só houver o exemplo cercado, o resultado deve continuar
sendo a recusa por ausência de checklist legível.

**Reteste.** O conserto `ed8b6cf8a7efeca0d35e8159f06c2607f6dffb6d` passou em `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42`.
O mesmo bloco de reprodução, `bash "$qa_dir/reproduzir-f2.sh"`, retornou rc 0.
`q-applied-example` mudou de rc 1 para rc 0 e devolveu exatamente `ready <sha>` para o HEAD publicado.
O controle aplicado continuou verde e as quatro variantes inválidas continuaram com rc 1.
Os SHAs da saída pertencem ao PR simulado.

~~~text
q-applied: head=95d51738f6c935881999ea6c3a69583391bc0fe1 rc=0 ready 95d51738f6c935881999ea6c3a69583391bc0fe1
q-empty: head=d8adfe26fd8ef00cc4b93a7ba7ab46b3bab77950 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on d8adfe26fd8ef00cc4b93a7ba7ab46b3bab77950
q-header: head=852d9701e5f2ad1974dcae25b86f87a3f4c4c403 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 852d9701e5f2ad1974dcae25b86f87a3f4c4c403
q-pend: head=725286d9b7b93d5b18c2c0ead3e6617f8d87dc43 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on 725286d9b7b93d5b18c2c0ead3e6617f8d87dc43
q-cross: head=289f9ff9678dc0cf5ac7c6ced0d509ee4c7a6385 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (✗) on 289f9ff9678dc0cf5ac7c6ced0d509ee4c7a6385
q-applied-example: head=372e97ba80a9047333a066566c6a6402f951393f rc=0 ready 372e97ba80a9047333a066566c6a6402f951393f
~~~

O Check F2 imprimiu `1 1` em `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`. Em `bash tests/check-worker.sh`,
a regressão inclui cercas de til e de crase, trecho divergente, pendência na checklist real
e relatório com apenas o exemplo. Na sondagem do leitor, `bin/sdd _docs-proof-input proposals`
retornou rc 0 e `B|.claude/rules/contract.md` para a mesma entrada que antes retornava `P|pend`.

**Reteste após R5.** Em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`, `bash "$qa_dir/reproduzir-f2.sh"` retornou rc 0. O Check F2 imprimiu `1 1`.
Os SHAs abaixo pertencem ao PR simulado.

~~~text
q-applied: head=8a2fedc170878f31971b2eb4f10da368ef183215 rc=0 ready 8a2fedc170878f31971b2eb4f10da368ef183215
q-empty: head=3a3b031ce488af974f69e9d386d9ceaa894a7ec7 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 3a3b031ce488af974f69e9d386d9ceaa894a7ec7
q-header: head=6718792c4e21753a7bc485ed54943af0eb6d8090 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 6718792c4e21753a7bc485ed54943af0eb6d8090
q-pend: head=daa8ba74c3dd7ac7b150eb5b3abcfbcd570af609 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on daa8ba74c3dd7ac7b150eb5b3abcfbcd570af609
q-cross: head=4b479b850aaf8f22734cf3d19770306d80a61840 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (✗) on 4b479b850aaf8f22734cf3d19770306d80a61840
q-applied-example: head=03a99e4657f6dceacf6fdb40f24cbf7517d6c04a rc=0 ready 03a99e4657f6dceacf6fdb40f24cbf7517d6c04a
~~~

### R5 — pr-ready com delimitadores recuados

**Jornada.** No PR simulado #412, o responsável publica `45-docs.md` com todos os trechos
aplicados, revisão e recibo válidos. Em `qa-open`, quatro espaços antes de `~~~md` formam um
exemplo de código indentado antes da checklist. Em `qa-close`, quatro espaços antes do til
interno preservam a cerca externa ao redor do `pend` ilustrativo. `qa-three` recua os
delimitadores externos três espaços. O [achado 1 da REVIEW](40-review-r3.md#achados-da-rodada)
registra as duas recusas anteriores ao conserto `f2eefe97`.

**Comando e entrada.** Na raiz do kit, o bloco monta os cinco relatórios e exercita
`bin/sdd-worker pr-ready <diretório-da-missão> 412` com Git local e `gh` simulado.

```bash
qa_dir="$(mktemp -d /tmp/l8a-r5.XXXXXXXX)" || exit
export L8A_QA_ROOT="$PWD"
{
  sed -e '/^# Check the complete set of documents/,$d' \
    -e 's|^\. .*isolate-git\.sh"$|. "$L8A_QA_ROOT/tests/isolate-git.sh"|' \
    -e 's|^ROOT=.*|ROOT="$L8A_QA_ROOT"|' tests/check-worker.sh
  cat <<'REPRO'
run_docs() {
  PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/$1" worker pr-ready "$MD" "$PRN"
  printf '%s: head=%s rc=%s %s\n' "$1" "$HEADNOW" "$W_RC" "$W_OUT"
}

printf '%s\n' '## Example of a Markdown opener' '' '    ~~~md' '' > "$BOX/qa-open.md"
printf '%s\n' '~~~md' '    ~~~' '| Area | Document | Evidence | Status |' \
  '|---|---|---|---|' '| Example | README.md | Awaiting review | pend |' '~~~' '' > "$BOX/qa-close.md"
sed -e 's/^~~~md$/   ~~~md/' -e 's/^~~~$/   ~~~/' "$BOX/qa-close.md" > "$BOX/qa-three.md"

for example in qa-open qa-close qa-three; do
  cat "$BOX/$example.md" "$docs_report" > "$BOX/qa-r5.md"
  docs_world "$example" "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-r5.md"
  run_docs "$example"
  [ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ] || exit 1
done

{
  cat "$BOX/qa-close.md"
  sed '/^| Operations |/a\| Tests | README.md | Awaiting review | pend |' "$docs_report"
} > "$BOX/qa-r5-pending.md"
docs_world qa-real-pending "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-r5-pending.md"
run_docs qa-real-pending
[ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status (pend) on $HEADNOW" ] || exit 1

docs_world qa-stale-excerpt "$docs_first" "$docs_second" "$docs_old_other" "$BOX/qa-r5.md"
run_docs qa-stale-excerpt
[ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready docs: $docs_b (excerpt 1 differs at its published location) on $HEADNOW" ]
REPRO
} > "$qa_dir/reproduzir-r5.sh"
bash "$qa_dir/reproduzir-r5.sh"
```

**Esperado e observado.** Em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`, `bash "$qa_dir/reproduzir-r5.sh"` retornou rc 0.
As três variantes aplicadas devolveram o SHA publicado exato. As duas recusas esperadas
identificaram a pendência real na checklist e o primeiro trecho divergente de `operations.md`.
O Check R5 imprimiu `1 1`. Os SHAs abaixo pertencem ao PR simulado.

~~~text
qa-open: head=0d4aabc7b2b84dd9829bb1b22788e5cf9252422a rc=0 ready 0d4aabc7b2b84dd9829bb1b22788e5cf9252422a
qa-close: head=db4e7b06e312c2937f18270bbf0cdda7bdd824ea rc=0 ready db4e7b06e312c2937f18270bbf0cdda7bdd824ea
qa-three: head=cf60a0495b8106e0c333cf0e6ec736f9edb2f6f4 rc=0 ready cf60a0495b8106e0c333cf0e6ec736f9edb2f6f4
qa-real-pending: head=961435be903e8235436a5bbda246c82372177547 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on 961435be903e8235436a5bbda246c82372177547
qa-stale-excerpt: head=25da38581de24a2ba7dd10758088341111ec4ace rc=1 not-ready docs: .claude/rules/operations.md (excerpt 1 differs at its published location) on 25da38581de24a2ba7dd10758088341111ec4ace
~~~

## Boot da próxima fase

Leia o [checkpoint.md](checkpoint.md) e o [achado 1 da REVIEW r3](40-review-r3.md#achados-da-rodada).
No HEAD avaliado, `bin/sdd review-base 20261221-l8a-os-reincidentes` devolveu
`base=5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1`, da r3. Recalcule o alcance no HEAD da rodada.
Confira `git show f2eefe97 -- bin/sdd tests/check-worker.sh` e repita a reprodução do
[R5](#r5--pr-ready-com-delimitadores-recuados). Ela deve liberar o SHA com a checklist válida
e recusar pendência real ou trecho divergente. [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos)
e [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) mantêm as reproduções de origem.

`SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` mede todos os incrementos. Para R2 e R4, `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` confere os 50 casos, os 12 controles e o título aberto da #533.
Para o item compartilhado com a L7e, as duas provas de I7 em `bash tests/check-worker.sh`
são `rendered worker preserves PR arguments and awk input` e `rendered run passes the selected mission`.
As duas apontam para `b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`.

## Pendências / Decisions for a Human

Nenhuma decisão humana surgiu nas jornadas revalidadas.

## Riscos e não-feitos

- Na rodada paralela, I3, I5 e I6 retornaram rc 1 após exceder o prazo da fixture headless. A suíte simultânea registrou falhas de autonomia. O veredito usa a suíte repetida sem concorrência e as asserções conferidas sobre essa saída.
- A #533 segue aberta. Os campos sem prova original seguem discriminados por caso e controle para a rodada final de mutação. [Inventário da R8](record-I2.md#pendências-para-a-rodada-final-de-mutação)
- A adequação de `.claude/rules/anatomia-do-agente.md` segue para proposta em DOCS conforme o plano.
- Três casos nativos do Codex ficaram fora desta execução pelo opt-in de `SDD_TEST_NATIVE_CODEX`.

## Achados fora de escopo

O README do cadastro atribui a edição de `Status:` só às skills. A seção 4 do
`sdd-qa` manda registrar `verified` no bug vinculado quando o Check e a jornada passam na
rota offline. A divergência foi registrada na seção Comentário e registro do TODO.
[README do cadastro](../../qa/README.md#relationship-with-the-sdd-pipeline) · [Instruções de QA](../../../agents/sdd-qa.md) · [TODO.md](../../../TODO.md)

O registro sobre a saída da busca de símbolos da REVIEW r1 segue na mesma seção do TODO.
