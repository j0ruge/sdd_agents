---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 12
status: done
sessao: 01a258a2-1105-78a1-a525-e805ea5df2ff
data: 2026-12-09 00:12
gate: No HEAD limpo `a5ed80fa59ddda048df078a4c036515ad4881077`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2565 s. Executou e aprovou 15 Checks. `tests/run-all.sh` retornou 0 em 1351 s nas 21 etapas, com `suite green`. As letras repetem as da r11. Platô em Error Handling (B), com R13 pending.
reviewed_head: a5ed80fa59ddda048df078a4c036515ad4881077
---

# Review — rodada r12 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R12 resolveu o caso da r11 em `18bf7a72`. O leitor passou a descartar uma R3 externa quando uma cerca citada ou um item de lista citado antecede uma linha recuada. A sonda de saúde retornou rc 90 nos dois casos. R13 registra a regressão. A nota geral e Error Handling permaneceram em **B**.

## Nota da rodada

Apliquei `codereview base=74fc5158ba2be924f18db024408916f117f0613f`. O comando `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta tem três commits e oito caminhos. A análise abrangeu sete caminhos e usou o extrato fornecido para as notas. A QA registrou as jornadas do runner e da integração no SHA `331b09c0`. [REVIEW r11](40-review-r11.md) · [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md)

No HEAD limpo `a5ed80fa59ddda048df078a4c036515ad4881077`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2565 s. Executou e aprovou 15 Checks. `tests/run-all.sh` retornou 0 em 1351 s nas 21 etapas, com `suite green`. As letras repetem as da r11. Platô em Error Handling (B), com R13 pending. Rodei o replay e a suíte em paralelo no mesmo HEAD. A etapa Codex campaign and planner registrou 3 casos `skipped`. [Replay](/tmp/sdd-review-r12.PqV4ZuTv/checks.log) · [Suíte](/tmp/sdd-review-r12-suite.hwrsA6CN/suite.log)

| ID | Decisão | Motivo | Esperado | Observado | rc da célula |
|---|---|---|---|---|---|
| I1 | executed | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | executed | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | executed | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R3 | executed | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R4 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R5 | executed | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R6 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R7 | executed | Sem declaração elegível. | `0 1 1 1` | `0 1 1 1` | 0 |
| R8 | executed | Sem declaração elegível. | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R9 | executed | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R10 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R11 | executed | Sem declaração elegível. | `0 1 1 1` | `0 1 1 1` | 0 |
| R12 | executed | Sem declaração elegível. | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R9","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R10","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R11","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R12","head":"a5ed80fa59ddda048df078a4c036515ad4881077","round":12,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0 no SHA revisado. Cruzei os sete vínculos exigidos por `risk_links: v1` com as marcas das células, os contrastes medidos pela QA e os registros dos pilotos. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [I1](record-I1.md) · [I3](record-I3.md)

| Risco | Check | Propriedade medida |
|---|---|---|
| Fechamento de insumos no par real | I1 | O replay da matriz exige execução na falta de declaração válida. No piloto, I2 foi reaproveitado, R1 e R2 rodaram e ambos os modos deram o mesmo veredito com 10 e 9 execuções. |
| Insumo transitivo ou compartilhado | I1 | A fixture reexecuta I2 e I3 por mudança no insumo compartilhado e I6 por prova de insumos ou ambiente insuficiente. |
| Perda da origem nas rodadas | I2 | A terceira rodada preserva a origem de I1 na primeira. A lacuna intermediária obriga I1 a rodar. |
| Divergência encoberta ou suíte evitada | I2 | A fixture registra `pass` contra `different`, rc 1 dos Checks e rc 0 da suíte. |
| Prova de integração do SHA errado | I2 | `pr-ready` recusa status ou recibo do SHA revisado quando o HEAD publicado é outro. |
| Resultado da suíte atribuído a outro contexto | I3 | A fixture conta uma chamada com prova válida. As variantes de modo, comando, árvore, ferramenta e prova exigem fallback, e um HEAD divergente força medição nesse SHA. |
| Supressão da suíte de integração | I3 | A QA observou uma invocação integral independente de `review-ci` no SHA publicado, com prova de REVIEW disponível. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 283 | 0 | 0 | PASS |

Regex e Gitleaks examinaram as linhas adicionadas no recorte autorizado. [Varredura](/tmp/sdd-review-r12.PqV4ZuTv/secrets.json)

### Código, testes e documentação

| Arquivo | Evidência conferida |
|---|---|
| `tests/check-checkpoint.sh` | Comparação de `--rows` na base e no HEAD com CommonMark renderizado por `markdown-it-py` 3.0.0 com tabelas habilitadas. O caminho lido pela saúde não executa a célula. |
| `tests/check-health.sh` | A R12 preserva a validação de célula única. A sonda reproduziu a seleção e a falha em cópias com o checkpoint da missão. |
| `tests/health-baseline.txt` e `TODO.md` | No HEAD revisado, 74 achados e 74 âncoras válidas. O Check de R3 mediu `0 1`. |
| `checkpoint.md` | Estrutura e vínculos aprovados. R12 mede o rc da saúde e quatro marcas de sucesso ancoradas. |
| `20-handoff-exec.md` e `40-review-r11.md` | A evidência de R12 confere no caso da r11. A garantia geral do TL;DR do EXEC falha nos dois contrastes abaixo. Os 14 registros legíveis por máquina da r11 conferem com o replay arquivado. |

`bash -n` e `shellcheck -S warning` passaram nos dois scripts. A varredura de código morto encontrou leitores para `quote_depth`, `indented_quote`, `example_quote_depth` e as variáveis da nova matriz. A revisão de prosa cobriu 17 unidades de `TODO.md` e do EXEC. As células, o baseline e o bloco de evidências da r11 foram conferidos no fluxo de código.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A sonda reaproveita a comparação de célula única e o leitor usa a função existente de colunas. |
| Type Safety | A | O AWK compara profundidade e recuo como números e a sonda compara a célula completa como texto. |
| Error Handling | B | O estado de continuação atravessa o fim de blocos citados. A saúde perde a R3 externa e retorna rc 90. |
| Security | A | A seleção usa a célula como dado. Regex e Gitleaks não encontraram credenciais no recorte. |
| Performance | A | A classificação usa a linha já carregada e percorre os marcadores da própria citação sem novas chamadas de processo no leitor. |
| Test Coverage | A | A R12 mede quatro marcas de regressão e o rc. A reprodução confirma os contrastes da r11 e localiza a fronteira que falta em R13. |
| Documentation | B | O TL;DR do EXEC estende a seleção de R3 externa além dos controles medidos. |
| **Overall** | **B** | R12 resolveu o achado funcional da r11. A regressão introduzida na seleção de uma tabela válida mantém Error Handling em B. |

A tabela repete as oito letras da [r11](40-review-r11.md#overall-grade).

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O leitor mantém o estado de parágrafo quando a linha pertence a uma cerca citada ou converte o parágrafo de um item citado em título Setext. Essa classificação omite a tabela externa e a sonda falha por falta de R3. | [check-checkpoint.sh:1446](../../../tests/check-checkpoint.sh#L1446) |
| 2 | LOW | O TL;DR do EXEC promete seleção única de R3 sempre que a tabela externa for válida. Os dois casos reproduzidos rendem uma tabela válida e zero células no leitor da entrega. | [EXEC:18](20-handoff-exec.md#L18) |

No primeiro caso, abra um item com `10. >` seguido de uma cerca de três crases. Na linha seguinte, escreva quatro espaços, `>`, cinco espaços e `---`. Em seguida, escreva o cabeçalho, o separador e R3 na coluna 1. A cerca termina ao sair da citação e do item. No segundo caso, abra com `10. > - Item` e use as mesmas linhas seguintes. O renderizador mostra `Item` como título Setext dentro do item citado. Ambos os casos renderizam uma tabela externa com R3. [Fixture da cerca](/tmp/sdd-review-r12.PqV4ZuTv/cerca-citada.md) · [HTML da cerca](/tmp/sdd-review-r12.PqV4ZuTv/cerca-citada.html) · [Fixture da lista](/tmp/sdd-review-r12.PqV4ZuTv/item-citado.md) · [HTML da lista](/tmp/sdd-review-r12.PqV4ZuTv/item-citado.html)

| Caso | R3 em HTML | R3 em `--rows` na base | R3 em `--rows` no HEAD |
|---|---|---|---|
| Cerca citada com linha de hífens após cinco espaços | 1 | 1 | 0 |
| Item citado com sublinhado Setext após cinco espaços | 1 | 1 | 0 |
| Cerca citada com quatro espaços depois de `>` | 1 | 1 | 1 |
| Cinco espaços e linha em branco antes da tabela externa | 1 | 1 | 1 |

Em todos os casos da tabela, `bash tests/check-checkpoint.sh --rows -` devolveu rc 0. Toda R3 emitida continha a célula exata. Ao mover a R3 original do checkpoint para cada posição acima que reproduz a regressão, `bash tests/check-health.sh` passou na base e saiu com rc 90 no HEAD, com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. [Matriz](/tmp/sdd-review-r12.PqV4ZuTv/reproduce.tsv) · [Sonda nos dois SHAs](/tmp/sdd-review-r12.PqV4ZuTv/health.tsv)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R13 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- **R13** exige a célula única e exata após a cerca citada e o item citado. O teste deve preservar o contraste com parágrafo aberto e a marca de R12. Em cópia descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R13` retornou 0 após medir um Check. Observou `0 0 1` para o esperado `0 1 1`. [Vermelho](/tmp/sdd-review-r12.PqV4ZuTv/r13-red.log)
- **R12 da r11** foi entregue em `18bf7a72`. O replay observou `0 1 1 1 1`. A reprodução independente encontrou zero células para a citação recuada isolada e uma com a tabela real presente. A base retornou uma e duas, respectivamente. A R3 externa com recuo normal ou com uma linha em branco continuou legível. [Matriz](/tmp/sdd-review-r12.PqV4ZuTv/reproduce.tsv)

