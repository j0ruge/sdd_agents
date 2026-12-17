---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 11
status: done
sessao: 01a25834-8392-7dc3-ae72-88092b980c48
data: 2026-12-08 22:15
gate: No HEAD limpo `74fc5158ba2be924f18db024408916f117f0613f`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2697 s com 14 Checks executados e aprovados. `tests/run-all.sh` retornou 0 em 1353 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R12 `pending`. Documentation e Overall ficaram em B.
reviewed_head: 74fc5158ba2be924f18db024408916f117f0613f
---

# Review — rodada r11 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R11 fechou os quatro casos da r10 em `7f2a79eb`. O novo leitor passou a aceitar uma R3 que está no texto de uma citação aberta. O contraste com a R3 real mostra quebra também por duplicidade. R12 registra o conserto. A nota geral ficou em **B**, com platô em `Error Handling`.

## Nota da rodada

Apliquei `codereview base=07c3f32d1f0e72ca247cd9c552284243bc515333`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta contém três commits e sete caminhos. Seis caminhos entraram na análise, com as notas de execução fornecidas no boot. A QA mediu as jornadas de CLI e integração no SHA `331b09c0`. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r10](40-review-r10.md)

No HEAD limpo `74fc5158ba2be924f18db024408916f117f0613f`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2697 s com 14 Checks executados e aprovados. `tests/run-all.sh` retornou 0 em 1353 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R12 `pending`. Documentation e Overall ficaram em B. A etapa Codex campaign and planner registrou 3 casos `skipped`. [Replay](/tmp/sdd-review-r11.PH1SCrOM/checks.log) · [Tempo do replay](/tmp/sdd-review-r11.PH1SCrOM/checks.time) · [Suíte](/tmp/sdd-review-r11.PH1SCrOM/suite.log) · [Tempo da suíte](/tmp/sdd-review-r11.PH1SCrOM/suite.time)

