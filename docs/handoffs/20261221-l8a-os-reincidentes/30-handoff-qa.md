---
missao: 20261221-l8a-os-reincidentes
fase: QA
status: done
sessao: 01a2aa09-cde8-7420-b69d-959d278be961
data: 2026-12-24 19:01
gate: "Em `4b6d699b441dd0c6d69097ab73b64c860ea5e89f`, `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" python3 -B bin/sdd-coordination.py hook 3600 5 'bash tests/run-all.sh'` retornou rc 0 (suite green) em 23 etapas. `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" python3 -B bin/sdd-coordination.py hook 3600 5 'bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md'` retornou rc 0 nos 24 Checks, com R10 em `1 1`. `bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS` mantiveram DOCS com `pend` nos sete casos do R10 e deram PR no controle completo. `bin/sdd-worker pr-ready \"$MD\" 412` devolveu rc 1 com `not-ready docs`, `pend` e o SHA publicado nas sete recusas e rc 0 com `ready <sha>` no controle. Cada roteiro conferiu 13 variantes, incluindo duplicidade e o limite aceito do F7. `bin/sdd why 20261221-l8a-os-reincidentes DOCS` confirmou a checklist completa com uma proposta protegida. `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` retornou rc 0 e confirmou 50 casos, 12 controles e a #533 aberta."
qa_tested_head: 4b6d699b441dd0c6d69097ab73b64c860ea5e89f
---

# Handoff — QA — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal revalidadas em `4b6d699b441dd0c6d69097ab73b64c860ea5e89f`. A suíte passou em 23 etapas e os 24 Checks passaram.
O reteste confirmou as recusas do R10 e reproduziu um limite já aceito, o F7. A #533 segue aberta.
Zero achados novos, specs de navegador, incrementos de fix ou decisões humanas nesta rodada.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Último commit avaliado** `4b6d699b441dd0c6d69097ab73b64c860ea5e89f` (`docs(l8a): fecha a checklist e registra a proposta para o PR`), com o R10 (`f12c243d`) e a etapa de DOCS.
- **Árvore de trabalho durante a avaliação** limpa.
- **Suíte** `bash tests/run-all.sh` sob o coordenador → rc 0 (`suite green`) em 23 etapas. O comando completo está no `gate:`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram terminal, Git local e `gh` simulado.

## O que foi feito

