---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: REVIEW
rodada: 4
status: done
sessao: 01a2b911-32eb-7711-9463-582b39a577b2
data: 2026-12-27 17:07
gate: TEST_CMD=tests/run-all.sh executado com TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null em ef2620a920fe7b7124ce04bd21653e6c1451c433, árvore limpa, rc 0 em 478 s, 199 provas do worker. Replay com --review rc 0 e explícito rc 0, seis Checks verdes em cada. Test Coverage B. Persiste o falso verde de F6 com recuo de lista e foram reproduzidos falsos vermelhos com duas quebras equivalentes no documento. R4 pending. Saídas em /tmp/sdd-l7e-review-r4.Yz3KHq/suite.log, /tmp/sdd-l7e-review-r4.Yz3KHq/checks-review.log e /tmp/sdd-l7e-review-r4.Yz3KHq/checks-full.log.
reviewed_head: ef2620a920fe7b7124ce04bd21653e6c1451c433
---

# Review — rodada r4 — Threads respondidos e orientações do worker

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

R3 passou nos casos originais da r3. O sensor ainda aprova uma ordem contrária em F6 quando a regra correta está numa cerca com recuo relativo à lista. Duas quebras equivalentes no documento de entrada reprovam controles do próprio sensor.
Test Coverage B, Documentation B e Overall B. Os dois achados do sensor entram em R4.

## Nota da rodada

Apliquei `codereview:codereview base=df949a747c04b02afc95c9bcb17544d6d3dd712d` pelo fluxo nativo do Codex, até `ef2620a920fe7b7124ce04bd21653e6c1451c433`. Revisei o delta de `tests/check-worker.sh`, `20-handoff-exec.md`, `30-handoff-qa.md`, `40-review-r3.md` e `checkpoint.md`, com os Checks e as reproduções do plano e da QA. A verificação de prosa recebeu 133 unidades nos quatro documentos. O verificador informou conferência parcial das referências. Conferi as afirmações que sustentam o veredito em logs, commits e replays.

| Commit | Conteúdo verificado |
|---|---|
| `6d515d63522d37c18a5f5ba899e39293d29c1865` | Acrescentou o relatório da r3 e abriu R3. |
| `3c126a37f0097b550cf019640346bf298e020658` | Alterou a filtragem Markdown e os controles. É o conserto registrado em R3. |
| `f22461fe147b9aa0cf7473593249be1dbb8b0358` | Registrou as medições de EXEC e marcou R3 como `done`. |
| `ef2620a920fe7b7124ce04bd21653e6c1451c433` | Registrou a revalidação de QA. As alterações desde o SHA testado por QA são o handoff e a nota da QA. |

### Verificações do delta

| Verificação | Resultado |
|---|---|
| Detecção de segredos | PASS. Regex e Gitleaks examinaram cinco arquivos e 342 linhas adicionadas, com zero ocorrências e zero erros. |
| Sintaxe e lint | `bash -n tests/check-worker.sh`, `shellcheck -S warning tests/check-worker.sh` e `git diff --check` retornaram rc 0. |
| Referências em uso | `reply_guidance`, `reply_pattern` e `comment_reply_mutation` alimentam os controles. `wrap_start` e `wrap_end` entram no laço de verificação. A varredura do delta não encontrou símbolos órfãos. |
| Leitor indisponível | Com `python3` simulado com rc 127, o recorte produziu oito falhas em oito provas e terminou com rc 1. |
| Prosa de EXEC e QA | Os logs de `3c126a37` e `f22461fe` confirmam 199 provas do worker e o reteste dos seis Checks. O `0 1 1` é a saída da célula R3 do checkpoint, cuja leitura já aparece no início do boot de EXEC. |

### Medições

Rodei `TEST_CMD` no HEAD revisado com a árvore limpa. O aviso anterior aponta para `f22461fe147b9aa0cf7473593249be1dbb8b0358`, por isso executei a suíte novamente.

~~~bash
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null
kit=/home/joruge/.wt/sdd-runtime-l7e
mission=20261227-l7e-threads-respondidos-e-textos-do-worker
checkpoint=docs/handoffs/$mission/checkpoint.md
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission"
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint"
~~~

