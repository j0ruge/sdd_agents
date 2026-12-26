---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: REVIEW
rodada: 3
status: done
sessao: 01a2b493-6e62-7fe0-bfcf-82740d3c66b8
data: 2026-12-26 20:06
gate: 'TEST_CMD `tests/run-all.sh`, rc 0, `suite green` em 23 passos, reaproveitada do runner no SHA `82425cc99c879bd7f5cb3f2e080183d24cb0b320` com árvore limpa, log `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-195020-41OkTf.log`. Oito Checks em `0 1`, rc 0 em 208 s. F2 confirmado. Error Handling e Test Coverage ficam em B. O primeiro cenário da r2 ainda dá falso verde pela enumeração da captura agora, com R4 pendente.'
reviewed_head: 82425cc99c879bd7f5cb3f2e080183d24cb0b320
---

# Review — rodada r3 — Menos código e menos repetição

## TL;DR

A suíte e os oito Checks passaram. O reteste confirmou F2 e o Check de R3 recusou duas capturas simultâneas. O primeiro cenário da r2 ainda aprova com prova antiga. A suíte serial vermelha perdeu acesso à listagem do diretório e o replay paralelo deu rc 0 sem executar o sensor. O achado HIGH virou R4. A redação da ADR sobre os mutantes foi registrada no backlog.

## Nota da rodada

Apliquei `codereview base=6eb45d1e9a262b2b5ca0e17f23c49afae2be2401` até `82425cc99c879bd7f5cb3f2e080183d24cb0b320` no Codex. O intervalo tem sete commits. Os scripts mudaram em `88ca5fb9` (R3) e `68bccf0d` (F2), que também mudou a ADR. Dos seis commits sem R próprio, `686bc655` registrou a r2, `68d7649e` registrou R3, `6277f48e` abriu F2 em QA, `68bccf0d` implementou F2, `2ba98ace` registrou seu fechamento e `82425cc9` registrou o reteste. Usei o delta dos três scripts, o Check como código, os três documentos enviados ao verificador e a r2 para fechar os achados. As notas mostradas no boot representaram o diário.

