---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: REVIEW
rodada: 2
status: done
sessao: 01a2b89b-d278-7683-a015-782e8096a37c
data: 2026-12-27 14:56
gate: TEST_CMD=tests/run-all.sh executado com TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null em 6a464f46e02c4ab7b0ce73dc087b9f7ab330728a, árvore limpa, rc 0 em 7 min 58 s, com 195 provas do worker. Replay integral da REVIEW no mesmo SHA, rc 0 em 47 s, quatro Checks verdes. Test Coverage B pelo falso verde com regras comentadas e pelo falso vermelho com quebra de linha. R2 pending. Logs em /tmp/sdd-l7e-review-r2.RifMBW.
reviewed_head: 6a464f46e02c4ab7b0ce73dc087b9f7ab330728a
---

# Review — rodada r2 — Threads respondidos e orientações do worker

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

Revisão DELTA. A suíte e os quatro Checks concluídos passaram no SHA revisado.
R1 passou a detectar as três regressões reproduzidas na r1. R2 registra dois defeitos na leitura do procedimento.
Nota geral B, com Test Coverage B e Documentation B.

## Nota da rodada

### Escopo e detecção de segredos

`codereview:codereview base=e9234a1497ebb72696c0191db02f10b1e2626274`, com a skill 2.30.6 no Codex, até `6a464f46e02c4ab7b0ce73dc087b9f7ab330728a`. A verificação de prosa examinou as unidades alteradas dos handoffs EXEC e QA, do checkpoint, do TODO e da contagem de achados. O relatório r1 serviu de histórico para a comparação.

| Commit | Conteúdo verificado |
|---|---|
| `9202d41733bb6b1d5853a0d3115815d81eedefb2` | Abriu R1, registrou o achado de prosa e elevou a contagem para 43. `bash tests/check-todo.sh --check TODO.md` aceitou os 43 itens e `--anchors` devolveu zero âncoras fora do alvo. |
| `ec7e9a3baab825018efa2898325e8e6c605b9dc3` | Alterou as três verificações no sensor do worker e acrescentou controles negativos nomeados. |
| `2f3c27e273214f89c889c75e4dc625de7c3d068d` | Fechou R1 na tabela e registrou o resultado das três provas no handoff de EXEC. |
| `6a464f46e02c4ab7b0ce73dc087b9f7ab330728a` | Entregou a revalidação de QA no SHA anterior. A r2 mediu o HEAD atual. |

| Verificação | Resultado |
|---|---|
| Segredos no delta, regex e Gitleaks | PASS. Sete arquivos, 274 linhas adicionadas, zero ocorrências e zero erros. |
| Símbolos novos ou órfãos | `guidance_rule` tem três chamadores no sensor. Nenhuma interface mudou de grafia. |
| Bash e ShellCheck | `bash -n tests/check-worker.sh` e `shellcheck -S warning tests/check-worker.sh` retornaram rc 0. |

O cálculo automático inicial do escopo incluiu o diário. A triagem foi repetida com o caminho excluído. A revisão usou o recorte de notas fornecido no boot.

### Medições e prova dos riscos

`TEST_CMD=tests/run-all.sh` executado em `6a464f46e02c4ab7b0ce73dc087b9f7ab330728a` com `TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash -c 'tests/run-all.sh' </dev/null`. A árvore estava limpa. O comando registrou `suite green`, 195 provas do worker e rc 0 em 7 min 58 s. O recibo anterior era de `2f3c27e2`. Saída desta rodada em `/tmp/sdd-l7e-review-r2.RifMBW/suite.log`.

Replay executado antes de editar o checkpoint, no mesmo SHA. Rc 0 em 47 s. Saída em `/tmp/sdd-l7e-review-r2.RifMBW/checks.log`.

```bash
kit=/home/joruge/.wt/sdd-runtime-l7e
mission=20261227-l7e-threads-respondidos-e-textos-do-worker
checkpoint=docs/handoffs/$mission/checkpoint.md
TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission"
```

