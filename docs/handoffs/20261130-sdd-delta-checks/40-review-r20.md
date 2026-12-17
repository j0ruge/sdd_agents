---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 20
status: done
sessao: 01a25d44-fd30-7590-8057-1c283f37a91d
data: 2026-12-09 21:40
gate: No HEAD limpo `9a75e625e13920df10eb0c6dc10c74bac9e1305a`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 em 2039 s com 8 de 8 Checks verdes. `tests/run-all.sh` retornou 0 em 1274 s nas 21 etapas e encerrou com `suite green`. O adaptador Codex marcou 3 cenários nativos como `skipped`. Error Handling e Test Coverage passaram de B para A. Documentation caiu de A para B, dentro do mínimo aceito. Overall permaneceu em B.
reviewed_head: 9a75e625e13920df10eb0c6dc10c74bac9e1305a
---

# Review — rodada r20 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R19 fechou os dois achados reproduzidos da r19. R20 passou a testar o validador de R3 com arquivos de dados e retirou a interface interna que lia o checkpoint para a sonda de saúde.
O replay ativo e a suíte integral ficaram verdes. **Error Handling** e **Test Coverage** subiram de **B** para **A**. Dois registros entraram no backlog. A rodada terminou sem incremento pendente.

## Nota da rodada

No HEAD `9a75e625e13920df10eb0c6dc10c74bac9e1305a`, com a árvore limpa, rodei `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md`. Usei o replay integral explicitamente. O resultado foi rc 0 em 2039 s. O esperado e o observado coincidiram nos oito Checks concluídos.

| Check | Decisão | Esperado | Observado | rc |
|---|---|---|---|---|
| I1 | executed | `0 1` | `0 1` | 0 |
| I2 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | executed | `0 1 1` | `0 1 1` | 0 |
| R2 | executed | `0 1 1` | `0 1 1` | 0 |
| R3 | executed | `ok findings baseline matches the open count` | `ok findings baseline matches the open count` | 0 |
| R4 | executed | `0 1 1` | `0 1 1` | 0 |
| R20 | executed | `0 1` | `0 1` | 0 |

`tests/run-all.sh` teve execução própria no mesmo HEAD e terminou com `suite green`, rc 0, em 1274 s. Foram 21 etapas. O adaptador Codex registrou 3 casos nativos `skipped`. [Replay](/tmp/sdd-r20-review.WDIwkI/checks.log) · [Suíte](/tmp/sdd-r20-review.WDIwkI/suite.log)

### Escopo

`/codereview:codereview base=b8a81e2df0e7d7f4e3cbcc5964989651cd1bf4a6`. `bin/sdd review-base 20261130-sdd-delta-checks` devolveu essa mesma base. O delta autorizado abrangeu quatro scripts Bash e quatro documentos. O verificador conferiu 123 de 123 unidades de prosa, com zero cortes. As notas append-only ficaram fora das leituras do delta, inclusive da seleção de unidades e do pré-scan. [Escopo de prosa](/tmp/sdd-r20-review.WDIwkI/prose.json)

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0. As células I1–I3 conservam as marcas que a QA percorreu. A linha 81 também exige a prova pareada histórica registrada no piloto conforme o plano.

| Plano | Check | Propriedade medida |
|---|---|---|
| 81 | I1 | A marca do selftest mede o seletor e o replay por falta de prova. O piloto exigido no plano mediu 10 execuções no integral e 9 no seletivo, com R1 e R2 executados e vereditos iguais. |
| 82 | I1 | A mesma marca cobre reexecução quando o insumo mudou ou sua identidade ficou sem prova. A QA observou ambos os casos. |
| 83 | I2 | A fixture exige preservar o HEAD original em três rodadas e voltar a executar quando faltar uma passagem. |
| 84 | I2 | O cenário de divergência registra `pass`, `different` e rc agregado 1 dos Checks, além da execução da suíte com rc 0. |
| 85 | I2 | A fixture do worker exige status e recibo no SHA publicado e recusa as provas no SHA revisado quando ele difere. |
| 86 | I3 | O contador exige uma execução integral com prova válida e duas com prova ausente ou divergente em SHA, árvore, modo, comando, ferramenta ou log. |
| 87 | I3 | A fixture do worker conta uma execução própria de `review-ci` no SHA publicado mesmo com prova reaproveitável na REVIEW. |

[Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [Piloto I1](record-I1.md)

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 8 | 263 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o diff autorizado. A opção nova lê os arquivos como dados e passa a contagem ao AWK. [Saída JSON](/tmp/sdd-r20-review.WDIwkI/secrets.json)

### Qualidade e cobertura

| Script | Evidência do delta |
|---|---|
| `tests/check-checkpoint.sh` | A opção interna foi retirada. O caminho normal de `--check` produziu a mesma saída e o mesmo rc da base nas seis fixtures históricas. A suíte e o replay exercitaram o caminho ativo. |
| `tests/check-todo.sh` | A opção nova foi exercitada pelo Check real de R3 e em oito medições isoladas, incluindo caminho ausente e entradas divergentes. |
| `tests/check-health.sh` | R4 exige as duas marcas de controles negativos e positivos. R20 exige rc 0 mais uma marca emitida após esses controles. |
| `tests/check-mutation.sh` | O catálogo deixou de copiar o checkpoint da missão. Seus testes de âncoras passaram na suíte. A sonda de saúde passou em uma cópia sem os handoffs. O controle opcional do catálogo reproduziu a falta de três guias já registrada. |

`bash -n` e `shellcheck -S warning` passaram para os quatro scripts. [Matriz histórica](/tmp/sdd-r20-review.WDIwkI/r19-matrix.tsv) · [Matriz do replay](/tmp/sdd-r20-review.WDIwkI/replay-matrix.tsv) · [Saúde isolada](/tmp/sdd-r20-review.WDIwkI/health-alvo.log)

### Sincronização da documentação

O handoff de EXEC introduziu a retomada por R20 e manteve uma instrução de boot que exige R19 e quatro marcas removidas. A tabela de artefatos também descreve o checkpoint ativo de antes da migração. As duas passagens têm o mesmo destino no backlog.

### Código sem uso

A varredura verificou os novos parâmetros, a função do validador e as assinaturas alteradas. Zero símbolos órfãos no delta. A busca pela opção antiga `--rows` encontrou referências históricas nos handoffs e nenhum chamador executável. [Validador](../../../tests/check-todo.sh#L3117) · [Sonda](../../../tests/check-health.sh#L176)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A sonda usa a mesma entrada de CLI que o replay e o caminho normal do parser manteve os vereditos da base. |
| Type Safety | A | O contador exige dígitos, a CLI valida os argumentos e a comparação do AWK devolve um veredito escalar. |
| Error Handling | A | O replay recusou contagem obsoleta, entradas duplicadas e conflitantes e baseline ausente. Os dois arquivos ausentes produziram rc e diagnóstico próprios na CLI. |
| Security | A | O pré-scan registrou zero ocorrências e zero erros. O novo fluxo passa caminhos entre aspas e lê o baseline como dados. |
| Performance | A | A sonda substitui a leitura do checkpoint por fixtures pequenas e compara o baseline em uma passagem AWK. |
| Test Coverage | A | Os oito Checks ativos passaram e a matriz isolada confirmou o contraste de R3 com o comando do checkpoint e os controles de R4 e R20. |
| Documentation | B | O boot de EXEC manda medir R19 com marcas retiradas, e o índice do handoff ainda descreve a tabela anterior. |
| **Overall** | **B** | Os critérios com sensor chegaram a A após as entregas de R19 e R20. A correção de prosa ficou registrada no backlog. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O boot solicita a linha R19 e quatro marcas retiradas. A descrição do checkpoint também diz que R1–R19 estão na tabela, que hoje contém R1–R4 e R20. | [20-handoff-exec.md:174](20-handoff-exec.md#L174) · [20-handoff-exec.md:165](20-handoff-exec.md#L165) |
| 2 | MEDIUM | Se a célula de R3 for redirecionada a outro baseline válido, a sonda de saúde permanece verde. O controle do comando isolado cobre os dados, e o vínculo com o alvo do checkpoint depende da inspeção da célula. | [check-health.sh:179](../../../tests/check-health.sh#L179) |

**Achado 1.** A linha R20 é a única da tabela ativa que referencia `review Check validates findings baseline from fixture files`. R19 está ausente da tabela e as quatro marcas exigidas no boot estão ausentes da saída de saúde. [Checkpoint](checkpoint.md) · [Suíte](/tmp/sdd-r20-review.WDIwkI/suite.log)

**Achado 2.** Em cópia isolada, baixei a contagem do baseline ativo em um. O Check R3 original recusou o arquivo com rc 1. A mesma célula com o caminho trocado para um segundo baseline correto passou. A execução integral de `bash tests/check-health.sh` na cópia passou e imprimiu as três marcas de R4/R20. No HEAD revisado, a célula aponta para o baseline ativo e o erro de contagem foi detectado. A lacuna é de verificação do vínculo em caso de edição futura, conforme a passada 6.11 da skill. Uma proteção geral para esse vínculo exige definir um contrato por Check. [Alvo ativo](/tmp/sdd-r20-review.WDIwkI/check-alvo-real.log) · [Alvo trocado](/tmp/sdd-r20-review.WDIwkI/replay-kit-outro-alvo.log) · [Saúde isolada](/tmp/sdd-r20-review.WDIwkI/health-alvo.log)

## Incrementos de conserto (R<n>)

Nenhum incremento novo. O achado 1 é de documentação. O achado 2 fica no backlog como cobertura geral de deriva de alvo.

## O que virou incremento

- **R19**, entregue em `b4d542c9c04db3dacb8c48d4c34b3ca916bf82a1`. Reproduzi os dois achados da r19 com `--rows` na base e no commit de entrega. A definição válida com rótulo ou título escapado passou de zero para uma R3. O destino inválido passou de uma R3 para zero. As duas variações de delimitador de tabela em citação passaram de zero para uma R3 externa. O controle positivo permaneceu em uma. [Reprodução](/tmp/sdd-r20-review.WDIwkI/r19-matrix.py) · [Resultado](/tmp/sdd-r20-review.WDIwkI/r19-matrix.tsv)
- **R20**, entregue em `fd03d2d50689b344316945f84e35bc41899ac510`. Em HEAD, `--findings-baseline` mede R3 diretamente. O replay isolado aceitou contagem correta e comentário ao final e recusou entradas obsoletas, duplicadas, conflitantes e ausentes. Com ausência de arquivo, a CLI retornou 2 para o baseline e 93 para o arquivo de achados. R4 e R20 mediram `0 1 1` e `0 1` no replay integral. [Reprodução](/tmp/sdd-r20-review.WDIwkI/replay-matrix.sh) · [Resultado](/tmp/sdd-r20-review.WDIwkI/replay-matrix.tsv)

## O que foi refutado

- A suspeita sobre o leitor do replay se restringiu à opção interna `--rows` e aos seus chamadores. `--check` na base e no HEAD produziu o mesmo rc e a mesma saída nas seis fixtures da r19, e o replay em HEAD executou oito Checks. [Matriz histórica](/tmp/sdd-r20-review.WDIwkI/r19-matrix.tsv) · [Replay](/tmp/sdd-r20-review.WDIwkI/checks.log)
- A matriz do Check de R3 derrubou a hipótese de aceite de baselines duplicados ou contagens antigas. Cada controle retornou rc agregado 1 com rc 1 da célula e ausência de stdout de sucesso. [Resultado](/tmp/sdd-r20-review.WDIwkI/replay-matrix.tsv)
- A matriz no commit de R19 confirmou as duas correções históricas usando os dados de Markdown e a opção antiga. [Resultado](/tmp/sdd-r20-review.WDIwkI/r19-matrix.tsv)

## Achados fora de escopo

- O boot e o índice divergentes entraram em «Comentário e registro» como um único achado. [Backlog](../../../TODO.md#comentário-e-registro)
- A detecção de deriva do alvo de um Check entrou em «Sensores que faltam». O replay atual de R3 apontou para o arquivo correto. [Backlog](../../../TODO.md#sensores-que-faltam)

- `bash tests/check-mutation.sh --only PLAN_empty_approval check-hat.sh` reproduziu rc 1 e `HARNESS-BROKEN` no controle em HEAD. O script da base com o checkpoint antigo reproduziu o mesmo veredito. Em cópia isolada, o diagnóstico nomeou os três guias ausentes e a sonda de saúde passou depois de incluí-los, ainda sem o checkpoint da missão. O item «A cópia do catálogo deixa o controle do check-hat sem os guias que ele lê» já tem uma recorrência desta missão. [Backlog](../../../TODO.md#sensores-que-faltam) · [Controle em HEAD](/tmp/sdd-r20-review.WDIwkI/catalogue-hat.log) · [Controle da base](/tmp/sdd-r20-review.WDIwkI/catalogue-hat-base.log) · [Diagnóstico isolado](/tmp/sdd-r20-review.WDIwkI/hat-isolado.log)

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

Atualizar a instrução de retomada e a tabela de artefatos no mesmo ajuste de prosa. Tratar o vínculo dos Checks com seus alvos como questão geral do backlog.

**Prosa de forma**

Nenhuma.

_Custo da revisão. Skill codereview 2.30.3 instalada, com contrato 2.30.1 idêntico salvo a linha de versão. Dois revisores de código, um verificador de prosa e um agente de varredura, todos gpt-6.1-terra. Os quatro resultados retornaram completos. O verificador leu 123 unidades em 16 chamadas._
