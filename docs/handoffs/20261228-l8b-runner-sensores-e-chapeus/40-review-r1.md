---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 1
status: done
sessao: 01a2be7a-af19-7601-b1a9-3151d41ac666
data: 2026-12-28 18:29
gate: "Em 3cc28870b2376cc364e49fb258078717b8359788, árvore limpa, TEST_CMD `tests/run-all.sh` executado por `nice -n 10 bash -c 'tests/run-all.sh'` com rc 0 e suite green em 23 etapas. Saída em /tmp/sdd-review-l8b.Sr1EMK/suite.log. Os sete Checks executados deram rc 0, com log em /tmp/sdd-review-l8b.Sr1EMK/checks.log. Revisão C com R1 a R3 pending."
reviewed_head: 3cc28870b2376cc364e49fb258078717b8359788
---

# Review — rodada r1 — Runner, sensores e chapéus

## TL;DR

Revisão completa da missão. Quatro defeitos reproduzidos dão origem a três incrementos. O fechamento pode consultar outra missão ou avançar a base para o commit de outro fetch. O baseline mascara a perda de uma âncora interna e o aceite recusa um nome que a CLI documenta. A divergência entre o quadro de planejamento e o extrato de aceite foi registrada no backlog.

## Nota da rodada

### Escopo e medições

- Diff completo de `0f34864a4459f77820ad8522a71ef50a549890d2` até `3cc28870b2376cc364e49fb258078717b8359788`, contra a base `main`, que coincide com `origin/main` no checkout. Revisão `full` pela skill `codereview` em Bash/Python, incluindo comandos executáveis em Markdown, sensores, documentação e artefatos de missão. As notas append-only ficaram fora da leitura e da varredura por instrução da missão.
- `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` → rc 0, sete células verdes. Saída em `/tmp/sdd-review-l8b.Sr1EMK/checks.log`. Os sete Checks foram medidos na árvore indicada em `reviewed_head`. A missão usa repositórios de teste, histórico, stubs e configuração efetiva. Sem declaração de insumos verificada, cada Check foi executado nesta rodada.
- `nice -n 10 bash -c 'tests/run-all.sh'` → rc 0, `suite green` em 23 etapas. Saída em `/tmp/sdd-review-l8b.Sr1EMK/suite.log`. Execução integral no SHA revisado, com árvore limpa e sem recibo de suíte reaproveitável para esse SHA.
- O leitor de riscos, a verificação do recibo de leitura independente, os quatro pares de chapéus e suas cópias, as 35 âncoras do backlog e as 1.080 âncoras de mutação passaram. A revisão de âncoras de mutação exercitou a aplicação dos mutantes e a validade das árvores, conforme `--anchors`.
- Os 13 títulos do plano correspondem literalmente ao handoff de EXEC e ao sensor `--resolved`. Para cada um, conferi o marcador no recibo e no arquivo atual, sua ausência no pai do recibo, a ancestralidade conserto → recibo → HEAD e o vínculo com a célula do incremento. A simulação de remoção e seus cinco controles pertencem às medições da execução.

| Check | Decisão | Medição e controles |
|---|---|---|
| I1 | Executado | `0 1`, rc 0. Deslocamento, exclusão, símbolo removido, marcador com âncora antiga, ref inválida e blob ilegível. Faltava o caso de remoção de link interno válido, achado 3. |
| I2 | Executado | `0 1`, rc 0. Descarte simples e ordenado, ordem inversa e outras mesclas, inclusive uma segunda mescla na mesma célula. Na amostra independente, seis linhas deram quatro ocorrências no nome final e dois IDs distintos. O prefixo ANSI deu zero correspondências. A orientação está no planner e no cabeçalho do sensor. |
| I3 | Executado | `0 1 0 1`, rc 0. Primeira execução sem fase, preparação, outra missão, branch divergente ou ambígua, F/R por concluir e condição obrigatória falha. A segunda falha reprova EXEC após o fim das pendências. A prova preserva os 36 arquivos, entrega os caminhos ao boot, recusa o checkout sujo na revisão e recusa aviso de outra missão no worker. |
| I4 | Executado | `0 1`, rc 0. Segundo vínculo incorreto, entradas externas nos dois inventários, âncora na segunda linha de status e remoção do segundo ADR. O segundo `--spec` é recusado. A forma de nome com barra não estava na matriz, achado 4. |
| I5 | Executado | `0 1`, rc 0. Duas provas de integração com base ocupada, preservação dos checkouts e recusa do cache com fetch falho. Os riscos do lookup inconclusivo e da troca de `FETCH_HEAD` foram reproduzidos, achados 1 e 2. |
| I6 | Executado | `0 1 0 1`, rc 0. Só IDs distintos e concluídos na mesma parte entram no boot. O relógio mede 29, 30 e 31 dias, histórico ausente ou inválido e renovação. O aviso conserva o rc anterior. |
| F1 | Executado | `0 1 1`, rc 0. Checkout atrasado consulta só o PR exato e avança ao tip. A prova em worktrees mede listagem e checkout. Repetição independente com a fixture de QA confirmou o PR 8 em `stale` e `control`. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"3cc28870b2376cc364e49fb258078717b8359788","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Riscos do plano