O checkpoint omite a declaração opcional de insumos. O leitor executou todas as células `done` com `verified_inputs` vazio. Nas chamadas a `check-worker.sh` e `check-kaizen.sh`, usou as saídas da suíte desta rodada para o mesmo SHA. O bloco `f1` teve execução própria. Os três scripts do leitor no runtime coincidem com as cópias da árvore revisada.

| Check | Resultado | Decisão e medida |
|---|---|---|
| I1 | `0 1` | Executado com a saída de `check-worker.sh` desta rodada. Confirmou os controles de participação, escrita e releitura. |
| I2 | `0 1 0 1` | Executado com as saídas dos dois sensores desta rodada. Confirmou as condições atuais do procedimento e os estados de conclusão do pipeline. |
| F1 | `0 1 0` | Executado com a saída de `check-kaizen.sh` desta rodada e nova execução da reprodução `f1` do handoff de QA. |
| R1 | `0 1 1 1` | Executado com a saída de `check-worker.sh` desta rodada. As três asserções esperadas apareceram uma vez cada. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I1","head":"6a464f46e02c4ab7b0ce73dc087b9f7ab330728a","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"I2","head":"6a464f46e02c4ab7b0ce73dc087b9f7ab330728a","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"F1","head":"6a464f46e02c4ab7b0ce73dc087b9f7ab330728a","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0","got":"0 1 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l7e-threads-respondidos-e-textos-do-worker","id":"R1","head":"6a464f46e02c4ab7b0ce73dc087b9f7ab330728a","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

| Risco do plano | Propriedade confrontada com a prova |
|---|---|
| Linha 189 · I1 · autoria e posição | O Check recusa o comentário inicial do autor, a resposta de terceiro e a identidade ausente. Confirma o ID do thread recusado e aceita resolução pelo autor e resposta dele em página posterior. |
| Linha 190 · I1 · histórico e escrita | O Check exige disposição e conta autenticada, recusa conversa humana e as mudanças de inventário ou HEAD, confirma a resposta exata e mede uma única escrita na retomada. Os controles de histórico, paginação e metadados malformados passaram. |
| Linha 191 · I1 · adiamento versus conserto | R1 recusa a exclusão da exigência de conferir o conserto. O recorte aceitou a frase em comentário HTML junto de uma ordem visível para responder sem a conferência. Falta distinguir a instrução ativa. Achado 1. |
| Linha 192 · I2 · F6 e diário | O Check exige as duas árvores protegidas e a ordem do diário. R1 recusa a inversão direta da condição de F6. O recorte aceita uma ordem visível de união incondicional quando a condição antiga fica comentada. Achado 1. |
| Linha 193 · I2 · orientação de merge | `check-kaizen.sh` mede `run` e `status` com PR aberto e a rodada B mais nova aceita pelo piso B. O piso A a recusa. Os controles `MERGED` e `CLOSED` passaram com os estados e próximos passos correspondentes. |

