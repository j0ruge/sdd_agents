---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: REVIEW
rodada: 2
status: done
sessao: 01a2b6ae-9983-78e1-9e8f-cafb4fa80f98
data: 2026-12-27 05:54
gate: `tests/run-all.sh` reaproveitada da abertura de REVIEW em `7201d0571ef14ca2bcb554052601efd36ec629a9` com árvore limpa, rc 0, `suite green` e 1.080 âncoras válidas, log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-qa-test-20261227-053912-cGwL8L.log`. Cinco Checks verdes, rc 0. Reteste focal com stdin da sonda isolado, rc 0 em 48 s. Critérios estritos em A e Documentation e Overall em B, dentro da tolerância.
reviewed_head: 7201d0571ef14ca2bcb554052601efd36ec629a9
---

# Review — rodada r2 — Kit fixo por corrida e suíte reaproveitada

## TL;DR

Revisão DELTA desde `e4fa76a25c59c59c7796c66b79557e27d82b39fd`. Os três achados da r1 foram encerrados por R1 e R2.
Cinco Checks verdes e suíte da abertura reaproveitada. Um achado documental LOW de comportamento foi registrado no backlog. Overall **B**, com todos os critérios estritos em **A**.

## Nota da rodada

Apliquei `codereview base=e4fa76a25c59c59c7796c66b79557e27d82b39fd` até `7201d0571ef14ca2bcb554052601efd36ec629a9`. Um arquivo de produção e três sensores foram analisados no delta. Dois verificadores leram 40 unidades do EXEC, da QA, do checkpoint e da proposta de anatomia. A r1 foi lida para fechar os achados anteriores. As notas append-only entraram somente na listagem de caminhos.

Os quatro commits fora das células de R concluídas mudam registros. `7fdfb36d` abre R1 e R2, `b53b5c40` registra R1, `b5d59bc3` fecha EXEC após R2 e `7201d057` registra o reteste de QA. As mudanças funcionais do intervalo estão em `05a8119d` e `28fce735`.

`/home/joruge/.wt/sdd-runtime-l9b/tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md --review 20261227-l9b-kit-fixo-e-suite-reaproveitada` devolveu rc 0 em `7201d0571ef14ca2bcb554052601efd36ec629a9`. As cinco células compartilham a mesma execução de `bash tests/check-autonomy.sh`. O leitor tomou essa saída da suíte de abertura no próprio HEAD e comparou cada célula nesta rodada. `executed` descreve a validação da célula. A rodada não forneceu `--verified-inputs` porque o checkpoint não declara insumos estáveis para reúso entre commits.

| Check | Resultado | Medição |
|---|---|---|
| I1 | `0 1` | Comparado nesta r2 com a saída do sensor no HEAD da suíte de abertura. |
| I2 | `0 1` | Mesma saída, incluindo a prova delegada de R2. |
| F1 | `0 1 1` | Mesma saída, com as duas marcas da cópia manual. |
| R1 | `0 1 1` | Mesma saída, com as duas marcas da origem destacada. |
| R2 | `0 1 1` | Mesma saída, com as marcas de publicação e delegação. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I1","head":"7201d0571ef14ca2bcb554052601efd36ec629a9","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I2","head":"7201d0571ef14ca2bcb554052601efd36ec629a9","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"F1","head":"7201d0571ef14ca2bcb554052601efd36ec629a9","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"R1","head":"7201d0571ef14ca2bcb554052601efd36ec629a9","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"R2","head":"7201d0571ef14ca2bcb554052601efd36ec629a9","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

A suíte de abertura `tests/run-all.sh` devolveu rc 0, `suite green` e 1.080 âncoras válidas em `7201d0571ef14ca2bcb554052601efd36ec629a9`, com árvore limpa. A rodada reaproveitou esse resultado em [log do gate de QA](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-qa-test-20261227-053912-cGwL8L.log). Os cinco Checks não tomaram veredito de outro relatório.

### Riscos vinculados

| Plano | Incremento | Prova conferida |
|---|---|---|
| 190–191 | I1 | A jornada elegível fez uma execução e dois reúsos do mesmo SHA e log. A sessão REVIEW executou sua própria suíte em outro SHA. Os controles de mudança externa, rename nas duas direções, alteração suja, Git com erro e verde seguido de vermelho forçaram novas chamadas. |
| 192–193 | I1 e R2 | E2E com o mesmo comando executou separadamente e produziu a parada de app indisponível. O publisher aceitou o registro documental e recusou a alteração externa. O worker simulado mediu o HEAD publicado entre `pending` e `success`. A validação de forma segue o risco aceito no plano. |
| 194 | I2 e R2 | Um `run` e um `retry` concorrentes compartilharam a cópia. O comando no checkout ocupado recebeu rc 75. A fixture delegada conferiu posse e teto efetivo em ambos os comandos, com seis controles de recusa sem sessão. |
| 195–196 | I2, F1 e R1 | A fixture conferiu a identidade de dois clones, uma cópia por SHA sob concorrência, recusa de destino sujo ou redirecionado e recusa de agente ligado divergente ou quebrado. O stub conferiu os caminhos dos templates. A cópia manual limpa continuou a executar no próprio caminho. |
| 197–198 | I2 e R1 | O sensor verificou o SHA do runner, a revisão de comportamento e o aviso de atraso. Os regimes das quatro portas passaram na suíte. Editar a cópia em uso disparou `KIT-TOUCHED`. O reteste com a origem em edição alcançou duas sessões. O fixture parte dos arquivos sob teste e espera prontidão com prazo explícito. |
| 199 | I2 | A sonda conferiu o caminho anunciado da cópia. A proposta de anatomia registra o tamanho aproximado e a inspeção antes da remoção manual prevista em DOCS. |

### Secrets Detection

**PASS.** O pré-scan com `regex` e `gitleaks` analisou nove arquivos e 374 linhas acrescentadas, com zero achados e zero erros.

### Zen Principles Summary

A condição que identifica o worktree manual vinculado contém a verificação e a saída desse caminho. A origem destacada alcança o mesmo caminho de preparação gerenciada da origem em branch. A fixture de guarda isola a seleção somente no kit temporário usado para medir a guarda. A sonda de I2 repõe o runner do HEAD e exercita a admissão real.

### Bug / Security / Performance / Types Summary

O delta preserva a passagem dos argumentos à seleção e ao coordenador. As recusas da cópia inválida e do agente divergente foram verificadas com stubs e ledger descartável. A comparação da fixture elegível com outro clone mediu três segundos em cada cenário, com uma e três chamadas reais dos gates, respectivamente.

### Test Coverage

O reteste do bloco de [QA](30-handoff-qa.md#reteste-focal-após-r2) foi executado com `bash /tmp/sdd-l9b-review-r2-7sp7Ja/retest-isolated.sh`, redirecionando apenas o stdin da sonda final a `/dev/null` na cópia sob `/tmp`. Devolveu rc 0 em 48 s em `7201d0571ef14ca2bcb554052601efd36ec629a9` ([saída](/tmp/sdd-l9b-review-r2-7sp7Ja/retest-isolated.log)). A fixture passa por Git, pelo coordenador e pelo worker locais. Os serviços e o provedor são simulados.

### Documentation Sync

A proposta de anatomia descreve a distinção confirmada entre origem destacada e worktree manual. Os tempos e SHAs dos handoffs correspondem aos registros das respectivas execuções. A receita de reteste tem o problema de stdin descrito abaixo.

### Dead Code & Cleanup

A busca da grafia anterior da chamada de `kit_pin_probe` sem argumento retornou zero ocorrências. Os chamadores do delta passam `branch` ou `detached`. `suite_reuse_review_ci` tem chamada na jornada elegível e `FIXTURE_PIN` é usado pelos dois controles do stub.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A saída antecipada ficou junto da validação do worktree manual. A origem destacada segue pela preparação gerenciada, que o reteste confirmou. |
| Type Safety | A | Comparações de caminhos e argumentos preservam a separação dos valores. A sintaxe dos três arquivos Bash e do teste Python passou. |
| Error Handling | A | O reteste confirmou rc 1 antes da sessão para cópias inválidas e rc 75 na disputa. A edição da cópia em uso continuou acionando a guarda. |
| Security | A | A varredura de credenciais ficou limpa. As sondas conferiram templates da cópia esperada, posse do checkout e os controles de recusa. |
| Performance | A | A mesma jornada elegível fez uma execução dos gates e dois reúsos. O controle em outro clone fez três execuções e zero reúsos. |
| Test Coverage | A | Os cinco Checks passaram no HEAD. R1 diferencia origem destacada de cópia manual e R2 liga as medições independentes de publicação e delegação aos Checks de I1 e I2. |
| Documentation | B | O comando do reteste no handoff de QA perde a linha que imprime a duração quando a sonda herda o stdin do Bash. |
| **Overall** | **B** | Os três achados da r1 foram encerrados. A perda do rodapé de duração é localizada no comando documentado e foi registrada no backlog. |

## Achados da rodada

| # | Severidade | Critério | Achado | Onde |
|---|---|---|---|---|
| 1 | LOW | Documentation, comportamento | A sonda de delegação herda a entrada que contém o restante da receita. O comando termina verde, mas deixa de imprimir a duração do reteste. | [30-handoff-qa.md:107](30-handoff-qa.md#L107) e [30-handoff-qa.md:141](30-handoff-qa.md#L141) |

Executei o bloco literal com `bash /tmp/sdd-l9b-review-r2-7sp7Ja/retest.sh` no HEAD revisado. O rc foi 0 e o log terminou na aprovação da cópia destacada, sem o rodapé `Reteste focal concluído`. Isolei o trecho em duas invocações de `bash -s` com o mesmo heredoc e uma linha de testemunha após `python3 -B tests/check-worker-admission.py "$PWD" grant`. Ambas devolveram rc 0. Somente a invocação com `</dev/null` na sonda imprimiu a testemunha. O bloco integral com esse mesmo redirecionamento imprimiu a duração. A diferença afeta a reprodução da métrica no handoff e não altera o Check do checkpoint, que executa o arquivo de teste como script.

Evidências em [reteste literal](/tmp/sdd-l9b-review-r2-7sp7Ja/retest.log), [controle com stdin herdado](/tmp/sdd-l9b-review-r2-7sp7Ja/grant-stdin.log), [controle com stdin isolado](/tmp/sdd-l9b-review-r2-7sp7Ja/grant-devnull.log) e [reteste completo com stdin isolado](/tmp/sdd-l9b-review-r2-7sp7Ja/retest-isolated.log).

## Incrementos de conserto (R<n>)

Nenhum incremento novo. O achado é documental e foi encaminhado ao `TODO_FILE`.

## O que virou incremento

- **Achado 1 da r1**, fechado por `05a8119d` com Check R1 `0 1 1`. Com a mesma sonda `kit_pin_probe detached`, o runner de `e4fa76a25c59c59c7796c66b79557e27d82b39fd` parou com uma sessão e um `KIT-TOUCHED`. O runner revisado abriu duas sessões em uma cópia limpa no SHA `1eacaac351429929a0ac1b00eaeeaeee8cd84e87` e registrou zero `KIT-TOUCHED`. Nos dois casos o comando da fixture devolveu rc 3. A versão atual parou por falta de progresso. F1 e R1 pertencem à classificação de uma instalação destacada antes da admissão. F1 cobre o worktree manual limpo ou sujo e R1 cobre a origem principal destacada editável. A matriz pedida pelos dois achados está coberta. O reteste confirmou também a recusa do agente divergente no worktree manual limpo e a guarda da cópia em uso. [Sonda com o runner anterior](/tmp/sdd-l9b-review-r2-7sp7Ja/detached-r1.log)
- **Achado 2 da r1**, fechado por `28fce735` com Check R2 `0 1 1`. O controle em `b53b5c40` tinha zero das duas marcas e Check `0 0 0`. Na r2, a sessão REVIEW mediu `c6247487f314ad274c6a01dd5841c253acc1bd69`. Depois, `review-ci` executou uma vez no HEAD publicado simulado `201a7b009ae7b6b929992f143fd46d7feb6b349b`. A asserção exige a sequência de eventos e propaga falha para a aprovação de I1. [Reteste da jornada](/tmp/sdd-l9b-review-r2-7sp7Ja/retest-isolated.log)
- **Achado 3 da r1**, fechado por `28fce735` com Check R2 `0 1 1`. I2 exige o rc da fixture de delegação. A instrumentação de uma cópia da fixture imprimiu uma sessão com US$ 40 para cada comando admitido e rc 1 com zero sessões para delegação renovada, teto divergente ou teto ausente, em `run` e `retry`. [Saída da sonda instrumentada](/tmp/sdd-l9b-review-r2-7sp7Ja/grant-observed.log)

Code Quality, Error Handling e Test Coverage passaram de B a A pelas provas acima. O achado desta rodada tem causa independente e afeta somente a reprodução documentada.

## O que foi refutado

- **Faltariam as saídas históricas de QA.** O [registro da QA](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/QA-20261227-053343-d54d6dcf.stream.jsonl#L95) contém a saída de ferramenta com rc 0 em 52 s, a jornada de 2 s no SHA `29bdf2a` e os dois estados da cópia manual em `cfe984a`. O novo defeito observável é na reprodução literal do comando no handoff.
- **A suíte de R2 e seu vermelho careceriam de medição.** O [registro de EXEC](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/EXEC-20261227-050427-0165d5b9.stream.jsonl) registra o vermelho nas linhas 178 e 182 e o verde na linha 310. Os logs sobreviventes em `/tmp/l9b-r2-base.lreM57` e `/tmp/l9b-r2-final.bWuVFx` confirmam as marcas e as 1.080 âncoras. O reteste instrumentado da r2 confirmou os seis casos de recusa com zero sessões.

## Achados fora de escopo

O achado documental foi registrado em [TODO.md](../../../TODO.md) sob **O reteste focal de QA perde a duração impressa**. Nenhum defeito de código fora do delta foi encaminhado.

## Pendências / Decisions for a Human

Nenhuma.

## Recommended Actions

### Must Fix (CRITICAL)

Nenhuma.

### Should Fix (HIGH)

Nenhuma.

### Consider Fixing (MEDIUM/LOW)

- O item do backlog pede isolar a entrada padrão da sonda de delegação na receita de QA e conferir o rodapé junto ao rc.

### Deferred (form)

- LOW, Documentation, [20-handoff-exec.md:27](20-handoff-exec.md#L27) e [30-handoff-qa.md:102](30-handoff-qa.md#L102). Um ponteiro direto à saída das medições históricas reduziria a busca. As medições foram localizadas e a forma dispensa nova rodada.

_Custo da revisão com codereview 2.30.6. Passadas de código na sessão principal e dois verificadores gpt-6.1-terra, com 40 unidades lidas em 40 chamadas declaradas. A suíte veio do gate de abertura e os retestes rodaram em diretórios descartáveis._
