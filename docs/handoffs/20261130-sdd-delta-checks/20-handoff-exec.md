---
missao: 20261130-sdd-delta-checks
fase: EXEC
status: done
sessao: 01a25284-b603-7fb3-9572-3a1b5ee18e51
data: 2026-12-07 19:49
gate: `tests/run-all.sh` retornou 0 nas 21 etapas da base `698555f8346c38d085f463281fd0cff2f87654a9` e da árvore de entrega `12b1a93e447c95ac353f2598ea86cc23a0357e68`. Saídas em `/tmp/sdd-r6.zTnDfAOm/baseline.log` e `/tmp/sdd-r6.zTnDfAOm/suite.log`. `bash tests/check-health.sh` mediu `0 1 1` na árvore de entrega. A saída e o replay isolado de R6 estão em `/tmp/sdd-r6.zTnDfAOm/health-green.log` e `/tmp/sdd-r6.zTnDfAOm/replay-r6.log`.
---

# Handoff — EXEC — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

I1–I3 concluídos. A suíte integral passou nas 21 etapas.
Na L5c, o replay seletivo executou 9 de 10 Checks, incluindo R1 e R2, com os mesmos vereditos.
Com a seleção fixa, a REVIEW reaproveitou uma suíte verde e reduziu as chamadas integrais de duas para uma no mesmo SHA.
R1 e R2 fecharam os dois defeitos funcionais da primeira REVIEW. R3 conciliou os 70 achados abertos.
R4 cobre baselines comentados ou conflitantes. R5 detecta a perda do vínculo com o validador. R6 aceita o cabeçalho compacto do checkpoint.

## Estado do repo

- **Branch** — `feat/sdd-delta-checks` no checkout da execução, sem upstream configurado neste ambiente.
- **Último commit antes do fecho** — `12b1a93e`, que aceita o cabeçalho compacto na leitura de R3.
- **Working tree antes do fecho** — árvore rastreada limpa após o commit da entrega.
- **Suíte** — `tests/run-all.sh` retornou 0 em 21 etapas antes e depois de R6. A execução da entrega levou 1442 s.
- **Validação da entrega** — Check R6 `0 1 1`, com a marca de R5 preservada.
- **E2E** — `E2E_CMD` está vazio. A suíte do kit percorreu o runner, a REVIEW e a integração com transporte GitHub simulado.

## O que foi feito

- `e0f69ebc` — I1 executa todos os Checks na primeira REVIEW e no replay integral explícito. No par reconstruído da L5c, o modo seletivo reaproveitou o I2 histórico. As duas suítes do piloto passaram.
- `411541b2` — I2 integrou a seleção à REVIEW e validou a origem do resultado em cada passagem. O relatório preserva a divergência de um Check e o resultado da suíte. O worker mede a integração separadamente.
- `da5c58bb` — I3 permite à REVIEW consumir a prova integral e verde do produtor na mesma invocação e no mesmo SHA e contexto. Quando a prova falha, a REVIEW executa a suíte integral.
- `a6160196` — O Check de I3 aponta para o commit que isolou a contagem da fixture e registrou o piloto de reúso.
- `290861ae` — O registro do piloto confirmou uma chamada integral evitada, com o mesmo Check e veredito em ambos os modos.
- `f2a40b84` — A fixture de reúso passou a usar um `HOME` vazio próprio para reproduzir o contexto de execução no pré-voo.

### Correções da primeira REVIEW

- `0da06123` — R1 recusa a prova da suíte quando mudam bytes ou permissões efetivos no mesmo SHA.
  A regressão observou o fallback com rc 126, 127 e 1.
- `6b659157` — R2 resolve o diretório antes de identificar a missão. A fixture exige uma execução
  e uma oferta de prova no mesmo SHA para o caminho nominal, com barra final e com `/.`.

### Correção da segunda REVIEW

- `50ca7725` — R3 registrou no baseline os 70 achados medidos no `TODO.md`. O Check passou de `0 0` para `0 1`. A função da catraca detectou duas falhas quando o total voltou a 69 e uma falha quando as duas linhas coexistiram.

### Correção da terceira REVIEW

