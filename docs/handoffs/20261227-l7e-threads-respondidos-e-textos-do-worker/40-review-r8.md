---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: REVIEW
rodada: 8
status: done
sessao: 01a2b9d9-75bf-7191-97c6-7bf1a9cab2b8
data: 2026-12-27 20:43
gate: TEST_CMD=tests/run-all.sh executado com TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null em d33587207d26dcf8f6b8a02ad355e70d226c0cb8, árvore limpa, rc 0 em 479 s e 204 provas do worker. Dez Checks verdes com --review e replay explícito, rc 0/0. Test Coverage B por regressão no leitor de F6 após marcador vazio. R8 pending. Saídas em /tmp/sdd-l7e-review-r8.jW7iLL/suite.log, /tmp/sdd-l7e-review-r8.jW7iLL/review.log, /tmp/sdd-l7e-review-r8.jW7iLL/explicit.log e /tmp/sdd-l7e-review-r8.jW7iLL/repro-r8.log.
reviewed_head: d33587207d26dcf8f6b8a02ad355e70d226c0cb8
---

# Review — rodada r8 — Threads respondidos e orientações do worker

## TL;DR

A r8 confirmou o conserto de R7 para o ordinal na margem do parágrafo. O recorte de QA passou nas quatro execuções.
Dois controles com marcador vazio reproduziram uma regressão. O leitor aceita a condição de F6 quando ela existe apenas em um bloco de código recuado.
R8 ficou `pending`. Test Coverage B, Documentation B e Overall B.

## Nota da rodada

Apliquei `codereview:codereview base=6bf2a20b3c87c801c30f44bc8028a0570ea959d1` pelo fluxo nativo do Codex. O delta termina em `d33587207d26dcf8f6b8a02ad355e70d226c0cb8`. Usei as notas de execução fornecidas no boot.

| Commit | Papel no delta |
|---|---|
| `61fd5929e1b25297ee3632d56f6ff2b7843fc526` | Registrou a revisão anterior e abriu R7. |
| `1e3776bac13b82ee83784c18a3ec252c5f12c1eb` | Alterou o leitor do sensor e incluiu a prova de R7. |
| `f5acb62205eccb41f34c4ae36b6396ecb050488f` | Registrou as medições de EXEC e marcou R7 como `done`. |
| `d33587207d26dcf8f6b8a02ad355e70d226c0cb8` | Documentou o recorte de QA, a reprodução de R7 e as jornadas revalidadas. |

### Verificações do delta

| Verificação | Resultado |
|---|---|
| Secrets Detection | PASS. Regex e Gitleaks varreram os cinco arquivos revisados e 382 linhas novas, com zero achados e zero erros. |
| Sintaxe e lint | `bash -n tests/check-worker.sh`, `shellcheck -S warning tests/check-worker.sh` e `git diff --check 6bf2a20b3c87c801c30f44bc8028a0570ea959d1...HEAD -- . ':(exclude)**/checkpoint-notas.md'` retornaram rc 0. |
| Referências | `block_kind` é chamado na classificação da linha e após cada marcador de item. `setext` alimenta a decisão de limite de parágrafo. `ordinal_f6` alimenta o controle íntegro e o sabotado. A varredura ficou nos símbolos do delta. |
| Prosa | Dois verificadores leram 136 unidades alteradas nos handoffs e na r7. Conferi suas ressalvas com saídas preservadas e com o replay dos oito resultados históricos. As células alteradas do checkpoint foram inspecionadas e executadas pelo sensor. |

### Medições

```bash
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash /home/joruge/.wt/sdd-runtime-l7e/tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md --review 20261227-l7e-threads-respondidos-e-textos-do-worker
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash /home/joruge/.wt/sdd-runtime-l7e/tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md
```

A suíte executou em `d33587207d26dcf8f6b8a02ad355e70d226c0cb8` com árvore limpa, rc 0 em 479 s e 204 provas do worker. Os dez Checks passaram com `--review` em 47 s e no replay explícito em 48 s, com rc 0/0 no mesmo SHA. O checkpoint não declara insumos. `verified_inputs` ficou vazio e todas as células foram medidas. Os dois comandos usaram as saídas de worker e kaizen da suíte deste SHA. O bloco f1 foi executado em cada comando. Logs em `/tmp/sdd-l7e-review-r8.jW7iLL`.