Os comandos rodaram em `ef2620a920fe7b7124ce04bd21653e6c1451c433`. A suíte retornou rc 0 em 478 s, com `suite green` e 199 provas do worker. `--review` retornou rc 0 em 526 s e o replay explícito retornou rc 0 em 30 s. Os dois confirmaram seis Checks verdes. Sem declaração de insumos, deixei `verified_inputs` vazio. O leitor de REVIEW executou os sensores no SHA atual e repetiu o bloco `f1`. O replay explícito usou as saídas da suíte deste mesmo SHA para os sensores compartilháveis. Saídas em `/tmp/sdd-l7e-review-r4.Yz3KHq/suite.log`, `/tmp/sdd-l7e-review-r4.Yz3KHq/checks-review.log`, `/tmp/sdd-l7e-review-r4.Yz3KHq/checks-full.log` e `/tmp/sdd-l7e-review-r4.Yz3KHq/qa-recorte.log`.

| Check | Esperado | Obtido | Decisão |
|---|---|---|---|
| I1 | `0 1` | `0 1` | Executado no SHA atual, a prova de autoria apareceu uma vez. |
| I2 | `0 1 0 1` | `0 1 0 1` | Executado no SHA atual, as provas de procedimento e da saída de `run` e `status` apareceram uma vez cada. |
| F1 | `0 1 0` | `0 1 0` | Executado no SHA atual, a prova de PR integrado apareceu uma vez e o bloco `f1` retornou rc 0. |
| R1 | `0 1 1 1` | `0 1 1 1` | Executado no SHA atual, os três controles de revisão apareceram uma vez cada. |
| R2 | `0 1 1` | `0 1 1` | Executado no SHA atual, os dois controles de comentário e reformatação apareceram uma vez cada. |
| R3 | `0 1 1` | `0 1 1` | Executado no SHA atual, os dois controles de cerca e comentário integral apareceram uma vez cada. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I1","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I2","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"F1","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0","got":"0 1 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R1","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R2","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R3","head":"ef2620a920fe7b7124ce04bd21653e6c1451c433","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

O recorte do [handoff de QA](30-handoff-qa.md) rodou no mesmo HEAD, com 14 provas, zero falhas e rc 0. `bash tests/check-todo.sh --resolved TODO.md` retornou rc 0 e listou os cinco títulos da missão ligados a `e32f4144` e `7b4ef0a9`.

### Provas dos riscos do plano

| Risco em `01-plano.md` | Propriedade confrontada com a prova |
|---|---|
| Linha 189 · I1 · autoria e posição | A prova `resolved threads require PR author evidence` e o recorte de QA recusam a resolução por terceiro sem comentário posterior do autor, inclusive quando outra conta responde. A resolução pelo autor e a resposta dele em página posterior são os controles verdes. |
| Linha 190 · I1 · histórico e escrita | O recorte preserva disposição verificada, paginação e recusa de dados malformados. A QA confirma uma escrita autorizada, o thread encerrado e a retomada sem segunda escrita. |
| Linha 191 · I1 · adiamento versus conserto | O controle de R1 acusa a retirada de `fixes`. R2 e R3 acusam a confirmação em comentário ou no exemplo original. O achado 2 mostra onde o sensor perde estabilidade quando a confirmação continua ativa. A distinção entre conserto e adiamento continua a cargo do ato `review`. |
| Linha 192 · I2 · F6 e diário | Os controles do diário cobram as duas árvores e a ordem. A prova de F6 rejeita a retirada direta da condição e a cerca de três espaços. Falta a asserção de que a condição confinada a uma cerca com recuo relativo à lista não vale como prosa. Achado 1. |
| Linha 193 · I2 · orientação do merge | A prova de `check-kaizen.sh` cobre `run` e `status` abaixo de A com PR aberto. O replay de F1 confirma a integração e a suíte cobre `CLOSED`, além dos controles de piso e PR aberto. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta reutiliza o auxiliar de controle e mantém a seleção das seções junto aos diagnósticos que ela alimenta. |
| Type Safety | A | O Bash passa argumentos de `sed` como campos citados e o leitor Python recebe texto por stdin. As comparações dos diagnósticos são literais. |
| Error Handling | A | O recorte acusa a indisponibilidade do leitor com rc 1 e oito provas reprovadas. |
| Security | A | O delta não introduz credenciais nem caminhos de escrita remota, e a prova de autoria e escrita autorizada passou com GitHub simulado. |
| Performance | A | O sensor limita a filtragem a uma leitura local por chamada, sem espera nem consulta externa. |
| Test Coverage | B | O recorte aprovou a regra contrária de F6 em oito provas e reprovou duas versões com renderização equivalente. |
| Documentation | B | Permanece aberto o achado de prosa da r1 sobre o próximo ato após integração ou encerramento do PR. |
| **Overall** | **B** | R3 corrigiu os casos originais. O falso verde de F6 e os falsos vermelhos de reformatação foram reproduzidos e entram em R4. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A cerca de um exemplo dentro da lista de F6 é lida como prosa quando tem quatro espaços absolutos. Isso aprova a ordem ativa de unir mesmo com perda de pendências. | `tests/check-worker.sh:4751`, `tests/check-worker.sh:4758` |
| 2 | MEDIUM | O próprio documento pode já usar a quebra que o controle tenta inserir. O sensor então reprova o documento válido e, na quebra inicial, também edita só uma das extremidades do exemplo. | `tests/check-worker.sh:4855`, `tests/check-worker.sh:4889`, `tests/check-worker.sh:4894` |