- `bffdad64` — R4 fez o Check de R3 aceitar o total atual com comentário final e exigir uma única entrada `todo-findings` correspondente ao contador. A regressão extrai a célula do checkpoint e a executa com `--green` em um checkout descartável. Com a célula antiga, `bash tests/check-health.sh` retornou `1` e reprovou as duas propriedades. Com a célula corrigida, o Check retornou `0 1 1`.

### Correção da quarta REVIEW

- `6bc66ad2` — R5 lê a célula única de R3 como texto e confere o comando e a saída esperada. Os casos de R4 continuam executando o validador versionado. O catálogo copia apenas o checkpoint que essa sonda lê.
- Com a célula histórica de `6ef290c9` restaurada na cópia descartável, `bash tests/check-health.sh` retornou 1 e a marca de R5 desapareceu. As duas marcas de R4 continuaram presentes. O controle retornou 0 com as três marcas. As saídas do ensaio limitado estão em `/tmp/sdd-r5.iNDXaMoe/legacy-cell.log` e `/tmp/sdd-r5.iNDXaMoe/control-after.log`.

### Correção da quinta REVIEW

- `12b1a93e` — R6 reconhece espaços e tabulações ao redor de `ID` no cabeçalho. A regressão passa `|ID|` pelo mesmo leitor que confere a célula de R3 do checkpoint.
- Com a asserção nova e a busca antiga, `bash tests/check-health.sh` mediu `1 0 1`. Com a busca corrigida, mediu `0 1 1`, também confirmado pelo replay isolado de R6. Saídas em `/tmp/sdd-r6.zTnDfAOm/health-red.log`, `/tmp/sdd-r6.zTnDfAOm/health-green.log` e `/tmp/sdd-r6.zTnDfAOm/replay-r6.log`.
- Em cópia do checkpoint com `|ID|`, o validador aceitou as nove linhas, o replay isolado de R3 observou `0 1` e o teste de saúde passou de rc 90 para rc 0. O catálogo executou `bash tests/check-mutation.sh --only HEALTH_todo_count_blind check-health.sh` com o mesmo cabeçalho, aprovou o controle e detectou o mutante. Saídas em `/tmp/sdd-r6.zTnDfAOm/replay-compact.log`, `/tmp/sdd-r6.zTnDfAOm/health-compact-base.log`, `/tmp/sdd-r6.zTnDfAOm/health-compact-final.log` e `/tmp/sdd-r6.zTnDfAOm/catalogue-compact.log`.
- Os ensaios isolados confirmaram rc 90 com célula duplicada ou ausente e rc 1 com a célula histórica, que perdeu apenas a marca de R5. As sabotagens do trecho tiveram controles verdes antes e depois, grupo de processos próprio, limite de 20 s e 512 MiB de memória virtual por processo. A restauração do bloco `END` duplicado preservou o veredito porque o primeiro `exit` encerra o AWK. A sonda com duplicata acusou a remoção da guarda ativa. Roteiro e sumário em `/tmp/sdd-r6.zTnDfAOm/probe-r6.py` e `/tmp/sdd-r6.zTnDfAOm/sabotage.log`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1–I3, R1–R6, Checks e commits da entrega. |
| [record-I1.md](record-I1.md) | Comparação no par reconstruído da L5c, com decisão por Check e tempos. |
| [record-I2.md](record-I2.md) | Continuidade em três rodadas, divergência de Check e integração no PR simulado. |
| [record-I3.md](record-I3.md) | Piloto com a suíte real, tempos, contagens e correção da fixture de pré-voo. |

## Boot da próxima fase

### Sexta REVIEW

Leia o relatório da quinta REVIEW e o checkpoint. Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks`. Rode `bash tests/check-health.sh` e confira as duas marcas de R4 e as marcas de R5 e R6. Para repetir o contraste em cópia descartável, troque `| ID |` por `|ID|` no checkpoint da missão e confira o teste de saúde, a validação de forma e o replay isolado de R3. Os casos de célula duplicada, ausente e histórica devem continuar reprovando. Obtenha a prova da suíte pelo contrato da REVIEW e execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Quinta REVIEW](40-review-r5.md) · [Checkpoint](checkpoint.md)

### Quinta REVIEW

Leia a [quarta REVIEW](40-review-r4.md) e o [checkpoint](checkpoint.md). Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks` e revalide os Checks. `bash tests/check-health.sh` deve emitir as duas marcas de R4 e a marca de R5. Para repetir o contraste, restaure a célula de R3 de `6ef290c9` em uma cópia descartável e confira o diagnóstico de R5. Obtenha a prova da suíte pelo contrato da REVIEW. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto.