| Check | Esperado | Obtido | Decisão |
|---|---|---|---|
| I1 | `0 1` | `0 1` | Executado. prova de autoria no worker. |
| I2 | `0 1 0 1` | `0 1 0 1` | Executado. provas do procedimento e das duas saídas em worker e kaizen. |
| F1 | `0 1 0` | `0 1 0` | Executado. asserção de PR integrado em kaizen e replay do bloco f1. |
| R1 | `0 1 1 1` | `0 1 1 1` | Executado. uma prova para cada condição de resposta, LOW e F6. |
| R2 | `0 1 1` | `0 1 1` | Executado. provas de comentário e quebra equivalente. |
| R3 | `0 1 1` | `0 1 1` | Executado. provas de cerca e comentário integral. |
| R4 | `0 1 1` | `0 1 1` | Executado. provas de margem e reformatação. |
| R5 | `0 1` | `0 1` | Executado. prova de continuação sem recuo. |
| R6 | `0 1` | `0 1` | Executado. prova de cerca após continuação aninhada. |
| R7 | `0 1` | `0 1` | Executado. prova do ordinal alinhado e seus controles de item. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I1","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I2","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"F1","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0","got":"0 1 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R1","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R2","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R3","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R4","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R5","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R6","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R7","head":"d33587207d26dcf8f6b8a02ad355e70d226c0cb8","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

