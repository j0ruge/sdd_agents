---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 7
status: done
sessao: 01a2ae5d-43ed-7803-8908-83f74fcecf38
data: 2026-12-25 15:13
gate: "tests/run-all.sh (TEST_CMD) executado integralmente em edbf8281873d78e09631dd4278b41364003714c7 com árvore limpa, rc 0, suite green, 23 passos e 1080 âncoras válidas. Nove Checks executados no mesmo SHA, rc 0. R10 fecha a causa da r6. Error Handling e Test Coverage B por duas regressões novas no percurso de F6. R11 fica pending."
reviewed_head: edbf8281873d78e09631dd4278b41364003714c7
---

# Review — rodada r7 — Menos voltas e menos espera

## TL;DR

R10 fechou a lacuna da r6. A sonda com recibo histórico fixo detectou a alteração que antes passava.
O percurso de F6 passou nos cenários da QA. Dois cenários novos falharam quando a gravação do log não era possível ou duas chamadas se sobrepunham. Ambos viraram R11.
Os nove Checks e a suíte ficaram verdes no HEAD revisado. Nota geral B.

## Nota da rodada

Executei o fluxo da skill `/codereview:codereview base=3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8` no Codex sobre `3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8...edbf8281873d78e09631dd4278b41364003714c7`. O delta inclui dez commits. Analisei treze arquivos e usei as notas de execução fornecidas no boot. A rodada de verificação cobriu 164 unidades em cinco arquivos de prosa. A nota de Documentation cobre essas unidades e as entradas e interfaces alteradas.