Reaproveitei a suíte `tests/run-all.sh` executada pelo runner em `82425cc99c879bd7f5cb3f2e080183d24cb0b320`, rc 0, 23 passos e `suite green`. Antes das edições, `git rev-parse HEAD` apontava para esse SHA e `GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all --ignore-submodules=none` deu saída vazia. Log original em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-195020-41OkTf.log`.

Executei `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md --review 20261226-l9c-menos-codigo-e-menos-repeticao` em `82425cc99c879bd7f5cb3f2e080183d24cb0b320`. O replay deu rc 0 em 208 s. O checkpoint dispensa a declaração de insumos entre rodadas. Executei sem `--verified-inputs`. Saídas em `/tmp/sdd-l9c-review-r3.e1DHpa/checks.log` e `/tmp/sdd-l9c-review-r3.e1DHpa/suite.log`.

| Check | Decisão | Evidência |
|---|---|---|
| I1 | Executado | `0 1`. A rodada executou `check-health.sh` uma vez para I1, I3, F1, R1, R2, R3 e F2. |
| I2 | Executado | `0 1`. A rodada executou `check-hat.sh`. |
| I3 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| F1 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| R1 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| R2 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| R3 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |
| F2 | Executado | `0 1`. Compartilhou a execução de `check-health.sh` da rodada. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I1","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I2","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I3","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F1","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R1","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R2","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R3","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F2","head":"82425cc99c879bd7f5cb3f2e080183d24cb0b320","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos | Linhas adicionadas | Ocorrências | Erros |
|---|---|---|---|---|
| PASS | 8 | 320 | 0 | 0 |

Regex e Gitleaks analisaram o delta com a exclusão do diário. Saída em `/tmp/sdd-l9c-review-r3.e1DHpa/secrets.json`.

### Riscos vinculados

| Risco do plano | Incremento | Prova conferida |
|---|---|---|
| `01-plano.md:184`, prova antiga, incompleta ou de outro checkout | I1, R1, R2, R3, F2 | I1 rejeita commit, árvore suja, suíte vermelha e saída ausente. R1 e F2 exigem reexecução em duas ordens concorrentes, R2 verifica o outro checkout e R3 recusa duas capturas. Falta provar o recuo quando a listagem falha e, depois, a pasta volta a ser legível. R4 cobre essa lacuna. |
| `01-plano.md:185`, economia e equivalência | I1 | O par histórico no handoff de EXEC registrou 464 s a frio, 1 s com reúso e quatro sensores evitados. Na suíte deste SHA, o controle elegível manteve rc 0 e pulou as duas chamadas. A equivalência divergiu no cenário de permissão desta rodada. |
| `01-plano.md:186`, orientações conflitantes | I2 | A sonda executada confirmou quatro chapéus e sete pontos. A leitura dos casos de entrada está no handoff de QA. |
| `01-plano.md:187`, repetição de falha legítima ou mutante lento | I3, F1 | O log do runner confirma a sonda de expiração inconclusiva e a saída antecipada 124 com uma tentativa e rc 1 em série, paralelo e mutante. |
| `01-plano.md:188`, saída parcial aceita | I3 | O log do runner mostra duas tentativas, um aviso, uma chamada do vizinho na suíte e replay rc 1 com contagem `1 0`, que executa apenas o sensor repetido. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O redesenho usa uma captura e os controles de R1 e F2 compartilham a fixture e o leitor reais. |
| Type Safety | A | O leitor exige uma única entrada de diretório e rejeita um link simbólico. A fixture mede códigos e contagens separados. |
| Error Handling | B | Uma falha de listagem deixa a captura anterior selecionável e permite aprovação depois de uma suíte vermelha. |
| Security | A | A varredura registrou zero credenciais e a reprodução exige uma mudança de permissão na pasta privada do mesmo usuário. |
| Performance | A | O controle elegível conservou zero novas chamadas para dois sensores. O tempo da leva pareada é evidência da execução de I1. |
| Test Coverage | B | Os oito Checks passaram. R3 mede a recusa de duas capturas e F2 mede a reserva anterior à consulta ao Git. Falta o controle de falha de listagem que deixa uma única prova antiga. |
| Documentation | B | O item 2 da ADR 0039 atribui a reserva a toda suíte e o modo mutante a ignora. |
| **Overall** | **B** | F2 fechou. O primeiro cenário da r2 ainda muda o veredito e precisa de R4. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A expansão de `run.*` em diretório temporariamente ilegível deixa a captura anterior. Após a falha da suíte em série, o replay paralelo aprova com a prova antiga. | `tests/run-all.sh:553`, `tests/run-all.sh:555`, `tests/run-all.sh:557`, `tests/run-all.sh:560`, `tests/pool.sh:135` |
| 2 | MEDIUM | A ADR atribui a reserva e a invalidação a toda suíte. O modo `SDD_MUTANT` preserva a captura. | `docs/adr/0039-reuse-green-suite-sensor-output.md:23`, `tests/run-all.sh:553` |

### 1. A falta de permissão de leitura conserva a prova antiga

Na raiz, rode `DENY_OPEN=1 nice -n 10 bash /tmp/sdd-l9c-review-r3.e1DHpa/replay-modo.sh`. A fixture usa os scripts reais e dois sensores contados em um repositório limpo. Uma suíte verde publica a prova. Durante a seguinte, em série, o wrapper de `mkdir` muda a pasta para modo `300` depois da validação de `pool_kept`, como no primeiro roteiro da r2. O sensor restaura o modo `700` e sai com rc 1.

A nova reserva com `mktemp` funciona no modo `300`. Sem permissão para listar, o shell passa o caminho literal `run.*` ao `rm -rf`, que retorna 0. A suíte tira com `rmdir` a captura que acabou de reservar e termina vermelha. A única captura restante mantém o marcador da suíte anterior. O replay paralelo dá rc 0, I1 em `0 1` e zero chamadas do sensor em falha. A frio, dá rc 1, I1 em `1 0` e uma chamada. I2 fica verde nos dois. O roteiro retorna 0 porque terminou de medir ambos os resultados. A prova está em `/tmp/sdd-l9c-review-r3.e1DHpa/sem-leitura.log`.

Com `DENY_OPEN=0` no mesmo comando, a suíte posterior também dá rc 1. O `rm` recebe o nome da captura anterior, sobram zero capturas e os dois replays dão rc 1 com uma chamada do sensor em falha. Saída em `/tmp/sdd-l9c-review-r3.e1DHpa/controle.log`. O Check de R4 deve exigir essa paridade também com a leitura recusada, além de conservar o reúso no controle verde elegível. O resultado já reproduzido no HEAD é o vermelho comportamental.

### 2. O texto da ADR excede as suítes que invalidam

A condição em `tests/run-all.sh:553` ignora a reserva com `SDD_MUTANT=1`. Na fixture, uma execução nesse modo deu rc 0 e manteve a mesma captura verde, com uma entrada antes e depois. Saídas em `/tmp/sdd-l9c-review-r3.e1DHpa/mutante.log` e `/tmp/sdd-l9c-review-r3.e1DHpa/mutante-suite.log`. É um achado de documentação (6.5.1, comportamento). O backlog registra a restrição que falta na frase da ADR.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R4 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: an unreadable capture directory cannot preserve stale suite proof$' <<< "$o"); echo "$r $n"` → `0 1` |