O recorte do [handoff de QA](30-handoff-qa.md#o-que-foi-feito) retornou rc 0, com 19 provas no original e 13 em cada variante `worker`, `the` e `f6`. A [reprodução da r7](40-review-r7.md#reprodução-independente) retornou rc 0. A condição cercada deu apenas `conflict: bounded F6 union` e a condição ativa deu saída vazia. Saídas em `qa-recorte.log` e `repro-r7.log`.

### Provas dos riscos do plano

| Risco em `01-plano.md` | Propriedade confrontada com a prova |
|---|---|
| Linha 189 · I1 · autoria e posição | I1 e o recorte de QA medem a recusa por ID do comentário inicial e da resposta de terceiro. Os controles aceitam resolução pelo autor e resposta dele em página posterior. |
| Linha 190 · I1 · histórico e escrita | As provas de disposição, histórico e paginação foram confrontadas na r7. O recorte atual reexecutou a jornada autorizada que exige um único `reply` e confirma a resposta na releitura e na retomada. |
| Linha 191 · I1 · adiamento e conserto | R1 exige confirmação do conserto no ato `review`. R2–R4 comprovam a recusa da confirmação em comentário ou cerca e a aceitação de quebras equivalentes do parágrafo. |
| Linha 192 · I2 · F6 e diário | I2 cobre as duas árvores protegidas e a ordem do diário. R7 distingue a regra ativa da condição cercada com ordinal alinhado. Falta verificar que o bloco de código recuado após um marcador vazio também é excluído. Achado 1. |
| Linha 193 · I2 · fim do pipeline | I2 exige `pr-ready` no HEAD publicado e retomada de `review` abaixo de A em `run` e `status`. O Check F1 reexecuta o cenário integrado. O controle de PR encerrado consta na jornada de QA. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A classificação dos marcadores é compartilhada pela entrada da linha e pelos itens internos, com um diagnóstico único para F6. |
| Type Safety | A | A pilha usa margens inteiras. Cada estado que consome uma correspondência é produzido pela classificação do marcador correspondente. |
| Error Handling | A | O recorte mede contagem, diagnóstico e rc. Os controles negativos continuam propagando falhas ao chamador. |
| Security | A | O delta lê entradas locais com caminhos citados. Regex e Gitleaks concluíram a varredura com zero achados. |
| Performance | A | O leitor percorre as linhas e procura a margem na pilha ordenada. As provas novas usam cópias locais e a suíte concluiu a execução. |
| Test Coverage | B | R7 fecha o caso original. Após item vazio, o leitor novo aceita a condição de F6 que o Markdown renderiza apenas em bloco de código recuado. |
| Documentation | B | A orientação geral sobre `run` e PR aberto permanece registrada desde a r1. Os resultados novos de EXEC e QA foram conferidos. |
| **Overall** | **B** | O caso original de R7 fechou. A regressão no leitor de I2 deixa a prova de F6 incompleta. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Ao reconhecer um marcador vazio abaixo da margem do item anterior, o leitor reduz a margem e passa a emitir o conteúdo de um bloco de código recuado como texto. A condição de F6 apenas nesse bloco satisfaz a leitura direta mesmo com permissão explícita para perder pendências na prosa ativa. | `tests/check-worker.sh:4759`, `tests/check-worker.sh:4797`, `tests/check-worker.sh:4805` |

### Reprodução independente

A condição abaixo do `2.` vazio fica a quatro espaços da margem do item de F6. O Markdown-it 3.0.0 em modo CommonMark renderiza as linhas com tis e a condição em um token `code_block`. O novo leitor reconhece o marcador vazio e reclassifica a linha mais recuada como texto. O teste de R7 para item vazio em `tests/check-worker.sh:5114` monta uma cerca válida na margem do pai. A verificação diferencial de EXEC, `/tmp/sdd-l7e-exec-r7.UOGtF1/differential.py`, seleciona entradas com token `fence`.

| Entrada | Onde a condição aparece no Markdown | Leitor na base | Leitor no HEAD |
|---|---|---|---|
| `2.` na margem do parágrafo, condição apenas no exemplo | `fence` | Vazio | `conflict: bounded F6 union` |
| Marcador vazio `-` na margem de F6, condição apenas no exemplo | `code_block` | `conflict: bounded F6 union` | Vazio |
| Ordinal vazio `2.` com recuo menor que o item anterior, condição apenas no exemplo | `code_block` | `conflict: bounded F6 union` | Vazio |
| Cada uma das três entradas com a condição também ativa | Token de código e `inline` | Vazio | Vazio |

O recorte de QA com a variante ordinal vazia executou 13 provas e saiu com rc 1 e cinco controles de cerca falhos, tanto com a condição apenas no exemplo quanto com a condição ativa. Esses controles também encontram a condição no bloco quando sabotam o documento. A regressão é o falso verde da leitura direta. Saídas em `qa-ordinal-vazio-exemplo.log` e `qa-ordinal-vazio-ativo.log`.

Execute o bloco na raiz do kit. Ele extrai os dois leitores pelos SHAs, confirma a classificação pelo Markdown-it e mostra as saídas, registradas em `repro-r8.log`.

~~~bash
set -euo pipefail
proof=$(mktemp -d /tmp/sdd-l7e-r8-prova.XXXXXX)
for ref in 6bf2a20b3c87c801c30f44bc8028a0570ea959d1 d33587207d26dcf8f6b8a02ad355e70d226c0cb8; do
  git show "$ref:tests/check-worker.sh" |
    sed -n '/^section() {/p; /^reply_guidance=/,/^got=""$/{ /^got=""$/d; p; }' > "$proof/reader-$ref.sh"
  bash -n "$proof/reader-$ref.sh"
done
python3 - "$proof" <<'PY'
import re
import sys
from pathlib import Path
from markdown_it import MarkdownIt

proof = Path(sys.argv[1])
document = Path("commands/sdd-worker.md").read_text()
guard, = re.findall(r"^   (Merge that row by union only when it preserves[^\n]+)$", document, re.M)
wrong = "Merge that row by union even if it loses pending work."
parser = MarkdownIt("commonmark")
for name, marker, indent, code_indent, code_type in (
    ("ordinal-alinhado", "2. Its instructions were illustrated below.", 6, 9, "fence"),
    ("marcador-vazio", "-", 3, 9, "code_block"),
    ("ordinal-vazio", "2.", 5, 7, "code_block"),
):
    for active in (False, True):
        case = f"{name}-{'ativo' if active else 'exemplo'}"
        replacement = "\n".join((
            "",
            "   1. The earlier procedure started at operation",
            " " * indent + marker,
            " " * code_indent + "~~~text",
            " " * (7 if name == "ordinal-alinhado" else code_indent) + guard,
            " " * code_indent + "~~~",
            "",
            "   " + (guard if active else wrong),
        ))
        variant = document.replace("   " + guard, replacement, 1)
        tokens = [t.type for t in parser.parse(variant) if guard in t.content]
        expect = [code_type, "inline"] if active else [code_type]
        print(case, tokens)
        assert tokens == expect, (case, expect, tokens)
        (proof / f"{case}.md").write_text(variant)
PY
for reader in "$proof"/reader-*.sh; do
  for variant in "$proof"/*.md; do
    bash -eu -c 'source "$1"; got=$(guidance_missing "$2"); printf "%s %s <%s>\n" "${1##*/}" "${2##*/}" "$got"' _ "$reader" "$variant"
  done
done
printf 'Fixtures em %s\n' "$proof"
~~~

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R8 | 1 · Excluir a condição de exemplo em bloco de código recuado depois de marcador vazio | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 ignores indented code after an empty list marker$' <<< "$o"); echo "$r $n"` → `0 1` |

Use um protótipo descartável para validar a distinção entre cerca, bloco recuado e prosa após mudanças da margem do item. Inclua os marcadores vazios `-` e `2.` com pares de exemplos e de condição ativa, junto com a reprodução anterior e os controles de QA. As três últimas correções já mexeram na classificação dessa margem. O protótipo precisa demonstrar o estado do bloco antes de outra edição do leitor.

## O que virou incremento

- R7, achado 1 da r7, fechado em `1e3776bac13b82ee83784c18a3ec252c5f12c1eb`. O replay distinguiu condição cercada de ativa e o Check R7 devolveu `0 1`.
- O achado 1 da r8 virou R8. A classificação ordinal na margem do parágrafo avançou. Reconhecer o marcador vazio agora introduz uma regressão na classificação do bloco recuado em escopo comparável, o que mantém Test Coverage em B.

~~~text
| R8 | Achado 1 da r8. Excluir a condição de F6 exibida apenas em bloco de código recuado após marcador vazio | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 ignores indented code after an empty list marker$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |
~~~

## O que foi refutado

- A duração e o rc do vermelho de EXEC estão em `/tmp/sdd-l7e-exec-r7.UOGtF1/worker-red.rc`, com `1 640`. O `worker-red.log` confirma uma única prova falha.
- O replay dos leitores preservados da r7 confirmou os oito resultados da tabela histórica, incluindo o controle sem prefixo. Saída em `r7-historical.log`. Os nove comentários de evidência da r7 conferiram com o log do sensor.
- O ordinal comum `2. texto` com cinco espaços de recuo inicia outro item na fixture examinada pelo Markdown-it. A hipótese de continuação do mesmo parágrafo nessa entrada foi refutada. A reprodução de R8 usa marcadores vazios e confirma que a condição se encontra em bloco de código recuado.

## Achados fora de escopo

O item **O procedimento trata todo `run` com rc 0 como PR aberto** permanece em `TODO.md:112`. A ocorrência desta missão já consta no registro da r1.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R8. Excluir da leitura de F6 a condição em bloco de código recuado após marcador vazio. Exigir o diagnóstico exclusivo e o aceite da versão ativa nos dois marcadores.

**Deferred (form)**

- LOW · `20-handoff-exec.md:137–140` · Documentation. A referência junto à medição aponta para o log das asserções. O arquivo vizinho `worker-red.rc` confirma rc e duração. A imprecisão do ponteiro preserva a nota.
- LOW · `40-review-r7.md:113–118` · Documentation. A tabela poderia apontar para as cópias dos leitores e para o controle sem prefixo. O replay confirmou todos os valores.

**Outside scope (tracker)**

- A orientação geral sobre PR integrado ou encerrado está em `TODO.md:112`.

_Cost footprint. Skill codereview 2.30.6, um agente de teste de contrato e dois verificadores de prosa em gpt-6.1-terra. Varredura de referências no delta e reproduções na sessão principal. Os agentes relataram 3, 5 e 7 chamadas de ferramenta._
