---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: REVIEW
rodada: 1
status: done
sessao: 01a2b403-7d7e-7b60-9627-8e2afdbe7b2f
data: 2026-12-26 17:28
gate: 'TEST_CMD `tests/run-all.sh`, rc 0, suite green, reaproveitada da execução do runner em 77e9bfbacec48ec9a160169b6d60f9bfd5cb5786 com árvore limpa, log .sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-171313-aXjeC0.log. Checks em 166 s, rc 0 e 0 1 nas quatro células. O falso verde de #1 foi reproduzido em fixture concorrente e a cobertura de I1 precisa da asserção #2.'
reviewed_head: 77e9bfbacec48ec9a160169b6d60f9bfd5cb5786
---

# Review — rodada r1 — Menos código e menos repetição

## TL;DR

Revisão completa com quatro Checks verdes e suíte do runner reaproveitada. Reproduzi um falso verde no reúso após duas suítes concorrentes e confirmei uma lacuna na sonda de isolamento entre checkouts. Os dois achados seguem para EXEC em `R1` e `R2`.

## Nota da rodada

Revisei o diff completo de `f9fd4a050b0e4a238a6f4b895e5fa56293fd19bb` (merge-base de `origin/main`) a `77e9bfbacec48ec9a160169b6d60f9bfd5cb5786`. A execução da skill `codereview` usou o roteamento nativo do Codex. Conferi os cinco scripts alterados, os seis chapéus e seus espelhos, o comando de planejamento, os dois templates, o backlog, a ADR e os artefatos da missão. O diário de execução foi considerado pelas dez notas do boot.

O runner executou `tests/run-all.sh` em `77e9bfbacec48ec9a160169b6d60f9bfd5cb5786` com árvore limpa. Reaproveitei o rc 0 e o veredito `suite green` do log `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-171313-aXjeC0.log`.

Executei `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md --review 20261226-l9c-menos-codigo-e-menos-repeticao` sobre `77e9bfbacec48ec9a160169b6d60f9bfd5cb5786`, antes das edições. Retornou rc 0 em 166 s. Saídas em `/tmp/sdd-l9c-review-r1.kbjXrk/checks.log` e `/tmp/sdd-l9c-review-r1.kbjXrk/suite.log`.

| Check | Decisão | Evidência |
|---|---|---|
| I1 | Executado | `0 1`. O leitor do kit executou `check-health.sh` uma vez para I1, I3 e F1. |
| I2 | Executado | `0 1`. `check-hat.sh` leu os quatro chapéus, as sete entradas e a regra comum. |
| I3 | Executado | `0 1`. Usou a mesma execução de `check-health.sh` da rodada. |
| F1 | Executado | `0 1`. Usou a mesma execução de `check-health.sh` da rodada. |

O checkpoint não declara insumos para reúso entre rodadas. Passei `--review` sem `--verified-inputs` e o leitor não reaproveitou evidência de outra rodada.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I1","head":"77e9bfbacec48ec9a160169b6d60f9bfd5cb5786","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I2","head":"77e9bfbacec48ec9a160169b6d60f9bfd5cb5786","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I3","head":"77e9bfbacec48ec9a160169b6d60f9bfd5cb5786","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F1","head":"77e9bfbacec48ec9a160169b6d60f9bfd5cb5786","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

**Detecção de segredos** — PASS. A varredura do diff com regex e Gitleaks analisou 31 arquivos, retornou zero ocorrências e zero erros.

**Riscos vinculados**

