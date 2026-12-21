---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: REVIEW
rodada: 1
status: done
sessao: 01a2978a-1da5-7071-81db-880c432e8657
data: 2026-12-21 05:10
gate: "`tests/run-all.sh` executado sem reúso no SHA ebb1659d92ec86b0338aa5d9bd879f9afda357cb, rc 0, 23 etapas verdes, 1040 âncoras de mutação válidas e árvore limpa durante a medição. Oito Checks executados, rc 0. Os achados 1 e 2 mantêm R1 pendente."
reviewed_head: ebb1659d92ec86b0338aa5d9bd879f9afda357cb
---

# Review — rodada r1 — Execução, coordenação e retomada

## TL;DR

Revisão completa da L7d. Oito Checks e 23 etapas da suíte passaram. Os seis relances de F1 abriram zero sessões.
TICKET forçada com Jira desligado abriu uma sessão sobre um handoff bloqueado. Seis mitigações do plano carecem de evidência nas células que as citam.
Os dois achados técnicos seguem em R1. Duas divergências da documentação foram registradas no backlog. Nota geral B.

## Nota da rodada

A rodada cobre o intervalo `2703f7fac307f27d73427fafb745ccc69161e73b...ebb1659d92ec86b0338aa5d9bd879f9afda357cb`, com 21 commits sobre `origin/main`. O diff tem 23 caminhos. A leitura direta examinou 22, com `checkpoint-notas.md` coberto pelas dez notas do boot. Da árvore avaliada por QA em `0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3` ao SHA desta rodada, o Git lista somente o handoff de QA e as notas da missão.

`bash /home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md --review 20261220-l7d-execucao-coordenacao-retomada` retornou 0 no SHA do frontmatter. Os Checks I1 a I7 e F1 rodaram integralmente. O checkpoint pede execução integral, pois as provas dependem dos fixtures, do Git e do runner efetivo. A suíte configurada `tests/run-all.sh` rodou de forma independente, sem recibo de reúso. Três casos do adaptador exigem a opção `SDD_TEST_NATIVE_CODEX` e ficaram fora da execução padrão.

| Check | Decisão | Saída |
|---|---|---|
| I1 | Executado | `1 1 1 1 1 1 1 1` |
| I2 | Executado | `1 1 1` |
| I3 | Executado | `1 1 1 1` |
| I4 | Executado | `1 1 1` |
| I5 | Executado | `1 1` |
| I6 | Executado | `1 1` |
| I7 | Executado | `1 1 1` |
| F1 | Executado | `0 1 1 1 1 1 1` |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I1","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I2","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I3","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I4","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I5","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I6","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I7","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"F1","head":"ebb1659d92ec86b0338aa5d9bd879f9afda357cb","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1","got":"0 1 1 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

#### Credenciais

| Verificação | Resultado |
|---|---|
| Regex e Gitleaks | 22 caminhos e 1217 linhas acrescentadas examinados, zero achados, zero erros. |

#### Cobertura e código sem uso

`bin/sdd` tem sensores atualizados de autonomia, retomada, gates, documentação e preflight. O catálogo de mutação ajusta a âncora da receita de destaque ao novo comando. A suíte valida as âncoras. A varredura de símbolos introduzidos ou órfãos no diff encontrou chamadas para os auxiliares novos e nenhum símbolo órfão. O achado 2 distingue as propriedades que a suíte cobre daquelas que as células vinculadas deixam passar.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | Os caminhos de escalada reusam os gates e o marcador existente, e a varredura confirmou uso dos auxiliares novos. |
| Type Safety | A | As fases e os estados continuam em tokens explícitos. As contagens novas vêm de operações Git cujo retorno é conferido. |
| Error Handling | B | A seleção explícita de TICKET com Jira desligado admite uma sessão e retorna sucesso sobre um handoff bloqueado. |
| Security | A | A varredura passou e os fixtures reproduziram os caminhos com serviços simulados e estado isolado. |
| Performance | A | A consulta de atraso ocorre uma vez por processo, usa a ref local e preserva o caminho informativo para mudanças fora da lista. |
| Test Coverage | B | O cenário do achado 1 escapou dos sensores e seis vínculos de risco continuam com asserções incompletas. |
| Documentation | B | As instruções de retomada omitem a renovação do recibo e a tabela de autonomia omite as portas antes da sessão. |
| **Overall** | **B** | A falha de admissão e as lacunas de evidência exigem a prova de R1. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Uma TICKET forçada ignora seu próprio handoff bloqueado quando `JIRA_ENABLED=false`. | `bin/sdd:1564`, `bin/sdd:11630` |
| 2 | MEDIUM | Seis mitigações registradas em `risk_links: v1` ficam parcialmente sem asserção nos Checks a que estão vinculadas. | `01-plano.md:217`, `01-plano.md:218`, `01-plano.md:219`, `01-plano.md:221`, `01-plano.md:222`, `01-plano.md:223` |
| 3 | LOW | A recuperação documentada de um incremento bloqueado invalida o recibo de leitura independente quando o operador segue o passo de editar o plano. | `docs/failure-modes.md:167`, `bin/sdd:1481` |
| 4 | LOW | A tabela de autonomia ainda atribui `handoff-blocked` às duas portas pós-sessão e omite os relances que param antes de gastar uma sessão. | `docs/pipeline.md:1713`, `bin/sdd:11636`, `bin/sdd:12269` |
| 5 | LOW | A receita de destaque deixa a limpeza de `CLAUDECODE` no texto que precede o bloco de shell. | `docs/failure-modes.md:877`, `docs/failure-modes.md:882` |

