---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: QA
status: done
sessao: 01a2c458-9065-7f32-9d9f-2edbc5eb2a34
data: 2026-12-29 21:40
gate: Em e9bf1bb78cef373e496028d675a0b134535a0285, nice -n 10 bash tests/check-worker.sh retornou rc 0 com 198 sondas. A escrita e a retomada preservaram frase, autoria e fechamento. O mesmo comentário editado entregou recibo, a retomada respeitou 45 s no relógio da fixture e o recibo com achados foi recusado em prontidão. Cada junção ausente impediu ready, restaurado com as duas provas. A célula I4 de checkpoint.md deu 0 4 0. tests/run-all.sh retornou rc 0 no mesmo SHA na entrada da fase, conforme .sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-211910-RrEaqL.log. F1 registra a falha adicional de prazo em E/S.
qa_tested_head: e9bf1bb78cef373e496028d675a0b134535a0285
---

# Handoff — QA — Respostas e rodada de revisão do worker

## TL;DR

QA percorreu três jornadas de terminal e conferiu a matriz de admissão de I4.
Um achado de lógica virou F1 e está `pending` para EXEC. Zero specs Playwright e zero decisões humanas.

## Estado do repo

- **Branch:** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, sem upstream configurado.
- **Último commit:** `e9bf1bb78cef373e496028d675a0b134535a0285` `chore(missão): fechar o I4 e entregar as provas para QA`.
- **Working tree:** limpa na aferição.
- **Suíte:** `tests/run-all.sh` deu rc 0 no SHA acima na entrada da fase. O log termina em `suite green` e registra 1083 âncoras de mutação. [Log do runner](../../../.sdd/logs/20261229-l8e-respostas-e-rodada-de-revisao/gate-exec-test-20261229-211910-RrEaqL.log)
- **E2E:** rota de terminal, com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

`nice -n 10 bash tests/check-worker.sh` retornou rc 0 com 198 sondas. Cada uma das três âncoras de I1 a I3 apareceu uma vez.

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

As quatro fontes indicam os mesmos destinos para os casos da matriz. [Template em inglês](../../../templates/todo.md), [template em português](../../../templates/todo.pt-BR.md), [REVIEW](../../../agents/sdd-reviewer.md#where-each-finding-goes) e [QA](../../../agents/sdd-qa.md#4-a-fixable-bug--a-fix-increment-never-your-own-fix).

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 `pending` com Check de regressão e nova passagem pela jornada de I2. |
| [F1](#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | Reprodução autônoma da falha de prazo. |
| [Registro de bugs](../../qa/bugs/) | Cinco registros `verified` e um `fixed`. F1 está registrado neste handoff. |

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

**Observado.** O controle `fast` deu rc 0 em 0 s e `receipt <sha>`. `delayed-comments` e `delayed-initial-pr` deram rc 1 e `no-receipt` apenas após 6 s. A reprodução usou o SHA registrado em `qa_tested_head`.

**Causa.** O saldo limita o `sleep` do laço. As consultas síncronas por `gh_at` podem consumir mais que o saldo antes de devolver o controle a `cmd_codex_wait`. [Laço da espera](../../../bin/sdd-worker#L2349) e [chamada a gh](../../../bin/sdd-worker#L1555).

**Esperado.** Ao esgotar os 3 s restantes, a espera encerra com rc 1 e `no-receipt`. O controle rápido mantém `receipt <sha>` com rc 0. O prazo continua vinculado ao pedido original.

**Para EXEC.** Limitar as consultas de `codex-wait` ao saldo do pedido, incluindo a releitura final do PR. Preservar o leitor de recibo compartilhado, a revalidação de head e o rc 3 para resposta ilegível dentro do prazo. Nas fixtures de `tests/check-worker.sh`, reproduzir o vermelho antes do conserto e emitir `codex wait bounds slow API calls` quando ambos os atrasos e o controle rápido passarem. O Check F1 também exige `codex wait follows the requested head` para reexecutar a jornada de I2.

**Reteste.** Pendente do conserto de F1.

## Boot da próxima fase

EXEC começa pelo bloco F1 acima e pelo Check homônimo em `checkpoint.md`. Na volta de EXEC, a QA roda o Check F1 e repete o bloco de reprodução na raiz. Registre o reteste no SHA corrigido. A REVIEW parte dessa evidência, das três âncoras do worker e da matriz de I4.

## Pendências / Decisions for a Human

Nenhuma decisão pendente.

## Riscos e não-feitos

- O reteste de F1 aguarda a correção do prazo aplicado às consultas. A medição de latência foi feita com dublê offline.
- A campanha reserva o catálogo integral de mutação para sua rodada final.

## Achados fora de escopo

Nenhum achado encaminhado ao backlog nesta passagem.
