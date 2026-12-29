---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 6
status: done
sessao: 01a2c22e-af09-7cf2-a367-dea3f5ef35d9
data: 2026-12-29 11:32
gate: "Em 559baaef790c46ec399009060047b81dcba4cb6f, árvore limpa, TEST_CMD `tests/run-all.sh` reutilizado do runner, rc 0 e suite green em 23 etapas (/home/joruge/repos/sdd_agents-l8b/.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261229-111453-mS9DEx.log). `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` avaliou 17 Checks, rc 0 (/tmp/sdd-l8b-review-r6.6QLcpk/checks.log). Test Coverage A no escopo decidido de I5. Documentation e Overall B pela falta do recibo da busca de referências na r5. Todos os critérios estritos em A."
reviewed_head: 559baaef790c46ec399009060047b81dcba4cb6f
---

# Review — rodada r6 — Runner, sensores e chapéus

## TL;DR

A r6 confirmou a correção do manual e reavaliou I5 no escopo aceito. Test Coverage
subiu de B para A. Documentation e Overall ficaram em B porque a r5 publicou
uma conclusão de varredura sem recibo que permita conferi-la. O achado foi para o
backlog. Nenhum incremento novo.

## Nota da rodada

### Escopo e medições

Usei a skill `codereview` com `base=b86e13bc92b3af1acbba449555c92e15f9802e17`.
O delta até `559baaef790c46ec399009060047b81dcba4cb6f` tem cinco arquivos,
301 linhas adicionadas e cinco removidas. Dois verificadores leram 118 unidades
em quatro arquivos. Para respeitar a instrução de boot, usei as duas notas inlinadas
como evidência do histórico e excluí `checkpoint-notas.md` do diff textual,
da seleção de unidades e da varredura de segredos. Conferi o handoff de QA,
com foco em F4, na listagem com base ocupada e nos limites registrados.

| Commit | Papel no delta |
|---|---|
| `5e52317c` | Publica a r5 e os dois achados então abertos. A catraca subiu de 36 para 38. |
| `559baaef` | Registra a decisão de I5 como limite aceito e corrige o manual. A catraca voltou a 36, valor confirmado por `bash tests/check-todo.sh --count TODO.md`. |

O `TEST_CMD` configurado é `tests/run-all.sh`. Reaproveitei exclusivamente a
execução do runner em `559baaef790c46ec399009060047b81dcba4cb6f`.
O log `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261229-111453-mS9DEx.log`
mostra 23 etapas e `suite green` (rc 0 informado no boot). Conferi o SHA e
`GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all --ignore-submodules=none`
antes de editar. A prova da suíte corresponde à árvore revisada.

`nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus`
retornou rc 0 nesse mesmo SHA. `verified_inputs` ficou vazio. A decisão
`executed` registra a execução das células. As saídas de sensores reaproveitadas
vieram da suíte verde do mesmo SHA, como consta no log. Nenhuma célula
reaproveitou um resultado de rodada anterior.

| Check | Decisão e origem dos sensores | Esperado | Obtido | rc |
|---|---|---|---|---|
| I1 | Executado. `check-todo.sh` (saída da suíte). | `0 1` | `0 1` | 0 |
| I2 | Executado. `check-checkpoint.sh` (saída da suíte). | `0 1` | `0 1` | 0 |
| I3 | Executado. `check-preflight.sh` (saída da suíte), `check-worker.sh` (rodou nesta chamada). | `0 1 0 1` | `0 1 0 1` | 0 |
| I4 | Executado. `check-gates.sh` (saída da suíte). | `0 1` | `0 1` | 0 |
| I5 | Executado. `check-gates.sh` (saída da suíte). | `0 1` | `0 1` | 0 |
| I6 | Executado. `check-autonomy.sh` (saída da suíte), `check-health.sh` (rodou nesta chamada). | `0 1 0 1` | `0 1 0 1` | 0 |
| F1 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1` | `0 1 1` | 0 |
| R1 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1` | `0 1 1 1` | 0 |
| R2 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1` | `0 1 1 1` | 0 |
| R3 | Executado. `check-todo.sh` (saída da suíte), `check-gates.sh` (rodou nesta chamada). | `0 1 0 1` | `0 1 0 1` | 0 |
| R4 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1 1 1` | `0 1 1 1 1 1` | 0 |
| R5 | Executado. `check-todo.sh` (saída da suíte). | `0 1 1` | `0 1 1` | 0 |
| F2 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1` | `0 1 1 1` | 0 |
| R6 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F3 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1` | `0 1 1 1` | 0 |
| R7 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F4 | Executado. `check-gates.sh` (saída da suíte). | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R7","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F4","head":"559baaef790c46ec399009060047b81dcba4cb6f","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Riscos ligados aos Checks

