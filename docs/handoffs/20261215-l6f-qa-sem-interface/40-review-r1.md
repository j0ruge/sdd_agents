---
missao: 20261215-l6f-qa-sem-interface
fase: REVIEW
status: done
rodada: 1
data: 2026-12-15 22:55
gate: "TEST_CMD tests/run-all.sh executado no SHA 070ac965aae1b167369e300fc28c00f026799bea, com rc 0. I1 foi executado e passou nesse SHA."
reviewed_head: 070ac965aae1b167369e300fc28c00f026799bea
---

# Review · L6f · A QA entrega o defeito de lógica ao EXEC

## TL;DR

A QA registra o achado de lógica e encaminha `F<n>`. O EXEC escreve
a regressão depois de ler a reprodução indicada. Na rota de terminal
a entrada fica no handoff. A spec do navegador continua na QA
quando o defeito é da própria jornada.

## Provas

- `tests/check-checkpoint.sh --green docs/handoffs/20261215-l6f-qa-sem-interface/checkpoint.md --review 20261215-l6f-qa-sem-interface`
  retornou rc 0 em `070ac965aae1b167369e300fc28c00f026799bea`. A primeira rodada executou I1,
  que chama o sensor de chapéus. Saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-review-checkpoint.log`.
- A suíte integral `tests/run-all.sh` executou em checkout fixo no
  SHA `070ac965aae1b167369e300fc28c00f026799bea` com rc 0. A identidade e a saída estão em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-review-exact.log` e `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-review-exact-suite.log`.
- O runner aceitou a QA do mesmo SHA com a evidência da jornada
  do terminal. Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-qa-gate.log`.
- A jornada de terminal comprovou a transição por F1, a recusa da
  evidência anterior ao fix e a conclusão do reteste. O comando
  integral e o log estão no handoff de QA.
- O controle do boot que devolve rc 42 reproduziu um falso verde em
  `cadb9307`. O teste de `ffcda50d` recusou o mesmo controle mantendo
  o texto esperado. Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-boot-status-green.log`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6f-qa-sem-interface","id":"I1","head":"070ac965aae1b167369e300fc28c00f026799bea","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A QA e o EXEC usam o `F<n>` e o handoff que já integram o fluxo. |
| Type Safety | A | O incremento identifica a mesma reprodução pelo ID ou pelo BUG. |
| Error Handling | A | O Check recusa boot com código de saída vermelho, mesmo com a frase esperada. |
| Security | A | A lista de paths permitidos da QA foi preservada e o teste confere a fronteira. |
| Performance | A | O boot usa a mesma derivação e o fluxo dispensa uma etapa adicional. |
| Test Coverage | A | I1, os controles negativos e a jornada de terminal cobrem a passagem entre os dois chapéus. |
| Documentation | A | O agente de QA, o executor, o template e o manual descrevem a mesma origem da evidência. |
| Overall | A | A suíte e o Check passaram, com o achado sobre o status do boot corrigido e verificado. |

## Riscos vinculados

I1 exerce o contrato da QA para lógica e jornada, a instrução do
boot, as duas fontes de reprodução do EXEC e a obrigação de retestar
a jornada. O fixture de terminal percorre o F1 pendente, a correção
e a revalidação do handoff. O sensor preserva o `writes:` da QA.