- I1, linhas 304–305 do plano. Os 12 probes comparam a árvore histórica, o working tree, o blob ilegível e o item marcado. Falta uma âncora válida por link interno que perde o alvo na árvore corrente. A fixture do achado 3 distinguiu perda nova de falha herdada.
- I2, linhas 306–307. O leitor recusa ordem inversa, segunda mescla, redirecionamento citado e captura mesclada com grep sem âncora. Contar casos distintos e desativar cor continuam obrigações do autor da célula, conforme o limite expresso no plano.
- I3, linhas 308–311. A matriz vincula branch, identidade e diário, e o worker verifica missão, rc e formato do aviso. A prova de sujeira mede separadamente o boot com 36 caminhos e a recusa do checkout na rota de revisão. A prova de falha remanescente verifica o rc do EXEC e a falha no log. O perfil de cópias diferencia Claude de Codex.
- I4, linha 312. Asserções de SHA, índice e blobs comprovam a recusa antes de aceitar qualquer ADR nos controles de vínculo, escopo e âncora. A linha não cobre o nome alternativo aceito pela CLI.
- I5, linha 313. A fixture cobre o fetch falho ao listar com a base ocupada e ao buscar uma missão sem correspondência parcial no checkout. Faltam a missão vizinha após fetch recusado e a troca de `FETCH_HEAD` entre o fetch próprio e a leitura do OID.
- I6, linhas 314–317. Os três boots medem a indicação de local aproximado. A confirmação dos dois commits ocorre antes de abrir conserto. A prova de loopback do QA mede os perfis via adaptador simulado. O gate continua aguardando os incrementos e a documentação declara a janela até a última suíte. O registro de sabotagem e a leitura independente têm provas pontuais do EXEC conforme o plano. Repeti o exemplo de QA pelo leitor real. `0/0` aprovou e as falhas 17 na regressão e 19 na jornada foram recusadas. O lembrete de terceiros inclui a ausência de histórico e preserva o rc.

### Secrets Detection

**Status** PASS. `regex` e `gitleaks` devolveram zero detecções e zero erros no diff examinado.

### Cobertura e documentação

- `bin/sdd` é exercitado pelos sensores de preflight, aprovação, fechamento, autonomia, health e worker. Os testes de leitura independente e de aceite exercitam `bin/sdd-plan-codex` e `bin/sdd-plan-anchors.py`. Os sensores de shell alterados entram em `tests/run-all.sh`, inclusive seus próprios controles.
- A cardinalidade dos ADRs está sincronizada entre ADR 0042, manual e chapéu. O README e o manual registram a fonte temporal do aviso de terceiros. A regra de loopback em `config/schema.md` declara a janela até o gate final. O quadro PLAN-AUTO da missão diverge do extrato, achado 5.
- A varredura de símbolos introduzidos ou órfãos encontrou chamadas para os novos helpers de runner e sensores. Usou busca de referências no repositório. A busca de dívida anterior ficou fora da revisão da missão.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A busca alternativa trata evidência inconclusiva como ausência e o baseline aplica critérios de existência diferentes entre as duas árvores. |
| Type Safety | A | As listas de ADR, os registros de fase, os identificadores de missão e os objetos Git têm validação de formato pertinente às interfaces de Bash e Python. |
| Error Handling | C | Uma falha de fetch permite selecionar a missão vizinha e uma leitura de FETCH_HEAD pode usar o resultado de outra operação. |
| Security | B | A operação de fechamento saiu do escopo do identificador solicitado e consultou o ticket de outra missão na fixture. O scanner de segredos passou. |
| Performance | A | A suíte permanece fora do intervalo entre incrementos pendentes e o lembrete usa apenas histórico local. O fetch de fechamento tem prazo explícito. |
| Test Coverage | C | Os controles existentes passaram pelos caminhos medidos. As quatro regressões confirmadas ficaram fora da matriz. |
| Documentation | B | O quadro PLAN-AUTO afirma que faltam medições que o extrato de aceite registra como concluídas. |
| **Overall** | **C** | Dois defeitos HIGH no fechamento e duas regressões MEDIUM em âncoras e aceite exigem correção. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Fetch inconclusivo para uma missão exata aciona o fechamento da vizinha. | `bin/sdd:393`, `bin/sdd:15351` |
| 2 | HIGH | Outro fetch pode trocar o OID e levar o fechamento a avançar a base para uma branch diferente. | `bin/sdd:15244`, `bin/sdd:15250` |
| 3 | MEDIUM | A perda de um link interno válido passa como violação herdada no baseline. | `tests/check-todo.sh:3198`, `tests/check-todo.sh:3282` |
| 4 | MEDIUM | Um ADR válido é recusado no aceite quando se usa o nome com barra inicial. | `bin/sdd:11151`, `bin/sdd:11284` |
| 5 | MEDIUM | O quadro PLAN-AUTO conserva estados do rascunho após a materialização das provas e o aceite. | `00-missao.md:66`, `00-missao.md:71` |