`nice -n 10 bash /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --risks docs/handoffs/20261228-l8b-runner-sensores-e-chapeus`
retornou rc 0. Conferi os riscos de `01-plano.md:304–317` com as asserções
dos sensores e os limites da entrega.

- **I1 (304–305).** `tests/check-todo.sh:2450–2499` distingue ausência do
  caminho e objeto histórico ilegível. O deslocamento e a remoção do símbolo
  dão violação nova, inclusive com o marcador até a âncora ser corrigida.
  R3 e R5 cobrem links simbólicos internos e cadeias profundas.
- **I2 (306–307).** `tests/check-checkpoint.sh:3696–3718` aceita o descarte
  ordenado e conserva a guarda sobre as mesclas e a ordem inversa. A célula
  exige o rc e conta exatamente uma marca sem cor e ancorada. O nome designa
  o grupo que acumula os controles. Na amostra da regra de contagem, a marca
  ancorada contou cinco linhas sem cor e a seleção do ID no nome final, com
  deduplicação, contou dois casos. O ID no nome de grupo e a linha com ANSI
  ficaram fora da seleção (`/tmp/sdd-l8b-review-r6.6QLcpk/marca-i2.log`).
- **I3 (308–311).** `tests/check-preflight.sh:3853–3963` mede fase própria,
  identidade e branch, preserva as 36 sobras e recusa a revisão do checkout sujo.
  O segundo vermelho reprova em `gate_EXEC` após encerrar o fix. Os controles
  de cópia defasada cobrem a ausência, a divergência e a cópia sincronizada.
  `tests/check-worker.sh:8890–8974` exige uma chamada do runner no caso válido
  da missão e zero nas recusas. O plano conserva a prova integrada de campanha
  como pendência, com os controles desta missão medidos nas fixtures.
- **I4 (312).** `tests/check-gates.sh:5957–6027` rejeita o vínculo errado,
  alterações externas no índice, na árvore ou após checkout e âncora em linha
  mutável. Nos negativos confere HEAD, blobs e ausência de selo. No positivo
  confere o conjunto exato de arquivos e os dois ADRs aceitos.
- **I5 (313).** `tests/check-gates.sh:8732–8779` exige o OID buscado e somente
  as duas provas previstas, por ancestralidade da base e por PR integrado.
  Fetch falho com cache produz zero linhas. Os snapshots preservam os dois
  checkouts. R2 cobre o fetch concorrente que troca a ref de acompanhamento
  e R6 cobre refspec restrito. A decisão do dono exclui a configuração com
  quebra de linha e a troca de upstream durante o comando, inclusive quando
  a saída atribui à base um commit exclusivo de outra ref.
- **I6 (314–317).** `tests/check-autonomy.sh:8019–8023` mede o mesmo local
  e os mesmos IDs nos três chapéus, exclusões e zero chamadas extras de suíte.
  A confirmação dos hunks e a anotação sem literal são procedimentos dos
  chapéus. O reteste de QA registra a janela de loopback até o gate final.
  `tests/check-health.sh:857–861` exige aviso offline no vencimento ou com
  referência não comprovada, preservando o rc. Os controles cobrem os dias 29,
  30 e 31 e a leitura inválida ou ausente.

### Secrets Detection

| Scanner | Ocorrências | Resultado |
|---|---:|---|
| `regex` e `gitleaks` | 0 | `PASS` em quatro arquivos e 299 linhas adicionadas. Os scanners retornaram sem erros. |

