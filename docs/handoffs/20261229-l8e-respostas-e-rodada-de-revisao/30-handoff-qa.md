---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: QA
status: done
sessao: 01a2c506-cff6-74f0-8230-37866ec9eb14
data: 2026-12-30 00:43
gate: Em 2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef, tests/run-all.sh do runner deu rc 0 e suite green em 23 etapas, com 202 sondas do worker e 1083 âncoras de mutação (.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261230-002844-LavGgs.log). A execução focal de tests/check-worker.sh chamou sdd-worker review-findings --resolve e pr-ready nas respostas exatas, com os quatro formatos e a confirmação prévia do CodeRabbit aprovados. sdd-worker codex-wait releu o mesmo comentário e entregou receipt. Com 3 s de saldo deu no-receipt e rc 1 em 3 s nas quatro consultas lentas do F1. Na fixture review_integration_briefing, sdd-worker pr-ready sobre rodadas commitadas deu ready e rc 0 no caso original de F2, e recusou comentários HTML e marcadores de R1. Check F2 0 1 1 1 1 e I4 0 4 0. A mesma jornada reproduziu falso ready e recusa indevida com citações que atravessam linhas, encaminhados em F3.
qa_tested_head: 2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef
---

# Handoff — QA — Respostas e rodada de revisão do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal percorridas. F1, R1 e F2 passaram no reteste.
Dos três achados de lógica da QA, F1 e F2 têm conserto confirmado e F3 segue `pending` para EXEC.
Zero specs Playwright e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, sem remoto configurado.
- **Commit avaliado** `2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef` — `docs(missão): registrar a recuperação do gate de execução`.
- **Árvore de trabalho** limpa durante os retestes.
- **Suíte** `tests/run-all.sh` do runner com rc 0, `suite green`, 23 etapas, 202 sondas do worker e 1083 âncoras de mutação. [Log do runner](../../../.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261230-002844-LavGgs.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas foram executadas no terminal.

## O que foi feito

- `ac12dc8d` — A fixture chamou `review-findings --resolve` e `pr-ready` com os quatro formatos de disposição. Verificou as frases exatas, o diagnóstico de resposta divergente e uma única resposta quando o CodeRabbit já havia fechado a conversa.
- `88962a8d` e `a87dab20` — A fixture releu o comentário do Codex no mesmo ID e no head do pedido. O recibo com achados concluiu `codex-wait` e manteve a recusa de `pr-ready`. O reteste real de F1 confirmou as quatro consultas lentas limitadas ao saldo de 3 s.
- `13b95c49`, `c19e503f` e `03f4b7c2` — O briefing entregou as duas linhas de junção. A rodada commitada passou com ambos os resultados ativos. A fixture recusou cada resultado ausente, os comentários HTML e os marcadores por preencher. A reprodução original de F2 devolveu `ready`. A variação com crases em linhas diferentes reproduziu os dois sintomas de F3.
- `cd4d926b` — A célula I4 deu `0 4 0`. A regra dos quatro textos admite defeito de uso real e mantém a injeção exclusivamente artificial como limite. Segurança, perda de dados e falso verde alcançáveis entram na primeira ocorrência.
- `44d13b19` — A suíte verde do runner inclui a fixture de revisão seletiva com data controlada. A recuperação e o teste da virada do dia estão no [handoff de EXEC](20-handoff-exec.md#reteste-do-gate-de-exec).

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Sete incrementos `done` e F3 `pending`, com regressão e nova passagem pela jornada delta no mesmo Check. |
| [F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | Reprodução e reteste do saldo do pedido. |
| [F2](#f2--o-código-em-linha-oculta-resultados-válidos) | Reprodução e reteste das provas ativas após o delimitador em código na mesma linha. |
| [F3](#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada) | Duas reproduções de interpretação de código que atravessa linhas. |
| [20-handoff-exec.md](20-handoff-exec.md) | Consertos, controles e recibos dos seis títulos. |
| [Registro de bugs](../../qa/bugs/) | Cinco registros `verified` e um `fixed`. Os F desta missão têm reprodução neste handoff. |

### F1 — A consulta ao GitHub ultrapassa o prazo do pedido

Na raiz do checkout, execute o bloco com Bash. O PR simulado fica aberto no head local. Cada chamada retoma um pedido feito há 3597 s, com 3 s de saldo. O dublê devolve respostas válidas do GitHub. Nos dois cenários lentos, só muda a latência da listagem de comentários ou de `gh pr view`. O relógio e a espera são reais. É o caminho de uma consulta a um serviço externo perto do fim do prazo do ato `review`. [Contrato do ato](../../../commands/sdd-worker.md#L719)

```bash
lab=$(mktemp -d /tmp/sdd-l8e-qa.XXXXXX) || exit
cat > "$lab/gh" <<'SH'
#!/usr/bin/env bash
set -eu
case "$*" in
  'pr view 41 --json headRefOid,mergeable,state')
    sleep "${QA_PR_DELAY:-0}"
    printf '{"headRefOid":"%s","state":"OPEN","mergeable":"MERGEABLE"}\n' "$QA_HEAD" ;;
  'repo view --json nameWithOwner -q .nameWithOwner')
    printf '%s\n' 'fixture/sdd' ;;
  'api --paginate repos/fixture/sdd/issues/41/comments')
    sleep "${QA_COMMENTS_DELAY:-0}"
    printf '[{"user":{"login":"chatgpt-codex-connector[bot]"},"body":"<!-- codex-review-state:v1 {\\"code_review\\":{\\"commit_sha\\":\\"%s\\",\\"status\\":\\"completed\\",\\"has_unresolved_findings\\":false}} -->"}]\n' "$QA_HEAD" ;;
  *) exit 9 ;;
esac
SH
chmod +x "$lab/gh"
QA_HEAD=$(git rev-parse HEAD) || exit
export QA_HEAD
mission_dir=docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao
for scenario in fast delayed-comments delayed-initial-pr; do
  QA_PR_DELAY=0 QA_COMMENTS_DELAY=0
  case "$scenario" in
    delayed-comments) QA_COMMENTS_DELAY=6 ;;
    delayed-initial-pr) QA_PR_DELAY=6 ;;
  esac
  requested_at=$(($(date +%s) - 3597))
  SECONDS=0
  rc=0
  result=$(QA_PR_DELAY="$QA_PR_DELAY" QA_COMMENTS_DELAY="$QA_COMMENTS_DELAY" \
    PATH="$lab:$PATH" timeout -k 1 12 ./bin/sdd-worker codex-wait \
    "$mission_dir" 41 --request "$QA_HEAD" "$requested_at") || rc=$?
  printf '%s rc=%s elapsed=%ss output=%s\n' "$scenario" "$rc" "$SECONDS" "$result"
done
printf 'lab=%s\n' "$lab"
```

**Observado antes do conserto.** Em `e9bf1bb78cef373e496028d675a0b134535a0285`, o controle `fast` deu rc 0 em 0 s e `receipt <sha>`. `delayed-comments` e `delayed-initial-pr` deram rc 1 e `no-receipt` após 6 s.

**Causa.** O saldo limitava o `sleep` do laço. As consultas síncronas por `gh_at` podiam consumir mais que o saldo antes de devolver o controle a `cmd_codex_wait`. [Conserto](20-handoff-exec.md#retorno-da-qa--f1)

**Esperado.** Ao esgotar os 3 s restantes, a espera encerra com rc 1 e `no-receipt`. O controle rápido entrega `receipt <sha>` com rc 0. O prazo é contado do pedido original.

**Conserto.** O commit `a87dab206c9598becc0c3325723ed3aadaa346f3` aplicou o saldo do pedido a cada consulta. A sonda de regressão inclui a consulta inicial ao PR, a identificação do repositório, a listagem de comentários e a releitura final do PR, além do controle rápido. O Check F1 também exige a sonda da jornada de I2. [Sensor](../../../tests/check-worker.sh#L3484)

**Reteste.** Em `2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef`, a saída de `bash tests/check-worker.sh` da suíte do runner confirmou o Check F1 `0 1 1`. A execução focal do mesmo sensor refez a jornada `codex-wait` com 3 s de saldo. O controle retornou `receipt <head-da-fixture>` com rc 0 em 0 s. A consulta inicial do PR, a identificação do repositório, a listagem de comentários e a releitura final do PR retornaram `no-receipt` com rc 1 em 3 s cada. A edição do comentário no mesmo ID entregou o recibo, e o `pr-ready` recusou o recibo com achados pendentes. [Check F1](checkpoint.md) · [Sondas de espera e prazo](../../../tests/check-worker.sh#L3386)

### F2 — O código em linha oculta resultados válidos

O revisor publica uma rodada delta com dois resultados ativos e cita em prosa o delimitador literal de comentário, entre crases, antes das provas. Na função `review_integration_briefing` em uma cópia descartável de `tests/check-worker.sh`, acrescente a chamada ao lado de `junctions-complete` e execute `nice -n 10 bash tests/check-worker.sh`. A função registra a rodada em um commit, serve seu head pelo dublê de GitHub e chama `sdd-worker pr-ready <mission-dir> <pr>`. [Fixture](../../../tests/check-worker.sh#L5235)

```bash
publish_round qa-f2-original '' 'A revisão conferiu o marcador literal `<!--` no filtro.' \
  "$first inspected" "$second empty diff"
```

**Observado antes do conserto.** Em `84fd1474ac9a2d8aab3c69c8e6229912d3679b4d`, a rodada de controle deu `ready` com rc 0. A rodada com a citação deu rc 1 e `not-ready review: missing result for integration junction 18e020c5918bec15632a70a6cf6ea9a0df862ffc in 40-review-r11.md`. O leitor passou a tratar as linhas seguintes como comentário HTML.

**Esperado.** Com os dois resultados ativos, `pr-ready` deve emitir `ready <head-da-rodada>` com rc 0. Um resultado só em comentário HTML deve manter a junção pendente.

**Reteste.** O conserto `03f4b7c2991b7d30157ddffb3d89ced39db48080` preservou o código em linha com crases pareadas na mesma linha. Na execução focal em `2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef`, o bloco acima devolveu rc 0 e `ready c55f76a99b4ce61daa719307e1b3c6b3a55e7698`. A fixture retirou cada resultado separadamente, conferiu o SHA recusado e restaurou `ready` com rc 0. Os dois briefings trouxeram as duas junções. F2 `0 1 1 1 1` e R1 `0 1 1 1`, com um único `ok` por âncora no log da suíte e as mesmas sondas verdes na execução focal. As duas formas de marcador, os comentários HTML reais e a matriz de disposições de I1 passaram. [Check F2](checkpoint.md) · [Sondas das junções](../../../tests/check-worker.sh#L5325)

### F3 — simplificar e refazer a leitura de evidências da rodada

**Jornada e comando.** Use a mesma fixture de F2. Em cópia descartável de `tests/check-worker.sh`, acrescente estas duas chamadas antes de `publish_round junctions-complete` e rode `nice -n 10 bash tests/check-worker.sh`. A reprodução focal em `2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef` usou a própria fixture e o `sdd-worker pr-ready <mission-dir> <pr>`. [Fixture](../../../tests/check-worker.sh#L5235)

```bash
publish_round qa-multiline-delimiter '' $'A revisão conferiu o marcador literal `<!--\nno HTML` no filtro.\n' \
  "$first inspected" "$second empty diff"
publish_round qa-multiline-example "$later_junction" "$first inspected" \
  $'Exemplo de formato: `\n'"$second empty diff"$'\n` (a leitura ainda está pendente).'
```

| Entrada | Observado | Esperado |
|---|---|---|
| `qa-multiline-delimiter` cita `<!--` em um trecho de código que atravessa uma quebra de linha. A rodada contém os dois resultados ativos. | rc 1 e `not-ready review: missing result for integration junction 0da327473df2381c2fff95f365e70964759b63ed in 40-review-r11.md` | rc 0 e `ready <head-da-rodada>` |
| `qa-multiline-example` registra a primeira junção e cita a segunda somente como exemplo de formato, entre crases em linhas diferentes. | rc 0 e `ready 575a388facb27dbf392fd2310a7addffd7d94f3e` | rc 1 e `not-ready review: missing result for integration junction <sha-da-segunda-junção>` |

**Causa e admissão.** `code_span_end` procura o fechamento somente na linha corrente. No primeiro caso, o leitor abre um comentário com o delimitador citado e descarta as provas seguintes. No segundo, a linha interna ao código chega ao leitor como prova ativa. `MarkdownIt('commonmark')` renderizou cada entrada como um elemento `<code>` dentro do parágrafo. O controle com os dois resultados ativos devolveu rc 0. As duas entradas são Markdown que o revisor pode escrever na rodada publicada. O segundo caso satisfaz o gate em uso normal sem a prova exigida para a segunda junção. [Leitor compartilhado](../../../bin/sdd-worker#L1895) · [Contrato da junção](../../../templates/review.md#L26)

**Encaminhamento.** Redesenhar o tratamento de citações que atravessam linhas em `review_evidence_lines`, com a menor mudança que preserve a leitura compartilhada das disposições e das junções. Partir dos consertos `c19e503f` (R1) e `03f4b7c2` (F2). Manter os controles de comentário HTML real, marcador por preencher, crases de mesma linha, crases escapadas e sem par, o briefing e a jornada das duas junções de I3 e as respostas por disposição de I1. O Check F3 pede a sonda `junction readiness distinguishes multiline code` com as duas reproduções e a nova passagem pela jornada `delta readiness requires every reviewed junction`. [Check F3](checkpoint.md)

## Boot da próxima fase

EXEC começa pela reprodução F3 e pela fixture `review_integration_briefing`. Meça os dois casos em vermelho, preserve os controles de I1, I3, R1 e F2 e execute o Check de F3 no conserto. Na volta, QA repete o Check e os dois casos no novo head. REVIEW retoma pelo checkpoint e pelos retestes de junções e recibo deste handoff quando F3 estiver `done`. [Reprodução F3](#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada) · [Checkpoint](checkpoint.md)

## Pendências / Decisions for a Human

Nenhuma decisão humana pendente.

## Riscos e não-feitos

- As jornadas usaram respostas locais do GitHub. A medição de latência de F1 usou o relógio real.
- A suíte do runner confirmou as 1083 âncoras do catálogo. A execução integral do catálogo fica para a rodada final da campanha.
- F3 mantém aberta a avaliação de prontidão para provas perto de código que atravessa linhas até o reteste em EXEC e QA.

## Achados fora de escopo

Nenhum achado encaminhado ao backlog.