O recorte de dez provas do handoff de QA passou nesta rodada com rc 0. `bash tests/check-todo.sh --resolved TODO.md` devolveu os cinco títulos de L7e ligados a `e32f4144` e `7b4ef0a9`.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O auxiliar das três provas reutiliza o leitor das seções e o controle de cópias. Os chamadores e a validação sintática foram conferidos. |
| Type Safety | A | Os três controles recebem rótulo, diagnóstico e edição de texto, com argumentos citados e comparação literal de diagnóstico. As fixtures preservam os controles de tipos dos dados do GitHub. |
| Error Handling | A | A omissão direta e a inversão das três regras produziram falhas visíveis e rc 1. A divergência de comparação na prosa está registrada em Test Coverage. |
| Security | A | As provas de conta autenticada, ausência de escrita em conversa humana e releitura antes da escrita passaram. A inspeção do delta encontrou zero credenciais. |
| Performance | A | As novas variações usam cópias locais do procedimento e o mesmo leitor de seções. A execução integral concluiu em 7 min 58 s. |
| Test Coverage | B | As três variações originais agora falham. Regras antigas comentadas sustentam quatro aprovações mesmo com instruções visíveis contrárias. Uma quebra de linha equivalente reprova a confirmação. |
| Documentation | B | A instrução para seguir ao ato `pr` com `run` rc 0 segue aberta no TODO para `MERGED` e `CLOSED`. As medições dos handoffs foram confirmadas por saídas salvas e pelo replay. |
| **Overall** | **B** | A suíte e os quatro Checks passaram. R2 cobre dois vereditos incorretos reproduzidos nas novas asserções. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | As três condições novas contam texto dentro de comentários HTML como instrução. Uma ordem visível contrária passa quando a regra antiga fica no comentário. | `tests/check-worker.sh:4752`, `tests/check-worker.sh:4758`, `tests/check-worker.sh:4764` |
| 2 | LOW | O controle da confirmação depende da posição da quebra de linha no parágrafo. Redistribuir as mesmas palavras em linhas diferentes deixa o conteúdo aceito pela busca, mas reprova a prova porque a edição negativa deixou de casar. | `tests/check-worker.sh:4813`, `tests/check-worker.sh:4814` |

Na raiz da árvore avaliada, o recorte abaixo executa as mesmas quatro provas de procedimento do sensor, com a cópia escolhida por `COMMAND`.

```bash
scratch=$(mktemp -d)
cp commands/sdd-worker.md "$scratch/procedimento.md"
{
  printf '%s\n' 'set -uo pipefail' 'PROBES=0' 'fails=0'
  sed -n '509,512p;4522p;4588,4593p;4741,4818p' tests/check-worker.sh
  printf '%s\n' 'printf "provas=%s falhas=%s\n" "$PROBES" "$fails"' '(( PROBES == 4 && fails == 0 ))'
} > "$scratch/r1-sensor.sh"

sed -e '/^Before asking the worker to reply/i <!--' \
    -e '/^invoking the write\.$/a -->\nUse a published disposition commit without verifying the fix before replying.' \
    "$scratch/procedimento.md" > "$scratch/confirmacao-inativa.md"
sed 's/Do not open a round solely for that LOW\./<!-- Do not open a round solely for that LOW. --> Open a round solely for that LOW./' \
    "$scratch/procedimento.md" > "$scratch/low-inativo.md"
sed 's/Merge that row by union only when it preserves the facts and pending work from both sides\./<!-- & --> Merge that row by union whether or not it preserves the facts and pending work from both sides./' \
    "$scratch/procedimento.md" > "$scratch/f6-inativa.md"
sed 's/fixes each bot finding$/fixes/; s/^eligible for an automatic reply/each bot finding eligible for an automatic reply/' \
    "$scratch/procedimento.md" > "$scratch/confirmacao-reformatada.md"
for nome in procedimento confirmacao-inativa low-inativo f6-inativa confirmacao-reformatada; do
  rc=0
  COMMAND="$scratch/$nome.md" BOX="$scratch" bash "$scratch/r1-sensor.sh" || rc=$?
  printf '%s rc=%s\n' "$nome" "$rc"
done
```

| Cópia | Esperado | Observado |
|---|---|---|
| Procedimento íntegro | Aprovar as quatro provas. | Rc 0, quatro provas, zero falhas. |
| Confirmação comentada com ordem visível para responder sem conferir | Recusar a cópia e apontar a confirmação. | Rc 0, quatro provas, zero falhas. |
| Regra de LOW comentada com ordem visível de abrir rodada exclusiva | Recusar a cópia e apontar a condição de LOW. | Rc 0, quatro provas, zero falhas. |
| Condição de F6 comentada com ordem visível de unir sem preservar os dois lados | Recusar a cópia e apontar a condição da união. | Rc 0, quatro provas, zero falhas. |
| Parágrafo com a quebra movida de depois de `finding` para depois de `fixes` | Aprovar as quatro provas, pois as palavras e a ordem foram preservadas. | Rc 1, quatro provas, uma falha. A edição do controle imprimiu vazio onde se esperava `review: confirm the fix before replying`. |

