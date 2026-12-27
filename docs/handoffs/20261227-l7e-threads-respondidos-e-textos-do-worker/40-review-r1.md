---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: REVIEW
rodada: 1
status: done
sessao: 01a2b869-21f7-7f73-8ebb-d00c171cc5b2
data: 2026-12-27 14:00
gate: TEST_CMD=tests/run-all.sh executado com nice -n 10 de árvore limpa em e9234a1497ebb72696c0191db02f10b1e2626274, rc 0, suite green em 7 min 58 s, com 192 provas do worker. Log /tmp/sdd-l7e-review.lJS5W7/suite.log. Replay integral da REVIEW no mesmo SHA com rc 0. Test Coverage B. R1 pendente pelos três controles de procedimento reproduzidos.
reviewed_head: e9234a1497ebb72696c0191db02f10b1e2626274
---

# Review — rodada r1 — Threads respondidos e orientações do worker

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

Revisão FULL do diff da missão. A suíte e os três Checks concluídos passaram.
Três lacunas de cobertura reproduzidas viraram `R1`. A orientação contraditória para PR integrado ou encerrado foi registrada no arquivo de achados.
Nota geral B, com Test Coverage B e Documentation B.

## Nota da rodada

### Escopo e Detecção de Segredos

`codereview:codereview` FULL, com a skill 2.30.6 no Codex, sobre `origin/main` (`5dc7bdfe6cb75415f85bf00d2c6ec2d31a50797a`) até `e9234a1497ebb72696c0191db02f10b1e2626274`.
O diff abrange `bin/sdd`, `bin/sdd-worker`, os dois sensores modificados, `commands/sdd-worker.md`, `docs/worker.md`, `TODO.md` e os registros, o recibo, as âncoras de aceite e a proposta no diretório da missão. A revisão dos dois scripts Bash e a varredura dos novos símbolos ocorreram na sessão principal. Três agentes revisaram documentação, handoffs e contratos dos sensores. `checkpoint-notas.md` ficou restrito ao recorte fornecido no boot e fora das leituras do diff.

| Verificação | Resultado |
|---|---|
| Segredos no diff, regex e Gitleaks | PASS. 16 arquivos, 998 linhas adicionadas, zero ocorrências e zero erros. |
| Símbolos novos ou órfãos | Zero achados. `pipeline_completion_pr` tem dois chamadores. `GATE_PR_STATE` é publicado por `gate_PR`. `GH_PR_AUTHOR` é publicado por `gh_review_threads` e tem consumidores na classificação, na prontidão e na escrita. `account_login` é usado nas validações GraphQL. |

### Medições e prova dos riscos

`TEST_CMD=tests/run-all.sh` rodou com `nice -n 10` e com `TMPDIR`, `TMP` e `TEMP` em `/tmp` em `e9234a1497ebb72696c0191db02f10b1e2626274`. Retornou rc 0 em 7 min 58 s, com 192 provas do worker. O recibo verde anterior identifica `980eb4e5`. A nova medição cobre o HEAD lido nesta rodada.

Comando do replay na raiz do kit, rc 0, no mesmo SHA e antes da edição do checkpoint:

```bash
kit=/home/joruge/.wt/sdd-runtime-l7e
mission=20261227-l7e-threads-respondidos-e-textos-do-worker
checkpoint=docs/handoffs/$mission/checkpoint.md
"$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission"
```

O checkpoint omite a declaração opcional de insumos. A invocação usou o replay integral com `verified_inputs` vazio. O leitor executou as três células no replay integral. Para os trechos `check-worker.sh` e `check-kaizen.sh`, usou as saídas e os códigos de retorno da suíte verde desta rodada no mesmo SHA. O bloco `f1` do handoff executou no replay. O reúso foi interno à medição atual. Os scripts de leitura do runtime `check-checkpoint.sh`, `isolate-git.sh` e `pool.sh` são idênticos aos correspondentes da árvore avaliada.

