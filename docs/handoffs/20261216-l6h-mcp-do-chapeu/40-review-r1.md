---
missao: 20261216-l6h-mcp-do-chapeu
fase: REVIEW
status: done
rodada: 1
data: 2026-12-16 06:45
gate: "TEST_CMD tests/run-all.sh executado em b7986c8a89805fb902c2a4f763930243f18a1037 com rc 0. O Check I1 também foi executado nesse commit e retornou 0 1."
reviewed_head: b7986c8a89805fb902c2a4f763930243f18a1037
---

# Review · L6h · Autorização STDIO do chapéu

## TL;DR

O operador autoriza definições externas e o chapéu seleciona nomes.
As duas CLIs aplicam a seleção STDIO. A fixture real confirmou o
`pong` do selecionado e a recusa explícita do alheio.

## Provas

- `tests/check-checkpoint.sh --green docs/handoffs/20261216-l6h-mcp-do-chapeu/checkpoint.md --review 20261216-l6h-mcp-do-chapeu`
  executou I1 e retornou `0 1` em `b7986c8a89805fb902c2a4f763930243f18a1037`. Saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-final-review-checkpoint.log`.
- `tests/run-all.sh` devolveu rc 0 no checkout de revisão em
  `b7986c8a89805fb902c2a4f763930243f18a1037`. A identidade está em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-final-review-exact.log` e a saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-final-review-exact-suite.log`.
- A QA nativa verificou a jornada de terminal e executou a suíte
  no mesmo candidato. Saída do gate em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-final-qa-gate.log`
  e da suíte em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-final-qa-gate-suite.log`.
- Antes, a porta de Claude recusou a declaração antes da sessão,
  e o adaptador Codex classificou a chamada declarada como vazamento.
  Os Reds estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-claude-runtime-red.log`
  e `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-codex-event-red.log`.
- A jornada com as CLIs reais usou dois servidores inertes e um
  endpoint de inferência simulado. Cada backend lançou exatamente
  o selecionado e o chamou. A lista vazia iniciou zero instâncias.
  O dispatcher recusou o alheio nos controles negativos. Provas em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-verified-qa-verdict.log`.
- O pré-voo Codex do plano aprovado rodou a suíte funcional.
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-preflight.log` registra essa etapa. A inspeção
  das 1.028 âncoras de mutação passou em b7986c8a89805fb902c2a4f763930243f18a1037.

- O controle de serialização reproduziu TOML inválido para DEL
  e confirmou sete argumentos preservados após o escape. Registros
  em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-del-red.log` e
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-del-green.log`.

- A integração do sensor recebeu o prazo mínimo da suíte. As três
  ordens do controle fail-fast agora incluem a etapa MCP e passam.
  Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-timeout-failfast-verdict.log`.

- O censo passou a reconhecer e testar a função de falha do sensor
  novo. O worker, reexecutado isoladamente no sandbox Codex, passou
  os 142 controles. Saídas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-census-green.log`
  e `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-native-worker-check.log`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"I1","head":"b7986c8a89805fb902c2a4f763930243f18a1037","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A seleção é comum às portas do runner e os adaptadores aplicam suas interfaces nativas. |
| Type Safety | A | O catálogo valida nomes, chaves, executáveis e argumentos antes do lançamento. |
| Error Handling | A | Ausência, ambiguidade, transporte incompatível e recusa após retirada da autorização impediram a sessão pertinente. |
| Security | A | O catálogo fica fora do checkout e a autoridade é limitada aos nomes do chapéu, com rejeição real de chamadas alheias. |
| Performance | A | A lista vazia dispensa o catálogo e a projeção temporária. Cada sessão com nome declarado lê a seleção pertinente. |
| Test Coverage | A | I1, a suíte, os controles das portas, os eventos Codex e os seis cenários reais da QA verificaram admissão e recusa. |
| Documentation | A | ADR, schema, manual e regra de anatomia descrevem a fonte de autorização e a diferença entre inventário e chamada. |
| Overall | A | A suíte, o Check e a jornada real comprovam a seleção STDIO nos dois backends. |

## Riscos vinculados

I1 controla catálogo externo, seleção parcial, ausência de nome,
transporte incompatível, argumentos privados, retry, close e a
recusa de eventos MCP alheios. A QA observou o resultado nativo
do dispatcher com a ferramenta inerte em ambos os clientes.
