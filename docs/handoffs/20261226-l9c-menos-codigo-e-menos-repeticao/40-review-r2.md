---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: REVIEW
rodada: 2
status: done
sessao: 01a2b443-eff3-7511-9647-e19a2489b4de
data: 2026-12-26 18:39
gate: 'TEST_CMD `tests/run-all.sh`, rc 0, `suite green` em 23 passos, reaproveitada da execução do runner em `6eb45d1e9a262b2b5ca0e17f23c49afae2be2401` com árvore limpa, log `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-182330-bfvagm.log`. Seis Checks em `0 1`, rc 0 em 196 s. Error Handling e Test Coverage ficam em B pelo falso verde reproduzido na falha do lock de publicação. R3 pendente.'
reviewed_head: 6eb45d1e9a262b2b5ca0e17f23c49afae2be2401
---

# Review — rodada r2 — Menos código e menos repetição

## TL;DR

O delta confirmou os consertos de R1 e R2. A suíte do runner e os seis Checks ficaram verdes. Em duas fixtures novas, uma falha do lock de publicação permitiu reutilizar a prova de uma suíte anterior e mudou o veredito do replay. O achado HIGH virou R3.

## Nota da rodada

Apliquei `codereview base=77e9bfbacec48ec9a160169b6d60f9bfd5cb5786` no Codex até `6eb45d1e9a262b2b5ca0e17f23c49afae2be2401`. O delta tem dois scripts e quatro artefatos avaliados. Usei o recorte de prosa para os handoffs e revi integralmente o relatório anterior após identificar os marcadores que o leitor consome. As células executáveis do checkpoint foram revisadas como código. O diário foi representado pelas notas fornecidas no boot.

Os seis commits do intervalo incluem `2bb0a4a180edf77dc1ae05a3a0449f8376c2c9db` (R1) e `c53dc75d6b58da6f8e35abbb5babdc634038c099` (R2). Os quatro commits sem incremento concluído próprio são registros da rodada anterior (`0318f04c`), do fechamento de R1 (`fb8cf799`), das provas de R2 (`758bf22a`) e da QA (`6eb45d1e`). Nenhum desses quatro alterou os scripts.

Reaproveitei o rc 0 de `tests/run-all.sh` no HEAD revisado e limpo. O log do runner registrou 23 passos e `suite green`. O reteste independente da QA em `758bf22a` tem o mesmo código e documenta as jornadas de F1, R1 e R2 em `30-handoff-qa.md`.

Executei `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md --review 20261226-l9c-menos-codigo-e-menos-repeticao` sobre `6eb45d1e9a262b2b5ca0e17f23c49afae2be2401` antes da primeira edição. O replay deu rc 0 em 196 s. As saídas estão em `/tmp/sdd-l9c-review-r2.uaUtvG/checks.log` e `/tmp/sdd-l9c-review-r2.uaUtvG/suite.log`.

| Check | Decisão | Evidência |
|---|---|---|
| I1 | Executado | `0 1`. Uma execução de `check-health.sh` na rodada atendeu I1, I3, F1, R1 e R2. |
| I2 | Executado | `0 1`. O leitor executou `check-hat.sh` nesta rodada. |
| I3 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| F1 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| R1 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| R2 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |

O checkpoint dispensa a declaração de insumos entre rodadas. Executei `--review` sem `--verified-inputs`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I1","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I2","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I3","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F1","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R1","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R2","head":"6eb45d1e9a262b2b5ca0e17f23c49afae2be2401","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos | Linhas adicionadas | Ocorrências | Erros |
|---|---|---|---|---|
| PASS | 6 | 318 | 0 | 0 |

Regex e Gitleaks analisaram o delta autorizado. O resultado bruto está em `/tmp/sdd-l9c-review-r2.uaUtvG/secrets.json`.

### Riscos vinculados