**Achado 1.** Em um repositório descartável com PLAN aprovado, Claude simulado e `10-ticket.md` em `blocked`, executei `sdd run 20260101-fixture --phase TICKET --max-phases 1`. Com Jira desligado, o comando retornou 0, abriu uma sessão TICKET, gravou a intervenção em commit e registrou somente `session / TICKET`. Com Jira ligado, a mesma chamada retornou 3, preservou HEAD e registrou um único `blocked / TICKET / handoff-blocked`, com zero chamadas ao harness. Com Jira desligado e sem o handoff, o forçamento continuou admitindo a sessão. Sem `--phase TICKET`, o handoff bloqueado com Jira desligado foi ignorado pela derivação e a sessão pertenceu a EXEC. O ramo de JIRA desligado sai de `gate_TICKET` antes de ler `status`, mesmo quando o chamador pediu `--handoff-only` para a fase que vai abrir.

**Achado 2.** Reexecutei os sete casos da sonda com registro das chamadas e controles de saída ou estado em fixtures descartáveis. A auditoria preservou as expressões que produzem os bits dos Checks.

| Vínculo | Prova que o Check deixa passar |
|---|---|
| I1, plano linha 217 | Os oito bits saíram de `run` e `retry` em TICKET já bloqueada, com Jira ligado. Nenhuma chamada forçada, recusa ordinária ou declaração nova nesse Check. `tests/check-autonomy.sh:2243` e os casos seguintes medem vários desses mundos. |
| I2, plano linha 218 | A sonda fez `install` e `run --help`. Produziu `1 1 1` sem lançar o filho nem recuperar a edição rastreada e o arquivo novo. `tests/check-hat.sh:1304` e `tests/check-hat.sh:1343` fazem essas provas com processos e Git. |
| I3, plano linha 219 | O Check produziu `1 1 1 1` mesmo ao adicionar uma entrada de US$ 99,00 ao journal do fixture antes da leitura. Não compara subtotais nem chama os controles de stream fechado e de árvore suja. `tests/check-dry-run.sh:1163` e `tests/check-dry-run.sh:1180` conferem esses invariantes. |
| I4, plano linha 220 | Mediu a mitigação. As duas variantes de PR retornaram 2 e passaram pelo aviso antes de consultar PLAN pendente. |
| I5, plano linha 221 | Só enviou `n` duas vezes, sem conferir o conteúdo em disco, o pai do commit ou aprovação com `y`. Continuou em `1 1` com uma gravação indevida em `00-missao.md` depois de cada recusa. O bloco de `tests/check-gates.sh:6039` cobre `n` na base e na lateral e `y` na lateral. A aprovação na base e a integridade do conteúdo merecem prova explícita no complemento. |
| I6, plano linha 222 | A ref mista mede um commit de comportamento. No atraso só de conteúdo, a sonda continuou em `1 1` ao substituir a contagem informativa de 1 por 99. `tests/check-preflight.sh:3519` confere a contagem e o canal. |
| I7, plano linha 223 | O stream `{}` do Check imprime `EXEC sessions 0`. Trocar 0 por 99 no resumo do ligado preservou `1 1 1`. `tests/check-hat.sh:1580` e `tests/check-hat.sh:1582` conferem uma sessão, dois turnos e uma recusa no fixture com eventos de sessão. |

**Achado 3.** Em cópia Git isolada com os quatro artefatos desta missão, `sdd phase` derivou EXEC. Alterar somente I2 para `pending` preservou a aprovação. Acrescentar a decisão ao `01-plano.md` e fazer commit derivou PLAN. `sdd why … PLAN` exibiu `the receipt does not attest to this version of the plan`. O leitor em `bin/sdd-plan-readback.py:74` inclui o conteúdo do plano no recibo. A documentação precisa cobrir essa modalidade de recuperação.