| Risco do plano | Incremento | Prova conferida |
|---|---|---|
| `01-plano.md:184`, prova antiga, incompleta ou de outro checkout | I1 | A fixture cobre commit diferente, árvore suja, suíte vermelha sequencial e arquivo ausente. A invalidação concorrente falhou (#1). A sonda também carece de controle entre checkouts limpos de mesmo SHA (#2). |
| `01-plano.md:185`, economia e equivalência | I1 | A medição pareada em `0cfb81fd` registrou dez Checks verdes em ambas as levas, 464 s a frio e 1 s com reúso, quatro sensores evitados. Evidência em `/tmp/sdd-l9c-i1.z4TR3c/bench.log`. A equivalência falhou em concorrência (#1). |
| `01-plano.md:186`, orientações conflitantes | I2 | `tests/check-hat.sh:1967` conta 4/4 papéis e 7/7 entradas e confere as exceções da regra em inglês. Comparei os dois templates e os pontos de decisão com a leitura da QA. Os seis espelhos coincidem com as fontes. |
| `01-plano.md:187`, repetição de falha legítima e mutante lento | I3 e F1 | A matriz confirmou o rc 124 inconclusivo no estouro e uma tentativa para a falha comum. O reteste de F1 em `77e9bfba` deu rc 1, uma tentativa e zero avisos em série, paralelo e mutante. |
| `01-plano.md:188`, saída parcial da tentativa | I3 | `tests/check-health.sh:2263` exige as duas tentativas no log, replay vermelho com a expectativa da saída parcial e zero novas chamadas do vizinho. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O produtor aproveita a captura individual existente e o leitor mantém a expressão original do Check. |
| Type Safety | A | Conferi o marcador de SHA, a validação do identificador do diretório e a passagem explícita dos códigos de saída. |
| Error Handling | B | Uma suíte posterior vermelha pode deixar selecionada a saída verde anterior, com rc 0 no replay paralelo. |
| Security | A | A varredura de segredos passou e o diretório de provas tem validação de dono, modo privado e links. |
| Performance | A | O par medido passou de 464 s para 1 s na leva elegível, com quatro execuções evitadas. |
| Test Coverage | B | Os quatro Checks passaram e a matriz de prazo foi verificada. Faltaram os controles da publicação concorrente e do mesmo SHA em outro checkout. |
| Documentation | A | ADR, plano e handoffs concordam sobre o contrato. A falha de publicação foi localizada na implementação. |
| **Overall** | **B** | A divergência de veredito e a lacuna da sonda exigem R1 e R2. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A publicação de uma suíte anterior pode substituir o ponteiro da mais recente. Após a mais recente terminar vermelha, o Check usa a saída verde antiga e aprova. | `tests/run-all.sh:553`, `tests/run-all.sh:558`, `tests/check-checkpoint.sh:2347` |
| 2 | MEDIUM | A sonda de I1 verifica a identidade do commit em um só checkout. Falta a asserção de isolamento entre checkouts limpos com o mesmo SHA, exigida pelo risco do plano. | `tests/check-health.sh:2302`, `01-plano.md:184` |

### 1. Prova antiga aprova depois de uma suíte posterior vermelha

Na raiz, `nice -n 10 bash /tmp/sdd-l9c-review-r1.kbjXrk/replay-publish.sh`. O roteiro usa a CLI de suíte e o leitor reais com sensores baratos em um repositório temporário limpo. A primeira suíte pausa imediatamente antes de trocar `current`. A segunda publica o diretório dela e chega ao sensor que vai falhar. Solte a primeira e aguarde o rc 0. Em seguida solte a segunda e aguarde o rc 1. As duas terminam nessa ordem, com o SHA da fixture intacto. Com isso, é possível repetir a sequência sem depender de acertar uma janela de tempo.

Depois de ambas terminarem, o replay paralelo anunciou as duas saídas da suíte verde e retornou rc 0 sem chamar o sensor afetado. O replay a frio com `SDD_TEST_JOBS=1` executou o mesmo sensor uma vez e retornou rc 1. I1 esperava `0 1` e recebeu `1 0` a frio. O esperado após a segunda suíte vermelha é executar o sensor e obter esse mesmo rc 1 no replay paralelo. Logs em `/tmp/sdd-l9c-review-r1.kbjXrk/publish.8GHHWx/`.

### 2. O isolamento entre checkouts está comprovado só na revisão manual

Na raiz, `nice -n 10 bash /tmp/sdd-l9c-review-r1.kbjXrk/replay-checkout.sh`. Rode a suíte de sensores baratos em A e faça o replay em A e B, cópias limpas com o mesmo SHA. A conservou rc 0 e nenhuma nova chamada. B, sem suíte própria, executou o sensor uma vez e o vermelho programado apareceu no Check, com rc 1. O resultado atual é o esperado. `pool_reuse` exercita apenas os quatro recuos no mesmo checkout e o Check de I1 segue verde sem a asserção de B. A lacuna é de cobertura do risco, com saídas em `/tmp/sdd-l9c-review-r1.kbjXrk/checkout.MhXNzC/`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | #1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a newer red suite invalidates an older concurrent run$' <<< "$o"); echo "$r $n"` → `0 1` |
| R2 | #2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a green suite cannot answer Checks of another checkout$' <<< "$o"); echo "$r $n"` → `0 1` |

## O que virou incremento

- #1 virou `R1`. Impedir falso verde quando uma suíte posterior vermelha disputa a publicação com uma anterior verde. Repetir a jornada concorrente de `40-review-r1.md`.
- #2 virou `R2`. Medir o isolamento do reúso entre dois checkouts limpos com o mesmo SHA. Repetir a jornada de isolamento de `40-review-r1.md`.

## O que foi refutado

- **O bloco autônomo de F1 passaria sem executar o sensor.** Extraí o bloco de `30-handoff-qa.md:55` e executei `nice -n 10 bash /tmp/sdd-l9c-review-r1.kbjXrk/replay-f1-bloco.sh`. Nos dois modos saíram `attempt` e `self_exit=124`, com rc 1 e nenhum diagnóstico de duração inválida. O `printf` emite a duração seguida de quebra de linha. O replay da CLI também confirmou a execução nas três variantes.
- **A terceira correção proibiria tratar um achado distinto.** O critério de movimento em `agents/sdd-reviewer.md:142` conserva a continuidade quando há progresso. A instrução em `agents/sdd-reviewer.md:170` pede redesenho quando há um terceiro conserto na mesma parte. As duas ações são compatíveis e a regra de redesenho já consta do aceite de I2.
- **O novo parágrafo de `commands/sdd-plan.md` teria introduzido a localização fixa dos templates.** `commands/sdd-plan.md:105` a exige antes da etapa de commit, e a versão da base usava o mesmo caminho em `commands/sdd-plan.md:492` para a gramática de `RECURRED`. O plano de I2, linha 139, exige aplicar a regra no local de templates já adotado pelo papel.

## Achados fora de escopo

Nenhum registrado.

## Pendências / Decisions for a Human

Nenhuma.

### Varredura de código sem uso

Conferi as referências dos símbolos novos em `tests/` e as chamadas do produtor e do leitor. Nenhum símbolo introduzido ficou sem consumidor. A varredura cobriu os símbolos introduzidos ou deixados sem uso pelo diff.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- R1, preservar a invalidação da prova quando duas execuções disputam a publicação e manter o mesmo veredito a frio e no replay.

**Consider Fixing (MEDIUM/LOW)**

- R2, tornar permanente o controle de isolamento com dois checkouts limpos no mesmo SHA.

**Deferred (form)**

- `03-leitura-independente.md:4`, espaço no fim da linha `approved_fixes:` detectado por `git diff --check` no intervalo da missão. O campo vazio permanece legível. Documentation e Overall mantêm as notas.

_Custo da revisão com codereview v2.30.6, três agentes gpt-6.1-terra, 13 arquivos lidos integralmente pelos agentes e zero verificadores. Varredura de referências na sessão principal. Versão carregada de `/home/joruge/.codex/skill-versions/codereview/2.30.6/SKILL.md`. A versão da publicação não foi comparada nesta sessão._
