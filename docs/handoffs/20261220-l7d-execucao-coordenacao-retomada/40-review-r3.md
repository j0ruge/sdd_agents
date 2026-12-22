---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: REVIEW
rodada: 3
status: done
data: 2026-12-21
reviewed_head: d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c
gate: 'No SHA d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c, TEST_CMD `tests/run-all.sh` executado de forma independente com rc 0, 23 etapas e 1040 âncoras válidas. Checkpoint reexecutado com rc 0, 10 células verdes e nenhum reúso. R2 confirmou os quatro controles adversos. A orientação de liberação do checkout exige correção.'
---

# Review — rodada r3 do PR #627

## TL;DR

A suíte e os dez Checks passaram no head publicado. Dois achados de documentação seguem para R3.

## Medição independente

Comandos na raiz do checkout:

```bash
export PATH="/home/joruge/.wt/sdd-runtime-l7d-20261220/bin:$PATH"
unset PHASE_ENGINE SDD_MUTATION_FIXTURE_ROOT
/home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md --review 20261220-l7d-execucao-coordenacao-retomada
tests/run-all.sh
```

**Checks.** `checks-default.rc` registrou `0`. As dez células `done` foram executadas. As dependências dos fixtures e das fontes Git levaram à reprodução integral, com `verified_inputs` vazio. Todos os vetores coincidiram e todos os comandos das células saíram com rc 0. O log completo está em `checks-default.log`.

**Suíte.** `suite-default.rc` registrou `0`. `suite-default.log` contém 23 etapas, `suite green` e 1040 âncoras de mutação válidas. A ausência de um bloco confiável `sdd:review-suite` exigiu execução independente no head congelado. `PHASE_ENGINE` estava desmarcada. A verificação final de HEAD e `git status` confirmou checkout limpo no mesmo SHA.

**Primeira tentativa.** A raiz externa que escolhi via `SDD_MUTATION_FIXTURE_ROOT` fez `tests/check-gates.sh:5450` procurar um plano versionado fora do checkout. O sensor de gates falhou nessa asserção e a suíte registrou rc 1. A mesma falha fez R1 produzir `0 1 1 1 1 0 1 1` e o replay registrar rc 1, com R2 verde. A repetição com a raiz padrão aprovou a asserção, R1 e os dois comandos completos. `suite.log`, `suite.rc`, `checks.log` e `checks.rc` preservam o resultado e a evidência integral da primeira tentativa.