```text
| R13 | Preservar a tabela externa de R3 após cerca e item de lista citados com conteúdo recuado | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- A ausência do diagnóstico no resumo da sonda levou o verificador a apontar falta de comprovação. A saída integral da mesma sonda contém o diagnóstico de R3 única para o exemplo isolado, e o resumo registra o rc 90. A afirmação da execução confere. [Saída integral](/tmp/sdd-r12.Rq428xky/sonda-sem-real.log) · [Resumo](/tmp/sdd-r12.Rq428xky/sonda-resumo.log)
- A suspeita de perda da tabela após qualquer linha de hífens citada foi refutada pelos controles de quatro espaços e de linha em branco. Os dois leitores emitiram a célula exata em ambos. [Matriz](/tmp/sdd-review-r12.PqV4ZuTv/reproduce.tsv)

## Achados fora de escopo

- O achado 2 foi registrado em `TODO.md` para restringir o TL;DR do EXEC aos casos medidos. O baseline acompanha a nova contagem de 75 achados. [Backlog](../../../TODO.md#comentário-e-registro)
- A cerca citada fechada sem a linha recuada já é um caso aberto. A renderização contém R3, e os dois leitores emitem zero. A generalização no relato da r11 também já consta no backlog. A origem dos dois registros é esta missão. [Backlog](../../../TODO.md#contrato-e-configuração) · [Matriz](/tmp/sdd-review-r12.PqV4ZuTv/reproduce.tsv)

## Pendências / Decisions for a Human

O platô em Error Handling (B) requer decisão do responsável pela missão sobre a retomada de EXEC com R13.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

- R13 registra a seleção quebrada após a cerca e o item citados.
- O backlog registra a abrangência do TL;DR do EXEC.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

O verificador registrou zero cortes. O relato anterior sobre o controle de parágrafo consta no backlog.

_Custo da revisão. Skill `codereview` 2.30.3 do registro de instalação, com texto idêntico à cópia 2.30.1 exceto pela versão. Análise de código e varredura de símbolos em linha. Um verificador `gpt-6.1-terra`, com 17 unidades lidas e 29 chamadas declaradas._