1. Repeti a fixture da seção F1 de QA com a missão exata no remoto local e apenas a vizinha no clone atrasado. Com fetch disponível, o fechamento consultou só o PR 8. Com o upstream indisponível e o stub da vizinha em `MERGED`, `sdd close 20261228-close-exact` retornou 0 e consultou só o PR 7. Com JIRA ligado e `acli` simulado, consultou `FIX-7` e declarou o ticket `Done`. O estado esperado é rc 1 e zero consultas ao PR ou ticket vizinho. A abreviação inequívoca `neighbor` permanece válida. O controle atual de fetch recusado não inclui vizinha. Logs `/tmp/sdd-review-l8b.Sr1EMK/close-review.log` e `close-review-jira.log` no mesmo diretório.
2. Na mesma fixture com fetch bem-sucedido, um wrapper transparente de Git executou um segundo fetch local entre o retorno do fetch de `main` e a resolução de `FETCH_HEAD`. O primeiro trouxe `3add84fc` com o PR 8. O segundo buscou `unrelated` e substituiu `FETCH_HEAD` por `096c11bb` com o PR 9. `sdd close` consultou apenas o PR 9 e avançou `main` para `096c11bb`, relatando fast-forward para `origin/main`. A aquisição do objeto precisa identificar o resultado do fetch da base. A proteção deve abranger a seleção da missão e o fast-forward. Log `/tmp/sdd-review-l8b.Sr1EMK/close-concurrent-fetch.log`.
3. Commitei um item apontando para `src/link.sh:20`, link relativo interno para `src/code.sh` com o símbolo válido na linha 20. `--anchors` mediu `1 measured, 0 off target` e rc 0. Removi o link da árvore de trabalho sem mexer no TODO. `--anchors` retornou rc 1. `--check TODO.md --baseline HEAD` devolveu rc 0 e `0 new shape violation(s) against HEAD (1 inherited)`. O leitor histórico só aceita modo regular e classifica o link válido como ausente antes de comparar. O conserto deve identificar a violação nova sem seguir ligações para fora do commit ou do repositório. O controle preexistente de link histórico externo permanece relevante. Receita `/tmp/sdd-review-l8b.Sr1EMK/anchor-link.sh`.
4. Em três repositórios descartáveis idênticos, um ADR foi emitido com `sdd adr new --spec`. Com `ADR_CHECK=block`, `sdd approve /20260102-approve` retornou 0 na base da missão, rc 1 no HEAD atual e deixou `aprovacao:` vazio. No HEAD atual, `sdd approve 20260102-approve` retornou 0. O novo validador deriva o caminho de `MISSION_DIR` e compara `docs/handoffs//20260102-approve/00-missao.md` com o `Spec:` canônico. A barra inicial já é aceita na CLI e o mesmo caminho normalizado deve ser usado ao verificar os vínculos de um ou mais ADRs. Receita `/tmp/sdd-review-l8b.Sr1EMK/approve-alias.sh`.
5. O quadro de `00-missao.md` marca c e d como pendentes e diz que `aprovacao:` permanece vazio. O próprio frontmatter traz aprovação humana. O extrato de aceite, linha 9, registra APTO e a execução dos três leitores. `python3 bin/sdd-plan-readback.py check docs/handoffs/20261228-l8b-runner-sensores-e-chapeus` retornou 0. **Tipo** comportamento documentado. O backlog pede sincronizar a evidência no relay antes de selar o plano para que a próxima fase consiga usar o quadro sem repetir a avaliação.