| Check | Decisão | Esperado e observado | rc da célula |
|---|---|---|---|
| I1 | Executado | `1 1 1 1 1 1 1 1` | 0 |
| I2 | Executado | `1 1 1` | 0 |
| I3 | Executado | `1 1 1 1` | 0 |
| I4 | Executado | `1 1 1` | 0 |
| I5 | Executado | `1 1` | 0 |
| I6 | Executado | `1 1` | 0 |
| I7 | Executado | `1 1 1` | 0 |
| F1 | Executado | `0 1 1 1 1 1 1` | 0 |
| R1 | Executado | `0 1 1 1 1 1 1 1` | 0 |
| R2 | Executado | `1 1 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I1","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I2","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I3","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I4","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I5","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I6","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I7","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"F1","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1","got":"0 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R1","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1 1","got":"0 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R2","head":"d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

## Escopo e decisão

A referência é a saída de `sdd review-base` para o head congelado do PR aberto #627. O delta traz dez commits e 13 arquivos, com 460 adições e 59 remoções. Classifiquei como código as sondas Bash/Python dentro dos handoffs e do checkpoint. Os dois relatos de CodeRabbit ampliaram a consulta somente até as linhas citadas e o contrato de coordenação, que antecedem este delta. A verificação de prosa delegada leu 15 unidades e declarou incompleta a comparação com a fonte. Revi diretamente as unidades sobre recuperação, aprovação, `handoff-blocked` e teto. O agente de código concluiu a leitura de `20-handoff-exec.md`, `40-review-r2.md` e `checkpoint.md` sem achados. O registro do PR confirma a base `main`. Usei o SHA da r2 como base do delta e descartei a consulta auxiliar a `origin/develop`, ref ausente neste checkout.

## Fechamento dos achados anteriores

O commit `2642242b` fecha o achado 1 da r2. Comparei a mesma sonda com a função de `171969ae` e com a versão do head. Em `r2-base-controls.log`, a referência imprimiu `1 0 0 0 0` e o replay aceitou as quatro saídas de subprocessos que terminaram com rc 23. Em `r2-controls.log`, o head imprimiu `1 1 1 1 1`. O controle ficou verde e o replay devolveu 1 nas quatro falhas injetadas. Os vetores observados mostram exatamente os bits de I2 e I7 para `hat`, I3 para `dry-run`, I5 para `gates` e I6 para `preflight`. A alteração exige `returncode == 0` antes de usar as asserções impressas. O verificador de checkpoint avalia o stdout contratual. O novo vetor rejeita essas falhas mesmo que o script da célula termine com rc 0.

Os dois achados de documentação da r1 foram tratados nos textos novos. `docs/failure-modes.md:165–174` exige releitura independente quando o plano com `plan_readback: v1` muda, renovação para aprovação humana com recibo e validação de PLAN. `docs/pipeline.md:1712` descreve as duas portas antes da admissão e as duas portas pós-sessão de `handoff-blocked`. `TODO.md:196` e `:203` referenciam `01db5292`. A verificação de âncoras mediu 78 itens e zero fora do alvo.

## Mitigações de `risk_links: v1`

| Plano | Check e propriedade medida |
|---|---|
| I1, linha 217 | I1 mede o relance TICKET derivado, R1 compara Jira ligado e desligado, fase explícita e derivação, controle sem handoff e bloqueio produzido pela sessão; F1 confirma as três entradas de QA antes de admitir sessão. |
| I2, linha 218 | I2 mede a receita, R1 usa os controles de `check-hat` que medem PID e sessão de filho distintos, redirecionamento e recuperação de edição e arquivo novo por stash, em checkout descartável. |
| I3, linha 219 | I3 mede o aviso, R1 compara ordem no journal, subtotal preservado, custos sem número e controle com árvore suja e streams encerrados ou tratados. |
| I4, linha 220 | I4 provoca uma volta a PLAN após PR na primeira tentativa e no retry. O sensor mede ordem, chamadas e controles de `--max-phases` e PR bloqueado. A segurança operacional do texto é o achado 1. |
| I5, linha 221 | I5 aciona o prompt, R1 mede `y` e `n`, base e lateral, branch efetiva, pais e artefatos do commit. |
| I6, linha 222 | I6 controla refs locais, R1 mede stdout para conteúdo e stderr quando dois caminhos de comportamento pertencem a um único commit. |
| I7, linha 223 | I7 compara a mesma missão nos dois checkouts, R1 confirma boot bill, pasta vazia sem aviso e resumo de uma sessão, dois turnos e uma recusa com logs presentes. |

## Cobertura da leitura

A inspeção de referências encontrou a célula R1 chamando a sonda, `run_sensor` enviado a `executor.map` e `measure` consumindo o mapa de resultados. O fragmento novo de R2 é consumido pela célula R2. Nenhum símbolo novo ou órfão apareceu no delta. Regex e Gitleaks escanearam 13 arquivos e 460 linhas acrescentadas, com zero achados e zero erros.

## Achados e remédios

1. MEDIUM em `bin/sdd:11513` e `docs/failure-modes.md:1229`. O aviso pós-PR deve exigir o marcador `CHECKOUT-FREE` de `sdd checkout-owner`. A reprodução descartável registrou `CHECKOUT-OWNER` após a saída do worker, com rc 0, e `CHECKOUT-FREE` após a saída do último descendente.
2. LOW em `.claude/rules/anatomia-do-agente.md:626`. A descrição de `no_work_escalation` contradiz as portas de `handoff-blocked` que também param antes da admissão. Remover a alegação de exclusividade.

Os dois achados de CodeRabbit `6442930262` vão para R3. O Copilot `6442738944` registrou cota insuficiente sem avaliação técnica.

review-disposition review 6442738944 dd83ad8c958f6a14ca0f7583e080bf8a84ada92b d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c O registro do Copilot informa apenas cota insuficiente.

## Ações

- Correção crítica ou alta | nenhuma.
- Corrigir a orientação pós-PR e ajustar as asserções da mensagem, preservando os controles existentes.
- Remover a exclusividade indevida de `no-work`.


A reprodução de posse usou o helper instalado. `ownership-provenance.log` confirma que o helper e a implementação de `checkout-owner` são idênticos aos do head. O checkout do teste reproduz a posse após o fim do worker sem editar o checkout da missão.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | R2 reaproveita a sonda de R1 e só aceita as asserções dos sensores complementares quando eles terminam com sucesso. |
| Type Safety | A | A sonda mantém rótulos de asserção e códigos de saída em seus tipos originais e produz o vetor binário esperado. |
| Error Handling | A | O replay preservou o controle verde e rejeitou separadamente as quatro falhas dos sensores complementares. |
| Security | A | Regex e Gitleaks examinaram as 460 linhas acrescentadas e registraram zero achados. |
| Performance | A | R2 usa cinco cenários simulados e R1 reaproveita a execução de autonomia. |
| Test Coverage | A | Após corrigir a raiz das fixtures que usei na primeira tentativa, a suíte independente de 23 etapas e os dez Checks retornaram 0. |
| Documentation | B | O aviso pós-PR precisa exigir `CHECKOUT-FREE`, e a regra de `no-work` precisa retirar a alegação de exclusividade. |
| **Overall** | **B** | R2 fechou o falso verde da rodada anterior, e a orientação incorreta sobre a liberação do checkout exige correção. |

_Cost footprint: codereview 2.30.6, um agente de código e um verificador de prosa com resultado incompleto, conferência direta das fontes, replays de Check e de TEST_CMD e dois controles diferenciais isolados._