| ID | Decisão | Motivo | Esperado | Observado | rc da célula |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R3 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R4 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R5 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R6 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R7 | `executed` | Sem declaração elegível. | `0 1 1 1` | `0 1 1 1` | 0 |
| R8 | `executed` | Sem declaração elegível. | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R9 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R10 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R11 | `executed` | Sem declaração elegível. | `0 1 1 1` | `0 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R9","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R10","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R11","head":"74fc5158ba2be924f18db024408916f117f0613f","round":11,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. As células de I1 a I3 exigem o rc e as marcas das fixtures abaixo. Cruzei as propriedades com os contrastes da QA e com a medição do piloto registrada no EXEC. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [EXEC](20-handoff-exec.md#o-que-foi-feito)

| Risco | Check | Propriedade medida |
|---|---|---|
| Viabilidade no par real | I1 | A célula exige replay sem prova de insumos e rc 0 da matriz seletiva. O piloto registrou 9 execuções em 10 Checks, com R1 e R2 executados e vereditos iguais. |
| Insumo compartilhado ou incompleto | I1 | As decisões da fixture da QA discriminam mudança de arquivo e falta de prova de insumos ou ambiente. |
| Origem perdida nas rodadas | I2 | A fixture exige que a terceira rodada aponte para a execução original e que uma lacuna force replay. |
| Divergência de Check encoberta | I2 | A fixture observa `pass` contra `different`, rc 1 dos Checks e rc 0 da suíte. |
| Integração atestada em outro SHA | I2 | O Check exige que `review-ci` e `pr-ready` verifiquem status e recibo no SHA publicado e recusem os de outro SHA. |
| Identidade do resultado integral | I3 | A asserção do runner observa reúso no mesmo SHA e fallback quando o contexto ou a prova divergem. |
| Execução independente de integração | I3 | A asserção do worker exige a própria invocação integral em `review-ci` com a prova de REVIEW disponível. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 6 | 228 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o delta no recorte autorizado. [Resultado](/tmp/sdd-review-r11.PH1SCrOM/secrets.json)

### Código, testes e documentação

| Arquivo | Evidência conferida |
|---|---|
| `tests/check-checkpoint.sh` | O contraste compara a saída de `--rows` na base e no HEAD com a renderização CommonMark com tabelas. A cobertura inclui os quatro casos de R11 e as variantes de citação com parágrafo aberto. |
| `tests/check-health.sh` | R11 exige rc 0 e três marcas ancoradas. O catálogo do EXEC registrou 25 degradações detectadas. A comparação do trecho nominal e recuado revelou a lacuna descrita em R12. |
| `20-handoff-exec.md` e `checkpoint.md` | A árvore atestada coincide com `7f2a79eb`. As saídas arquivadas sustentam os resultados da regressão e da suíte da entrega. |
| `40-review-r10.md` | O bloco consumido pelo leitor contém 13 registros idênticos aos do replay daquela rodada. |
| `TODO.md` | O delta conserva a âncora da r9 e registra a resolução em `07c3f32d`. R3 mede a contagem vigente no HEAD revisado. |

`bash -n` e `shellcheck -S warning` passaram nos dois scripts. As variáveis de classificação e as três da sonda têm atribuições e leituras no delta. A varredura de código morto ficou restrita aos símbolos introduzidos ou alterados pelo delta e encontrou zero candidatos. O verificador leu 123 unidades em quatro artefatos. O bloco de evidência da r10 voltou ao fluxo de código porque o leitor o consome. [Replay da r10](/tmp/sdd-review-r10.6AxQoXQl/checks.log) · [Sabotagens de R11](/tmp/sdd-r11.6ZlgbNE3/sabotage.tsv)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A sonda reaproveita o leitor e o comparador de célula única. Os símbolos adicionados têm consumidores. |
| Type Safety | A | A classificação usa texto e resultados booleanos no AWK. A sonda compara a célula completa e conta as marcas de aprovação separadamente. |
| Error Handling | B | Uma R3 dentro do texto de uma citação é aceita como célula. Com a R3 real presente, a falsa duplicata derruba a sonda com rc 90. |
| Security | A | O caminho `--rows` emite a célula como dado. A varredura de credenciais terminou sem ocorrências ou erros no recorte. |
| Performance | A | A classificação usa a linha já carregada e uma normalização no trecho da citação. A sonda de seleção executa zero células. |
| Test Coverage | A | O replay mediu as marcas de R11 e os contrastes confirmaram as quatro correções e o controle de parágrafo aberto. R12 especifica o caso recuado que falta. |
| Documentation | B | O handoff generaliza para citações com parágrafo aberto o resultado observado em um controle sem recuo adicional. |
| **Overall** | **B** | O commit de R11 fecha os casos da r10. A regressão de seleção mantém o critério estrito Error Handling em B. |

As oito letras coincidem com as da r10. [Notas da r10](40-review-r10.md#overall-grade)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A normalização remove o recuo após o marcador de citação. Um título, uma linha temática, `<hr>` ou outro marcador de citação dentro do parágrafo passa a encerrar o estado de continuação. O leitor emite a tabela aparente como R3. | [check-checkpoint.sh:1433](../../../tests/check-checkpoint.sh#L1433) · [check-health.sh:203](../../../tests/check-health.sh#L203) |
| 2 | LOW | O handoff atribui a citações com parágrafo aberto o resultado do controle de uma linha. A reprodução com recuo adicional mantém o parágrafo no Markdown e muda a decisão do leitor. | [EXEC:95](20-handoff-exec.md#L95) |

A reprodução mínima começa com `10. > Exemplo` e, na linha seguinte, quatro espaços, `>`, cinco espaços e `## Título`. Logo depois vêm o cabeçalho, o separador e a linha de R3 na coluna 1. Com os cinco espaços, o renderizador mantém as linhas no parágrafo citado. Com um espaço, renderiza o título e a tabela externa. Apliquei o mesmo contraste a `---`, `<hr>` e `>`. Nas linhas abaixo, `--rows` retornou rc 0 na base e no HEAD. [Roteiro](/tmp/sdd-review-r11.PH1SCrOM/rows.py) · [Matriz](/tmp/sdd-review-r11.PH1SCrOM/rows.log) · [Fixture mínima](/tmp/sdd-review-r11.PH1SCrOM/continued_then_deep_heading.md) · [HTML](/tmp/sdd-review-r11.PH1SCrOM/continued_then_deep_heading.html)