## Incrementos de conserto (R<n>)

| Incremento | Achado | Prova exigida |
|---|---|---|
| R1 | 1 | Recusa após fetch inconclusivo com vizinha presente. Preserva a missão exata com fetch válido, a abreviação inequívoca e a base ocupada. |
| R2 | 2 | Refaz a jornada sob a troca concorrente de FETCH_HEAD e mede PR consultado e HEAD final. Preserva as duas provas do fechamento entre worktrees. |
| R3 | 3 e 4 | Mede perda de âncora interna como nova e o aceite pela grafia com barra inicial. Preserva os controles de vínculo e escopo do aceite com dois ADRs. |

## O que virou incremento

~~~md
| R1 | simplificar e refazer a seleção de missão no `sdd close` (achado 1 da r1) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n=$(grep -c '^  ok    close rejects the neighboring mission after a failed exact fetch$' <<< "$o"); a=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); b=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r $n $a $b"` → `0 1 1 1` | pending | — |
| R2 | Fixar a origem do OID da base no fechamento (achado 2 da r1) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n=$(grep -c '^  ok    close uses the base fetched by this invocation with competing fetches$' <<< "$o"); a=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); b=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r $n $a $b"` → `0 1 1 1` | pending | — |
| R3 | Medir a perda de âncoras internas e aceitar o nome com barra em `sdd approve` (achados 3 e 4 da r1) | `o=$(bash tests/check-todo.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    anchors detect the removal of a valid internal symlink$' <<< "$o"); o=$(bash tests/check-gates.sh 2>&1); r1=$?; n1=$(grep -c '^  ok    approval accepts slash-prefixed mission names with declared ADRs$' <<< "$o"); echo "$r0 $n0 $r1 $n1"` → `0 1 0 1` | pending | — |
~~~

I5 (`341938bf`) abriu o caminho de consulta à base buscada. F1 (`dd5c0593`) mudou a precedência sobre a abreviação. R1 pede simplificar a seleção com as duas evidências à vista. O defeito novo é tratar falha de leitura como ausência confirmada. R2 trata a origem do OID em `close_fetch_base`, que F1 não alterou.

## O que foi refutado

- **Retomada de QA estratificada.** `run_phase` obtém `agent` de `pstep` e grava `phase` no diário. O rótulo gravado para as duas subetapas é `QA` com `agent=`, forma aceita por `preflight_resume_mission`. Medi rc 0 e a missão da branch nas duas entradas de uma fixture.
- **F1 só contaria marcas.** As duas marcas dependem de execuções de `sdd close` com Git local e stubs. A primeira exige a URL exata como única consulta, rc 0 e HEAD no tip remoto. A segunda exige preservação de checkout, as duas provas e os controles com fetch recusado. A jornada observada no Check é executável pela fixture.
- **SHA de leitura independente divergente.** `plan_sha256` é a impressão conjunta dos três artefatos normalizados, com o inventário de F/R. O verificador oficial retornou 0 no HEAD revisado. O espaço final em `approved_fixes: ` pertence ao formato do inventário vazio.
- **Retirada da suíte em série no extrato.** A arquitetura do plano manda deixar o pool interno decidir o paralelismo. A regra de uma invocação por vez é sobre as invocações externas.

## Achados fora de escopo

- **O aceite deixa as medições do PLAN-AUTO com status de rascunho** — achado 5 registrado no `TODO.md`, em *Comentário e registro*. A catraca foi atualizada a partir de `tests/check-todo.sh --count TODO.md`.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhuma.

**Should Fix (HIGH)**

- R1 e R2, com reproduções separadas no sensor de fechamento.

**Consider Fixing (MEDIUM/LOW)**

- R3 reúne as duas regressões pontuais. O item de documentação segue no backlog.

**Deferred (form)**

- `30-handoff-qa.md:34` — LOW em Documentation. A entrada de cronologia usa o SHA avaliado como rótulo do reteste. O frontmatter e a seção de estado identificam corretamente `c64edfa3` como a árvore avaliada. O reteste foi registrado em `3cc28870`. A redação pode explicitar a distinção sem alterar veredicto ou nota.

_Cost footprint — skill 2.30.6, três agentes por arquivo em oito lotes, zero verificadores e uma varredura. Os agentes usaram gpt-6.1-terra. Os trailers registraram 15 leituras integrais, com 2 a 11 chamadas por lote._
