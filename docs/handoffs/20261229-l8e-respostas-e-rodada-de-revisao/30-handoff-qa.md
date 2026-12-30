---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: QA
status: done
sessao: 01a2c482-7088-7652-b74b-983ea952a64a
data: 2026-12-29 22:25
gate: Em 1165baca03571df6c8021adf98791a584d2f7e30, o Check F1 de checkpoint.md executado com nice -n 10 sobre bash tests/check-worker.sh retornou 0 1 1 com 199 sondas verdes. O bloco Bash de F1 chamou ./bin/sdd-worker codex-wait com 3 s de saldo, recebeu receipt 1165baca03571df6c8021adf98791a584d2f7e30 com rc 0 no controle e devolveu no-receipt com rc 1 em 3 s nas duas consultas lentas. As três âncoras de I1 a I3 passaram e a célula I4 do checkpoint retornou 0 4 0. tests/run-all.sh terminou com suite green no mesmo SHA limpo na entrada da fase, conforme .sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-220417-8IR5Xe.log.
qa_tested_head: 1165baca03571df6c8021adf98791a584d2f7e30
---

# Handoff — QA — Respostas e rodada de revisão do worker

## TL;DR

A QA percorreu três jornadas de terminal e confirmou a matriz de admissão de I4.
Um achado de lógica virou F1, corrigido em `a87dab20` e retestado no head `1165baca03571df6c8021adf98791a584d2f7e30`. Zero specs Playwright e zero decisões humanas.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, sem remoto configurado.
- **Último commit na aferição** `1165baca03571df6c8021adf98791a584d2f7e30` `docs(missão): fechar o F1 e registrar o reteste para QA`.
- **Working tree** limpa durante as medições.
- **Suíte** `tests/run-all.sh` retornou rc 0 no mesmo SHA na entrada desta fase. O log registra `suite green`, 199 sondas do worker e 1083 âncoras de mutação. [Log do runner](../../../.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-220417-8IR5Xe.log)
- **E2E** jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

`nice -n 10 bash tests/check-worker.sh` retornou rc 0 com 199 sondas em `1165baca03571df6c8021adf98791a584d2f7e30`. Cada uma das três âncoras de I1 a I3 apareceu uma vez.

- I1 (`ac12dc8d`). `review-findings --resolve` publicou `Deferred in` e `Rejected in` com SHA e fingerprint exatos. A fixture do #674 exigiu a autoria do worker e uma única resposta com o fingerprint original, preservou o fechamento pelo bot e confirmou a idempotência. A confirmação posterior à resposta também preservou a prova.
- I2 (`88962a8d`). `codex-wait` releu o mesmo ID de comentário de `pending` para `completed` e devolveu `receipt <sha>`. `pr-ready` recusou esse recibo porque tinha achados abertos. Em outro cenário, a retomada consumiu os 45 s restantes em esperas de 30 s e 15 s. A sondagem adicional com relógio real encontrou F1.
- I3 (`13b95c49`). O briefing do runner e o do worker forneceram as duas linhas com os SHAs completos. Na rodada commitada, retirar isoladamente cada resultado produziu `not-ready review` com o SHA correspondente. Restaurar as duas linhas devolveu `ready`. Os casos de rodada integral e delta sem junções passaram.
- I4 (`cd4d926b`). A célula I4 retornou `0 4 0`. A leitura das seções de admissão nos dois templates, no revisor § 3 e na QA §§ 3–4 confirmou a matriz abaixo.
- `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` listou os seis recibos. `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` mediu 20 âncoras e zero fora do alvo.

| Caso | Destino conferido |
|---|---|
| R8 do L8b, com rc 1 injetado em `find /proc/self/fd` | Limite registrado. [Medição](../20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md) e [fecho](../20261228-l8b-runner-sensores-e-chapeus/40-review-r8.md) |
| F3 do L9c, com permissões alteradas e restauradas dentro da suíte | Limite registrado. [Reprodução e decisão](../20261226-l9c-menos-codigo-e-menos-repeticao/30-handoff-qa.md#f3--a-reserva-e-a-invalidação-falham-na-mesma-suíte) |
| Defeito técnico em projeto real, inclusive reproduzido em fixture | Após admissão, `F<n>` na QA ou `R<n>` na REVIEW quando o conserto cabe na missão. |
| Segurança, perda de dados ou falso verde alcançável em uso real | Admissão imediata na primeira ocorrência. |
| Incômodo sem efeito real | Ignorado. A primeira ocorrência admissível de um incômodo contornado sem parar a corrida ou alterar o veredito fica registrada no handoff ou nas notas. |
| Simulação de uma condição demonstrada em uso real, como latência próxima ao fim do prazo | Serve como reprodução e segue a regra de admissão. |

As quatro fontes indicam os mesmos destinos para os casos da matriz. [Template em inglês](../../../templates/todo.md), [template em português](../../../templates/todo.pt-BR.md), [REVIEW](../../../agents/sdd-reviewer.md#where-each-finding-goes) e [QA](../../../agents/sdd-qa.md#4-a-fixable-bug--a-fix-increment-never-your-own-fix).

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 `done` em `a87dab20`, com Check de regressão e nova passagem pela jornada de I2. |
| [F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | Reprodução autônoma, resultado original e reteste em `1165baca03571df6c8021adf98791a584d2f7e30`. |
| [20-handoff-exec.md](20-handoff-exec.md) | Evidência do vermelho e do conserto, incluindo as quatro consultas cobertas pelo sensor. |
| [Registro de bugs](../../qa/bugs/) | Cinco registros `verified` e um `fixed`. A referência de F1 é a entrada nesta seção. |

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

**Reteste.** Em `1165baca03571df6c8021adf98791a584d2f7e30`, na raiz do checkout limpo, a QA executou a célula F1 de `checkpoint.md` com `nice -n 10` e obteve `0 1 1`. A QA executou também o bloco Bash acima na raiz e observou os resultados abaixo. [Check F1](checkpoint.md)

| Cenário | rc | Tempo | Saída |
|---|---:|---:|---|
| `fast` | 0 | 0 s | `receipt 1165baca03571df6c8021adf98791a584d2f7e30` |
| `delayed-comments` | 1 | 3 s | `no-receipt` |
| `delayed-initial-pr` | 1 | 3 s | `no-receipt` |

## Boot da próxima fase

A REVIEW começa pelo bloco F1 deste handoff e pela célula homônima de `checkpoint.md`. A execução de `nice -n 10 bash tests/check-worker.sh` fornece as duas âncoras de F1 e as três âncoras de I1 a I3. Confira a sequência de resposta do #674, a releitura do recibo no mesmo comentário e a recusa de prontidão pela falta de cada junção. Compare os destinos da matriz I4 nos dois templates e nos dois chapéus. [Reteste de F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) · [Checks](checkpoint.md)

## Pendências / Decisions for a Human

Nenhuma decisão pendente.

## Riscos e não-feitos

- As jornadas usaram fixtures locais e as medições de latência do F1 usaram relógio real com um dublê de GitHub. A publicação no GitHub e os tempos do serviço em produção ficam para o fluxo normal da campanha.
- A campanha reserva o catálogo integral de mutação para sua rodada final.

## Achados fora de escopo

Nenhum achado encaminhado ao backlog.
