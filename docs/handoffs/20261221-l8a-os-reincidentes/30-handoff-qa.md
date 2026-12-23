---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a2a331-7002-7933-834c-40878ccbbc57
data: 2026-12-23 12:23
gate: "Em `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42`, `bash tests/run-all.sh` retornou rc 0 (`suite green`), 23 etapas, 154 sondas do worker, 1.040 âncoras do catálogo válidas e três casos nativos do Codex pulados pelo opt-in de `SDD_TEST_NATIVE_CODEX`. `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` retornou rc 0, com 14 Checks verdes e F2 imprimindo `1 1`. No PR simulado #412, `bash \"$qa_dir/repro.sh\"` (F1) retornou rc 0. O controle e a variante aplicada deram `ready <sha>` e o trecho divergente deu `not-ready docs`. `bash \"$qa_dir/reproduzir-f2.sh\"` (F2) retornou rc 0. O controle e o exemplo cercado deram `ready <sha>` com o SHA publicado exato. Relatório vazio, só com cabeçalho ou com pendência real (`pend` ou `✗`) deram rc 1 e `not-ready docs`. `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` retornou rc 0, com 50 casos, 12 controles e a #533 aberta."
qa_tested_head: 466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal revalidadas em `466dc1ee`. A suíte e os 14 Checks passaram.
Os dois achados da QA viraram F1 e F2. Ambos passaram, incluindo o exemplo cercado no F2.
Zero specs Playwright e zero decisões encaminhadas ao humano. A #533 segue aberta pelas lacunas da R8.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado neste checkout.
- **Último commit avaliado** `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42` (`docs(exec): registra a prova do F2 para a QA`).
- **Árvore de trabalho durante a avaliação** limpa.
- **Suíte** `bash tests/run-all.sh` → rc 0 (`suite green`), 23 etapas, 154 sondas do worker, 1.040 âncoras do catálogo válidas e três casos nativos do Codex pulados pelo opt-in de `SDD_TEST_NATIVE_CODEX`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram terminal, Git local e um dublê do GitHub.

## O que foi feito

Em `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` conferiu as 14 células `done`.
A QA repetiu a jornada de aplicação da DOCS no PR simulado #412 e a validação do inventário da R8.

| Incremento | Comando | Resultado no HEAD avaliado |
|---|---|---|
| F1 · `6e3cdbf9` e `dbac33da` | `bash tests/check-worker.sh` e o bloco do [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Check `1 1`. Controle e status mistos com tudo aplicado deram `ready <sha>`. Com o trecho pendente, rc 1 e divergência em `operations.md`. |
| R1 · `89f5f7a5` | `bash tests/check-worker.sh` e os casos `q-empty` e `q-header` do bloco do F2 | Check `1 1`. Relatório publicado vazio ou só com cabeçalho deu rc 1 e `has no readable drift checklist`. |
| R2 · `d5761ae1` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` e seus controles internos | Check `1`. O inventário real e a resolução só no vizinho deram rc 0. O item retirado ou resolvido em prosa deu rc 1. |
| R3 · `4c9f4089` | `bash tests/check-worker.sh` e os casos `q-applied`, `q-pend` e `q-cross` do bloco do F2 | Check `1 1`. Com todos os trechos aplicados, a checklist regular deu rc 0 e `ready <sha>`. `pend` e `✗` em linha da checklist real deram rc 1 e `not-ready docs` com o status e SHA publicados. |
| R4 · `877409a1` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` e `verify_open_issue` com variantes isoladas do item real | Check `1`. A citação em código foi aceita. A variante com a citação e a marca em prosa foi recusada com `a #533 tem marca de resolução no TODO`. |
| F2 · `ed8b6cf8` | `bash tests/check-worker.sh` e o bloco do [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) | Check `1 1`. O exemplo cercado liberou o SHA publicado quando todos os trechos foram aplicados. O sensor também confirmou a recusa de trecho divergente, pendência real e relatório com só o exemplo. |

`bash tests/check-todo.sh --anchors TODO.md` retornou rc 0, com 69 âncoras conferidas.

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
| [checkpoint.md](checkpoint.md) | Quatorze incrementos `done` com seus Checks e commits. |
| [record-I2.md](record-I2.md) | Inventário de 50 casos, 12 controles e lacunas nas saídas originais da R8. |
| [check-r8-record.py](check-r8-record.py) | Validação dos vínculos e do estado aberto da #533. |
| [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Reprodução terminal e retestes do defeito. |
| [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) | Reprodução original e reteste do falso bloqueio no PR simulado #412. |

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

## Boot da próxima fase

REVIEW começa pelo [checkpoint.md](checkpoint.md), com F2 concluído em `ed8b6cf8`.
Em `466dc1ee8059ef5e1fc63ec5fc6d5f90fd01ed42`, `bin/sdd review-base 20261221-l8a-os-reincidentes` devolveu
`base=d51cf907cb8a8f72b5b60448fffca30325e77345` a partir de `40-review-r2.md`.
Calcule o alcance no HEAD da rodada e inspecione com `git show --remerge-diff <merge>` cada junção indicada.

Repita `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` e a reprodução do
[F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs).
No PR simulado #412, confira o SHA publicado com todos os trechos aplicados e os diagnósticos
com pendência real, trecho divergente e checklist ausente. A reprodução do
[F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) cobre os status mistos.

Para R2 e R4, rode `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py`. O inventário confere os 50 casos e 12 controles
e mantém a #533 aberta. Para a L7e, as duas provas em `bash tests/check-worker.sh`
são `rendered worker preserves PR arguments and awk input` e `rendered run passes the selected mission`.
Ambas apontam para `b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`.

## Pendências / Decisions for a Human

Nenhuma decisão humana surgiu nas jornadas revalidadas.

## Riscos e não-feitos

- A #533 continua aberta conforme o critério de prova original. A rodada final de mutação recebe
  os IDs e os campos que faltam no [inventário da R8](record-I2.md#pendências-para-a-rodada-final-de-mutação).
- A adequação de `.claude/rules/anatomia-do-agente.md` segue para proposta em DOCS, conforme o plano.
- Três casos nativos do Codex ficaram fora desta execução pelo opt-in de `SDD_TEST_NATIVE_CODEX`.

## Achados fora de escopo

Nenhum achado novo fora de escopo foi confirmado. Os registros de evidência abertos pela REVIEW r2 ficam no [TODO.md](../../../TODO.md).