## O que virou incremento

```md
| R4 | Impedir que uma suíte serial vermelha deixe prova verde antiga elegível quando perder acesso à listagem durante a invalidação. Repetir a jornada e o controle íntegro de `40-review-r3.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: an unreadable capture directory cannot preserve stale suite proof$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |
```

- `88ca5fb9` retirou o ponteiro e o lock de publicação. O Check de R3 deu `0 1` e a sonda confirmou recuo com duas capturas, rc 1 e uma chamada por sensor. O caminho de disputa pela aquisição do lock saiu do produtor. A propriedade geral de recuo do primeiro cenário da r2 permanece aberta por causa da listagem, que substituiu a seleção pelo ponteiro.
- `68bccf0d` fechou F2. O Check deu `0 1`. Reexecutei `nice -n 10 bash /tmp/sdd-l9c-review-r3.e1DHpa/replay-f2.sh`, rc 0. As suítes deram rc 0 e 1. A captura anterior ficou ausente e os dois replays deram rc 1 com uma chamada por sensor. Saída em `/tmp/sdd-l9c-review-r3.e1DHpa/qa-f2.log`.
- A condição de acesso do primeiro cenário da r2 reproduziu a mesma divergência nesta rodada. Error Handling e Test Coverage continuam em B por essa recorrência. O Check de R4 mede o caminho novo. F2 e a sonda de captura dupla demonstram o progresso já verificado.

## O que foi refutado

- **Qualquer falha do `rm` produziria o falso verde.** Com `DENY_OPEN=1 FAIL_DELETE_ONLY=1` na fixture, a raiz permaneceu no modo `700` e a captura anterior passou a `500` durante a invalidação. O `rm` recebeu a captura real e retornou 1. Duas capturas restaram e os dois replays deram rc 1 com uma chamada do sensor em falha. O achado confirmado usa a falha de listagem, em que o `rm` recebe um padrão literal e retorna 0. Saída em `/tmp/sdd-l9c-review-r3.e1DHpa/falha-rm.log`.
- **O comando do reteste de reúso passaria aspas literais no argumento.** A leitura do campo `gate` como YAML decodificou as aspas de `"$PWD"`. A execução do comando decodificado deu rc 0 e confirmou reúso válido, concorrência, captura dupla e isolamento. Saída em `/tmp/sdd-l9c-review-r3.e1DHpa/qa-reuse-decodificado.log`.

## Achados fora de escopo

- O achado 2 foi para `TODO.md`, em **Comentário e registro**. A correção é na redação do contrato dos mutantes.

## Pendências / Decisions for a Human

Nenhuma.

### Varredura de código sem uso

`older_barrier` e `newer_jobs` dirigem a corrida de F2. `RACE_GIT` é consumido pelo wrapper e `PREPARING_DESC` e `TWIN_DESC` são usados nos vereditos. O leitor e as sondas chamam `pool_kept_run`. A busca pela grafia anterior nos scripts ficou sem referências ao ponteiro e ao descritor de publicação.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- R4 mede se a falta temporária de acesso à listagem impede aprovação pela saída anterior. A paridade com a execução a frio é a condição de aceite.

**Consider Fixing (MEDIUM/LOW)**

- Delimitar a regra de captura da ADR ao modo normal conforme o achado 2 no backlog.

**Deferred (form)**

Nenhum.

**Outside scope (tracker)**

Nenhum achado fora do delta.

_Skill codereview v2.30.6 em `/home/joruge/.codex/skill-versions/codereview/2.30.6/SKILL.md`. A versão publicada ficou sem comparação. Análise dos três scripts e varredura de referências na sessão principal, sem agentes por arquivo. Um verificador gpt-6.1-terra examinou 61 unidades em três documentos, com 19 chamadas reportadas._