| Variante | R3 renderizadas como células | R3 em `--rows` na base | R3 em `--rows` no HEAD |
|---|---|---|---|
| Quatro casos de R11, isoladamente | 1 | 0 | 1 |
| Citação com parágrafo, sem segunda linha citada | 0 | 0 | 0 |
| Citação com parágrafo seguida de título citado, um espaço | 1 | 0 | 1 |
| Citação com parágrafo seguido de linha citada com cinco espaços, quatro variantes | 0 | 0 | 1 |
| Título recuado depois do parágrafo, com tabela real antes do exemplo | 1 | 1 | 2 |
| Título recuado depois do parágrafo, com linha em branco antes da tabela | 1 | 1 | 1 |

Com a tabela aparente sozinha, `bash tests/check-health.sh` rejeitou a entrada na base com rc 90 e passou no HEAD com rc 0, incluindo a marca de vínculo da célula de R3. Com a tabela real presente, a base passou com rc 0 e o HEAD retornou rc 90 e `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. [Saúde nas cópias](/tmp/sdd-review-r11.PH1SCrOM/complete.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R12 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); d=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` |

## O que virou incremento

- **R12** exige recusa das R3 que continuam o parágrafo, seleção exata e única na presença da tabela real e preservação dos contrastes em que a tabela externa é válida. Os controles devem variar o recuo e a presença do parágrafo anterior. O Check conserva as três marcas já exigidas em R11. Em cópia descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R12` retornou rc 0 após medir um Check. Observou `0 0 1 1 1` para o esperado `0 1 1 1 1`. [Vermelho](/tmp/sdd-review-r11.PH1SCrOM/r12-red-complete.log)
- **R11 da r10** foi entregue em `7f2a79eb`. O replay mediu `0 1 1 1`. A matriz independente confirma uma única célula para cada um dos quatro casos da r10, zero para a citação com parágrafo e uma quando ela acompanha a tabela real. [Matriz](/tmp/sdd-review-r11.PH1SCrOM/rows.log)

```text
| R12 | Preservar a continuação de parágrafos citados com recuo adicional e manter a seleção única de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); d=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | pending | — |
```

## O que foi refutado

- O caso de título citado com recuo normal continua válido mesmo quando há um parágrafo anterior. O controle com um espaço depois de `>` produz um título em HTML e uma célula R3. O leitor do HEAD emite a mesma célula. [Controle](/tmp/sdd-review-r11.PH1SCrOM/continued_then_heading.html) · [Matriz](/tmp/sdd-review-r11.PH1SCrOM/rows.log)
- Os marcadores e registros legíveis por máquina que o verificador destacou na r10 foram conferidos como dados. O conteúdo dos 13 registros coincide com o replay arquivado. [Relatório](40-review-r10.md#nota-da-rodada) · [Replay](/tmp/sdd-review-r10.6AxQoXQl/checks.log)

## Achados fora de escopo

- O achado 2 recebeu um item no backlog para restringir a descrição do EXEC ao controle de citação efetivamente exercitado. [Backlog](../../../TODO.md#comentário-e-registro)
- A omissão da R3 externa após uma cerca citada fechada ou após `<div></div>` ocorre na base e no HEAD. O HTML contém uma célula em cada caso e ambos os leitores emitem zero. Registrei essa omissão anterior a R11 no backlog. [Backlog](../../../TODO.md#contrato-e-configuração) · [Matriz](/tmp/sdd-review-r11.PH1SCrOM/rows.log)

## Pendências / Decisions for a Human

O platô em `Error Handling` pede decisão do responsável pela missão antes de retomar EXEC com R12.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

- R12 registra o contraste de seleção quebrado pelo recuo.
- O backlog registra a afirmação de prosa e a omissão anterior ao delta.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

O verificador informou zero cortes.

_Custo da revisão. `codereview` 2.30.1 na cópia indicada e 2.30.3 no registro de instalação. Um agente de contrato e um verificador em `gpt-6.1-terra`, com 10 e 12 chamadas declaradas. Varredura de símbolos em linha._