| Risco do plano | Incremento | Prova conferida |
|---|---|---|
| `01-plano.md:184`, prova antiga, incompleta ou de outro checkout | I1, R1, R2 | I1 cobre os quatro recuos e a reavaliação da expressão. R1 exige replays vermelhos com execução real após duas suítes concorrentes com lock funcional. R2 exige o recuo no outro checkout limpo do mesmo SHA e a execução dos dois sensores. A falha do lock deixa a mitigação incompleta e exige R3. |
| `01-plano.md:185`, economia e equivalência | I1 | O par registrado em I1 deu 464 s a frio e 1 s com reúso, quatro execuções evitadas. A equivalência se mantém no reteste normal de R1 e diverge nos dois cenários de falha do lock. |
| `01-plano.md:186`, orientações conflitantes | I2 | O Check executou a sonda de 4/4 chapéus e 7/7 pontos e a QA conferiu os casos da regra de admissão. Os textos dos chapéus ficaram fora do delta. |
| `01-plano.md:187`, repetição de falha legítima ou mutante lento | I3, F1 | A matriz verde mede o rc 124 inconclusivo após expiração real e F1 exige uma tentativa para a saída própria 124. A QA repetiu série, paralelo e mutante com rc 1 e zero avisos. |
| `01-plano.md:188`, saída parcial da tentativa | I3 | A sonda exige replay vermelho com a expectativa da primeira tentativa, uma nova execução do passo repetido e zero do vizinho. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A publicação continua no produtor e a fixture usa o mesmo leitor, os mesmos sensores e as contagens de saída já existentes. |
| Type Safety | A | O delta conserva o descritor alocado pelo Bash, cita o caminho do diretório e mantém os códigos de saída como valores distintos no teste. |
| Error Handling | B | Uma falha ao abrir ou adquirir o lock permite que o replay paralelo retorne rc 0 onde a execução a frio retorna rc 1. |
| Security | A | A varredura do delta registrou zero segredos. Os casos reproduzidos afetam a validade da prova dentro do checkout, com o próprio usuário da suíte. |
| Performance | A | O reteste de R2 manteve zero novas chamadas no checkout elegível. A espera do lock no controle de concorrência terminou com a troca do ponteiro. |
| Test Coverage | B | As seis células passaram. R1 e R2 medem concorrência com lock funcional e isolamento respectivamente. Os dois casos reproduzidos de falha do lock ainda carecem de asserções permanentes. |
| Documentation | A | Handoffs, checkpoint e saídas de QA concordam quanto ao que as sondas mediram. As saídas da r1 sustentam as duas verificações questionadas. |
| **Overall** | **B** | R1 e R2 fecharam. O falso verde causado por erros do novo lock exige R3. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Falhar ao abrir o lock preserva o ponteiro antigo. Falhar ao adquiri-lo permite remover o ponteiro sem exclusão mútua, antes de uma suíte anterior publicar. Nos dois casos o replay paralelo aprova com saída velha. | `tests/run-all.sh:552`, `tests/run-all.sh:554`, `tests/run-all.sh:556`, `tests/run-all.sh:563` |

### 1. A falha do lock permite falso verde

Os dois roteiros usam a CLI de suíte e o leitor reais em repositórios descartáveis com sensores contados e HEAD limpo. O Check I1 da fixture espera `0 1`. Ao executar o sensor vermelho, imprime `1 0` e o replay retorna rc 1.

- **Abertura do descritor.** Na raiz, `nice -n 10 bash /tmp/sdd-l9c-review-r2.uaUtvG/replay-open.sh`. A suíte de origem publica a prova verde. Na suíte serial seguinte, o wrapper de `mkdir` muda a permissão do diretório após a validação e confirma `Permission denied` ao abrir o descritor. O sensor restaura a permissão durante a suíte e sai vermelho. A suíte retorna rc 1 e `current` conserva a mesma captura. O replay paralelo usa a prova antiga, dá rc 0 e executa o sensor zero vezes. O replay a frio dá rc 1 e executa o sensor uma vez. Com `RUN_ALL_OVERRIDE=/tmp/sdd-l9c-review-r2.uaUtvG/run-all-r1.sh`, extraído da base `77e9bfba`, o mesmo roteiro invalida a prova e ambos os replays dão rc 1 com uma chamada. Saídas em `/tmp/sdd-l9c-review-r2.uaUtvG/open-reviewed.log` e `/tmp/sdd-l9c-review-r2.uaUtvG/open-base.log`.
- **Aquisição em concorrência.** Na raiz, `FAIL_PUBLICATION_LOCK=1 nice -n 10 bash /tmp/sdd-l9c-review-r2.uaUtvG/replay-flock.sh`. A primeira suíte para antes de trocar `current`. O wrapper devolve rc 1 só ao `flock` de publicação da segunda. A segunda chega ao sensor vermelho antes de a primeira publicar. A primeira então termina com rc 0 e a segunda com rc 1. O leitor paralelo aprova com rc 0 e zero chamadas usando a saída anterior. A frio, rc 1 e uma chamada. Com `FAIL_PUBLICATION_LOCK=0`, a segunda espera pelo lock e os dois replays dão rc 1 com uma chamada cada. Saídas em `/tmp/sdd-l9c-review-r2.uaUtvG/flock-1.log` e `/tmp/sdd-l9c-review-r2.uaUtvG/flock-0.log`.