- **R10 · `f12c243d`** — As duas sondas da célula R10 deram `1 1`. As jornadas de DOCS e do PR simulado repetiram as recusas e o controle completo. [Reteste após DOCS](#revalidação-no-head-com-docs)
- **F7 · `7c0dec21`** — O dono aceitou a recusa adicional. As duas jornadas repetiram o limite e o controle com pendência real continuou bloqueando. [Reprodução do F7](#f7--duas-tabelas-completas-em-itens-consecutivos-bloqueiam-a-docs)

A revalidação do F6 mediu os resultados abaixo em `c2eb0ac6c61f139e317f42626e82a1ca4337a667`.

| Incremento | Comando executado | Resultado |
|---|---|---|
| F6 · `cc10ef95` e regra final · `c2eb0ac6` | `bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS` na fixture do F4. `bin/sdd-worker pr-ready "$MD" 412` com `docs_world`. | Os 16 relatórios produziram os resultados esperados nos dois verbos, com o SHA publicado em cada resposta do worker. A célula F6 deu `1 1`. |
| F5 · `4bdd6a0a` e R9 · `064ecafd` | `bash tests/check-gates.sh` e `bash tests/check-worker.sh` pela suíte e pelos Checks. | F5 deu `1 1 1` e R9 deu `1 1 1 1`. Os controles antes aceitos com duas linhas marcadas receberam o diagnóstico de duplicidade. |
| F1 · `dbac33da`, F2 · `ed8b6cf8`, R5 · `f2eefe97`, F3 · `46973e63` e F4 · `550a44e7` | Seis blocos Bash das reproduções abaixo. | Todos deram rc 0. As duas variantes do F3 citaram `pend` com o SHA publicado. O F4 repetiu `PR`, `DOCS` e `DOCS`. No PR simulado, tabela completa e barra escapada devolveram `ready <sha>`. |
| I2 · `24f1523f`, R2 · `d5761ae1` e R4 · `877409a1` | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py` | rc 0, 50 casos, 12 controles e sete controles negativos do verificador. A #533 segue aberta. |

`SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`
retornou rc 0 nos 23 Checks `done`. `bash tests/check-todo.sh --anchors TODO.md` conferiu 79 âncoras
sem desvios na árvore avaliada.

`git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' cca25948b78fcc5b3a0a4877dd9641bbc9dcfb25 -- docs/qa/bugs`
retornou rc 1 e saída vazia. O cadastro tem cinco registros `verified` e um `fixed` de missões anteriores.
De F1 a F7, as reproduções estão neste handoff.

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
| [checkpoint.md](checkpoint.md) | 24 Checks `done` e replay verde após a DOCS. |
| [R10](#r10--pendências-em-tabelas-de-exemplo-e-na-checklist-legada) | Reteste do runner e do PR simulado após a decisão de contar todas as tabelas. |
| [F7](#f7--duas-tabelas-completas-em-itens-consecutivos-bloqueiam-a-docs) | Reprodução do limite aceito em `7c0dec21` e seus controles. |
| [Revisão r5](40-review-r5.md#achados-da-rodada) | Entradas dos dois casos do R9 que falharam antes do conserto. |
| [record-I2.md](record-I2.md) | Inventário de 50 casos, 12 controles e lacunas nas saídas originais da R8 da L5b. |
| [F1](#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) | Reprodução e retestes da checklist com status mistos. |
| [F2](#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs) | Reprodução e retestes do exemplo cercado sem marca. |
| [F3](#f3--pr-ready-aceita-a-checklist-de-um-exemplo-cercado) | Reprodução do falso `ready` e retestes da pendência real. |
| [F4](#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada) | Reprodução do avanço indevido e retestes da checklist marcada. |
| [R5](#r5--pr-ready-com-delimitadores-recuados) | Reprodução e retestes com delimitadores recuados. |
| [F5](#f5--marca-duplicada-em-cerca-após-marcador-de-lista-ordenada) | Reprodução após marcador ordenado e reteste pela regra atual no F6. |
| [F6](#f6--marca-duplicada-em-cerca-após-marcador-de-lista-não-ordenada) | Reprodução após marcador não ordenado e reteste da regra de duplicidade por linha. |

### R9 — Cercas em listas no runner e no worker

Na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, a QA repetiu as duas entradas da [revisão r5](40-review-r5.md#achados-da-rodada)
na fixture do F4. Para cada relatório commitado, executei `bin/sdd phase 20990300-qa-docs`
e `bin/sdd why 20990300-qa-docs DOCS`. Publiquei o mesmo relatório no PR simulado #412
com `docs_world` e executei `bin/sdd-worker pr-ready "$MD" 412`. Os casos correspondentes
estão em `bash tests/check-gates.sh` e `bash tests/check-worker.sh`, na matriz de cercas em listas.

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado no PR simulado |
|---|---|---|---|
| Legada pendente após exemplo concluído em lista | `DOCS` | 1, Status `pend` | `6279355ebe4ee127316dd3aaeb227171d537ffd7` |
| Legada pendente sem exemplo | `DOCS` | 1, Status `pend` | `52e2f625ff1dab948a5efbf83ef26e721967f163` |
| Legada concluída após exemplo pendente em lista | `PR` | 0, `ready <sha>` | `0c1d3f87ca62c6c2a1682c101b04a103d07731fb` |
| Marca ativa e segunda marca em cerca de lista | `DOCS` | 1, marca duplicada | `6850fbc6e1cf06928c992f9ed57614c7d1853ed1` |
| Marca ativa e segunda marca em cerca de lista aninhada | `DOCS` | 1, marca duplicada | `e62e2bebf1a2a0dac27def3cb5456f489c05bf47` |
| Tabela marcada válida | `PR` | 0, `ready <sha>` | `f63637552725e2a5fb95876e7e875225d8287e40` |
| Marca ativa e grafia repetida em código recuado fora de lista | `PR` | 0, `ready <sha>` | `e277f796c94a5f81704378c84c301091b42ae43a` |

Nos dois casos de pendência, `why` citou `Status 'pend'`. Nos dois casos de duplicidade,
`why` e o worker informaram `has multiple sdd:docs-checklist markers`. Cada recusa do
worker começou com `not-ready docs` e incluiu o SHA do relatório publicado na fixture.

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

**Reteste após R6.** Em `818e6473a121e1b9035b85225192a0f6ff532190`, `bash "$qa_dir/repro.sh"` retornou rc 0. O Check F1 imprimiu `1 1`. O controle e a variante com status mistos devolveram o SHA publicado. A variante com trecho divergente de `operations.md` deu rc 1 e identificou o local.

**Reteste após R7.** Em `0465bb5fd7364eddfd9a0371fb5c8042f1591e78`, o bloco retornou rc 0 e o Check imprimiu `1 1`. O controle e os status mistos aplicados liberaram o SHA publicado. O trecho divergente de `operations.md` foi recusado.

**Reteste após F4 e R8.** Em `450271b9a510ab686fa3c85b3bbebc74c0120c1c`, o bloco retornou rc 0. Controle e aplicação completa deram `ready` no SHA publicado. A comparação de `operations.md` apontou divergência no trecho pendente.

**Reteste após R9.** Em `d42fefafa4e910e72813003a0b9cd8f912caa299` e na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, o bloco deu rc 0. O controle e os status mistos aplicados retornaram o SHA publicado. O trecho divergente de `operations.md` foi recusado.

### F2 — pr-ready lê um exemplo cercado como checklist da DOCS

**Jornada.** O responsável publica `45-docs.md` com todos os trechos aplicados e um exemplo
de preenchimento em bloco de código antes da checklist real. O worker deve confirmar o
HEAD publicado do PR, com revisão e recibo já válidos.

> **Regra atual, desde `f12c243d` (R10).** Uma linha pendente dentro de um exemplo segura a fase, por decisão do
> dono. Os roteiros de F2 e de R5 abaixo são o registro das medições nos commits que eles citam. No HEAD atual, os casos
> com `pend` no exemplo (`q-applied-example`, `qa-close` e `qa-three`) dão rc 1 e `not-ready docs`, e esse é o certo.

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

**Reteste após R6.** Em `818e6473a121e1b9035b85225192a0f6ff532190`, `bash "$qa_dir/reproduzir-f2.sh"` retornou rc 0. O Check F2 imprimiu `1 1`. O exemplo cercado sem marca conservou o `ready`. Relatório vazio, cabeçalho isolado e os dois status pendentes deram rc 1. O [F3](#f3--pr-ready-aceita-a-checklist-de-um-exemplo-cercado) cobre o novo caso de uma marca dentro da cerca.

**Reteste após R7.** Em `0465bb5fd7364eddfd9a0371fb5c8042f1591e78`, o bloco retornou rc 0 e o Check imprimiu `1 1`. O status real `pend` e o `✗` foram recusados. O exemplo cercado deixou passar a checklist real completa.

**Reteste após F4 e R8.** Em `450271b9a510ab686fa3c85b3bbebc74c0120c1c`, o bloco retornou rc 0. O exemplo cercado e o controle deram `ready` no SHA publicado. Relatório vazio, cabeçalho isolado, `pend` e `✗` foram recusados.

**Reteste após R9.** Em `d42fefafa4e910e72813003a0b9cd8f912caa299` e na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, o bloco deu rc 0. Relatórios aplicados com e sem exemplo devolveram o SHA publicado. Relatório vazio, cabeçalho isolado, `pend` e `✗` foram recusados.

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

**Reteste após R6.** Em `818e6473a121e1b9035b85225192a0f6ff532190`, `bash "$qa_dir/reproduzir-r5.sh"` retornou rc 0.
O Check R5 imprimiu `1 1`. Os três relatórios válidos devolveram o SHA publicado e os dois
controles recusaram o status pendente e o trecho divergente.

**Reteste após R9.** Em `d42fefafa4e910e72813003a0b9cd8f912caa299` e na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, o bloco deu rc 0. Os três controles de recuo deram `ready` no SHA publicado. A pendência e o trecho divergente foram recusados.

### F3 — pr-ready aceita a checklist de um exemplo cercado

**Jornada.** No PR simulado #412, o operador pede ao worker a verificação de prontidão.
O `45-docs.md` publicado tem uma tabela ilustrativa com `n/a` em um bloco de código e a
checklist real contém `pend`. Revisão, recibo e demais condições já passam. A única diferença
entre os dois relatórios é a presença da marca de checklist dentro do exemplo cercado.

**Comando e entrada.** Na raiz do kit, execute o bloco para publicar as duas variantes em Git local
com `gh` simulado e chamar `bin/sdd-worker pr-ready <diretório-da-missão> 412`.

```bash
qa_dir="$(mktemp -d /tmp/l8a-f3.XXXXXXXX)" || exit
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

cat > "$BOX/qa-exemplo-marcado.md" <<'DOCS'
## Exemplo de preenchimento

~~~md
<!-- sdd:docs-checklist -->
| Area | Document | Status | Evidence |
|---|---|---|---|
| Exemplo | README.md | n/a | Apenas demonstração. |
~~~

## Drift checklist

| Area | Document | Status | Evidence |
|---|---|---|---|
| Contrato | .claude/rules/contract.md | pend | Revisão pendente. |
DOCS

sed '/^<!-- sdd:docs-checklist -->$/d' "$BOX/qa-exemplo-marcado.md" > "$BOX/qa-exemplo-legado.md"
docs_world qa-exemplo-legado "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-exemplo-legado.md"
run_docs qa-exemplo-legado
[ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status (pend) on $HEADNOW" ] || exit 2

docs_world qa-exemplo-marcado "$docs_first" "$docs_second" "$docs_other" "$BOX/qa-exemplo-marcado.md"
run_docs qa-exemplo-marcado
[ "$W_RC" = 1 ] && [[ "$W_OUT" == "not-ready docs: "*" on $HEADNOW" ]]
REPRO
} > "$qa_dir/reproduzir-f3.sh"
bash "$qa_dir/reproduzir-f3.sh"
```

**Observado.** Em `818e6473a121e1b9035b85225192a0f6ff532190`, a reprodução retornou rc 1. Os SHAs abaixo pertencem ao PR simulado.

```text
qa-exemplo-legado: head=c0bfaa842b4b80bb3dbd5e53092318b8647cc00f rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on c0bfaa842b4b80bb3dbd5e53092318b8647cc00f
qa-exemplo-marcado: head=71dc1cb3bf81012cd5aa9eb093c606e418591c3b rc=0 ready 71dc1cb3bf81012cd5aa9eb093c606e418591c3b
```

**Esperado.** O worker deve devolver rc 1 e `not-ready docs` nos dois casos. A marca em código
não torna a tabela do exemplo a checklist do relatório. A checklist real com `pend` deve
barrar a prontidão.

**Causa localizada.** Em `docs_checklist_rows`, o primeiro `awk` recolhe linhas de marca sem
verificar o estado da cerca. Quando encontra uma só, o leitor usa sua posição para localizar a
tabela e deixa de aplicar a busca que ignora cercas. O mesmo relatório fornecido a
`bin/sdd _docs-proof-input proposals` devolveu `P|pend` com o leitor anterior ao R6
(`efd8afbe`) e deixou de emitir essa pendência no SHA avaliado.
[Leitor da checklist](../../../bin/sdd#L2530)

**Reteste após F3.** O bloco acima retornou rc 0 em `7822073840d8aceecf4387cc43e2dd5bdfaa7b30`, que contém
o conserto `46973e6374ac7dd497b8ec4bbebd75dc5718e3b1`. Cada cenário devolveu rc 1
com a pendência real e o SHA publicado correspondente. Os SHAs abaixo são do PR simulado.

```text
qa-exemplo-legado: head=1266d518723642f192497ccc36c5b2b06f3fd191 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on 1266d518723642f192497ccc36c5b2b06f3fd191
qa-exemplo-marcado: head=e3aaaa47c2f3053613823e1adb274b8f19a2981f rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (pend) on e3aaaa47c2f3053613823e1adb274b8f19a2981f
```

As duas asserções da célula F3 do [checkpoint](checkpoint.md) deram `1 1` na etapa
do worker e no recorte de `tests/check-worker.sh` encerrado antes de `docs_mixed_world()`.
A primeira asserção exige o diagnóstico exato de `pend` nas duas variantes. A segunda
confere a leitura da tabela marcada válida e os controles R6, incluindo a recusa de
marca duplicada.

**Reteste após R7.** Em `0465bb5fd7364eddfd9a0371fb5c8042f1591e78`, o bloco retornou rc 0 e o Check F3 imprimiu `1 1`.
As variantes com e sem marca cercada deram rc 1 com `not-ready docs`, `pend` e seus respectivos SHAs publicados.

**Reteste após F4 e R8.** Em `450271b9a510ab686fa3c85b3bbebc74c0120c1c`, o bloco retornou rc 0. Os relatórios com e sem marca cercada foram recusados pela pendência `pend` no SHA publicado.

**Reteste após R9.** Em `d42fefafa4e910e72813003a0b9cd8f912caa299` e na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, o bloco deu rc 0. Os dois relatórios devolveram rc 1, pendência `pend` e seu SHA publicado.

### F4 — DOCS avança sem linhas de dados na checklist marcada

**Jornada.** O operador commita `45-docs.md` e consulta a fase derivada. Aplique as três
variantes abaixo sobre a mesma missão Git temporária. A variante `sem-linhas` conserva a
marca, o cabeçalho com `Status` e o separador de quatro colunas. A única linha de dados
é retirada. A variante `sem-separador` repete a recusa do R7.

**Comando e entrada.** Na raiz do kit, execute o bloco em Bash. Ele aciona `bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS` pelo mesmo checkout temporário.

```bash
#!/usr/bin/env bash
set -eu
kit_root="$PWD"
. "$kit_root/tests/isolate-git.sh"
fixture="$(mktemp -d /tmp/l8a-docs.XXXXXXXX)"
export SDD_STATE_DIR="$fixture/estado"
cd "$fixture"
git init -q -b main
git config user.name 'Fixture QA'
git config user.email fixture@example.com
mission=20990300-qa-docs
mission_dir="docs/handoffs/$mission"
mkdir -p .sdd "$mission_dir"
cat > .sdd/config.sh <<'CONFIG'
PROJECT_NAME="qa-docs"
DEFAULT_BRANCH="main"
JIRA_ENABLED=false
TEST_CMD="bash -n check.sh"
CONFIG
printf '%s\n' ':' > check.sh
printf '%s\n' '# Guia da missão de teste' > README.md
git add -- .sdd/config.sh README.md check.sh
git commit -qm 'Prepara a alteração da missão de teste'
base="$(git rev-parse HEAD)"
printf '%s\n' '---' 'branch: main' 'aprovacao: auto' 'kaizen_log: skipped' '---' '# Missão de teste' \
  > "$mission_dir/00-missao.md"
printf '%s\n' '# Plano de teste' > "$mission_dir/01-plano.md"
printf '%s\n' '| ID | Incremento | Check (comando → esperado) | Status | Commit |' \
  '|---|---|---|---|---|' "| I1 | Prepara a missão | \`bash -n check.sh\` → 0 | done | $base |" \
  > "$mission_dir/checkpoint.md"
printf '%s\n' '## TL;DR' '' 'O roteiro de teste executa a verificação de sintaxe.' \
  > "$mission_dir/20-handoff-exec.md"
printf '%s\n' '---' 'status: done' 'gate: bash -n check.sh retornou rc 0 na missão de teste.' \
  '---' '' '## TL;DR' '' 'O roteiro de terminal passou.' > "$mission_dir/30-handoff-qa.md"
{
  printf '%s\n' '### Overall Grade' '' '| Criterion | Grade | Rationale |' '|---|---|---|'
  for criterion in 'Code Quality (Zen)' 'Type Safety' 'Error Handling' Security Performance 'Test Coverage' Documentation Overall; do
    printf '| %s | A | A verificação de sintaxe passou. |\n' "$criterion"
  done
} > "$mission_dir/40-review-r1.md"
git add -- "$mission_dir"
git commit -qm 'Prepara as fases anteriores à DOCS'
report="$mission_dir/45-docs.md"
failed=0
for variant in completa sem-separador sem-linhas; do
  printf '%s\n' '## Drift checklist' '' '<!-- sdd:docs-checklist -->' \
    '| Área | Documento | Status | Evidência |' > "$report"
  if [ "$variant" != sem-separador ]; then
    printf '%s\n' '|---|---|---|---|' >> "$report"
  fi
  if [ "$variant" != sem-linhas ]; then
    printf '%s\n' "| Guia | README.md | ✅ | Atualizado em $base. |" >> "$report"
  fi
  git add -- "$report"
  git commit -qm "DOCS de teste: $variant"
  phase="$("$kit_root/bin/sdd" phase "$mission")"
  reason="$("$kit_root/bin/sdd" why "$mission" DOCS)"
  printf '%s: fase=%s; %s\n' "$variant" "$phase" "$reason"
  if [ "$variant" = completa ]; then
    [ "$phase" = PR ] && [ "$reason" = 'DOCS: drift checklist complete' ] || failed=1
  else
    [ "$phase" = DOCS ] && [[ "$reason" == 'DOCS: 45-docs.md has no drift table the gate can read'* ]] || failed=1
  fi
done
exit "$failed"
```

**Observado.** Na árvore `0465bb5fd7364eddfd9a0371fb5c8042f1591e78`, o bloco retornou rc 1 pela fase `PR` em `sem-linhas`.

```text
completa: fase=PR; DOCS: drift checklist complete
sem-separador: fase=DOCS; DOCS: 45-docs.md has no drift table the gate can read — a table whose header has a 'Status' cell (the contract token, in English) and whose rows start with '|'
sem-linhas: fase=PR; DOCS: drift checklist complete
```

No PR simulado #412, as três variantes de `bin/sdd-worker pr-ready <diretório-da-missão> 412`
usaram os mundos construídos por `docs_world` em `tests/check-worker.sh`, com todos os trechos
aplicados e revisão e recibo válidos. Em `docs_report`, ponha a marca entre o heading
e o cabeçalho. Para os controles, retire a linha `|---|---|---|:---:|` ou as duas linhas de dados `Contract` e
`Operations`, preservando as propostas. Os SHAs pertencem ao PR simulado.

```text
completa: head=a9fa8f8c2ada015d8ad31a7efdb0616225f84be4 rc=0 ready a9fa8f8c2ada015d8ad31a7efdb0616225f84be4
sem-separador: head=39b20d433a424f1ed61305705e09eb8264a82fbd rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 39b20d433a424f1ed61305705e09eb8264a82fbd
sem-linhas: head=e99e345bf605273469bda70236fdbca16a26b9ff rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on e99e345bf605273469bda70236fdbca16a26b9ff
```

**Esperado.** `sem-linhas` deve permanecer em `DOCS` com diagnóstico de checklist ilegível,
assim como `sem-separador`. O controle `completa` deve continuar em `PR`. `sdd why` informa
seu veredito pela mensagem, com rc 0 tanto na aprovação quanto na recusa.

**Causa localizada.** `docs_checklist_rows` valida o separador e mantém `col` preenchido.
Ao chegar ao fim sem linha de dados, só emite `N|` na chamada com `include_completed=1`,
feita pelo worker. `gate_DOCS` usa o padrão e recebe saída vazia. Basta uma regressão no
runner com o relatório marcado sem linhas e o controle preenchido. Preserve a leitura legada.
[Leitor da checklist](../../../bin/sdd#L2604)

A instrução de DOCS exige uma linha para cada área tocada. A fixture inclui uma alteração
no `README.md`. [Regras da checklist](../../../agents/sdd-docs.md#L101)

**Reteste após F4 e R8.** Em `450271b9a510ab686fa3c85b3bbebc74c0120c1c`, o bloco do F4 voltou
com rc 0. A célula F4 deu `1 1 1` e o conserto `550a44e7` está no histórico do SHA avaliado.
As duas formas incompletas ficaram em DOCS com o mesmo motivo. O controle avançou a PR.

```text
completa: fase=PR; DOCS: drift checklist complete
sem-separador: fase=DOCS; DOCS: 45-docs.md has no drift table the gate can read — a table whose header has a 'Status' cell (the contract token, in English) and whose rows start with '|'
sem-linhas: fase=DOCS; DOCS: 45-docs.md has no drift table the gate can read — a table whose header has a 'Status' cell (the contract token, in English) and whose rows start with '|'
```

Na mesma fixture do runner, repeti a jornada com uma linha cujo status é `---`, duas linhas
de dados separadas por uma linha em branco e uma linha válida com `Guia \| manual` na primeira
célula. O bloco retornou rc 0.

```text
traço: fase=DOCS; DOCS: 45-docs.md has 1 area(s) pending in the drift checklist (the first with Status '---') — every row needs ✅ (with a hash) or a justified n/a
partida: fase=DOCS; DOCS: 45-docs.md has no drift table the gate can read — a table whose header has a 'Status' cell (the contract token, in English) and whose rows start with '|'
barra-escapada: fase=PR; DOCS: drift checklist complete
```

Para repetir as variantes no PR simulado #412, execute este bloco em Bash a partir da raiz.
O recorte monta o relatório publicado, com os trechos aplicados e a revisão e o recibo válidos.

```bash
qa_dir="$(mktemp -d /tmp/l8a-qa-pr.XXXXXXXX)" || exit
export L8A_QA_ROOT="$PWD"
{
  sed -e '/^# Check the complete set of documents/,$d' \
    -e 's|^\. .*isolate-git\.sh"$|. "$L8A_QA_ROOT/tests/isolate-git.sh"|' \
    -e 's|^ROOT=.*|ROOT="$L8A_QA_ROOT"|' tests/check-worker.sh
  cat <<'BASH'
marker='<!-- sdd:docs-checklist -->'
report="$BOX/qa-docs.md"
published_report=docs/handoffs/20990300-ready/45-docs.md
failed=0
for variant in completa sem-separador sem-linhas traço partida barra-escapada; do
  case "$variant" in
    completa) sed "/^## Drift checklist/a $marker" "$docs_report" ;;
    sem-separador) sed -e "/^## Drift checklist/a $marker" -e '/^|---|---|---|:---:|$/d' "$docs_report" ;;
    sem-linhas) sed -e "/^## Drift checklist/a $marker" -e '/^| \(Contract\|Operations\) |/d' "$docs_report" ;;
    traço) sed -e "/^## Drift checklist/a $marker" -e '/^| Operations |/a\| Tests | README.md | Awaiting review | --- |' "$docs_report" ;;
    partida) sed -e "/^## Drift checklist/a $marker" -e '/^| Operations |/a\\n| Tests | README.md | Awaiting review | pend |' "$docs_report" ;;
    barra-escapada) sed -e "/^## Drift checklist/a $marker" -e 's/^| Contract |/| Contract \\| API |/' "$docs_report" ;;
  esac > "$report"
  world="qa-close-$variant"
  docs_world "$world" "$docs_first" "$docs_second" "$docs_other" "$report"
  PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/$world" worker pr-ready "$MD" "$PRN"
  printf '%s: PR #%s head=%s rc=%s %s\n' "$variant" "$PRN" "$HEADNOW" "$W_RC" "$W_OUT"
  case "$variant" in
    completa|barra-escapada)
      expected_rc=0
      expected="ready $HEADNOW"
      ;;
    traço)
      expected_rc=1
      expected="not-ready docs: $published_report has a pending drift checklist status (---) on $HEADNOW"
      ;;
    *)
      expected_rc=1
      expected="not-ready docs: $published_report has no readable drift checklist on $HEADNOW"
      ;;
  esac
  if [[ "$PRN" != 412 || "$W_RC" != "$expected_rc" || "$W_OUT" != "$expected" ]]; then
    printf 'Esperado: rc=%s %s\n' "$expected_rc" "$expected" >&2
    failed=1
  fi
done
[ "$failed" = 0 ] && [ "$fails" = 0 ]
BASH
} > "$qa_dir/qa-pr-ready.sh"
bash "$qa_dir/qa-pr-ready.sh"
```

O bloco do PR simulado retornou rc 0 no mesmo commit avaliado. Os SHAs abaixo pertencem aos
relatórios publicados na fixture.

```text
completa: PR #412 head=42e62cb77ae5e6e4ac563fbafaadfea869ec53fc rc=0 ready 42e62cb77ae5e6e4ac563fbafaadfea869ec53fc
sem-separador: PR #412 head=1c042cdf88f245d2b8f665f8d456af66fe9ca26b rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 1c042cdf88f245d2b8f665f8d456af66fe9ca26b
sem-linhas: PR #412 head=b190831a0a02667d5d115049adee27d9aeb4727a rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on b190831a0a02667d5d115049adee27d9aeb4727a
traço: PR #412 head=a2e224039b99317bfcdddc4f629e79da043e5f11 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has a pending drift checklist status (---) on a2e224039b99317bfcdddc4f629e79da043e5f11
partida: PR #412 head=0a5e1768e18f4e4029691b0b9c76f80bcdab17f4 rc=1 not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on 0a5e1768e18f4e4029691b0b9c76f80bcdab17f4
barra-escapada: PR #412 head=bcecdfe3211d7e61b02c1ed1f8bfe137d52ac2ce rc=0 ready bcecdfe3211d7e61b02c1ed1f8bfe137d52ac2ce
```

**Reteste após R9.** Em `d42fefafa4e910e72813003a0b9cd8f912caa299` e na revalidação em `b00fe8f05ee769690b57c94e481e06f09ab58068`, os dois blocos deram rc 0. A tabela completa chegou a `PR` e a `ready`. Sem separador ou sem linhas, permaneceu em `DOCS` e o worker devolveu rc 1 com checklist ilegível. Traço e tabela partida bloquearam o PR simulado. A barra escapada devolveu o SHA publicado.

### F5 — Marca duplicada em cerca após marcador de lista ordenada

**Jornada.** O operador commita `45-docs.md` e consulta a fase do runner. Com revisão e recibo
válidos no PR simulado #412, consulta também a prontidão pelo worker. A primeira linha, `10.`,
abre um item cujo primeiro bloco é uma cerca com recuo de quatro espaços. A cerca contém
uma marca e a checklist ativa contém a segunda.

**Comandos e entrada.** Na fixture Git do primeiro bloco do [F4](#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada),
execute a preparação até `report="$mission_dir/45-docs.md"`. No lugar do laço daquele bloco,
grave e commite este relatório. O comando `realpath "$report"` informa o arquivo para o worker.

```bash
cat > "$report" <<DOCS
10.
    ~~~md
    <!-- sdd:docs-checklist -->
    ~~~

## Drift checklist

<!-- sdd:docs-checklist -->
| Área | Documento | Status | Evidência |
|---|---|---|---|
| Guia | README.md | ✅ | Atualizado em $base. |
DOCS
git add -- "$report"
git commit -qm 'Prepara o relatório DOCS com marca duplicada'
"$kit_root/bin/sdd" phase 20990300-qa-docs
"$kit_root/bin/sdd" why 20990300-qa-docs DOCS
realpath "$report"
```

No segundo bloco do F4, reaproveite a preparação da fixture `docs_world`. Execute o trecho
abaixo no lugar do roteiro interno e passe o caminho absoluto acima em `QA_F5_REPORT`.

```bash
docs_world qa-f5 "$docs_first" "$docs_second" "$docs_other" "$QA_F5_REPORT"
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/qa-f5" worker pr-ready "$MD" 412
printf 'head=%s rc=%s %s\n' "$HEADNOW" "$W_RC" "$W_OUT"
```

**Observado.** Em `b00fe8f05ee769690b57c94e481e06f09ab58068`, a variante avançou para `PR`, com
`DOCS: drift checklist complete`. No PR simulado, retornou rc 0 e `ready 6293837c09e24e03a84d02488b1c31a454e613be`.
Os roteiros que exigiram recusa nos dois verbos devolveram rc 1. Os controles mediram:

| Variante | Fase | Resultado de `pr-ready` | SHA publicado no PR simulado |
|---|---|---|---|
| `10. Exemplo` na primeira linha, com as duas marcas | `DOCS` | rc 1, marca duplicada | `b8d2fccef14c0b72a7c31fef216459a461709c6a` |
| `10.` e cerca cujo conteúdo é `Exemplo.` | `PR` | rc 0, `ready` | `d07491f302dc6570928f1e4243f190c9feeb4edb` |
| Grafia repetida em código recuado fora de lista | `PR` | rc 0, `ready` | `61c88a98f6736b5c6197a29f56efca5d253d9c92` |

**Esperado no F5 original.** O runner fica em `DOCS`. `sdd why` e `pr-ready` citam
`has multiple sdd:docs-checklist markers`. O worker retorna rc 1 com `not-ready docs`
e o SHA publicado simulado. Os três controles preservam seus resultados.

**Causa localizada.** Em `checklist_fence_line`, o padrão de abertura exige espaço e
conteúdo junto ao marcador de lista. A linha `10.` não estabelece a margem de quatro
espaços antes da cerca e o leitor omite a ocorrência recuada. O `markdown-it-py` no modo
`commonmark` reconheceu o bloco cercado como conteúdo do item e incluiu a primeira marca
no corpo da cerca. O controle com `10. Exemplo` exerceu o caminho cuja margem já é registrada.
[Leitor compartilhado](../../../bin/sdd#L2537)

**Reteste.** Em `87f097cc8e686338165f7cf3a98627dcce218dac`, com o conserto `4bdd6a0a`, a
célula F5 deu `1 1 1`. O roteiro acima e as suas três variantes produziram as respostas abaixo.
Os SHAs correspondem a cada relatório no PR simulado #412.

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado simulado |
|---|---|---|---|
| `10.` com a marca dentro da cerca e a marca ativa | `DOCS` | rc 1, marca duplicada | `51a0bc3c10f980f1d58c9a98548e3ffcfcee2b1c` |
| `10. Exemplo` com as duas marcas | `DOCS` | rc 1, marca duplicada | `460b96ec7d76aa5cc7b4978f414d23585b3427e4` |
| `10.` e cerca cujo conteúdo é `Exemplo.` | `PR` | rc 0, `ready` | `ddb0588ce4a9642269fc584cd2dc25fa0b56fe72` |
| Grafia repetida em código recuado fora de lista | `PR` | rc 0, `ready` | `5397813bbeb9662792641caddb73c4785c249e0c` |

Nas duas recusas, `why DOCS` respondeu `DOCS: 45-docs.md has multiple sdd:docs-checklist markers`.
O worker devolveu `not-ready docs` com o mesmo motivo e o SHA da linha correspondente. Nos dois
controles válidos, `why DOCS` respondeu `drift checklist complete` e o worker devolveu `ready <sha>`.

### F6 — Marca duplicada em cerca após marcador de lista não ordenada

**Jornada.** Reaplique o [F5](#f5--marca-duplicada-em-cerca-após-marcador-de-lista-ordenada)
na mesma fixture. Gere um relatório por variante, trocando apenas a primeira linha `10.`
por `-`, `+` ou `*`, sozinho na linha. Preserve os quatro espaços na abertura, no conteúdo
e no fechamento da cerca, e a marca na coluna zero acima da checklist ativa.

**Comandos.** Com `report` e `kit_root` definidos pela preparação do F4, para cada primeira linha
commite o relatório e consulte a fase e o motivo. No roteiro do worker do F5, passe o caminho
absoluto mostrado por `realpath` em `QA_F5_REPORT` para publicar o mesmo relatório no PR simulado #412.

```bash
git add -- "$report"
git commit -qm 'Prepara o relatório DOCS com marca duplicada em lista não ordenada'
"$kit_root/bin/sdd" phase 20990300-qa-docs
"$kit_root/bin/sdd" why 20990300-qa-docs DOCS
realpath "$report"
```

```bash
docs_world qa-f6 "$docs_first" "$docs_second" "$docs_other" "$QA_F5_REPORT"
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/qa-f6" worker pr-ready "$MD" 412
printf 'head=%s rc=%s %s
' "$HEADNOW" "$W_RC" "$W_OUT"
```

**Observado.** Em `87f097cc8e686338165f7cf3a98627dcce218dac`, as três variantes avançaram para `PR`.
`why DOCS` devolveu `DOCS: drift checklist complete` e `pr-ready` devolveu rc 0 com
`ready <sha>`. A verificação da recusa esperada deu rc 1 com três divergências.

| Primeira linha | SHA publicado simulado |
|---|---|
| `-` | `5af63380bdbb989d4ab1ce14713e1cbf01b9a4e3` |
| `+` | `e3c87b7b91a953f0b73c10623edf9fb5ff06ec98` |
| `*` | `e5162396fdbb17d74145ec23fc060fd133a7d32f` |

**Esperado.** As três variantes ficam em `DOCS`, com `has multiple sdd:docs-checklist markers`.
O worker retorna rc 1, `not-ready docs`, o mesmo motivo e o SHA publicado. O controle com
`- Exemplo` e as duas marcas já retorna recusa nos dois verbos. Com `-` e apenas `Exemplo.`
dentro da cerca, o runner já devolve `PR` e o worker devolve `ready <sha>`. Preserve também
os controles do F5 e a regra de que um item vazio não interrompe um parágrafo.

**Causa localizada.** `checklist_fence_line` registra a margem de um marcador de lista seguido
de conteúdo. O ramo para um marcador sozinho admite apenas listas ordenadas. Sem a margem
do item, a cerca com quatro espaços é ignorada. O parser `markdown-it-py` 4.2.0 no modo
`commonmark` reconheceu a primeira marca dentro de uma cerca filha do item nas três variantes.
[Leitor compartilhado](../../../bin/sdd#L2537)

**Reteste.** Em `c2eb0ac6c61f139e317f42626e82a1ca4337a667`, com `cc10ef95` no histórico, a célula F6 deu `1 1`.
Repeti os comandos acima com os três marcadores isolados. Usei uma checklist válida com
`Status` igual a `n/a` justificado. Na fixture do F4, commitei cada `45-docs.md` e consultei
`phase` e `why DOCS`. Publiquei o mesmo relatório no PR simulado #412 com `docs_world` e
consultei `pr-ready`. Com a marca literal em mais de uma linha, `why DOCS` informa
`has multiple sdd:docs-checklist markers`. O worker devolve `not-ready docs` com o mesmo
motivo e o SHA publicado. Os dois roteiros devolveram rc 0.

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado simulado |
|---|---|---|---|
| `-` isolado e marca no exemplo | `DOCS` | 1, marca duplicada | `51496feb7843e5da0a6e5ae2bcdc15b777481d76` |
| `+` isolado e marca no exemplo | `DOCS` | 1, marca duplicada | `2af4a909a0454f21cf6dd87aae5e937a3e3d3b7b` |
| `*` isolado e marca no exemplo | `DOCS` | 1, marca duplicada | `bb834eb641dce50e6c3d6f3308e42dda68b1ec6e` |
| `10.` isolado e marca no exemplo | `DOCS` | 1, marca duplicada | `58806878396c2708f318a4b6f903d6c829da5374` |
| `- Exemplo` e marca no exemplo | `DOCS` | 1, marca duplicada | `c0f9e7b1fba2a463790805737d44fe2c9673cdb7` |
| `-` e cerca sem segunda marca | `PR` | 0, `ready` | `643ee1fd800082434c62399807664d5948da497c` |
| `+` após parágrafo e marca no trecho recuado | `DOCS` | 1, marca duplicada | `462805997a2ea2ec139d4b3a466e39e5e9422d2d` |
| `10.` após parágrafo e marca no trecho recuado | `DOCS` | 1, marca duplicada | `17c0509e18fe0d026560cb4722e6df6af0e135d0` |
| Segunda marca em código recuado | `DOCS` | 1, marca duplicada | `627cb3dbe3b3ba629a6376a4144e7b6e3fb52d49` |
| Segunda marca em citação | `DOCS` | 1, marca duplicada | `e4ca98a83cbb7379ebd73140e1ff5f1d0a28f9ac` |
| Segunda marca em frase | `DOCS` | 1, marca duplicada | `de07e65dfbe45cbeaf5bd78d514074aa5971f7e8` |
| Segunda marca em célula | `DOCS` | 1, marca duplicada | `b529b0a27acafd9879533414638831477ac8acd7` |
| Marca única em frase e tabela legada | `PR` | 0, `ready` | `023e666657c195aaccfc9d8fa4a28e8e62af46e8` |
| Duas ocorrências na mesma linha e tabela legada | `PR` | 0, `ready` | `abeb06e892604e5a6265e0b68a63af75ff33cd02` |
| Marca única em cerca dentro de lista e tabela legada com `pend` | `DOCS` | 1, `pend` | `48d2d69bd9b84598da00e629501e978b4acc22e9` |
| Marca única em cerca fora de lista e tabela legada com `pend` | `DOCS` | 1, `pend` | `511971d2dec47d2855ec62b86ee89f9ce3fc689b` |

A regra de `c2eb0ac6` aplica a decisão do dono registrada no commit. Para reproduzir os controles
novos, substitua a cerca do F5 por uma linha recuada com a marca, uma linha de citação
com `> ` ou uma frase contendo a marca. Para a célula, retire a cerca e insira a segunda
marca na evidência da linha de dados. Para os dois exemplos com marca única, retire a
marca da checklist real, deixe seu status em `pend` e use uma tabela concluída no
exemplo cercado. A tabela real continuou governando os dois verbos.

As permissões antigas para `marked-indented-code`, `bare-ordered-in-paragraph` e
`bare-bullet-in-paragraph` pertencem aos retestes anteriores. Todos passam a recusar
a repetição em linhas distintas. A cerca sem segunda marca e a leitura legada válida
continuam liberando a fase e o SHA publicado.

### R10 — Pendências em tabelas de exemplo e na checklist legada

Reteste em `cca25948b78fcc5b3a0a4877dd9641bbc9dcfb25`, que contém `f12c243d`.
Na fixture Git do [F4](#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada), commitei
cada `45-docs.md` e rodei `bin/sdd phase 20990300-qa-docs` e
`bin/sdd why 20990300-qa-docs DOCS`. Publiquei o mesmo arquivo com `docs_world`
e rodei `bin/sdd-worker pr-ready "$MD" 412` com `gh` simulado.

Para repetir, use uma cerca `2. ~~~md` seguida de uma tabela de exemplo com indentação
de três espaços, cabeçalho `| Área | Documento | Status | Evidência |`, separador de
quatro colunas e uma linha `n/a` justificada. Feche a cerca com três espaços de recuo.
Depois de uma linha em branco, escreva o heading `## Drift checklist` e a mesma estrutura
de tabela, com `pend` na linha de dados. Imediatamente antes da cerca, teste `___`, o
título Setext `Exemplos` seguido de `===` e o comentário de duas linhas `<!-- nota`
e `   fim -->`. Para o quarto caso use `___`, a marca única no início do exemplo
com três espaços de recuo e uma linha em branco entre a tabela de exemplo e a cerca
de fechamento. Em seguida teste `pend` só no exemplo, e por fim `n/a` nas duas tabelas.

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado simulado |
|---|---|---|---|
| Linha temática e checklist real pendente | `DOCS` | rc 1, `not-ready docs`, `pend` | `f8886023c344142b552f85482723c6fecb846b8e` |
| Setext e checklist real pendente | `DOCS` | rc 1, `not-ready docs`, `pend` | `1482a076b225a035ceda1eddd487fb392046f2e0` |
| Comentário HTML e checklist real pendente | `DOCS` | rc 1, `not-ready docs`, `pend` | `23d2a40f9265b16ebecb2c030ec4907323149bba` |
| Marca única no exemplo e checklist real pendente | `DOCS` | rc 1, `not-ready docs`, `pend` | `19c7888ad975d29949e09c07b0db12d471b793a9` |
| Exemplo pendente e checklist real concluída | `DOCS` | rc 1, `not-ready docs`, `pend` | `3ac62d2462867b0a806678773fb8c07c5aba68da` |
| Exemplo e checklist real concluídos | `PR` | rc 0, `ready` | `e739f86914ef001f5fc577846fefead3183d2c00` |

Nos cinco casos de recusa, `why DOCS` citou `Status 'pend'`. No controle
completo respondeu `DOCS: drift checklist complete`. As duas verificações da
jornada deram rc 0. A recusa quando só o exemplo está pendente confirma a regra
do R10 e substitui a permissão observada no controle histórico do R9.

### F7 — Duas tabelas completas em itens consecutivos bloqueiam a DOCS

**Jornada.** O operador commita um `45-docs.md` com dois exemplos completos em itens
consecutivos e uma checklist marcada completa. Consulta a fase e, no PR simulado #412,
a prontidão do SHA que publicou o relatório.

**Comando e entrada.** Na primeira fixture do [F4](#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada),
execute a preparação até `report="$mission_dir/45-docs.md"`. No lugar do laço,
grave o relatório e consulte o runner.

```bash
cat > "$report" <<'DOCS'
- | Área | Documento | Status | Evidência |
  |---|---|---|---|
  | Exemplo A | README.md | n/a | Exemplo sem alteração. |
- | Área | Documento | Status | Evidência |
  |---|---|---|---|
  | Exemplo B | README.md | n/a | Exemplo sem alteração. |

## Drift checklist

<!-- sdd:docs-checklist -->
| Área | Documento | Status | Evidência |
|---|---|---|---|
| Guia | README.md | n/a | Fixture sem documentação aplicável. |
DOCS
git add -- "$report"
git commit -qm 'Prepara as tabelas em itens consecutivos'
"$kit_root/bin/sdd" phase 20990300-qa-docs
"$kit_root/bin/sdd" why 20990300-qa-docs DOCS
realpath "$report"
```

Na segunda fixture do F4, use a preparação até `docs_world`. No lugar do laço,
passe o caminho absoluto do relatório como `QA_F7_REPORT` e rode o trecho abaixo.
O wrapper `worker` chama `bin/sdd-worker pr-ready "$MD" 412` e preserva o rc.

```bash
docs_world qa-f7 "$docs_first" "$docs_second" "$docs_other" "$QA_F7_REPORT"
PATH="$BOX/stub-ready:$PATH" GHFX="$BOX/ghfx/qa-f7" worker pr-ready "$MD" 412
printf 'head=%s rc=%s %s\n' "$HEADNOW" "$W_RC" "$W_OUT"
```

Repita os dois comandos com uma linha em branco entre os itens e, em outro
relatório, mantenha os itens consecutivos e troque apenas o `n/a` do Exemplo B
por `pend`.

**Observado em `cca25948b78fcc5b3a0a4877dd9641bbc9dcfb25`.** A variante completa com
itens consecutivos ficou em `DOCS` e `why DOCS` apontou duas pendências, a primeira com
`Status 'Status'`. O worker recusou com rc 1 e o mesmo valor espúrio no diagnóstico.
O controle com uma linha em branco devolveu `PR` e `ready <sha>`. Com `pend` no
segundo item, o runner contou três pendências e voltou a informar `Status 'Status'`.
As duas verificações do F7 deram rc 1 contra o resultado esperado.

| Variante | Resultado de `pr-ready` | SHA publicado simulado |
|---|---|---|
| Itens consecutivos, ambos completos | rc 1, `not-ready docs`, status `Status` | `49372724e542778987e191941f2e5d61267008be` |
| Linha em branco entre itens, ambos completos | rc 0, `ready` | `e4e3f0a1ff4be73b523406ffe7ec97a0b6fefadb` |
| Itens consecutivos, segundo com `pend` | rc 1, `not-ready docs`, status `Status` | `b27c0ca020bd9510aa4f28dbd86de569673f311f` |

**Esperado na proposta original de F7.** As duas versões completas chegam a `PR`, com `drift checklist complete`
e `ready <sha>` (rc 0). O segundo item com `pend` mantém `DOCS` por uma única
pendência, com `Status 'pend'`, e gera `not-ready docs` com `pend` e o SHA publicado
(rc 1). Esse era o critério proposto antes da retirada de F7 em `7c0dec21`.

**Causa localizada.** Depois de normalizar os prefixos de lista, `docs_checklist_rows`
carrega a posição da coluna `Status` do primeiro item para o segundo. Emite `P|Status`
para o novo cabeçalho e `P|---` para seu separador. Na variante pendente também emite
`P|pend`. A linha em branco zera a coluna. O `markdown-it-py` 3.0.0 com a regra
`table` reconheceu dois itens e três tabelas, incluindo a checklist marcada.
[Leitor compartilhado](../../../bin/sdd#L2575)

### Revalidação no HEAD com DOCS

Em `4b6d699b441dd0c6d69097ab73b64c860ea5e89f`, os dois roteiros retornaram rc 0. Usei a fixture Git do F4 com
`bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS`. Publiquei as
mesmas entradas com `docs_world` e executei `bin/sdd-worker pr-ready "$MD" 412` com
`gh` simulado. As variantes adicionais constam na matriz da [REVIEW r7](40-review-r7.md#reteste-de-r10-f7-e-duplicidade).

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado no PR simulado |
|---|---|---|---|
| Linha temática antes da lista | `DOCS` | 1, `not-ready docs`, `pend` | `f286214ee1f41d93c80baa5142b8a01889571777` |
| Título Setext antes da lista | `DOCS` | 1, `not-ready docs`, `pend` | `856592f0931d3fbb878735fdc3d57bd8f0fe68ec` |
| Comentário HTML antes da lista | `DOCS` | 1, `not-ready docs`, `pend` | `fe2f6309551d3527055ddcf9082e2aaa9ec9e211` |
| Item vazio após Setext, com cerca sem fechamento | `DOCS` | 1, `not-ready docs`, `pend` | `4a73ef6c638db6f32e7c860d4568197fd3e81ad9` |
| Linha em branco entre a linha temática e a lista | `DOCS` | 1, `not-ready docs`, `pend` | `51351b6d727050a740f98df25aa1f69378fca6f9` |
| Marca única no exemplo | `DOCS` | 1, `not-ready docs`, `pend` | `0aff07acdcf325bbe316beb7162f60c5c74270fc` |
| Exemplo pendente e checklist concluída | `DOCS` | 1, `not-ready docs`, `pend` | `be55486d57041386d95af717cadb14159edb587b` |
| Exemplo e checklist concluídos | `PR` | 0, `ready` | `0fe882280efc257057df16ac608baf918ff1af3b` |
| F7, itens consecutivos completos | `DOCS` | 1, `not-ready docs`, `Status` | `d7aa1afc991211780db9f4217eab8b200f530a79` |
| F7, itens completos com linha em branco | `PR` | 0, `ready` | `ec32fdab41cde42d62326621ce9eefadbfc78219` |
| F7, segundo item com pendência real | `DOCS` | 1, `not-ready docs`, `Status` | `4ca145fc7cfb4719727e92910170b96e8b620572` |
| Duas linhas marcadas, uma em código recuado | `DOCS` | 1, `not-ready docs`, marca duplicada | `20e4458b8461841b95792991fa13081efe17b804` |
| Checklist concluída com marca única | `PR` | 0, `ready` | `096122bfbe25d7ca0a589e945fa151a980998f22` |

Com itens consecutivos, o runner contou duas pendências espúrias nos exemplos completos
e três quando o segundo exemplo trazia `pend`. O SHA publicado foi recusado nos dois
casos. O controle com linha em branco chegou a `PR` e devolveu `ready` com o SHA correto.
A decisão registrada em `7c0dec21` aceita esse limite fora da amostra dos 132 relatórios
reais e preserva o F7 para registro no pós-merge.

Na própria missão, `bin/sdd why 20261221-l8a-os-reincidentes DOCS` devolveu
`drift checklist complete` e identificou uma proposta ⛔ para `.claude/rules/anatomia-do-agente.md`.
O verificador de âncoras, `bash tests/check-todo.sh --anchors TODO.md`, confirmou 80 referências.
A consulta `git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' 4b6d699b441dd0c6d69097ab73b64c860ea5e89f -- docs/qa/bugs`
devolveu rc 1 e saída vazia. Os F1–F6 apontam para as reproduções deste handoff e não têm
registro aberto vinculado para marcar como `verified`.

## Boot da próxima fase

Consulte `bin/sdd phase 20261221-l8a-os-reincidentes` para confirmar o próximo ato.
Para a publicação, comece pelo [checkpoint](checkpoint.md), pelo reteste na
[REVIEW r7](40-review-r7.md) e pela proposta em [45-docs.md](45-docs.md).
Leve os três locais e seus trechos ao corpo do PR. Em caso de merge delegado, o
responsável aplica os trechos e o worker confere a aplicação e as notas da rodada
no HEAD publicado. A prova dupla de `b2b7cafb` fica na célula I7 para a #567 e a L7e.

## Pendências / Decisions for a Human

A aplicação da proposta para a regra protegida cabe ao responsável autorizado no PR.
Os locais e trechos estão no [handoff de DOCS](45-docs.md).

## Riscos e não-feitos

- A #533 segue aberta pelas lacunas nas saídas originais da R8 da L5b. [Inventário](record-I2.md#pendências-para-a-rodada-final-de-mutação)
- Três casos nativos do Codex ficaram em `skip`. Eles exigem o opt-in de `SDD_TEST_NATIVE_CODEX`. A prontidão foi verificada no PR simulado #412.
- O leitor aceita um exemplo completo legível enquanto uma checklist legada sem coluna `Status` ou sem barra inicial fica fora da leitura. O limite está declarado no leitor. [Leitor compartilhado](../../../bin/sdd#L2530)

## Achados fora de escopo

- O F7 e a divergência da sonda de HUP vão ao `TODO.md` na limpeza pós-merge pelo
  worker, conforme `7c0dec21`. [Reprodução do F7](#f7--duas-tabelas-completas-em-itens-consecutivos-bloqueiam-a-docs)
- No reteste anterior em `cca25948b78fcc5b3a0a4877dd9641bbc9dcfb25`, a primeira suíte
  devolveu rc 1 com `HUP pid` em `ended: 1, rc 143, 3 process(es) left`. A repetição sob
  o coordenador passou. A suíte desta rodada também passou. [Registro da REVIEW r7](40-review-r7.md#achados-fora-de-escopo)
