---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: QA
status: done
sessao: bf7b2916-94af-473b-b7cf-3679ecec5243
data: 2026-12-30 12:24
gate: Em cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1, bash tests/check-worker.sh em ambiente limpo deu rc 0, com 204 sondas e nenhum FAIL, e os nove Checks do checkpoint conferiram (I1 0 1, I2 0 1, I3 0 1, I4 0 4 0, F1 0 1 1, R1 0 1 1 1, F2 0 1 1 1 1, F3 0 1 1 1 1 1 1, R2 0 1 1). As duas reproduções de R2, em rodadas commitadas lidas por sdd-worker pr-ready, deram ready com rc 0 na prova ativa depois da lista e missing result com rc 1 na prova só de exemplo. As duas de F3 seguem certas. sdd-worker review-findings --resolve respondeu à disposição ativa depois da lista e nada escreveu com a disposição só em exemplo, comentário ou item de lista. sdd-worker codex-wait deu receipt com rc 0 em 0 s e no-receipt com rc 1 em 3 s nas duas consultas lentas. A suíte integral tests/run-all.sh está verde neste mesmo commit no preflight da última corrida, e esta sessão não a repetiu.
qa_tested_head: cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1
---

# Handoff — QA — Respostas e rodada de revisão do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R2 está fechado: os dois casos da r2 dão o veredito certo no head atual, para junções e para disposições.
Três jornadas de terminal percorridas (respostas por disposição, espera do Codex e junções da rodada delta), e os nove Checks conferem.
O leitor concordou com um leitor de Markdown em 962 registros de rodadas reais e em 1152 combinações montadas.
Nenhum achado novo virou `F<n>`. Os limites do leitor estão registrados, sem ocorrência em rodada real.
Zero specs Playwright e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`.
- **Commit avaliado** `cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1` — `docs(missão): registrar o conserto de R2 para QA`.
- **Árvore de trabalho** limpa durante os retestes.
- **Sensor do worker** `bash tests/check-worker.sh` com rc 0 e 204 sondas, uma execução para os oito Checks funcionais.
- **Suíte integral** verde no preflight da última corrida, neste commit (`TEST_CMD ran green`). O EXEC a mediu em `0e8efdd4615aad54840a73217c9b11eda5f26567`, com rc 0 em 518 s. De lá até aqui só mudaram três arquivos desta pasta.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas foram executadas no terminal.

## O que foi feito

- **Junções da rodada delta (I3, R1, F2, F3 e R2).** Uma cópia descartável do sensor publicou doze rodadas a mais e leu cada uma por `sdd-worker pr-ready`. [Resultados](#r2--as-cercas-dentro-de-listas)
- **Respostas por disposição (I1).** A mesma cópia mediu sete posições da disposição por `sdd-worker review-findings --resolve` e `pr-ready`.
- **Espera do Codex (I2 e F1).** O bloco de F1 foi repetido contra este checkout, com relógio real.
- **Admissão (I4).** Check `0 4 0`. A regra foi aplicada aos limites deste handoff.
- **Textos.** `agents/sdd-reviewer.md`, `commands/sdd-worker.md`, `docs/worker.md` e `templates/review.md` pedem o que o leitor aceita: parágrafo próprio, na coluna 1, fora de lista e cerca. Para disposições, quem diz isso é `commands/sdd-worker.md`, e `docs/worker.md` só traz o formato da linha.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Nove incrementos `done`. |
| [F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | Reprodução e retestes do saldo do pedido. |
| [F2](#f2--o-código-em-linha-oculta-resultados-válidos) | Reprodução e retestes das provas depois do delimitador em código. |
| [F3](#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada) | Duas reproduções, conserto e reteste. |
| [R2](#r2--as-cercas-dentro-de-listas) | Reteste das reproduções da r2 e das outras formas de escrever a rodada. |
| [Limites do leitor](#limites-do-leitor) | O que o leitor recusa ou aceita fora do uso visto. |
| [20-handoff-exec.md](20-handoff-exec.md) | Consertos, controles e recibos dos seis títulos. |
| [Registro de bugs](../../qa/bugs/) | Sem mudança nesta sessão. Os F desta missão têm reprodução neste handoff. |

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

**Reteste no head atual.** Em `cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1`, o bloco acima deu `receipt cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1` com rc 0 em 0 s no controle e `no-receipt` com rc 1 em 3 s nas duas consultas lentas. Check F1 `0 1 1`.

### F2 — O código em linha oculta resultados válidos

O revisor publica uma rodada delta com dois resultados ativos e cita em prosa o delimitador literal de comentário, entre crases, antes das provas. Na função `review_integration_briefing` em uma cópia descartável de `tests/check-worker.sh`, acrescente a chamada ao lado de `junctions-complete` e execute `nice -n 10 bash tests/check-worker.sh`. A função registra a rodada em um commit, serve seu head pelo dublê de GitHub e chama `sdd-worker pr-ready <mission-dir> <pr>`. [Fixture](../../../tests/check-worker.sh#L5235)

```bash
publish_round qa-f2-original '' 'A revisão conferiu o marcador literal `<!--` no filtro.' \
  "$first inspected" "$second empty diff"