- `/home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `edbf8281873d78e09631dd4278b41364003714c7`, rc 0 em 639 s. O checkpoint dispensa reúso seletivo e nenhum ID foi atestado. Os Checks rodaram nesta leva. O sensor pôde compartilhar execuções dentro da própria leva. [Log dos Checks](/tmp/sdd-l9a-review-r7.7Di5QyCr/checks.log)
- `tests/run-all.sh` em `edbf8281873d78e09631dd4278b41364003714c7`, rc 0 em 539 s, com 23 passos, 1080 âncoras válidas e árvore limpa. O boot veio sem referência de reúso. [Log da suíte](/tmp/sdd-l9a-review-r7.7Di5QyCr/suite.log)

| ID | Decisão | Motivo | Esperado | Obtido | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem opt-in para reúso | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I2 | `executed` | Sem opt-in para reúso | `1 1 1` | `1 1 1` | 0 |
| I4 | `executed` | Sem opt-in para reúso | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I5 | `executed` | Sem opt-in para reúso | `1 1 1` | `1 1 1` | 0 |
| R8 | `executed` | Sem opt-in para reúso | `0 0 0 1` | `0 0 0 1` | 0 |
| F5 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| R9 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| R10 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| F6 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R8","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0 0 1","got":"0 0 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F5","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R9","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R10","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F6","head":"edbf8281873d78e09631dd4278b41364003714c7","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

`PASS`. Regex e Gitleaks examinaram 13 arquivos e 455 linhas acrescentadas, com zero ocorrências e zero erros. [Resultado](/tmp/sdd-l9a-review-r7.7Di5QyCr/secrets.json)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A política de log fica explícita no chamador e a fixture legada é uma entrada independente do emissor atual. |
| Type Safety | A | A política é comparada por valor, os argumentos que representam caminhos ficam entre aspas e o recibo fixo exercita o formato anterior. |
| Error Handling | B | A reserva do log impede a execução da suíte em um alvo antes aceito e causa uma recusa indevida quando duas chamadas se sobrepõem. |
| Security | A | Os argumentos do Git preservam os limites dos caminhos e a pré-varredura do delta teve zero ocorrências. |
| Performance | A | A verificação de ignorados consulta um caminho por execução e a prova do recibo usa quatro entradas pequenas em diretório temporário. |
| Test Coverage | B | R10 agora detecta a quebra de compatibilidade. A sonda verde de F6 cobre três regras de exclusão e deixa escapar os dois cenários reproduzidos. |
| Documentation | B | O SHA anunciado como último commit da EXEC no handoff aponta para um estado anterior ao desbloqueio. |
| **Overall** | **B** | A regressão de cobertura da r6 foi fechada. R11 exige provar dois comportamentos do verbo público acrescentados ao escopo pelo conserto de F6. |

### Cobertura e referências

| Caminho | Prova |
|---|---|
| `bin/sdd` | `tests/check-worker.sh` e a matriz pública desta rodada cobrem o destino do log, a árvore Git, o aviso e a propagação do código de saída. |
| `tests/check-worker.sh` | A sonda passou em três configurações de exclusão. O reteste compara a base e o HEAD sem configuração Git pessoal e verifica os dois casos ausentes. |
| `tests/check-codex-runner.sh` | A seção de leitura passou no HEAD e ficou vermelha com a alteração de formatação da r6. O recibo emitido pelo leitor antigo coincide com a fixture. |
| `docs/worker.md` e handoffs | A regra da saída em stderr foi verificada pelo verbo público. A divergência de SHA no handoff da EXEC está no achado 3. |

A busca pelos símbolos alterados encontrou o chamador de `ignored-only`, a asserção da função `review_suite_log_paths` e a leitura da fixture de R10. O censo da grafia retirada de I1 deu zero resultados na superfície ativa em ambos os SHAs da rodada. [Censo e referências](/tmp/sdd-l9a-review-r7.7Di5QyCr/controls.log)

### Riscos vinculados

| Incremento | Propriedade medida |
|---|---|
| I1 | A sonda de boot compara presença do aviso em REVIEW e ausência em DOCS. O censo do runner e do chapéu exige zero referências antigas e os marcadores de controle presentes. A sonda da ordem compara as duas disposições no comando com a instrução de chamar `review-ci`. |
| I2 | A sonda do recibo recusa o separador solto e o Check alterado e aceita o conserto junto do título. A sonda do teto testa os argumentos, a variável homônima no ambiente e os valores inválidos. A suíte do adaptador mede a chamada do `timeout`. |
| I4 | A prova geradora exige zero pendências escapadas, um piso de entradas aceitas e um controle que deixa escapar uma pendência. A sonda do Git usa os drivers de Bash e Python em repositório temporário e a suíte valida as âncoras do catálogo. |
| I5 | Os cenários negativos reabrem a QA em subpastas de `docs/`, `agents/`, código e `CHANGELOG.md`. As mudanças na lista de registros preservam o veredito. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Um arquivo rastreado em `.sdd/logs` impede a execução de `TEST_CMD`. A base executa a suíte e encaminha a saída para stderr neste mesmo alvo limpo. | `bin/sdd:1067` |
| 2 | MEDIUM | Antes da consulta de exclusão, a primeira chamada cria um arquivo que aparece em `git status`. Durante esse intervalo, outra chamada pelo verbo público recusa o mesmo checkout. | `bin/sdd:1068` |
| 3 | LOW | O handoff da EXEC chama `263a1387` de último commit anterior ao registro. O pai do commit que gravou o registro de desbloqueio é `6958b9ef`. | `20-handoff-exec.md:24` |

### Reprodução dos achados 1 e 2

- Execute `bash /tmp/sdd-l9a-review-r7.7Di5QyCr/worker-matrix.sh /tmp/sdd-l9a-review-r7.7Di5QyCr` na raiz do kit. Em cada alvo temporário, o script usa `TEST_CMD="echo SUITE_OK"` e chama `bin/sdd-worker review-suite <pasta-da-missão> <head>` na base e no HEAD. No cenário `log_parent_file`, o script versiona um arquivo comum em `.sdd/logs`. A base deu rc 0, árvore limpa e `SUITE_OK` em stderr, com stdout vazia. O HEAD deu rc 1 e `Not a directory` antes de executar a suíte. [Saída da matriz](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-matrix.log)
- Execute `bash /tmp/sdd-l9a-review-r7.7Di5QyCr/worker-overlap.sh /tmp/sdd-l9a-review-r7.7Di5QyCr` na raiz do kit. Um interceptador observa o estado e chama um segundo `review-suite` quando a primeira chamada chega a `git check-ignore`. O Git real faz as duas leituras de estado e decide a exclusão. Na base, as duas chamadas deram rc 0. No HEAD, a segunda deu rc 1 e `review checkout requires a clean checkout`. O único caminho visto no status era o log recém-criado pela primeira chamada, que deu rc 0 e terminou com árvore limpa. [Saída da execução sobreposta](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-overlap.log)

Os dois casos vêm da reserva em `run_check_cmd` antes de confirmar que o checkout pode receber o log. O primeiro exercita uma falha de criação. O segundo exercita a exposição do caminho durante a execução. A asserção atual de F6 mede os três estados de exclusão ao concluir cada chamada. Na saída do sensor da suíte, a asserção de F6 ocorreu uma vez e cada uma das duas novas asserções teve contagem zero. [Contagens](/tmp/sdd-l9a-review-r7.7Di5QyCr/r11-assertions.log)

### Comparação com a r6

| Commit | Papel no delta |
|---|---|
| `2ff6073c` | Publicou a r6 e abriu R10. |
| `17fc305b` | Introduziu a entrada histórica fixa e as duas asserções de R10. |
| `5b716549` | Registrou R10 como `done` e documentou as provas de EXEC. |
| `8aaf4931` | Registrou o reteste de R10 e abriu F6 pela falha com só o nome antigo ignorado. |
| `822105a1` | Mudou a política de log e acrescentou os três cenários à sonda de F6. |
| `263a1387` | Marcou F6 como `done` e registrou o percurso público. |
| `0a548b2e` | Bloqueou F6 porque a fixture exigia identidade Git pessoal. |
| `6958b9ef` | Forneceu identidade fictícia ao commit da fixture. |
| `5b97cc57` | Registrou a recuperação da suíte e voltou F6 a `done`. |
| `edbf8281` | Registrou o reteste da QA após o desbloqueio. |

R10 fechou a causa da r6. O B em Test Coverage agora se deve aos cenários do verbo público introduzidos pelo delta de F6. O cenário original de F6 permanece verde no HEAD. [Handoff de QA](30-handoff-qa.md) · [Reprodução de R10](/tmp/sdd-l9a-review-r7.7Di5QyCr/readback-matrix.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R11 | 1 e 2 | `o=$(bash tests/check-worker.sh 2>&1) && { a=$(grep -c '^  ok    worker review-suite runs when the log directory cannot be created$' <<< "$o"); b=$(grep -c '^  ok    overlapping worker review-suite calls do not expose unignored logs$' <<< "$o"); echo "$a $b"; }` → `1 1` |

## O que virou incremento

| R11 | Executar a suíte quando o destino do log não está disponível e preservar a árvore durante chamadas sobrepostas, conforme os achados 1 e 2 da [r7](40-review-r7.md#achados-da-rodada) | `o=$(bash tests/check-worker.sh 2>&1) && { a=$(grep -c '^  ok    worker review-suite runs when the log directory cannot be created$' <<< "$o"); b=$(grep -c '^  ok    overlapping worker review-suite calls do not expose unignored logs$' <<< "$o"); echo "$a $b"; }` → `1 1` | pending | — |

- R11 exige duas asserções no verbo público. Com `.sdd/logs` indisponível, a suíte deve rodar, preservar o código de saída e encaminhar a saída para stderr sem emitir aviso reaproveitável. Com duas chamadas sobrepostas, a primeira deve deixar o checkout limpo também durante a decisão sobre ignorar o log. A segunda deve executar `TEST_CMD` e devolver rc 0 no cenário verde. Os controles de F6 devem continuar passando. [Matriz](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-matrix.log) · [Sobreposição](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-overlap.log)
- O achado 1 da r6 fechou em `17fc305b`. Em r7, reproduzi o recibo com `1cb63dc0` e `cmp` deu rc 0. O leitor do HEAD deu rc 0 antes e depois do conserto acrescentado. Com a alteração de formatação da r6 em uma cópia, as quatro asserções anteriores passaram e a primeira asserção com a fixture histórica falhou com rc 1. O Check R10 deu `1`. [Prova e controles](/tmp/sdd-l9a-review-r7.7Di5QyCr/readback-matrix.log)
- O caso que abriu F6 na QA fechou em `822105a1`. Com só o nome antigo ignorado, o rc caiu de 1 para 0 e a árvore ficou limpa. Com o caminho gerado ignorado, o HEAD publicou o log existente. As duas formas de executar uma suíte vermelha preservaram rc 23. O Check F6 deu `1` com a identidade da fixture de `6958b9ef`. [Matriz](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-matrix.log)

## O que foi refutado

- A evidência de igualdade do recibo da QA pode ser refeita a partir da cópia que a sessão preservou. `cmp` entre essa cópia e o recibo fixo deu rc 0. O reteste desta rodada também registrou rc 0 depois das duas leituras. [Comparações](/tmp/sdd-l9a-review-r7.7Di5QyCr/readback-matrix.log)
- O censo da r6 registrou a ausência por rc 1 de `grep`. O censo repetido em `1cb63dc0` e `3bd0f58a` deu zero ocorrências. O rc 1 do R10 vermelho está gravado em `r10-red.rc`, ao lado do log que contém a contagem zero. [Controles](/tmp/sdd-l9a-review-r7.7Di5QyCr/controls.log)
- A mudança para consultar o nome efetivo preservou o percurso original de F6 e o aviso quando só `worker-review-test-*.log` é ignorado. A matriz confirma rc 0 e checkout limpo nos dois casos. [Percurso público](/tmp/sdd-l9a-review-r7.7Di5QyCr/worker-matrix.log)

## Achados fora de escopo

- O achado 3 foi registrado em `TODO.md`, na seção Comentário e registro. `git rev-parse 5b97cc57^` confirmou `6958b9ef`. O SHA `263a1387` é o pai do registro de bloqueio `0a548b2e`. [Backlog](../../../TODO.md)
- O exemplo de Check do chapéu da QA continua no item já registrado na r5. [Backlog](../../../TODO.md)

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R11. Preserve o percurso público quando a reserva do log é inviável e durante duas chamadas sobrepostas. As duas reproduções dão a entrada e o resultado esperado.
- Registre a referência correta ao commit no handoff conforme o item aberto no backlog.

## Deferred (form)

- `30-handoff-qa.md:127` pode apontar diretamente para um resultado de `cmp`. A cópia preservada bate byte a byte com a fixture. [Comparação](/tmp/sdd-l9a-review-r7.7Di5QyCr/readback-matrix.log)
- `40-review-r6.md:103` e `40-review-r6.md:115` podem explicitar a contagem do censo e ligar o arquivo de rc ao log. As medições foram confirmadas. [Controles](/tmp/sdd-l9a-review-r7.7Di5QyCr/controls.log)

### Boot da próxima fase

O EXEC começa pelo R11 do checkpoint e pelas duas reproduções na seção Achados da rodada. Rode as asserções no verbo público e valide F6 e I1 junto com o Check novo.

_Cost footprint: codereview 2.30.6, análise de código e varredura de referências na sessão principal e três verificadores de prosa gpt-6.1-terra. Os verificadores leram 60, 92 e 12 unidades em 7, 8 e 21 chamadas, respectivamente. Os Checks levaram 639 s e a suíte, 539 s._