### Reprodução independente

Rodei `bash /tmp/sdd-l7e-review-r4.Yz3KHq/repro.sh` na raiz. O script extrai `section`, `control` e `guidance_missing` e roda as oito provas de `tests/check-worker.sh:4791` a `4907` com `COMMAND` apontado para cada cópia. O recorte íntegro retornou rc 0. A preparação das entradas abaixo permite repetir o teste se o diretório temporário expirar.

~~~bash
scratch=$(mktemp -d) || exit 1
python3 - "$scratch" <<'PY'
from pathlib import Path
import sys

out = Path(sys.argv[1])
document = Path('commands/sdd-worker.md').read_text()
f6 = '   Merge that row by union only when it preserves the facts and pending work from both sides.'
start = 'Before asking the worker to reply,'
end = 'invoking the write.'
assert all(document.count(anchor) == 1 for anchor in (f6, start, end))
(out / 'f6.md').write_text(document.replace(f6, '\n    ~~~text\n' + f6 + '\n    ~~~\n\n   Merge that row by union even if it loses pending work.'))
(out / 'inicio.md').write_text(document.replace(start, 'Before asking the worker\nto reply,'))
(out / 'fim.md').write_text(document.replace(end, 'invoking the\nwrite.'))
PY
{
  printf '%s\n' 'set -uo pipefail'
  sed -n '4522p;4588,4594p;4741,4789p' tests/check-worker.sh
  printf '%s\n' 'fails=0' 'PROBES=0' \
    'pass() { PROBES=$((PROBES + 1)); printf "ok %s\n" "$1"; }' \
    'fail() { PROBES=$((PROBES + 1)); fails=$((fails + 1)); printf "FAIL %s — %s\n" "$1" "$3"; }'
  sed -n '4791,4907p' tests/check-worker.sh
  printf '%s\n' 'printf "%s provas, %s falhas\n" "$PROBES" "$fails"' '(( PROBES == 8 && fails == 0 ))'
} > "$scratch/recorte.sh"
bash -n "$scratch/recorte.sh" || exit 2
for copy in commands/sdd-worker.md "$scratch/f6.md" "$scratch/inicio.md" "$scratch/fim.md"; do
  rc=0
  COMMAND="$copy" BOX="$scratch" bash "$scratch/recorte.sh" || rc=$?
  printf '%s rc=%s\n' "$copy" "$rc"
done
~~~

| Entrada | Esperado | Obtido |
|---|---|---|
| Documento íntegro | Oito provas verdes | 8 verdes, rc 0 |
| F6 com a condição dentro de `~~~text` | Recusa com `conflict: bounded F6 union` | 8 verdes, rc 0. `guidance_missing` não imprimiu diagnóstico. `markdown-it` renderizou a condição dentro de `<pre><code>` e a ordem contrária num parágrafo do item. |
| Quebra depois de `worker` | A orientação e os controles passam | 2 de 8 falharam, rc 1. O controle da cerca imprimiu vazio e o gerador acusou `reflowed-start.md was not reflowed`. |
| Quebra depois de `the` em `invoking the write.` | A orientação e os controles passam | 1 de 8 falhou, rc 1, com `reflowed-end.md was not reflowed`. |