### Quarta REVIEW

Leia a [terceira REVIEW](40-review-r3.md) e o [checkpoint](checkpoint.md). Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks`. Revalide R3 e execute `bash tests/check-health.sh` para R4. A fixture deve aceitar o total correto com comentário e rejeitar o total obsoleto tanto sozinho quanto ao lado do correto. Obtenha a prova da suíte pelo contrato da REVIEW. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. A verificação usa Bash e Git em checkout local.

### Terceira REVIEW

Leia a [segunda REVIEW](40-review-r2.md) e o [checkpoint](checkpoint.md). Consulte a base
com `bin/sdd review-base 20261130-sdd-delta-checks` e execute o Check de R3. Na raiz do kit,
`bash tests/check-todo.sh --count TODO.md` deve concordar com a única linha `todo-findings`
de `tests/health-baseline.txt`. A mudança afeta a catraca de `sdd health`.

### Segunda REVIEW

Leia a [primeira REVIEW](40-review-r1.md) e o [checkpoint](checkpoint.md). Consulte a base
com `bin/sdd review-base 20261130-sdd-delta-checks` e revalide R1 e R2 com
`bash tests/check-worker.sh`. A fixture usa GitHub simulado. No cenário de reúso, a REVIEW
mediu `fc441204d1f3fde514976d880a8f4b7ae899d662` e a integração mediu
`6495f1f56142312cb03428a6dd99017b3e277a30`. Confira `local/ci` e o recibo no SHA
da integração. O runner volta a executar `TEST_CMD` no gate.

### Jornadas da QA inicial

Leia o [plano](01-plano.md), o [checkpoint](checkpoint.md) e os três registros acima. Rode os comandos na raiz Git do kit, em um checkout gravável fora de `/tmp`, com Bash, Git, Python 3 e ShellCheck. As fixtures criam o ambiente de teste e simulam o provedor e o GitHub.

1. Rode `bash tests/check-checkpoint.sh --selftest`. Compare o caminho integral `--green <checkpoint>` com `--green <checkpoint> --review <missão>`. Confira a execução na primeira rodada, a justificativa por ID e a reexecução de Check novo, afetado ou com prova insuficiente.
2. Rode `bash tests/check-codex-runner.sh`. Examine a prova original ao longo de três rodadas, a reexecução após lacuna na cadeia e a divergência visível no relatório. Compare o reúso da suíte com o fallback integral quando SHA, árvore, comando ou contexto divergem.
3. Rode `bash tests/check-worker.sh`. No PR simulado, confirme que `review-ci` executa a suíte integral independentemente, publica `local/ci` e emite recibo no SHA exato. Confira que `pr-ready` recusa outro SHA e que a divergência de Check impede a integração mesmo com suíte verde.

## Pendências / Decisions for a Human

Nenhuma pendência de decisão foi identificada no fecho de EXEC.

## Riscos e não-feitos

- Uma alteração legítima no comando ou no esperado de R3 exige atualizar a comparação literal em `tests/check-health.sh`.
- No piloto I1, as execuções se sobrepuseram. A janela observada do seletivo foi de 1.007,025 s e a do integral foi de 1.005,841 s. O ganho confirmado foi um Check a menos. A medição de I3 usou ensaios sequenciais.
- A comprovação de `local/ci` e do recibo nesta fase usou PR simulado. A verificação no HEAD publicado será feita na integração.
- A cópia ignorada `.sdd-tmpguard-i2-qjLBQa/` identificada em I2 continua no checkout.

## Achados fora de escopo

- A descoberta de rodadas em checkout com colchetes já consta no [TODO.md](../../../TODO.md), com a recorrência desta missão registrada em Contrato e configuração.
- A interferência de `SDD_MUTANT` na oferta da prova e os dois ajustes de texto da primeira REVIEW constam no [TODO.md](../../../TODO.md).
- A cópia do catálogo sem os três guias do `check-hat.sh` voltou a falhar na sonda isolada. A recorrência foi registrada no item existente do [TODO.md](../../../TODO.md).
