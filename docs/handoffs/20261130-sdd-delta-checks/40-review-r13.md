---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 13
status: done
sessao: 01a2590e-0ab6-7973-aac8-2001f43361e4
data: 2026-12-09 02:15
gate: No HEAD limpo `fe09c95afb4f98b145a0d165c39cee86e220a616`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2887.703 s com 16 Checks executados e aprovados. `tests/run-all.sh` retornou 0 em 1345.850 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R14 pending.
reviewed_head: fe09c95afb4f98b145a0d165c39cee86e220a616
---

# Review — rodada r13 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R13 recuperou as duas tabelas externas da r12. O novo cálculo da margem passou a aceitar como R3 uma linha que pertence a um parágrafo citado. A sonda ficou verde com apenas a cópia e falhou com rc 90 quando a R3 real também estava presente. R14 registra a regressão. Error Handling, Documentation e Overall ficaram em **B**.

## Nota da rodada

Apliquei `codereview base=a5ed80fa59ddda048df078a4c036515ad4881077`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a mesma base. O delta tem três commits e oito caminhos. A análise abrangeu sete caminhos e usou o extrato fornecido para as notas. A QA inicial validou as jornadas de CLI, de continuidade da prova e de integração no SHA `331b09c09e9a1c73e487228ab96d9a8fa1b24c11`. [REVIEW r12](40-review-r12.md) · [EXEC](20-handoff-exec.md#décima-terceira-review) · [QA](30-handoff-qa.md)

No HEAD limpo `fe09c95afb4f98b145a0d165c39cee86e220a616`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2887.703 s com 16 Checks executados e aprovados. `tests/run-all.sh` retornou 0 em 1345.850 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R14 pending. Rodei o replay e a suíte integral em paralelo. A etapa Codex campaign and planner registrou 3 casos `skipped`. [Replay](/tmp/sdd-review-r13.FoBmUlbE/checks.log) · [Suíte](/tmp/sdd-review-r13.FoBmUlbE/suite.log)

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
| R13 | executed | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R9","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R10","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R11","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R12","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R13","head":"fe09c95afb4f98b145a0d165c39cee86e220a616","round":13,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. Cruzei as sete mitigações de `risk_links: v1` com as marcas exigidas pelas células e com os contrastes registrados pela QA. Para o ensaio histórico de I1, o plano exige também `record-I1.md`. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [Piloto de I1](record-I1.md) · [Piloto de I3](record-I3.md)

| Risco | Check | Propriedade medida |
|---|---|---|
| Insumos fechados e iguais no par histórico | I1 | A asserção mede a decisão do seletor. O piloto complementar mediu o reúso de I2, R1 e R2 executados e vereditos iguais com dez execuções no integral e nove no seletivo. |
| Insumo omitido ou arquivo compartilhado alterado | I1 | A matriz exige reexecução dos Checks que dependem do arquivo compartilhado e quando a prova de insumos ou ambiente fica insuficiente. |
| Perda da execução original em rodadas sucessivas | I2 | Na terceira rodada I1 aponta para a primeira. Uma lacuna intermediária obriga nova execução de I1. |
| Divergência ocultada ou suíte evitada | I2 | O cenário registra ID, `pass` esperado, `different` observado, rc 1 dos Checks e rc 0 da suíte concluída. |
| Prova de integração de outro SHA | I2 | `pr-ready` confirma status e recibo no SHA publicado. Os controles de SHA divergente permanecem bloqueados. |
| Suíte atribuída a outro contexto | I3 | Modo, comando, árvore, ferramenta, HEAD e prova ausente, inválida ou vermelha provocam a execução integral. Com prova válida, a testemunha mede uma chamada. |
| Reúso suprime a execução de integração | I3 | `review-ci` executa a própria suíte integral no SHA publicado mesmo quando a REVIEW reaproveita prova. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 249 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o delta autorizado. [Varredura](/tmp/sdd-review-r13.FoBmUlbE/secrets.json)

### Código, testes e documentação

| Arquivo | Evidência conferida |
|---|---|
| `tests/check-checkpoint.sh` | `bash -n` e `shellcheck -S warning` passaram. `--rows` emite a célula como dado. A classificação de lista e Setext diverge do Markdown nos três contrastes do achado 1. |
| `tests/check-health.sh` | `bash -n` e `shellcheck -S warning` passaram. R13 testa sete tabelas externas pela célula exata e quatro parágrafos que devem excluir a cópia. Os dois ramos produziram os vereditos previstos nas reproduções da r12. |
| `tests/health-baseline.txt` e `TODO.md` | `bash tests/check-todo.sh --count TODO.md` contou 75. `bash tests/check-todo.sh --check TODO.md --allow-empty` validou as 75 âncoras. O baseline corresponde à contagem. |
| `checkpoint.md` | `bash tests/check-checkpoint.sh --check docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` aprovou 16 linhas no HEAD revisado. R13 exige o rc da sonda e as marcas de R12 e R13. |
| `20-handoff-exec.md` e `40-review-r12.md` | Conferi os casos do TL;DR de R13 e as afirmações sobre a correção da r12. Os 15 registros de máquina da r12 são iguais aos do replay arquivado. O registro aberto de prosa sobre R12 ainda apontava para a frase já restringida no EXEC. |

A varredura de símbolos no delta confirmou o consumo de `example_quote_item_margin` na decisão de Setext e de `REVIEW_R3_QUOTED_BLOCK_FAILURE` no veredito da sonda. `REVIEW_R3_PREFIX` é usado para formar as entradas e os diagnósticos. [Leitor](../../../tests/check-checkpoint.sh#L1432) · [Sonda](../../../tests/check-health.sh#L364)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O leitor reaproveita o cálculo de colunas e a sonda mantém a comparação pela célula exata. |
| Type Safety | A | Recuo e margem são tratados como colunas numéricas. A sonda compara a célula inteira como texto. |
| Error Handling | B | O leitor admite R3 dentro de um parágrafo citado. A sonda aceita a cópia isolada e falha com rc 90 quando há também uma R3 real. |
| Security | A | A sonda trata a célula candidata como dado. Regex e Gitleaks encontraram zero credenciais no recorte. |
| Performance | A | O AWK calcula a margem na linha já carregada, com trabalho proporcional ao comprimento do prefixo citado. |
| Test Coverage | A | R13 mede a correção anterior em onze casos e preserva a marca de R12. Os contrastes novos têm reprodução independente e Check em R14. |
| Documentation | B | O EXEC restringiu a prosa de R12 aos casos medidos. O registro aberto ainda apontava para a garantia anterior. |
| **Overall** | **B** | R13 corrige os dois casos da r12. O novo falso positivo na seleção de R3 mantém Error Handling em B. |

As oito letras repetem as da r12. A correção de R13 é verificável no commit `7b6b61a5`, e um novo caso da mesma classe mantém Error Handling em B. [Notas da r12](40-review-r12.md#overall-grade)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O leitor atribui uma margem de lista a texto que permanece dentro da citação ou aceita um sublinhado antes da margem do item. A R3 aparente ocupa o lugar da real ou gera duplicidade. | [check-checkpoint.sh:1441](../../../tests/check-checkpoint.sh#L1441) · [check-checkpoint.sh:1456](../../../tests/check-checkpoint.sh#L1456) |
| 2 | LOW | O backlog mantinha em aberto a generalização do TL;DR de R12 depois que o EXEC limitou a frase aos controles medidos. | [Registro de prosa](../../../TODO.md#comentário-e-registro) · [TL;DR do EXEC](20-handoff-exec.md#tldr) |

Depois de `10. > Paragraph`, escreva quatro espaços, `> 2. Text`, e em seguida quatro espaços, `>` e cinco espaços antes de `---`. Acrescente o cabeçalho, o separador e R3 na coluna 1 sem linha em branco. `2.` não pode iniciar uma lista interrompendo esse parágrafo. `markdown-it-py` 3.0.0 com tabelas habilitadas renderiza as linhas dentro de `<p>` no bloco citado. Trocando `2.` por `1.`, o renderizador cria a lista e a tabela externa. [Roteiro](/tmp/sdd-review-r13.FoBmUlbE/reproduce.py) · [Entrada](/tmp/sdd-review-r13.FoBmUlbE/numero-dois.md) · [HTML](/tmp/sdd-review-r13.FoBmUlbE/numero-dois.html)

Um segundo contraste começa com `10. > 1.   Text`. Após quatro espaços e `>`, cinco espaços deixam `===` antes da margem do item, e sete os colocam dentro. O leitor atual encerra o parágrafo nos dois casos. Com cinco espaços após o marcador `-` na abertura, o texto do item vira código recuado e a linha `===` posterior pertence ao parágrafo externo ao item, ainda na citação. [Matriz](/tmp/sdd-review-r13.FoBmUlbE/reproduce.tsv) · [HTML antes da margem](/tmp/sdd-review-r13.FoBmUlbE/recuo-antes-da-margem.html) · [HTML após cinco espaços no marcador](/tmp/sdd-review-r13.FoBmUlbE/cinco-espacos-pos-marcador.html)

| Caso | R3 em tabela renderizada | R3 exata na base | R3 exata no HEAD |
|---|---|---|---|
| Cerca citada da r12 | 1 | 0 | 1 |
| Item com Setext da r12 | 1 | 0 | 1 |
| Parágrafo com crases em linha | 0 | 0 | 0 |
| `2.` no parágrafo citado, cópia isolada | 0 | 0 | 1 |
| `2.` no parágrafo citado, cópia e tabela real | 1 | 1 | 2 |
| `1.` abre lista no parágrafo citado | 1 | 0 | 1 |
| `===` antes da margem | 0 | 0 | 1 |
| `===` dentro da margem | 1 | 0 | 1 |
| Cinco espaços depois de `-`, seguida de `===` no parágrafo citado | 0 | 0 | 1 |

`bash tests/check-checkpoint.sh --rows -` retornou 0 em todos os casos da tabela. Em cópias descartáveis com somente a R3 aparente do caso `2.`, `bash tests/check-health.sh` retornou 0 no HEAD e emitiu as duas marcas de R12 e R13. Ao incluir a R3 real separada por linha em branco, a sonda passou na base e retornou 90 no HEAD com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. [Saída da sonda](/tmp/sdd-review-r13.FoBmUlbE/health.tsv) · [Cópia e tabela real](/tmp/sdd-review-r13.FoBmUlbE/numero-dois-com-real.md)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R14 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- **R14** exige zero R3 nas cópias isoladas de parágrafos citados e a célula exata e única com a tabela real presente. O sensor deve preservar os controles de `1.` válido, de Setext dentro da margem e a marca de R13. `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R14` mediu um Check em cópia descartável e retornou 0. O Check observou `0 0 1` para o esperado `0 1 1`. [Vermelho](/tmp/sdd-review-r13.FoBmUlbE/red.log)
- **R13 da r12** foi entregue em `7b6b61a5`. O replay mediu `0 1 1`. A reprodução independente encontrou uma R3 exata após cada abertura citada seguida da linha recuada e rc 0 na sonda, tanto após a cerca como após o item Setext. [Matriz](/tmp/sdd-review-r13.FoBmUlbE/reproduce.tsv) · [Sonda](/tmp/sdd-review-r13.FoBmUlbE/health.tsv)

```text
| R14 | Preservar o parágrafo citado quando o marcador de lista é texto ou o sublinhado está fora da margem do item | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- A hipótese de que qualquer linha começada por crases passe a encerrar o parágrafo foi refutada pelo controle de crases em linha. Ambas as versões emitiram zero R3 com o exemplo isolado e uma célula exata quando uma tabela separada seguia o exemplo. [Matriz](/tmp/sdd-review-r13.FoBmUlbE/reproduce.tsv)
- A indicação de que o TL;DR do EXEC ainda generaliza R12 foi refutada no código de `fe09c95a`. A frase passou a mencionar os controles com recuo adicional. O achado de prosa da r12 permanece no histórico com o fecho indicado no backlog. [EXEC](20-handoff-exec.md#tldr) · [Backlog](../../../TODO.md#comentário-e-registro)

## Achados fora de escopo

- O achado 2 marcou a resolução do item existente no backlog com `RESOLVED by fe09c95a`. O item permanece na contagem até o merge, conforme o ciclo de vida do kit. [Backlog](../../../TODO.md#comentário-e-registro)
- A tabela após uma linha intermediária de continuação citada renderiza R3 e os dois leitores emitem zero, como no limite do EXEC. O item de Contrato e configuração já contém a recorrência desta missão. A variante de cerca citada fechada sem linha recuada agora emite a célula no HEAD. O backlog também abrange outros blocos. [Fixture do EXEC](/tmp/sdd-r13-exec/limite.md) · [Cerca fechada](/tmp/sdd-review-r12.PqV4ZuTv/cerca-fechada-sem-recuo.md) · [Backlog](../../../TODO.md#contrato-e-configuração)

## Pendências / Decisions for a Human

O platô em Error Handling (B) pede decisão do responsável sobre retomar EXEC com R14.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

- R14 mede a rejeição da cópia citada e a seleção da tabela válida nos contrastes de margem.
- O backlog aponta para o commit que corrigiu a prosa sobre R12.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

Os verificadores registraram zero cortes. O bloco de evidências da r12 foi conferido como entrada do leitor.

_Custo da revisão. Skill `codereview` 2.30.3 instalada, com texto igual à cópia 2.30.1 exceto pela versão. Análise e varredura de símbolos em linha. Dois verificadores `gpt-6.1-terra` e um relançamento, com 28 a 153 chamadas declaradas. A verificação de EXEC e backlog cobriu 16 unidades. Conferi em linha a r12, incluindo o bloco que o leitor consome e a unidade faltante na contagem do verificador (103 de 104)._