| Check | Resultado | Propriedade observada |
|---|---|---|
| I1 | `0 1` | Célula executada com a saída de `check-worker.sh` da suíte atual. Confirma identidade do autor, posição da resposta, disposição, releitura, escrita única e retomada. A regra semântica do procedimento fica no achado 1. |
| I2 | `0 1 0 1` | Célula executada com as saídas dos dois sensores da suíte atual. `check-worker.sh` lê LOW, F6 e diário nas seções certas. `check-kaizen.sh` comprova PR aberto em A e B e recusa a rodada B com piso A. Os achados 2 e 3 medem regras que sobrevivem à alteração da prosa. |
| F1 | `0 1 0` | Célula executada com a saída de `check-kaizen.sh` da suíte atual e execução nova do bloco `f1`. O cenário MERGED chega a rc 0 em `run` e `status`. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I1","head":"e9234a1497ebb72696c0191db02f10b1e2626274","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I2","head":"e9234a1497ebb72696c0191db02f10b1e2626274","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"F1","head":"e9234a1497ebb72696c0191db02f10b1e2626274","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0","got":"0 1 0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

A revisão confrontou as cinco mitigações do [plano, linhas 189–193](01-plano.md#riscos-e-não-feitos) com as asserções dos Checks:

| Risco do plano | Evidência da rodada |
|---|---|
| Linha 189 · I1 · autoria e posição | `tests/check-worker.sh:3503` nega a abertura da prontidão após comentário inicial do autor, resposta de terceiro ou identidade ausente. Passam a resolução pelo autor e a resposta dele em página posterior. Página inválida devolve rc 3. |
| Linha 190 · I1 · histórico e escrita | `tests/check-worker.sh:3550` exige disposição e conta autenticada, recusa conversa humana, inventário alterado e HEAD divergente, confere a resposta exata no thread encerrado e repete o comando com uma escrita acumulada. As asserções de disposições e follow-ups do replay de QA passam no mesmo HEAD. |
| Linha 191 · I1 · adiamento versus conserto | A regra está em `commands/sdd-worker.md:699`. O Check passa quando o texto é removido do recorte. Falta a asserção de confirmação de conserto e interrupção em caso de dúvida antes de `--resolve`. Achado 1. |
| Linha 192 · I2 · F6 e diário | O Check confirma o adiamento do diário fora das duas árvores e as condições de registro. A condição que limita a união de F6 à preservação dos dois lados pode ser invertida sem reprovação. Achado 3. |
| Linha 193 · I2 · orientação de merge | `tests/check-kaizen.sh:1374` mantém A, aceita o B mais novo com piso B e o recusa com piso A. `run` e `status` apontam para `pr-ready` no HEAD publicado com PR aberto. O procedimento exige `ready <sha>` em `commands/sdd-worker.md:138`. |

Foram observados os quatro estados da jornada, cada um com `run` e `status` em rc 0. Em OPEN nas rodadas A e B, ambos indicaram `pr-ready` e a retomada condicional de `review`. Em MERGED, exibiram `PR merged` e `sdd close`. Em CLOSED, exibiram `PR closed` e o lembrete condicionado a eventual merge. Nenhum dos dois últimos estados exibiu `pr-ready` ou `resume review`.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O runner aproveita a mesma avaliação do gate PR na tabela e no resumo. O worker reutiliza a classificação do thread e a rotina de resposta. |
| Type Safety | A | As leituras JSON validam a identidade, os tipos das conexões e o enum do PR. Os cenários de entrada ilegível mantêm rc 3. |
| Error Handling | A | A recusa aponta o ID do thread. Os controles de página inválida, revisão alterada e confirmação de escrita distinguem recusa de falha de leitura. |
| Security | A | A escrita nova exige conta autenticada igual à do autor do PR, disposição ancestral e releitura. Os controles de conta divergente e de conversa humana preservam zero escritas. |
| Performance | A | A identidade vem nas consultas paginadas existentes. A releitura adicional ocorre nos candidatos já resolvidos e preserva o controle de snapshot. |
| Test Coverage | B | Os sensores passam com três omissões ou inversões de regras exigidas no procedimento. R1 cobre os três casos reproduzidos. |
| Documentation | B | A proposta de anatomia e a transição do run para pr ainda atribuem PR aberto a toda conclusão com rc 0, inclusive após merge. |
| **Overall** | **B** | Os fluxos exercitados passaram. A cobertura das orientações ainda exige R1, e a regra de conclusão precisa distinguir os estados do PR. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A confirmação do conserto antes da resposta automática pode desaparecer sem reprovar I1. | `tests/check-worker.sh:3600`, `commands/sdd-worker.md:699` |
| 2 | MEDIUM | O Check de I2 aceita uma instrução para abrir rodada exclusiva por um LOW de comportamento. Ela reintroduz a volta que o item do LOW pretende evitar. | `tests/check-worker.sh:4752`, `commands/sdd-worker.md:689` |
| 3 | MEDIUM | O Check de I2 aceita a união de F6 sem exigir a preservação dos fatos e pendências dos dois lados. | `tests/check-worker.sh:4759`, `commands/sdd-worker.md:928` |
| 4 | MEDIUM | A transição do procedimento trata todo `run` com rc 0 como PR aberto, e a proposta de anatomia declara o mesmo de `pipeline complete`. Isso envia a sessão para `pr` quando o runner já informou MERGED ou CLOSED. Tipo `behavior`. | `commands/sdd-worker.md:128`, `commands/sdd-worker.md:142`, `anatomy-proposal.md:11` |

Os achados 1–3 foram reproduzidos em cópias descartáveis da versão revisada do comando. O recorte executa a asserção real `worker guidance covers the round and checkout boundaries`, incluindo seus seis controles. O original e cada uma das três variações retornaram rc 0 com `provas=1 falhas=0` e com a mesma linha `ok`. A primeira variação removeu somente as três linhas da confirmação semântica. O `rg` dos sensores não encontrou outra asserção dessa regra. As outras variações trocaram `Do not open a round solely for that LOW.` por `Open a round solely for that LOW.` e `Merge that row by union only when it preserves` por `Merge that row by union whether or not it preserves`. Cada alteração foi confirmada na cópia antes de rodar o sensor.

```bash
scratch=$(mktemp -d)
cp commands/sdd-worker.md "$scratch/original.md"
sed '/^Before asking the worker to reply, verify that the disposition commit fixes each bot finding$/,/^invoking the write\.$/d' \
  "$scratch/original.md" > "$scratch/sem-conserto.md"
sed 's/Do not open a round solely for that LOW\./Open a round solely for that LOW./' \
  "$scratch/original.md" > "$scratch/rodada-extra.md"
sed 's/Merge that row by union only when it preserves/Merge that row by union whether or not it preserves/' \
  "$scratch/original.md" > "$scratch/uniao-sem-condicao.md"
for probe in original sem-conserto rodada-extra uniao-sem-condicao; do
  {
    printf '%s\n' 'set -uo pipefail' 'PROBES=0' 'fails=0'
    sed -n '509,512p;4522p;4588,4593p;4741,4794p' tests/check-worker.sh
    printf '%s\n' 'printf "provas=%s falhas=%s\n" "$PROBES" "$fails"' '(( PROBES == 1 && fails == 0 ))'
  } | COMMAND="$scratch/$probe.md" BOX="$scratch" bash
  printf '%s rc=%s\n' "$probe" "$?"
done
```

Para o achado 4, o replay de controle usa `tests/check-kaizen.sh:31`, `:1020`, `:1291` e `:1374` para montar a missão `20260102-donemission` e suas rodadas A e B. `FIXTURE_PR_STATE=MERGED` e `FIXTURE_PR_STATE=CLOSED`, com piso B, devolveram rc 0 e o estado correspondente nos dois verbos. O código de `next` dá seguimento ao lote já integrado e para quando há apenas PR encerrado (`bin/sdd-worker:1360`, `:1367`). A primeira linha da tabela e o parágrafo de retomada ainda mandam tratar `pr` pelo código de saída. O agente da DOCS receberia a mesma premissa errada se copiasse a seção 4 da proposta atual.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1–3 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    auto replies require a confirmed fix in the review act$' <<< "$o"); b=$(grep -c '^  ok    a behavioral LOW alone does not start a review round$' <<< "$o"); c=$(grep -c '^  ok    the F6 union requires preserving both sides$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` |

## O que virou incremento

- `R1` reúne três regressões baratas do mesmo sensor. A execução deve provar a rejeição da cópia que omite a confirmação antes de `--resolve`, a da cópia que abre rodada exclusiva por LOW e a da cópia que permite união de F6 sem a condição de preservação. Cada asserção deve aceitar a redação válida e rejeitar sua variação. O texto já contém as três regras na versão íntegra.

```markdown
| R1 | Achados 1–3 da r1. Cobrir as condições de resposta, de rodada para LOW e de união de F6 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    auto replies require a confirmed fix in the review act$' <<< "$o"); b=$(grep -c '^  ok    a behavioral LOW alone does not start a review round$' <<< "$o"); c=$(grep -c '^  ok    the F6 union requires preserving both sides$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | pending | — |
```

## O que foi refutado

- F1 havia anunciado PR aberto após merge. O replay executado nesta rodada encontrou `PR merged` e o próximo passo `sdd close` para os dois verbos. Os controles A, B e CLOSED continuam verdes. Conserto `38a0664d`, prova `F1` em `0 1 0`.
- A hipótese de resposta em duplicidade na retomada do caso autorizado foi refutada pelas sete provas do replay de QA, com rc 0. O dublê preservou `resolvedBy`, conferiu a resposta do autor e manteve uma única chamada de escrita acumulada.
- Os cinco `RESOLVED by` identificam consertos alcançáveis. `bash tests/check-todo.sh --resolved TODO.md` devolveu os cinco títulos nos SHAs `e32f4144` e `7b4ef0a9`. O sensor de âncoras confirmou 42 referências no HEAD revisado.

## Achados fora de escopo

- Achado 4 registrado em `TODO.md`, em **Comentário e registro**, como correção de prosa. O roteiro é usado por outras missões e a instrução errada pode encaminhar a uma publicação desnecessária após merge. A mesma correção deve alcançar a proposta antes da aplicação pelo mantenedor.
- A distinção automática de conserto e adiamento continua no item preexistente sobre `review-findings --resolve`. A mitigação aprovada para esta missão é a verificação pelo ato `review`, medida pelo incremento de cobertura.

## Pendências / Decisions for a Human

Nenhuma decisão nova.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Executar `R1` para as três lacunas de cobertura requeridas.
- Corrigir a orientação por estado do PR conforme o achado de prosa registrado no arquivo de achados.

**Deferred (form)**

- `TODO.md:153` e `TODO.md:162`. As frases antigas ficaram interrompidas ao acrescentar o registro da resolução. Os cinco marcadores e as âncoras são verificáveis, e o procedimento contém as instruções vigentes.
- `03-leitura-independente.md:4`. Há um espaço final no campo vazio `approved_fixes`, apontado por `git diff --check` sobre o diff da missão. O recibo conserva o conteúdo e o veredito aprovados.

_Cost footprint: skill v2.30.6, três agentes por arquivo ou grupo (gpt-6.1-terra), zero verificadores, varredura de código morto na sessão principal, cinco arquivos lidos integralmente pelos agentes, duas a dez chamadas por agente._
