---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 18
status: done
sessao: 01a25b05-e132-78c0-933c-43908759cbf8
data: 2026-12-09 11:26
gate: No HEAD limpo `d2f6b769244d602ec108d0ed4a4e986a28bfe0f8`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 20 Checks aprovados em 2926 s. `tests/run-all.sh` executou 21 etapas em 1341 s e retornou 1 pela sonda de identidade do worker, fora do delta. Platô em Error Handling e Test Coverage, ambos B. R18 está pending para EXEC.
reviewed_head: d2f6b769244d602ec108d0ed4a4e986a28bfe0f8
---

# Review — rodada r18 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

A entrega de R17 fechou os dois achados da r17. A classificação após o separador omite tabelas legítimas e ainda admite cópias de R3 em parágrafos iniciados por autolink ou HTML inline. Os dois achados viraram R18. Error Handling e Test Coverage ficaram em **B**. Uma falha fora do delta deixou a suíte vermelha e foi registrada no backlog.

## Nota da rodada

Apliquei `/codereview:codereview base=c5a2966ad524b08c7cf865ac30e55afe2a3617b3` à branch `feat/sdd-delta-checks` no HEAD limpo `d2f6b769244d602ec108d0ed4a4e986a28bfe0f8`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta tem três commits, sete caminhos, 285 adições e 15 remoções. O recorte inspecionado tem seis caminhos, com 232 adições e 15 remoções. As notas de execução vieram do extrato do boot. [QA](30-handoff-qa.md) · [EXEC](20-handoff-exec.md#verificação-após-r17) · [REVIEW r17](40-review-r17.md#achados-da-rodada)

No HEAD revisado, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 20 Checks aprovados em 2926 s. `tests/run-all.sh` executou 21 etapas em 1341 s, retornou 1 e terminou com `1 suite(s) failed`. Os dois comandos rodaram em paralelo. A suíte registrou 3 cenários opcionais como `skipped`. [Replay](/tmp/sdd-r18-checks.ixxKgx/green.log) · [Suíte](/tmp/sdd-r18-review.75R15U/suite.log)

| ID | Decisão | Esperado | Observado | rc da célula |
|---|---|---|---|---|
| I1 | executed | `0 1` | `0 1` | 0 |
| I2 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | executed | `0 1 1` | `0 1 1` | 0 |
| R2 | executed | `0 1 1` | `0 1 1` | 0 |
| R3 | executed | `0 1` | `0 1` | 0 |
| R4 | executed | `0 1 1` | `0 1 1` | 0 |
| R5 | executed | `0 1` | `0 1` | 0 |
| R6 | executed | `0 1 1` | `0 1 1` | 0 |
| R7 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R8 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R9 | executed | `0 1` | `0 1` | 0 |
| R10 | executed | `0 1 1` | `0 1 1` | 0 |
| R11 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R12 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R13 | executed | `0 1 1` | `0 1 1` | 0 |
| R14 | executed | `0 1 1` | `0 1 1` | 0 |
| R15 | executed | `0 1 1` | `0 1 1` | 0 |
| R16 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R17 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

### Vínculos de risco

No HEAD revisado, `bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0. As marcas nas células são acompanhadas pelas medições abaixo.

| Risco do plano | Check | Asserção e evidência |
|---|---|---|
| Nenhum insumo histórico elegível | I1 | A matriz exige reexecução sob prova inválida. No par histórico o controle executou 10 Checks e o seletivo, 9, com R1 e R2 executados e vereditos iguais. |
| Insumo transitivo omitido ou arquivo compartilhado alterado | I1 | As fixtures observam a execução quando a prova de insumos ou contexto falha e quando muda o arquivo de que o Check depende. |
| Reúsos sucessivos perdem a execução original | I2 | A fixture chega à origem na terceira rodada e executa I1 quando falta uma passagem. |
| Divergência de Check encobre o diagnóstico ou a suíte | I2 | O cenário registra `pass`, `different` e rc agregado 1 para os Checks, com a suíte executada e rc 0. |
| Prova de outro SHA aceita na integração | I2 | O worker recusa status ou recibo de outro SHA e aceita o controle com ambos no SHA publicado. |
| Suíte atribuída a SHA, comando ou contexto diferente | I3 | A fixture conta uma chamada com prova válida e duas com prova ausente ou divergente. Os controles variam origem, comando, SHA, árvore e ferramentas. |
| Reúso elimina a suíte independente de integração | I3 | O cenário com reúso conta uma execução integral de `review-ci` no SHA publicado. |

[Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 6 | 232 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o recorte autorizado. [Saída JSON](/tmp/sdd-r18-review.75R15U/secrets.json)

### Qualidade e cobertura

| Script | Evidência do delta |
|---|---|
| `tests/check-checkpoint.sh` | O estado novo se restringe à linha após o separador. As fixtures usam o leitor real e comparam as células emitidas com o Markdown renderizado. |
| `tests/check-health.sh` | `pipefail` conserva o erro do leitor e o AWK exige a cardinalidade pedida. As quatro marcas de R17 passam nas fixtures da entrega e os dois controles de sabotagem derrubam as marcas esperadas. |

`bash -n` e `shellcheck -S warning` retornaram 0 para os dois scripts no HEAD revisado. O leitor trata o Markdown como dado, e as sondas passam a célula como texto. O ramo novo faz comparações na linha atual e acrescenta um número fixo de fixtures à saúde. O tempo do replay e da suíte consta acima.

### Sincronização da documentação

O verificador leu 117 de 117 unidades em quatro documentos. Conferi as três observações sobre evidência histórica no item «O que foi refutado». O handoff do EXEC registra as fixtures e o limite de uma linha. `bash tests/check-todo.sh --anchors TODO.md` mediu 77 âncoras válidas no HEAD revisado, igual ao `todo-findings 77` do baseline. Uma busca auxiliar do verificador percorreu outras missões no mesmo checkout e cópias temporárias. Descartei esse retorno e usei as fontes indicadas nesta rodada. [Escopo das unidades](/tmp/sdd-r18-review.75R15U/prose.json) · [Backlog](../../../TODO.md) · [Baseline](../../../tests/health-baseline.txt)

### Código sem uso

A varredura em linha confirmou a escrita e a leitura de `example_quote_break` e `REVIEW_R3_PARAGRAPH_FAILURE`. A mudança em `review_r3_cell` conserva a contagem padrão de uma linha para os chamadores existentes. Nenhuma função ou dependência ficou órfã no delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A sonda compartilha a extração de R3, e as novas variáveis foram rastreadas até seus usos. |
| Type Safety | A | O leitor compara colunas e quantidade como números e preserva a célula completa como texto. |
| Error Handling | B | A saúde acusa ausência ou duplicidade com rc 90 em entradas válidas e aceita a cópia isolada do autolink. |
| Security | A | Regex e Gitleaks registraram zero ocorrências e zero erros, e os novos controles leem Markdown e células como dados. |
| Performance | A | O ramo examina a linha atual e as novas sondas usam um conjunto fixo de entradas pequenas. |
| Test Coverage | B | A regressão no ramo após o separador e a cópia no autolink escapam das quatro marcas verdes de R17. |
| Documentation | A | Os 117 trechos do delta foram verificados e as afirmações questionadas foram confirmadas pelas fontes. |
| **Overall** | **B** | R17 fechou seus dois casos e a fronteira entre bloco e parágrafo ainda exige R18. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Após o separador no item citado, uma definição de referência, um item numerado vazio, um título em uma citação interna ou uma tabela interna fazem o leitor omitir a tabela externa legítima de R3. | [check-checkpoint.sh:1449](../../../tests/check-checkpoint.sh#L1449) |
| 2 | MEDIUM | Após o mesmo separador, um parágrafo iniciado por autolink ou HTML inline faz o leitor contar R3 dentro do parágrafo. | [check-checkpoint.sh:1451](../../../tests/check-checkpoint.sh#L1451) |
| 3 | MEDIUM | A sonda de confirmação do worker falhou na suíte integral e passou na repetição isolada. O achado está fora do delta. | [check-worker.sh:4110](../../../tests/check-worker.sh#L4110) |

Para reproduzir, comece pelo prefixo abaixo e acrescente na coluna 1 o cabeçalho, o delimitador e a linha de R3 do checkpoint. No segundo caso, acrescente também uma linha em branco e uma tabela legítima para verificar a seleção única.

```markdown
10. > 1.   A
    >      ***
    >      [ref]: /exemplo
```

O Markdown-it-py 3.0.0 com a regra de tabelas encerra o bloco e renderiza uma tabela externa após a definição. Substituir a terceira linha por `    >      <https://example.com>` ou `    >      <em>Texto</em>` mantém a cópia no parágrafo. O ramo novo ativa a continuação de parágrafo para a definição e desativa toda linha que começa com `<`, forma compartilhada pelos blocos HTML e pelo texto inline. [Fixture da definição](/tmp/sdd-r18-review.75R15U/reference-definition.md) · [Renderização](/tmp/sdd-r18-review.75R15U/reference-definition.html) · [Renderização do autolink](/tmp/sdd-r18-review.75R15U/autolink-with-real.html)

| Terceira linha dentro do item | R3 em tabelas renderizadas | Células R3 na base | Células R3 no HEAD |
|---|---|---|---|
| Definição de referência, marcador `2.` vazio ou citação com título | 1 | 1 | 0 |
| Cabeçalho de uma tabela interna com delimitador na próxima linha | 1 | 1 | 0 |
| Autolink ou `<em>Texto</em>`, exemplo isolado | 0 | 1 | 1 |
| Mesmo exemplo com tabela legítima após uma linha em branco | 1 | 2 | 2 |
| Controles com bloco `<div></div>`, título ou cerca | 1 | 1 | 1 |

`bash tests/check-checkpoint.sh --rows <fixture>` retornou 0 em todos os casos. Na cópia descartável, o recorte das asserções de R3 da saúde retornou 90 com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint` quando recebeu a definição seguida da tabela legítima. O mesmo diagnóstico apareceu com a cópia no autolink e a tabela legítima juntas. Com somente a cópia no autolink, o recorte retornou 0 e emitiu as quatro marcas verdes de R17. [Script de reprodução](/tmp/sdd-r18-review.75R15U/repro.py) · [Matriz](/tmp/sdd-r18-review.75R15U/repro.tsv) · [Tabela omitida](/tmp/sdd-r18-review.75R15U/reference-definition-health.log) · [Cópia aceita](/tmp/sdd-r18-review.75R15U/autolink-health.log) · [Duplicidade](/tmp/sdd-r18-review.75R15U/autolink-with-real-health.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R18 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); c=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); d=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` |

## O que virou incremento

- **R17 da r17**, entregue em `1a15a25f0b5619c284ac26915a1cf5013f878d0a`. Com texto imediatamente após o separador, a cópia isolada passou de uma célula para zero. Com a cópia e a tabela legítima, a seleção passou de duas células para uma exata. No exemplo negativo de R16, simulei isoladamente duas linhas R3 com rc 0 e uma saída vazia com rc 7. Em ambos, a saúde retornou 2 e as duas marcas que exigem leitura vazia bem-sucedida ficaram vermelhas. [Matriz](/tmp/sdd-r18-review.75R15U/repro.tsv) · [Duplicidade simulada](/tmp/sdd-r18-review.75R15U/reader-duplicate.log) · [Erro simulado](/tmp/sdd-r18-review.75R15U/reader-rc7.log)
- **R18** exige uma célula externa exata após os blocos do achado 1. Para o achado 2, exige leitura bem-sucedida, zero linhas no exemplo isolado e seleção única da célula legítima quando presente. Mantém duas marcas de R17. Com as duas asserções acrescentadas ao recorte da saúde em cópia descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R18` retornou 0 ao confirmar `2 0 0 1 1` diante de `0 1 1 1 1`. [Sondas](/tmp/sdd-r18-review.75R15U/red-probes.sh) · [Check vermelho](/tmp/sdd-r18-review.75R15U/red-r18.log)

```text
| R18 | Distinguir blocos e parágrafos após separadores em itens citados, preservando a tabela externa de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); c=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); d=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | pending | — |
```

## O que foi refutado

- A suspeita de que a entrega só tivesse escondido a duplicidade da r17 caiu com as leituras de zero e uma célula exata e com os dois controles de erro. A matriz também confirmou a célula legítima após bloco HTML, título ATX, cerca e código recuado. [Matriz](/tmp/sdd-r18-review.75R15U/repro.tsv)
- A duração de 1.560,97 s da suíte de base do EXEC coincide com os 1.560,967 s entre a criação do log e sua última escrita. O log termina em `suite green`. [Log da base](/tmp/sdd-r17-exec.Vny2FM/base.log)
- Repeti `bash -n` nos dois arquivos e `shellcheck -S warning` sobre os respectivos blobs de `c5a2966ad524b08c7cf865ac30e55afe2a3617b3`. Os três comandos retornaram 0, confirmando a observação da r17. [Verificações no SHA da r17](/tmp/sdd-r18-review.75R15U/static-base.log)
- O resultado integral do verificador da r17 está gravado na sessão daquele relatório. O registro termina em `END_OF_VERIFICATION` e informa 127 unidades lidas, zero achados e zero cortes. [Registro da sessão](/home/joruge/.codex/sessions/2026/12/09/rollout-2026-12-09T08-21-12-01a25a89-38af-7ea2-b897-ba6c527ba7db.jsonl:127)

## Achados fora de escopo

A suíte marcou `worker decisions bind grants and current git identities` como FAIL. O `printf` em `tests/check-worker.sh:4033` acusou `Broken pipe`, e o cenário `approval stable` retornou 1. Os arquivos `tests/check-worker.sh`, `bin/sdd-worker` e `tests/run-all.sh` têm diff vazio no intervalo. I2 e I3 executaram esse sensor no mesmo HEAD e passaram. A repetição de `bash tests/check-worker.sh` durou 440 s e retornou 0. A mesma sonda passou nessa repetição. O achado está em «Sensores que faltam» e a contagem do backlog passou de 77 para 78. [Suíte](/tmp/sdd-r18-review.75R15U/suite.log:2769) · [Repetição](/tmp/sdd-r18-review.75R15U/worker-retry.log) · [Backlog](../../../TODO.md)

A citação aninhada da r16 e a evidência da varredura de credenciais da r15 já constam no backlog da missão.

## Pendências / Decisions for a Human

O platô está em Error Handling e Test Coverage. R18 está pronto para EXEC. Cabe ao dono decidir sobre a retomada da REVIEW após a entrega.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

Executar R18 para preservar as tabelas externas e exigir a leitura vazia bem-sucedida nos parágrafos iniciados por autolink ou HTML inline.

**Prosa de forma**

Nenhuma.

_Custo da revisão. Skill `codereview` 2.30.1 no caminho solicitado, com referências e scripts da instalação 2.30.3 após comparar os textos do contrato. Dois scripts analisados em linha, com varredura de símbolos em linha. Um verificador `gpt-6.1-terra` leu 117 unidades em 21 chamadas, com zero cortes._