Usei `git diff b86e13bc92b3af1acbba449555c92e15f9802e17...HEAD --unified=0 -- . ':(exclude)docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint-notas.md'`
com `bash /home/joruge/.agents/skills/codereview/scripts/scan_secrets.sh`.
O recibo está em `/tmp/sdd-l8b-review-r6.6QLcpk/secrets.json`.

### Cobertura e sincronização

| Arquivo | Sensor ou evidência |
|---|---|
| `docs/pipeline.md:1094–1108` | O teste com `GIT_TRACE` confirmou o exemplo do manual. Com upstream local acessível, `20261228-close` fez um fetch, retornou rc 1 e não consultou PR ou Jira. As seis formas inválidas testadas retornaram rc 1 com zero fetches e zero consultas. ID exato, ID com barras e `neighbor` retornaram rc 0, consultando somente PR 7 e FIX-7. |
| `docs/pipeline.md:1092–1096`, `TODO.md:352` no SHA revisado | A fixture de base ocupada confirmou a prova normal e reproduziu a atribuição indevida no limite aceito. Os dois caminhos preservaram os HEADs e consultaram só PR 8 e FIX-8. |
| `40-review-r5.md` | Os 17 registros de Check são idênticos aos do log original da r5, na mesma ordem. O registro de varredura de referências ficou sem prova identificável. |
| `checkpoint.md` | O delta alterou apenas a data. As 17 células concluídas conservam os Checks e os SHAs. |

A revisão do delta comparou admissibilidade de entrada, falha de lookup, alcance de
PR e Jira e custo de fetch. A correção é de orientação ao operador e não altera
a interface implementada. `git diff b86e13bc92b3af1acbba449555c92e15f9802e17...HEAD -- bin tests`
ficou vazio. A busca restrita pela redação anterior sobre zero fetch e seleção
exata teve zero ocorrências. A verificação de código sem uso no delta não
teve símbolos de produção a examinar.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta preserva o fluxo exercitado pelo CLI e separa no manual o formato da busca por correspondência exata. |
| Type Safety | A | Os controles separam formato inválido, prefixo sintaticamente válido e ID exato, com o slug por letra preservado. |
| Error Handling | A | As recusas medidas em R7 e F4 não consultam PR nem Jira e preservam HEAD. |
| Security | A | As seleções válidas consultaram somente os identificadores da missão selecionada. A varredura de segredos retornou zero ocorrências no recorte. |
| Performance | A | O prefixo com formato válido fez um fetch e as seis entradas inválidas fizeram zero fetches. O delta preserva o caminho medido em QA. |
| Test Coverage | A | Os 17 Checks passaram e a suíte verde do SHA revisado teve 23 etapas. I5 demonstra as duas provas e a recusa do cache após falha no escopo vigente. |
| Documentation | B | O manual corrigiu a divergência da r5. A conclusão histórica sobre referências antigas ficou sem uma busca auditável. |
| **Overall** | **B** | R7 e F4 seguem verificados. A decisão de I5 delimita a cobertura e a lacuna restante está no registro de uma medição. |

A comparação com a r5 distingue correção de mudança de escopo. `559baaef`
corrigiu a divergência de prosa ao descrever o formato e a correspondência.
A atribuição indevida de I5 persiste pela mesma causa e saiu do escopo decidido.
A cobertura subiu pela prova dos casos admitidos, com a contraprova preservada.
O achado sobre a auditabilidade da r5 tem outra causa e incide somente na
Documentação.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O relatório afirma que as antigas asserções e o Check substituído não têm referência fora do registro histórico. Falta o recibo com padrões, escopo e total para verificar o resultado. | `40-review-r5.md:141–143` |