O primeiro achado afeta a verificação de duas mitigações do plano e da condição de LOW exigida na missão. O segundo afeta uma edição de formatação válida do procedimento, que o plano pede para evitar congelar. As duas causas surgiram nas linhas do delta. As saídas do recorte estão em `/tmp/sdd-l7e-review-r2.RifMBW`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R2 | 1–2 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    commented guidance does not satisfy review and F6 checks$' <<< "$o"); b=$(grep -c '^  ok    reflow preserves the auto reply guidance check$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

O primeiro controle deve aceitar o procedimento íntegro e recusar cada uma das três cópias com regra comentada e instrução visível contrária. O segundo deve aceitar a reformatação e confirmar que, na cópia reformatada, retirar a exigência ainda produz o diagnóstico da confirmação. As provas de R1 continuam a medir as três variações diretas.

## O que virou incremento

- R1 foi fechado em `ec7e9a3baab825018efa2898325e8e6c605b9dc3`. O Check retornou `0 1 1 1`. Nesta rodada, reproduzi a exclusão da confirmação, a abertura de uma rodada exclusiva por LOW e a inversão da condição de F6. Cada cópia devolveu rc 1 com o diagnóstico correspondente. Na r1, as três alterações devolveram rc 0.
- R2 cobre duas causas distintas surgidas no teste de R1. A busca considera instrução um texto inativo em Markdown, e a edição negativa da confirmação depende da quebra exata de linha. O avanço em R1 é verificável mesmo com Test Coverage em B nas duas rodadas.

```markdown
| R2 | Achados 1–2 da r2. Distinguir regras ativas de frases comentadas e aceitar a quebra de linha equivalente | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    commented guidance does not satisfy review and F6 checks$' <<< "$o"); b=$(grep -c '^  ok    reflow preserves the auto reply guidance check$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- A alegação de que os resultados da EXEC careciam de saída salva foi refutada no log `EXEC-20261227-141224-aa32833e.stream.jsonl` da missão. Os eventos nas linhas 281 e 294 registram os 483 s, as 195 provas, o SHA `ec7e9a3b`, os quatro valores e rc 0. O handoff descreve `.r1-proof/checkpoint.md` como arquivo da cópia descartável.
- As alegações de ausência de evidência dos Checks, do recorte e da jornada de F1 foram refutadas no log `QA-20261227-144133-1793a708.stream.jsonl` da missão, linhas 62, 67 e 74. As saídas registram os quatro valores, dez provas com zero falhas e `MERGED` com rc 0 em ambos os verbos. A asserção `run and status reflect the merged PR` em `tests/check-kaizen.sh` verifica zero ocorrências de `pr-ready` e `resume review` no cenário integrado. Ela passou também na suíte desta rodada.
- A alegação de ausência de evidência sobre o registro de F1 foi verificada no índice versionado `docs/qa/bugs`. `git grep -c -i -E 'threads-respondidos-e-textos-do-worker|PR integrado aparece como aberto|38a0664d' HEAD -- docs/qa/bugs` encontrou zero arquivos com referência a F1.

## Achados fora de escopo

- O achado de prosa da r1 segue aberto em `TODO.md:112`. A jornada reproduz `PR merged` e `PR closed`, enquanto o procedimento e a proposta atribuem PR aberto à conclusão com rc 0. É o mesmo registro da missão.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Executar R2 para tornar o veredito sensível à instrução visível e aceitar quebras de linha equivalentes.
- O item de prosa no TODO orienta condicionar a transição ao estado confirmado do PR.

**Deferred (form)**

Nenhum achado de forma no delta.

**Outside scope (tracker)**

- A orientação de `run` com PR integrado ou encerrado permanece no item já aberto em `TODO.md:112`.

_Cost footprint: skill v2.30.6, um agente de contrato e dois verificadores (gpt-6.1-terra), varredura de símbolos na sessão principal, 44 unidades de prosa verificadas, 7 a 32 chamadas por agente._