O esperado é preservar o mesmo veredito a frio e em paralelo após qualquer uma dessas falhas. A sonda de R1 testa a ordem quando as duas suítes obtêm o lock. Sua aprovação se confirmou. O novo achado trata do caminho em que a exclusão mútua falha.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R3 | #1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: publication lock failure cannot leave a green suite eligible$' <<< "$o"); echo "$r $n"` → `0 1` |

## O que virou incremento

- R3 recebe esta linha no checkpoint.

  ```md
  | R3 | Impedir reúso de prova antiga quando a suíte não consegue abrir ou adquirir o lock de publicação. Repetir os dois controles de `40-review-r2.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: publication lock failure cannot leave a green suite eligible$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |
  ```

- O achado 1 da r1 fechou em `2bb0a4a180edf77dc1ae05a3a0449f8376c2c9db`. O Check R1 deu `0 1`. O log do runner registra as suítes com rc 0 e rc 1 e os dois replays com rc 1 e uma chamada de cada sensor. O controle independente `flock-0.log` também confirmou a espera pelo lock e o recuo.
- O achado 2 da r1 fechou em `c53dc75d6b58da6f8e35abbb5babdc634038c099`. O Check R2 deu `0 1`. O log do runner confirma rc 0 e zero chamadas na origem e rc 1 com uma chamada de cada sensor no checkout vizinho. A sonda exige que I1 revele o vermelho e I2 fique verde.

## O que foi refutado

- **O limite de descritores, sozinho, demonstraria uma regressão no delta.** O controle com `ulimit -n 10` deixou a prova selecionada tanto na base quanto no HEAD. Esse controle reduz os descritores de toda a suíte. Usei os dois controles localizados acima para atribuir o falso verde aos novos caminhos de abertura e aquisição do lock. Saídas em `/tmp/sdd-l9c-review-r2.uaUtvG/replay-reviewed.log`, `/tmp/sdd-l9c-review-r2.uaUtvG/replay-restricted-base.log` e `/tmp/sdd-l9c-review-r2.uaUtvG/replay-unrestricted.log`.
- **A r1 careceria da saída original para sua varredura.** O registro `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/REVIEW-20261226-172057-1e734f79.stream.jsonl` contém o JSON da pré-varredura na linha 23 e as referências entre produtor, leitor e sonda na linha 89. A primeira saída registra 31 arquivos, zero ocorrências e zero erros. As referências confirmam consumidores para os símbolos de reúso questionados na verificação de prosa.

## Achados fora de escopo

Nenhum achado confirmado para o backlog.

## Pendências / Decisions for a Human

Nenhuma.

### Varredura de código sem uso

Conferi as referências de `kept_fd`, `pool_race_wait`, `REUSE_JOBS`, `RACE_DESC` e `CHECKOUT_DESC` no delta. O primeiro descritor é aberto, passado ao `flock` e fechado. Os demais símbolos são consumidos pela fixture, pelo replay ou pelos registros de veredito.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- R3 deve provar que a abertura recusada e a aquisição malsucedida do lock impedem a aprovação por saída anterior.

**Consider Fixing (MEDIUM/LOW)**

Nenhum.

**Deferred (form)**

- `40-review-r1.md:42` e `40-review-r1.md:112`. Faltou apontar para as duas saídas no relatório anterior. O registro original permite conferi-las e as notas de Documentation e Overall permanecem as da tabela.

**Outside scope (tracker)**

Nenhum.

_Custo da revisão com codereview v2.30.6, dois pareceres por arquivo e um de verificação de prosa com gpt-6.1-terra. A verificação examinou 114 unidades de prosa em três documentos. A varredura de referências de código foi feita na sessão principal. A versão publicada da skill não foi consultada._