O verificador marcou o achado 1 como `behavior` por ausência de evidência.
Conferi os recibos em `/tmp/sdd-l8b-review-r5.J0hl8A/` e as buscas preservadas
em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/REVIEW-20261229-103804-3fc2d64e.stream.jsonl`.
A trilha tem 73 chamadas e 73 retornos. A busca candidata por abreviações
consultou o backlog. Os recibos da suíte, dos Checks e da varredura de
segredos estavam presentes. Nenhum dos recibos localizados permite conferir
a conclusão sobre referências. A triagem está em
`/tmp/sdd-l8b-review-r6.6QLcpk/auditoria-varredura-r5.log`. O impacto é a
necessidade de reabrir a investigação para auditar uma afirmação histórica.

O limite do achado 1 da r5 também foi confirmado. R2, R4, F2, R6 e F3
tratam da procedência do OID e da leitura do upstream em `close_fetch_base`.
O estado que ainda falta distinguir no cenário excluído é o OID que veio
do fetch e o OID da ref que dá nome à prova. Na variante com quebra de linha
em `branch.main.merge`, o fixture imprimiu `Aux-only finding ... in main`,
com ancestralidade rc 1 em `main` e rc 0 em `aux`. O controle normal imprimiu
só `Integrated finding`. A instrução de confirmar o conserto na base antes
de remover o item explicita o limite operacional. Evidência em
`/tmp/sdd-l8b-review-r6.6QLcpk/close-occupied-proof.log` (reprodução rc 0).

## Incrementos de conserto (R<n>)

Nenhum. O achado desta rodada é de documentação e foi registrado na fila de
achados. O cenário de I5 tem decisão registrada em `559baaef`.

## O que virou incremento

- **R7**, `7780ce59`. Check `0 1 1 1 1`. A seleção exata e a listagem
  normal com base ocupada continuam verdes no sensor. F1, R1, R4, R7 e F4
  trataram da seleção da missão após busca parcial, ausente ou inconclusiva.
- **F4**, `c056deb8`. Check `0 1 1 1 1`. Repeti
  `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-f4.yHiO2A/close-incomplete-date.sh`
  (rc 0). A data isolada, a data seguida de hífen e a abreviação datada
  retornaram rc 1 com zero consultas. O ID completo e o slug retornaram
  rc 0 e consultaram somente o PR 7 e o FIX-7. Os cinco casos preservaram HEAD.

## O que foi refutado

- O segundo achado da r5, que dizia que o manual atribuía correspondência
  exata também a slugs e prometia zero fetch para qualquer ID incompleto,
  fechou em `559baaef`. O comando
  `nice -n 10 timeout 40 bash /tmp/sdd-l8b-review-r6.6QLcpk/close-reachable.sh`
  retornou rc 0. O teste confirmou a seleção por slug, a recusa após um
  fetch para o exemplo `20261228-close` e a recusa pré-fetch para formato
  inválido. Saída em `/tmp/sdd-l8b-review-r6.6QLcpk/close-reachable.log`.
- A hipótese de que a contraprova de I5 também afeta o controle normal foi
  refutada pela fixture com `branch.main.merge=refs/heads/main`, que listou
  apenas o conserto cuja ancestralidade na base estava comprovada.
  Comando `nice -n 10 timeout 40 bash /tmp/sdd-l8b-review-r5.J0hl8A/close-occupied-proof.sh /tmp/sdd-l8b-review-r6.6QLcpk`.

## Achados fora de escopo

- **A revisão registra busca de referências sem recibo verificável** —
  registrado em `TODO.md`. A r5 já registrava ausência de recibo análogo na
  r4. O retorno da lacuna obriga a repetir a investigação para conferir a
  alegação de ausência. O item se refere ao registro auditável nas revisões.
- **O `sdd close` atribui à base a prova de um commit de outra ref** —
  o registro decidido de `559baaef` preserva a contraprova e a decisão do dono.

## Pendências / Decisions for a Human

A decisão sobre a listagem de I5 está registrada em `TODO.md`. Uma eventual
reabertura cabe ao dono. Nenhuma decisão pendente para a r6.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Guardar comando, recorte e resultado da varredura de referências, inclusive
  quando ela retorna zero, no item de backlog do achado 1.

**Deferred (form)**

Nenhum.

**Outside scope (tracker)**

- O achado de prosa foi registrado na fila. A decisão da listagem de I5 permanece
  no registro decidido.

_Custo da rodada. Skill 2.30.6, dois verificadores gpt-6.1-terra, 118 unidades,
18 chamadas dos verificadores, zero agentes por arquivo e zero arquivos de
produção no delta. Busca de nomes antigos em linha, restrita à redação alterada._
