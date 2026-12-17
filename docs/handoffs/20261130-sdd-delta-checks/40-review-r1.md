---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 1
status: done
sessao: 01a24f48-2ca0-7da1-9d99-75ff569542ca
data: 2026-12-07 04:18
gate: `tests/run-all.sh` executado em `ece379498148da083dd8b09a6bf295b613fbc4fb` com árvore rastreada limpa retornou 0 em 1417 s, com 21 etapas e `suite green`. Checks com rc 0. Error Handling e Test Coverage ficaram em B. R1 e R2 retornam ao EXEC.
reviewed_head: ece379498148da083dd8b09a6bf295b613fbc4fb
---

# Review — rodada r1 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

A REVIEW integral executou os três Checks e a suíte de 21 etapas no HEAD da rodada.
Confirmei dois defeitos funcionais e duas divergências na documentação.
A nota geral foi **B**. Os incrementos `R1` e `R2` aguardam EXEC.

## Nota da rodada

O diff da missão parte de `0ad6113ea4acf919ff829a72f0ebed4d5886d6c5` (`main`) e termina em `ece379498148da083dd8b09a6bf295b613fbc4fb`. A skill `codereview` 2.30.1 avaliou a rodada completa. A QA entrou pela síntese e pelo boot fornecidos na invocação. A revisão usou a cauda fornecida das notas.

`bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou **0** em 1150 s nesse HEAD. A primeira rodada executou todas as linhas `done`. Nenhuma das três células tem declaração opt-in. Os commits das três entregas são ancestrais do HEAD medido.

| ID | Decisão | Motivo | Esperado | Observado | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"ece379498148da083dd8b09a6bf295b613fbc4fb","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"ece379498148da083dd8b09a6bf295b613fbc4fb","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"ece379498148da083dd8b09a6bf295b613fbc4fb","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

`tests/run-all.sh` executou no mesmo HEAD, pois o boot veio sem prova de produtor para esta invocação. Retornou **0** em 1417 s, com 21 etapas e `suite green`. A execução padrão registrou três skips de testes que exigem `SDD_TEST_NATIVE_CODEX`. Saídas da rodada em `/tmp/sdd-l5e-review.s5nIOe/checks.log` e `/tmp/sdd-l5e-suite.OF5qPv/suite.log`.

### Vínculos de risco

| Incremento | Risco do plano | O que o Check e os registros comprovam |
|---|---|---|
| I1 | Nenhum Check elegível no par histórico | Os hashes dos cinco logs do piloto conferem com o registro. A passagem histórica executou 8 Checks, e no segundo HEAD o controle executou 10 contra 9 no seletivo. R1 e R2 históricos executaram e só o I2 histórico foi reaproveitado. As duas suítes passaram. A janela do seletivo foi 1,184 s maior. |
| I1 | Omissão transitiva ou mudança compartilhada | A fixture mede célula, esperado, arquivos, configuração e ambiente. A mudança do insumo compartilhado executa as duas células dependentes. Em prova focal, trocar os bytes da ferramenta declarada no mesmo caminho também forçou replay. Para uma declaração incompleta, o replay integral é a mitigação operacional. A divergência nas instruções que levam a essa escolha consta no achado 3. |
| I2 | Perda da origem no reúso consecutivo | A testemunha de três rodadas conserva SHA e número da primeira execução. Passagem ausente, duplicata, origem divergente, edição e restauração de insumo forçam execução. |
| I2 | Delta vermelho oculta Check ou pula a suíte | A fixture exige o diagnóstico com esperado, obtido e rc. Mede as células obrigatórias após a divergência e preserva o resultado verde da suíte em outro campo. |
| I2 | Prova de outra rodada ou outro SHA libera integração | A fixture usa o SHA publicado simulado. Mede `review-ci` e recusa status e recibo de SHA anterior separadamente. Também recusa a revisão com achado diante de `local/ci` verde. |
| I3 | Suíte atribuída a contexto diferente | Os testes invalidam mudanças de SHA, árvore visível, comando, modo, ferramenta e log. Falta a asserção para bytes e permissões efetivos quando o Git conserva o status limpo. A reprodução está no achado 1. No piloto nominal, os hashes e rc dos três logs conferem com o registro e as chamadas integrais caíram de duas para uma. |
| I3 | Reúso substitui a suíte da integração | A fixture consome prova válida na REVIEW e observa outra execução integral no SHA publicado, com `local/ci` e recibo próprios. |

Referências dos ensaios e dos riscos. [Plano](01-plano.md) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

### Cobertura da revisão

| Arquivo de código | Cobertura na entrega |
|---|---|
| `bin/sdd` | `tests/check-codex-runner.sh` percorre o runner até a REVIEW, e `tests/check-worker.sh` exercita produção e consumo de prova. |
| `bin/sdd-worker` | `tests/check-worker.sh` exercita produção, suíte independente e aceitação de SHA exato com transporte simulado. |
| `tests/check-checkpoint.sh` | `--selftest` mede as decisões com testemunhas por ID. A fixture de runner complementa com relatórios entre rodadas. |

A varredura de credenciais com regex e Gitleaks terminou sem ocorrências ou erros nos 25 arquivos examinados. O diff tem 27 arquivos, incluindo o handoff de QA e as notas consumidos pelos extratos fornecidos. A varredura de símbolos introduzidos conferiu as chamadas diretas e o despacho dos verbos internos. Todos têm referência. A verificação sintática Bash, o ShellCheck da suíte e o espelho do agente passaram.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | Os novos caminhos reaproveitam a validação da base, a avaliação das células e a execução da suíte já usadas no kit. |
| Type Safety | A | A validação de argumentos, SHA, forma das declarações e registros JSON acompanha o contrato Bash e Git. |
| Error Handling | B | A prova pode mascarar falhas reais por diferenças invisíveis ao status Git. O worker também rejeita um caminho de missão válido com barra final. |
| Security | A | A varredura encontrou zero credenciais. A prova vincula conteúdo do log e produtor oferecido pelo boot, e a integração mede o SHA publicado de forma independente. |
| Performance | A | Os dois pilotos comparam vereditos no mesmo HEAD e demonstram uma execução evitada cada, com tempos de Checks e suíte discriminados. |
| Test Coverage | B | Faltam os controles de permissões e bytes efetivos sob status Git limpo e de caminho equivalente no novo verbo do worker. |
| Documentation | B | A escolha do replay integral e a possibilidade de reúso da suíte estão descritas de forma inconsistente entre instruções e exemplos. |
| **Overall** | **B** | Dois defeitos funcionais reproduzidos requerem regressões específicas do fluxo de REVIEW. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A prova verde da suíte sobrevive à mudança de bytes ou permissões efetivos da árvore revisada. | `bin/sdd:14737`, `bin/sdd:14744`, `bin/sdd:14836` |
| 2 | MEDIUM | O worker recusa um diretório de missão válido com barra final. | `bin/sdd-worker:1638` |
| 3 | MEDIUM | O exemplo do papel sempre passa `--review`. A inspeção de uma declaração incerta exige o replay integral explícito. | `agents/sdd-reviewer.md:52`, `agents/sdd-reviewer.md:70` |
| 4 | LOW | O procedimento geral manda executar a suíte em toda rodada. A seção do worker permite o reúso. | `docs/pipeline.md:464`, `docs/pipeline.md:2509` |

**Achado 1.** Produzi uma prova real com `sdd-worker review-suite` em cada fixture limpa. O controle consumiu a prova sem alterações. Com `core.filemode=false`, retirei a permissão de execução de `tests/run-all.sh`. Com `core.autocrlf=true`, alterei a cópia do script de LF para CRLF e atualizei o índice com `git add`, que conservou o blob. Em cada caso, `git status --porcelain` continuou vazio no mesmo SHA e `_review-suite-use` retornou 0 com o log original. A execução direta retornou **126** por permissão e **127** pelo interpretador com CRLF, respectivamente. O contexto contém o hash das entradas do índice e o status Git. Ele precisa capturar o estado efetivo relevante para a suíte, ou recorrer à execução diante da incerteza. Evidências em `/tmp/sdd-l5e-probes.wMi1h4/probe.log` e `/tmp/sdd-l5e-normalization.kjuzv5/probe.log`.

**Achado 2.** No mesmo checkout nominal, `sdd-worker review-suite "$md" "$head"` retornou 0 e ofereceu prova. Com `"$md/"`, retornou 1 com `missing mission name`, antes de executar a suíte. `-d` aceita as duas formas, mas a expansão em `cmd_review_suite` extrai uma string vazia da segunda. Evidência em `/tmp/sdd-l5e-probes.wMi1h4/probe.log`.

**Achado 3.** Executei o trecho Bash extraído do agente em uma fixture com um leitor que usa `input.txt` e declaração que cobre só o leitor e a ferramenta. A primeira rodada mediu `pass`. Depois de mudar o insumo omitido, o trecho reaproveitou I1 com rc agregado 0. O replay integral previsto no próprio texto executou a célula e retornou 1, com esperado `pass`, observado `different` e rc da célula 0. A inspeção da declaração pertence ao revisor pelo plano. A divergência está na orientação sobre qual comando usar após essa inspeção. A mesma orientação aparece no espelho `.claude/agents/sdd-reviewer.md`. Evidência em `/tmp/sdd-l5e-role.qYQdte/repo.copied-checks.log` e `/tmp/sdd-l5e-role.qYQdte/repo.full`.

**Achado 4.** A frase da linha 464 exige uma nova execução. A linha 2509 permite validar a prova do produtor e aproveitar a medição já concluída. O fluxo nominal e o piloto I3 confirmam esse segundo comportamento. [Manual](../../../docs/pipeline.md) · [Piloto de I3](record-I3.md)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker rejects suite proof after checkout mode or byte drift$' <<< "$o"); b=$(grep -c '^  ok    worker keeps published head testing independent of review reuse$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |
| R2 | 2 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker review-suite accepts equivalent mission directory paths$' <<< "$o"); b=$(grep -c '^  ok    worker measures review integration on the exact PR head$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- `R1` exige que a prova legítima seja recusada nos dois casos reproduzidos, que o fallback da REVIEW observe os rc reais e que a integração nominal continue medindo o SHA publicado.
- `R2` reúne o achado funcional de severidade média desta rodada. O Check exige a mesma execução no caminho nominal e no caminho equivalente com barra final, além da jornada de integração.

```text
| R1 | Recusar prova da suíte quando bytes ou permissões efetivos mudam no mesmo SHA | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker rejects suite proof after checkout mode or byte drift$' <<< "$o"); b=$(grep -c '^  ok    worker keeps published head testing independent of review reuse$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
| R2 | Aceitar caminhos equivalentes para o diretório da missão em review-suite | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker review-suite accepts equivalent mission directory paths$' <<< "$o"); b=$(grep -c '^  ok    worker measures review integration on the exact PR head$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- **Uma ferramenta declarada poderia mudar sem invalidar a prova do Check.** Em prova focal, o controle reaproveitou I1 no mesmo contexto. Alterar somente os bytes da ferramenta no mesmo caminho produziu `inputs changed`, execução e rc agregado 1. Evidência em `/tmp/sdd-l5e-tool.VzUF3i/probe.log`.
- **I3 ainda estaria `pending`.** A frase da próxima janela entrou em `a6160196`. A comparação concluída entrou depois, em `290861ae`, e o checkpoint marca I3 como `done`. Os três rc do piloto são 0 e os hashes dos logs correspondem ao registro. [Registro de I3](record-I3.md) · [Checkpoint](checkpoint.md)
- **Uma suíte verde poderia apagar um Check vermelho ou liberar integração por si só.** O cenário vermelho da fixture I2 conserva a falha no relatório, mede a suíte separadamente e obtém recusa em `pr-ready` mesmo com `local/ci` verde. A fixture I3 também cobre o Check vermelho com prova válida do produtor. [Registro de I2](record-I2.md)

## Achados fora de escopo

- Achado 3, orientação de replay integral para declarações incertas, registrado no `TODO.md` em 2026-12-07.
- Achado 4, divergência no manual sobre a suíte, registrado no `TODO.md` em 2026-12-07.

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

- **CRITICAL** — Nenhuma.
- **HIGH** — Fechar `R1` com regressões dos dois desvios e confirmar o fallback e a integração.
- **MEDIUM/LOW** — Fechar `R2` e acompanhar no `TODO.md` as duas correções de texto.
- **Forma** — Nenhuma.

Skill `codereview` v2.30.1, três agentes de análise por arquivo com `gpt-6.1-terra`, zero verificadores e varredura de código morto na sessão principal. Os agentes reportaram 13 leituras integrais e de 3 a 12 chamadas por tarefa.