```

**Observado antes do conserto.** Em `84fd1474ac9a2d8aab3c69c8e6229912d3679b4d`, a rodada de controle deu `ready` com rc 0. A rodada com a citação deu rc 1 e `not-ready review: missing result for integration junction 18e020c5918bec15632a70a6cf6ea9a0df862ffc in 40-review-r11.md`. O leitor passou a tratar as linhas seguintes como comentário HTML.

**Esperado.** Com os dois resultados ativos, `pr-ready` deve emitir `ready <head-da-rodada>` com rc 0. Um resultado só em comentário HTML deve manter a junção pendente.

**Reteste.** O conserto `03f4b7c2991b7d30157ddffb3d89ced39db48080` preservou o código em linha com crases pareadas na mesma linha. Na execução focal em `2afd0a73c7c14f062ee3ed25ca5900c70b0f88ef`, o bloco acima devolveu rc 0 e `ready c55f76a99b4ce61daa719307e1b3c6b3a55e7698`. A fixture retirou cada resultado separadamente, conferiu o SHA recusado e restaurou `ready` com rc 0. Os dois briefings trouxeram as duas junções. F2 `0 1 1 1 1` e R1 `0 1 1 1`, com um único `ok` por âncora no log da suíte e as mesmas sondas verdes na execução focal. As duas formas de marcador, os comentários HTML reais e a matriz de disposições de I1 passaram. [Check F2](checkpoint.md) · [Sondas das junções](../../../tests/check-worker.sh#L5325)

**Reteste no head atual.** Em `cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1`, Check F2 `0 1 1 1 1` e Check R1 `0 1 1 1`. O leitor que F2 consertou foi substituído em F3, e a sonda da reprodução original continua verde.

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

**Causa e admissão.** `code_span_end` procura o fechamento somente na linha corrente. No primeiro caso, o leitor abre um comentário com o delimitador citado e descarta as provas seguintes. No segundo, a linha interna ao código chega ao leitor como prova ativa. `MarkdownIt('commonmark')` renderizou cada entrada como um elemento `<code>` dentro do parágrafo. O controle com os dois resultados ativos devolveu rc 0. As duas entradas são Markdown que o revisor pode escrever na rodada publicada. O segundo caso satisfaz o gate em uso normal sem a prova exigida para a segunda junção. [Leitor compartilhado](../../../bin/sdd-worker#L1897) · [Contrato da junção](../../../templates/review.md#L26)

**Encaminhamento.** Redesenhar o tratamento de citações que atravessam linhas em `review_evidence_lines`, com a menor mudança que preserve a leitura compartilhada das disposições e das junções. Partir dos consertos `c19e503f` (R1) e `03f4b7c2` (F2). Manter os controles de comentário HTML real, marcador por preencher, crases de mesma linha, crases escapadas e sem par, o briefing e a jornada das duas junções de I3 e as respostas por disposição de I1. O Check F3 pede a sonda `junction readiness distinguishes multiline code` com as duas reproduções e a nova passagem pela jornada `delta readiness requires every reviewed junction`. [Check F3](checkpoint.md)

**Conserto.** O commit `fc48be6c0f65d1978c2288fedf8a51c4d679b3e4` retirou a leitura de crases e de comentário no meio da linha. O registro só conta em parágrafo próprio (depois de linha vazia, título ou outro registro), fora de cerca e de bloco de comentário. [Conserto](20-handoff-exec.md#retorno-da-qa--f3)

**Reteste anterior a R2.** Em `7d4d42a32941c1ffd8cc5255e8f1a2703172440d`, numa cópia descartável do sensor, com as duas chamadas acima em rodadas commitadas e lidas por `sdd-worker pr-ready`:

| Entrada | Resultado |
|---|---|
| `qa-multiline-delimiter` | rc 0 e `ready e6b818f4f3763367018e526fef7511c2210d0cb7` |
| `qa-multiline-example` | rc 1 e `not-ready review: missing result for integration junction d3adb40ec311b31ec56eebf1d9a9c8c36f7f346a in 40-review-r11.md` |
| Controle, com os dois resultados ativos | rc 0 e `ready 99ceaf7200d9aabfcb6dbec74515e293a2f989e3` |

A mesma cópia mediu o outro uso do leitor, `review-disposition`, por `sdd-worker review-findings --resolve` e `pr-ready`, com a conversa aberta:

| Disposição na rodada | Resultado |
|---|---|
| Depois da citação de `<!--` em código de duas linhas | Resposta `Fixed in` publicada, conversa fechada e `ready` |
| Dentro de código que atravessa linhas, de bloco de comentário ou de cerca recuada | rc 1, nenhuma escrita no GitHub e `not-ready threads: 1 of 1 review thread(s) not resolved` |
| Na linha logo abaixo de uma frase | Igual à anterior. É o primeiro limite abaixo |

**Reteste no head atual.** Em `cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1`, `qa-multiline-delimiter` deu `ready` com rc 0, e `qa-multiline-example` deu `missing result` com rc 1. Check F3 `0 1 1 1 1 1 1`. F3 está fechado. A parte de F3 que lia cerca recuada saiu em R2.

### R2 — As cercas dentro de listas

**O que era.** O fechamento recuado de uma cerca em lista contava como abertura. O `pr-ready` recusava prova ativa e aceitava prova só de exemplo. [Reprodução na r2](40-review-r2.md#achados-da-rodada)

**Conserto.** `5cdb6bcf4a7d8db46552921e4eb090c89cd85e9d` lê cerca só na coluna 1. [Conserto](20-handoff-exec.md#retorno-da-review-r2--r2)

**Reteste.** Em `cdb9b3867d78b412ab1fe0b2bfab3913f7c23fb1`, numa cópia descartável de `tests/check-worker.sh` com a fixture `review_integration_briefing`. Cada linha é uma rodada commitada e lida por `sdd-worker pr-ready`. A primeira junção tem sempre prova ativa, e a tabela varia a segunda.

| Segunda junção na rodada | Resultado |
|---|---|
| Ativa, depois de cerca em lista (caso 1 da r2) | rc 0, `ready` |
| Só no exemplo cercado, depois de cerca em lista (caso 2 da r2) | rc 1, `missing result` com o SHA da junção |
| Recuada em item de lista (achado #2 da r2) | rc 1, `missing result` |
| Na coluna 1, depois do item de lista | rc 0, `ready` |
| Ativa, depois de duas listas com cerca e uma cerca na raiz | rc 0, `ready` |
| Ativa, depois de tabela e linha vazia | rc 0, `ready` |
| Ativa, em arquivo com fim de linha CRLF | rc 0, `ready` |
| Só em cerca de três crases dentro de outra de quatro | rc 1, `missing result` |
| Só em citação (`>`) | rc 1, `missing result` |

As outras três rodadas foram as duas de F3 e a cerca recuada da lista de limites.

O outro uso do leitor, `review-disposition`, com a conversa aberta:

| Disposição na rodada | `review-findings --resolve` | `pr-ready` |
|---|---|---|
| Parágrafo próprio | rc 0, responde e fecha | `ready` |
| Depois de cerca em lista | rc 0, responde e fecha | `ready` |
| Depois de citar `<!--` entre crases | rc 0, responde e fecha | `ready` |
| Só no exemplo cercado, depois de cerca em lista | rc 1, nada escrito | rc 1, conversa não resolvida |
| Dentro de bloco de comentário | rc 1, nada escrito | rc 1, conversa não resolvida |
| Recuada em item de lista | rc 1, nada escrito | rc 1, conversa não resolvida |
| Colada na frase de cima | rc 1, nada escrito | rc 1, conversa não resolvida |

**Comparação com um leitor de Markdown.** `MarkdownIt("commonmark")` 3.0.0 serviu de referência: conta a linha que começa na coluna 1 dentro de um parágrafo de primeiro nível.

- Rodadas reais: 651 versões commitadas de `40-review-r*.md` em `sdd_agents`, `lighthouse_project`, `expiry_guardian` e `sales_quote`. 233 leituras tinham o termo, com 962 registros e nenhuma diferença.
- Rodadas montadas: 24 blocos comuns (listas com cerca, tabelas, citações, comentários, `<details>`, evidência de Checks) combinados dois a dois, com linha vazia entre eles. 1152 casos e nenhuma diferença. O leitor anterior, de F3, diverge em 43 dos mesmos casos, 2 deles aceitando prova de exemplo.

Check R2 `0 1 1`. R2 está fechado.

### Limites do leitor

Nenhum destes apareceu nas rodadas reais. Pela regra de admissão, ficam registrados sem `F<n>`.

- **Recusa prova válida.** O registro não conta colado abaixo de frase, tabela, `---` ou da continuação de outro registro quebrado em duas linhas. Também não conta recuado em item de lista. Os quatro textos já pedem parágrafo próprio na coluna 1. Falta uma linha vazia ou sobra recuo, e o worker diz qual junção ou conversa ficou sem prova.
- **Recusa prova válida, em texto raro.** O registro também se perde depois de uma cerca que abre recuada e fecha na coluna 1, e depois de uma cerca de lista cujo conteúdo abre `<!--` e não o fecha.
- **Aprova sem prova, limite aceito pelo dono.** Um exemplo na coluna 1, dentro de cerca recuada, conta como registro quando há uma linha vazia antes dele dentro da cerca. Colado à linha da cerca, não conta. O item está no `TODO.md`.
- **Aprova sem prova, só em texto montado.** O leitor conta o exemplo que segue um registro cuja linha termina com crase aberta. Exige citar o SHA real da junção como exemplo e não registrar o resultado.
- **O gate confere a presença do resultado, não o sentido.** `review-junction <sha> pendente` ou `TODO` conta como resultado. É a decisão 2 do grill. Só `<result>`, `<resultado>`, vazio e comentário ficam pendentes. [Decisão](00-missao.md#decisões-do-grill-não-re-litigar)

## Boot da próxima fase

REVIEW parte do delta desde a [r2](40-review-r2.md), que inclui o reteste de F3 e o conserto de R2. O ponto central é `review_evidence_lines`, usado por `review-disposition` e `review-junction`. Este leitor já teve quatro consertos. Se ele tiver outro defeito admissível, a decisão do dono é não remendar e levar a ele a retirada da checagem. [Leitor](../../../bin/sdd-worker#L1898) · [Limites já medidos](#limites-do-leitor)

Na rodada, escreva cada `review-disposition` e `review-junction` em parágrafo próprio, na coluna 1, com uma linha vazia antes.

## Pendências / Decisions for a Human

Nenhuma decisão humana pendente.

## Riscos e não-feitos

- As jornadas usaram respostas locais do GitHub.
- A suíte integral e o catálogo de mutação não rodaram nesta sessão. A suíte está verde no preflight deste commit. O catálogo fica para a rodada final da campanha.

## Achados fora de escopo

Nenhum achado encaminhado ao backlog.