**Achado 4.** A descrição de `kind` no manual conta as portas do laço anteriores à mudança. No reteste de F1, os relances `run` e `retry` registraram `handoff-blocked` sem passar por nenhuma sessão. A contagem atual em `CLAUDE.md:118` e as duas chamadas antes da admissão contradizem a enumeração do manual.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1 e 2 | `d=docs/handoffs/20261220-l7d-execucao-coordenacao-retomada; o=$(bash tests/check-autonomy.sh 2>&1); rc=$?; printf '%s %s ' "$rc" "$(grep -c '^  ok    a forced TICKET with Jira disabled stops before admission when its handoff is blocked$' <<< "$o")"; if grep -qxF '# BEGIN REVIEW R1' "$d/20-handoff-exec.md"; then python3 -I -B - < <(sed -n '/^# BEGIN REVIEW R1$/,/^# END REVIEW R1$/p' "$d/20-handoff-exec.md"); else printf '%s\n' '0 0 0 0 0 0'; fi` → `0 1 1 1 1 1 1 1` |

O primeiro par mede o rc do sensor de autonomia e uma asserção sobre a TICKET forçada com Jira desligado. No mesmo fixture, exigir rc 3, zero sessões e chamadas, HEAD preservado e uma única escalada TICKET. Exercitar também os controles com Jira ligado, sem o handoff e por derivação normal.

Os seis bits do complemento correspondem a I1, I2, I3, I5, I6 e I7, nessa ordem. Registrar a sonda reproduzível de aceite entre `# BEGIN REVIEW R1` e `# END REVIEW R1` no handoff de EXEC e reaproveitar as asserções duráveis indicadas na tabela. A sonda precisa acusar a falta de cada propriedade individualmente. O recibo de PLAN cobre o plano e as células I originais. O complemento pertence a R1, que a normalização exclui do recibo.

## O que virou incremento

A linha abaixo é a entrada acrescentada ao checkpoint.

~~~md
| R1 | Parar TICKET forçada com Jira desligado e comprovar as mitigações omitidas pela sonda | `d=docs/handoffs/20261220-l7d-execucao-coordenacao-retomada; o=$(bash tests/check-autonomy.sh 2>&1); rc=$?; printf '%s %s ' "$rc" "$(grep -c '^  ok    a forced TICKET with Jira disabled stops before admission when its handoff is blocked$' <<< "$o")"; if grep -qxF '# BEGIN REVIEW R1' "$d/20-handoff-exec.md"; then python3 -I -B - < <(sed -n '/^# BEGIN REVIEW R1$/,/^# END REVIEW R1$/p' "$d/20-handoff-exec.md"); else printf '%s\n' '0 0 0 0 0 0'; fi` → `0 1 1 1 1 1 1 1` | pending | — |
~~~

## O que foi refutado

- O limite de 21 linhas ainda permitiria abrir QA bloqueada. A sonda F1 retornou `1 1 1 1 1 1`. Para 20 e 21 linhas, `run`, `retry` e `run --phase QA` retornaram 3, invocaram zero vezes o harness, registraram zero sessões e um único evento `QA / handoff-blocked` e preservaram HEAD. A precedência vem de `7a2bd771`. O controle de `tests/check-gates.sh` continuou recusando o excesso em handoff normal.
- O bloqueio de QA deveria impedir PR forçado. O controle do caminho legado em `tests/check-autonomy.sh:2290` abriu PR e chegou à sua falha ordinária com QA bloqueada. A fase selecionada determina a escalada.
- Aprovar com Jira ligado teria mudado o destino do commit. No fixture com `main` e `side`, cada `n` preservou o HEAD e cada `y` criou um commit na branch corrente com o pai esperado e o conteúdo de `01-plano.md` preservado. O aviso saiu apenas em `side`.

## Achados fora de escopo

- Achado 3 em `TODO.md`, seção **Comentário e registro**, sob **A retomada de incremento bloqueado omite a atualização do recibo do plano**.
- Achado 4 na mesma seção, sob **A tabela de autonomia omite as portas de handoff bloqueado antes da sessão**.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Fechar R1 em EXEC. Reavaliar a admissão forçada e o vínculo entre os seis Checks e suas mitigações no próximo REVIEW.
- Tratar os achados 3 e 4 nos itens correspondentes do backlog.

**Deferred (form)**

- Achado 5 em `docs/failure-modes.md:882`, critério Documentation. O parágrafo anterior já orienta remover `CLAUDECODE` e usar um shell do operador. A limpeza está fora do exemplo, embora conste da instrução. A diferença de apresentação preserva Documentation e Overall.

_Cost footprint: skill 2.30.6 da instalação versionada do Codex, cópia local do marketplace em 2.30.5 (b728a69e). Oito agentes por arquivo ou grupo e uma varredura com gpt-6.1-terra, zero verificadores. Dois grupos de sensores voltaram com leituras truncadas, complementadas na leitura direta. As chamadas dos agentes variaram de 2 a 6 por tarefa._
