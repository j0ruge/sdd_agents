---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: QA
status: done
sessao: 01a2c4c0-8e20-7910-aa0f-c831d687cfc5
data: 2026-12-29 23:35
gate: Em 84fd1474ac9a2d8aab3c69c8e6229912d3679b4d, tests/run-all.sh do runner terminou com rc 0 e suite green (.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-231153-UESBkc.log), com 201 sondas em bash tests/check-worker.sh. A saída desse sensor dá R1 0 1 1 1 e F1 0 1 1. A execução isolada de review_integration_briefing chamou sdd-worker pr-ready nas rodadas commitadas e confirmou a recusa pelo SHA para comentário HTML ou marcador sem preencher e ready com empty diff ativo. O bloco de F1 chamou sdd-worker codex-wait com 3 s de saldo e mediu receipt com rc 0 no controle e no-receipt com rc 1 em 3 s nas duas consultas lentas. A célula I4 de checkpoint.md deu 0 4 0. O caso novo de código em linha reproduziu a recusa indevida e segue em F2.
qa_tested_head: 84fd1474ac9a2d8aab3c69c8e6229912d3679b4d
---

# Handoff — QA — Respostas e rodada de revisão do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A QA percorreu três jornadas de terminal e revalidou R1 com o Check `0 1 1 1`.
Dos dois achados de lógica da QA, F1 passou no reteste e F2 está `pending` para EXEC. A próxima sessão começa pela reprodução de F2.
Zero specs Playwright e zero decisões humanas.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, sem remoto configurado.
- **Último commit na aferição** `84fd1474ac9a2d8aab3c69c8e6229912d3679b4d` `docs(missão): registrar o reteste das junções para QA`.
- **Working tree** limpa durante as medições.
- **Suíte** `tests/run-all.sh` do runner no commit avaliado terminou com rc 0, `suite green`, 201 sondas do worker e 1083 âncoras de mutação. [Log do runner](../../../.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-231153-UESBkc.log)
- **E2E** jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- I1 (`ac12dc8d`). A fixture de `review-findings --resolve` confirmou as frases `Deferred in` e `Rejected in` com SHA e fingerprint exatos. Com o fechamento do fio pelo CodeRabbit antes da resposta, o worker publicou uma única vez com o fingerprint original. A releitura confirmou o fio fechado e a idempotência.
- I2 (`88962a8d`). A fixture de `codex-wait` releu o mesmo comentário de `pending` para `completed` e devolveu o recibo do head. `pr-ready` recusou o estado com achados pendentes. O Check F1 acrescenta a medição do saldo nas consultas.
- I3 (`13b95c49`). Os briefings do runner e do worker passaram as duas linhas com SHAs completos. A fixture local publicou a rodada delta, retirou cada resultado por vez, verificou a recusa pelo SHA e restaurou `ready`. Também passou para rodada integral e para delta sem junções.
- I4 (`cd4d926b`). A célula I4 de `checkpoint.md` retornou `0 4 0`. Nos dois templates e nos dois chapéus, uma falha que só aparece com injeção manual e carece de caminho de uso real fica registrada como limite. Defeito técnico alcançável em projeto real segue a admissão. Segurança, perda de dados e falso verde alcançáveis entram desde a primeira ocorrência. Incômodo sem efeito real fica de fora. A leitura confirma a matriz da aferição anterior. [Templates](../../../templates/todo.pt-BR.md) · [REVIEW](../../../agents/sdd-reviewer.md#where-each-finding-goes) · [QA](../../../agents/sdd-qa.md#4-a-fixable-bug--a-fix-increment-never-your-own-fix)
- R1 (`c19e503f`). A saída da suíte do runner deu `0 1 1 1` nas três âncoras do Check R1. A execução isolada de `review_integration_briefing` também passou. O `pr-ready` recusou resultados ocultos em comentários HTML de uma ou várias linhas, inclusive comentário sem fechamento. Recusou `<result>` e `<resultado>`. Aceitou `empty diff` visível após um comentário fechado. Cada recusa nomeou a junção pendente. [Fixture de terminal](../../../tests/check-worker.sh#L5235) · [Check R1](checkpoint.md)
- F1 (`a87dab20`). As âncoras de F1 e I2 no log do runner deram o Check `0 1 1`. O reteste com relógio real confirmou os 3 s de saldo do pedido. [Reprodução e reteste](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido)

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 e R1 `done`. F2 `pending` com Check de regressão e nova passagem pela jornada de I3. |
| [F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | Reprodução, resultado anterior ao conserto e novo reteste do prazo. |
| [F2](#f2--o-código-em-linha-oculta-resultados-válidos) | Reprodução da recusa de prontidão com duas provas ativas após uma citação Markdown. |
| [20-handoff-exec.md](20-handoff-exec.md) | Consertos, controles e recibos dos seis títulos da fila. |
| [Registro de bugs](../../qa/bugs/) | F1 aponta para este handoff. O registro contém cinco bugs `verified` e um `fixed`, sem bug aberto vinculado. |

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

**Reteste.** Em `84fd1474ac9a2d8aab3c69c8e6229912d3679b4d`, na raiz do checkout limpo, o Check F1 sobre a saída de `bash tests/check-worker.sh` da suíte do runner deu `0 1 1`. A QA repetiu o bloco Bash acima, sob `nice -n 10`, com o dublê em um diretório temporário do ensaio e observou os resultados abaixo. [Check F1](checkpoint.md)

| Cenário | rc | Tempo | Saída |
|---|---:|---:|---|
| `fast` | 0 | 0 s | `receipt 84fd1474ac9a2d8aab3c69c8e6229912d3679b4d` |
| `delayed-comments` | 1 | 3 s | `no-receipt` |
| `delayed-initial-pr` | 1 | 3 s | `no-receipt` |

### F2 — O código em linha oculta resultados válidos

**Jornada e entrada.** O revisor publica uma rodada delta com dois resultados ativos e cita em prosa o delimitador literal de comentário, entre crases, antes das provas. Na fixture `review_integration_briefing`, o controle `junctions-complete` usa os dois resultados ativos. Para repetir o caso no sensor, acrescente a chamada abaixo logo após esse controle em uma cópia descartável da fixture e execute `nice -n 10 bash tests/check-worker.sh` na raiz do checkout de ensaio. A chamada publica a rodada, serve o novo head no dublê de GitHub e chega ao mesmo `sdd-worker pr-ready <mission-dir> <pr>` do ato real. [Controle e entrada na fixture](../../../tests/check-worker.sh#L5337)

```bash
publish_round junctions-inline-code '' \
  'A revisão conferiu o marcador literal `<!--` no filtro.' \
  "$first inspected" "$second empty diff"
```

**Observado.** Em `84fd1474ac9a2d8aab3c69c8e6229912d3679b4d`, a execução isolada da fixture aceitou o controle com rc 0 e `ready d38037fe41974610838c7a3c021df250f6d53526`. Com a citação, os mesmos resultados levaram a rc 1 e `not-ready review: missing result for integration junction 18e020c5918bec15632a70a6cf6ea9a0df862ffc in 40-review-r11.md`. A sonda `delta readiness requires every reviewed junction` falhou apenas com a entrada adicional.

**Esperado.** Os dois resultados continuam ativos e `pr-ready` devolve rc 0 e `ready <head-da-rodada>`. A mesma linha sob comentário HTML real deve continuar oculta. A reprodução altera somente o Markdown publicado e percorre os mesmos comandos do fluxo de revisão.

**Causa e reprodução focal.** O leitor compartilhado procura `<!--` também dentro de código em linha. A partir daí o estado de comentário avança pelas linhas seguintes. O trecho abaixo devolve saída vazia no commit avaliado. Ao extrair a mesma função com `git show`, I3 (`13b95c49`) devolveu o resultado ativo e R1 (`c19e503f`) devolveu saída vazia. [Leitor](../../../bin/sdd-worker#L1895)

```bash
source <(sed -n '/^review_evidence_lines() {/,/^}/p' bin/sdd-worker)
sha=$(git rev-parse HEAD)
input=$(printf '%s\n' 'A revisão conferiu o marcador literal `<!--` no filtro.' \
  "review-junction $sha empty diff")
review_evidence_lines "$input" review-junction
```

**Encaminhamento.** Simplificar e refazer a leitura compartilhada de evidências da rodada a partir dos contratos exercitados por I3 e R1. Tratar o contexto de código em linha ao distinguir o delimitador literal de um comentário HTML. Preservar no sensor a jornada das duas junções, as recusas de comentários e marcadores e a matriz de disposições de I1. O Check F2 exige a nova sonda `junction readiness preserves inline code` e a nova passagem pela jornada de I3 com os controles de R1. [Check F2](checkpoint.md)

## Boot da próxima fase

O próximo passo é do EXEC porque F2 está `pending`. Comece pela entrada F2, reproduza a recusa na fixture e acrescente a sonda de regressão à suíte antes de corrigir o leitor. Na volta, QA repete o Check F2 e a jornada delta no novo head. Para REVIEW, as provas de I1 a I4, F1 e R1 ficam neste handoff e no checkpoint. [Reprodução](#f2--o-código-em-linha-oculta-resultados-válidos) · [Checks](checkpoint.md)

## Pendências / Decisions for a Human

Nenhuma decisão pendente.

## Riscos e não-feitos

- As jornadas passaram por GitHub simulado. A medição de latência de F1 usou relógio real com respostas locais.
- O piso do catálogo de mutação foi conferido pela suíte do runner. A execução integral do catálogo fica para a rodada final da campanha.
- A execução avulsa do sensor terminou sem saída capturada. Os totais dos Checks do worker vêm do log verde do runner. A revalidação direta usou a fixture isolada de I3 e R1 e a reprodução de F1.

## Achados fora de escopo

Nenhum achado encaminhado ao backlog.