As duas cópias reformatadas renderizaram o mesmo HTML do original após normalizar espaços. Nos dois casos, `guidance_missing` aceitou a instrução. A regressão está nas mutações do documento e na expectativa de que a cópia sempre difira do original. No caso de F6, o recuo permitido deve ser calculado a partir do item de lista. O leitor de exemplos em `tests/check-checkpoint.sh` já distingue essa margem. Em um protótipo descartável com esse leitor, a contagem da regra na prosa caiu de 1 no original para 0 na cópia com a cerca, como esperado.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R4 | Achado 1. A condição de F6 em um exemplo cercado válido dentro da lista deve ser ignorada. | A asserção `a fence inside the F6 list item cannot satisfy its guard` deve aparecer uma vez. |
| R4 | Achado 2. O documento já reformatado deve passar e ainda produzir o diagnóstico exclusivo da confirmação depois de comentar as duas frases ou movê-las para uma cerca. | A asserção `guidance controls accept an already reflowed source paragraph` deve aparecer uma vez. |

A célula R4 exige rc 0 do sensor e as duas asserções verdes. Na saída do worker da suíte revisada, o sensor saiu com rc 0 e nenhuma das duas asserções novas apareceu (`0 0 0`).

## O que virou incremento

- R3 está fechado em `3c126a37f0097b550cf019640346bf298e020658`, com Check `0 1 1`. Os três exemplos da r3 e as três quebras então usadas como cópias continuam cobertos. A confirmação é comentada por inteiro nessas cópias.
- O problema de F6 persiste com Markdown válido fora do recuo absoluto aceito. O controle de comentário ficou estável nas cópias originais, mas a geração das cópias e o controle de cerca ainda dependem das linhas do documento de entrada. A comparação com a r3 sustenta manter Test Coverage em B e pedir o redesenho local em R4. A prova precisa reconhecer a margem da lista e trabalhar a partir dos limites das duas frases, preservando as asserções já verdes.

~~~text
| R4 | Achados 1–2 da r4. Validar cercas internas da lista de F6 e executar os controles sobre a confirmação já reformatada | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    a fence inside the F6 list item cannot satisfy its guard$' <<< "$o"); w=$(grep -c '^  ok    guidance controls accept an already reflowed source paragraph$' <<< "$o"); echo "$r $f $w"` → `0 1 1` | pending | — |
~~~

## O que foi refutado

- R3 corrige os exemplos e as quebras que deram origem ao incremento. Os dois controles constam entre as oito provas verdes no recorte íntegro. Os novos casos atingem o mesmo contrato por caminhos que as provas anteriores não exercitam.
- O verificador sugeriu que o boot de EXEC promete que a execução direta de `tests/check-worker.sh` imprime `0 1 1`. A saída realmente vem da célula composta. O boot aponta para o checkpoint nas linhas 98–101 e chama `0 1 1` de resultado do Check na linha 116. A redação pode aproximar essas duas referências. O ponto fica em `Deferred (form)`.

## Achados fora de escopo

O item **O procedimento trata todo `run` com rc 0 como PR aberto** permanece em `TODO.md:112`, onde a r1 registrou também o ajuste da proposta de anatomia. A mesma ocorrência já está vinculada a esta missão.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Executar R4 com controles sobre a prosa de lista e sobre o documento já reformatado. Repetir os controles de R1–R3 e o recorte de QA.

**Deferred (form)**

- LOW · `20-handoff-exec.md:116` · Documentation. Referenciar a célula R3 diretamente ao citar `0 1 1`. A ordem de execução e o checkpoint já estão disponíveis no boot, e a célula produz o resultado declarado.

**Outside scope (tracker)**

- A orientação operacional pós-merge permanece no item aberto em `TODO.md:112`.

_Cost footprint: skill 2.30.6 do caminho fornecido, marketplace local em 2.30.7 (`8485da1`), um agente de contrato e um verificador `gpt-6.1-terra` com 133 unidades, 11 chamadas declaradas pelos agentes, varredura de símbolos do delta e reprodução na sessão principal._
