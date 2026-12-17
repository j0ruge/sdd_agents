---
missao: 20261126-l5b-o-worker-e-os-verbos-dele
fase: REVIEW
rodada: 11
status: done
sessao: 01a2236b-46bb-7362-a548-f106231d28ce
data: 2026-11-28 15:51
gate: "`tests/run-all.sh` em 9c0b5e0e3f31a0ec8c16c8efe1241275e3db7451 com árvore limpa retornou rc 0, 21 etapas, 2577 linhas de asserção ok e suite green, 121 sondas do worker, 3 casos Codex em skipped. Em relação à r10, Documentation sobe de B para A, Overall cai de B para C. Code Quality, Error Handling, Security e Test Coverage ficam em B. A rodada para pela regressão em Overall e deixa R20–R23 pendentes."
reviewed_head: 9c0b5e0e3f31a0ec8c16c8efe1241275e3db7451
---

# Review — rodada r11 — O worker e os verbos dele

## TL;DR

O delta da r10 tem quatro achados confirmados, três altos. O produtor de `local/ci` pode tanto certificar um no-op quanto reprovar a suíte do kit por causa do local do snapshot. O item grill perde decisões e a retomada pode ficar presa a uma intenção antiga. Nota geral C e quatro incrementos, R20–R23. Nenhuma correção nesta rodada.

## Nota da rodada

Revisão delta com `/codereview:codereview base=f02f2be1f085c126740eea9a8339024cceeef6be`, de `f02f2be1f085c126740eea9a8339024cceeef6be` a
`9c0b5e0e3f31a0ec8c16c8efe1241275e3db7451`, com a QA e os achados da r10 em mãos. O range contém 20
arquivos. `checkpoint-notas.md` ficou fora da leitura e da varredura, conforme o boot.

- Produção e procedimento executável: `bin/sdd`, `bin/sdd-worker`, `bin/sdd-worker-ahead` e os blocos de `commands/sdd-worker.md`.
- Sensores: `tests/check-worker.sh`, `tests/check-worker-admission.py`, `tests/check-worker-ahead.py`, `tests/check-lang.sh` e `tests/check-mutation.sh`.
- Contratos e registros: `README.md`, `docs/pipeline.md`, `templates/delegation.md`, `KAIZEN_LOG.md`, `TODO.md`, catraca, plano, handoff de EXEC, checkpoint e r10.
- As reproduções usaram Git e processos locais com `gh` simulado. Nenhum status foi publicado de verdade. Não houve merge, pager do usuário ou lançamento de modelo.

### Secrets Detection

| Status | Scanners | Ocorrências | Erros |
|---|---|---:|---:|
| PASS | `regex`, `gitleaks` | 0 | 0 |

A pré-varredura cobriu 1.217 linhas acrescentadas em 19 arquivos. Nenhum segredo literal foi identificado.

### Verificação dos contratos e sensores

- O Check R13 está mapeado à admissão de `run` e `retry`. R14 e R15 medem o produtor e o consumidor da evidência. R16 e R17 exercitam os blocos documentados, e R18 e R19 medem, respectivamente, a jornada CLI de despacho e a invocação do pager.
- A leitura de Bash e dos formatos de Git e JSON não revelou falha de tipo nos contratos que mudaram. A distinção entre erro de transporte e resposta de negócio passa nos controles da recuperação. O estado válido `OPEN` em head novo está ausente da transição, como mostra o achado #4.
- A varredura de referências do delta não achou símbolo novo ou tornado órfão. Foram preservados os usos preliminares de `allows … merge --mission`, e o novo `--head` está no ponto da concessão final. Sem varredura de dívida antiga.
- O Markdown renderizou inteiros os cinco comandos do plano com pipes. O Kaizen atribui a medição da r9 a `1446b628`. README, pipeline e delegação descrevem autoria do `local/ci` por SHA e teto de custos conhecidos.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | O leitor de Markdown confunde a cerca do item de lista com a estrutura da seção real. |
| Type Safety | A | Os formatos de SHA, argumentos e campos JSON do delta mantêm validação explícita nos pontos de leitura. |
| Error Handling | B | O produtor admite um no-op e a recuperação não distingue uma intenção obsoleta de uma consulta inválida. |
| Security | B | A evidência de prontidão perde integridade quando o status fica verde sem suíte ou o item grill passa sem ler o corpo. |
| Performance | A | A varredura de marcadores não apresentou regressão nas amostras do delta e não há repetição de suíte no mesmo ato. |
| Test Coverage | B | As sondas de R14, R15 e R17 não atingem os quatro regimes reproduzidos. |
| Documentation | A | Os comandos renderizam intactos e os limites de gasto e o SHA medido foram alinhados às provas. |
| **Overall** | **C** | Três falhas altas foram reproduzidas em duas exigências anteriores ao merge, além da parada na retomada. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | `review-ci` publica `local/ci success` para um comando que contém só comentário. | `bin/sdd:6792–6799`, `bin/sdd-worker:1634–1644` |
| 2 | HIGH | O snapshot sob `/tmp` invalida a suíte do kit quando `/var/tmp` não é gravável e não se informou uma raiz externa para a sonda. | `bin/sdd-worker:1626–1641` |
| 3 | HIGH | Uma cerca em lista pode ocultar a seção real do grill e liberar o respectivo item sem ler o corpo do PR. O mesmo leitor também apaga blocos de código que fazem parte de uma escolha. | `bin/sdd-worker:1935–1955`, `bin/sdd-worker:1965–1976` |
| 4 | MEDIUM | Se o head muda entre a intenção e a escrita, a retomada de um PR ainda aberto e sem merge fica presa à intenção antiga. | `commands/sdd-worker.md:676–679`, `commands/sdd-worker.md:701–729` |

1. **Comando sem suíte.** Em repo descartável, `sdd-worker review-ci <missão> 1` rodou a suíte válida com rc 0, evento `pending,success` e marca de execução. Só espaços deu rc 1 e apenas `pending`. Só o comentário de configuração `# suíte ainda não configurada` deu rc 0 e `pending,success`, sem a marca. A regra compartilhada em `_test-cmd-check` não reconhece esse caso. A próxima sonda deve medir publicação e leitura no item `local/ci` de `pr-ready`, incluindo o controle válido.
2. **Suíte real no snapshot.** Executei o mesmo verbo com o bloco exato `writer: the real ledger is refused to a temp checkout` de `tests/check-autonomy.sh` como suíte versionada numa fixture. Sem sobrescrever `TMPDIR` nem `SDD_MUTATION_FIXTURE_ROOT`, neste sandbox `/var/tmp` é não gravável e o fallback colocou a testemunha de fora dos temporários dentro do snapshot sob `/tmp`. Três controles passaram. O controle de escrita legítima esperava `3 silent 1`, veio `1 refused 0` e o produtor registrou `pending,failure` com rc 1. A sonda não pode ser pulada para obter verde. Exercitar o mesmo mundo e manter a separação entre a árvore testada e os insumos da suíte.
3. **Decisões do grill.** Uma missão com exemplo cercado aberto por marcador de lista, seguido por seção real, renderizou exatamente um título de decisões em CommonMark. O `pr-grill` da base emitiu a decisão. O do head respondeu rc 0 sem texto, e o próprio `pr_grill_ready` retornou 0 com zero consultas ao corpo. Em outra missão, a base conservou um bloco de código com os valores da decisão e o head devolveu só a frase acima. O critério do PR deve reconhecer o título real e comparar a escolha completa, sem confundir exemplo de outra seção com evidência.
4. **Intenção obsoleta.** Executei `merge_checked` e `merge_recovery` extraídos do comando. O stub escreveu um novo head ao receber o merge comparado ao head antigo. O merge devolveu rc 1 com uma intenção registrada. O PR original permaneceu `OPEN`, sem merge, e duas retomadas devolveram rc 3 e saída vazia com a mesma intenção pendente. Com o mesmo SHA, os controles devolveram `retry` para PR aberto e `postmerge` para merge confirmado. A saída segura para head novo deve revalidar o mesmo lote desde orçamento, revisão e consentimento, sem confirmar merge antigo nem saltar para o sucessor.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R20 | #1 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    merge requires local ci on the tested head$' <<< "$o")" = 1 ] && grep -c '^  ok    local ci rejects commands containing only comments$' <<< "$o"` → `1` |
| R21 | #2 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    local ci requires real tests on stable head content$' <<< "$o")" = 1 ] && grep -c '^  ok    local ci runs the kit suite in a supported snapshot$' <<< "$o"` → `1` |
| R22 | #3 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    worker uses fresh thread evidence and actual grill decisions$' <<< "$o")" = 1 ] && grep -c '^  ok    worker preserves real grill decisions across markdown fences$' <<< "$o"` → `1` |
| R23 | #4 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    worker recovers postmerge after a lost merge response$' <<< "$o")" = 1 ] && grep -c '^  ok    worker recovers a stale merge intent before rerunning the gates$' <<< "$o"` → `1` |

## O que virou incremento

- R20 (#1) — Comentários não publicam sucesso nem habilitam o item local/ci. A suíte real no SHA, inclusive se precedida de comentário, ainda publica e é aceita.
- R21 (#2) — Com /var/tmp indisponível, a sonda real do ledger conserva os controles e review-ci publica o resultado no SHA testado.
- R22 (#3) — Exemplo cercado dentro de lista não oculta escolhas. Blocos pertencentes à decisão são preservados e o item grill recusa corpo incompleto.
- R23 (#4) — Com PR aberto e sem merge no head novo, encerrar a intenção antiga de forma rastreável e retornar aos gates e ao consentimento do novo SHA, sem avançar o lote.

Verificação dos fechamentos anteriores na suíte desta rodada.

- R13 — `58440eff`, marcador `runner admission revalidates delegation and cap after gates` presente uma vez.
- R14 — `cc349c5e`, marcador `local ci requires real tests on stable head content` presente uma vez.
- R15 — `484f9496`, marcador `worker uses fresh thread evidence and actual grill decisions` presente uma vez.
- R16 — `ccbacbbd e 055a0dad`, marcador `worker decisions bind grants and current git identities` presente uma vez.
- R17 — `87dcf28c`, marcador `worker recovers postmerge after a lost merge response` presente uma vez.
- R18 — `97dab4ba`, marcador `ahead planning counts container relative owner headings` presente uma vez.
- R19 — `c7061447`, marcador `worker pager checks the invocation that sends the event` presente uma vez.

## O que foi refutado

- O falso verde com **só espaços** da r10 não se repetiu. O mesmo teste que confirmou o novo caso só com comentários deixou o status em `pending` e retornou 1 para espaços.
- Suspeita de que o novo clone recusaria todo worktree vinculado. Executei `ci_snapshot` em Git 2.43.0 contra repositório principal e vinculado, ambos locais e descartáveis. Os dois retornaram 0. A falha confirmada é a do regime de teste do ledger, não da abertura de worktree vinculado.
- A retomada após resposta perdida não foi descartada. Com PR mergeado no SHA anotado, o próprio bloco executado devolveu `postmerge` com SHA e base corretos. A parada em #4 é o caso diferente de uma intenção não consumada, com PR que continuou aberto.
- A extensão para títulos em listas manteve os controles da QA anteriores ao despacho. Em 3.120 combinações diferenciais de parágrafos, listas, cercas, HTML e recuos no parser de títulos do pedido, nenhum caso em que a base coincidisse com CommonMark passou a divergir no delta. Isso não é uma validação completa do Markdown.

## Achados fora de escopo

Nenhum achado novo fora de escopo. O arquivo de achados e sua catraca ficaram intactos.

## Pendências / Decisions for a Human

Overall caiu de B para C. A rodada encerra pela regressão, com os quatro incrementos pendentes e sem publicação ou merge. Não há decisão de produto nova. A aplicação do trecho proposto ao changelog da skill continua com o mantenedor.

### Recommended Actions

**Must Fix (CRITICAL)**

_Nenhum._

**Should Fix (HIGH)**

- Fechar R20–R22 com evidência no caminho público, antes de publicar status ou avançar para merge.

**Consider Fixing (MEDIUM/LOW)**

- Fechar R23 preservando a retenção de respostas ambíguas, o aceite do head e a obrigação de pós-merge.

_Cost footprint — codereview v2.27.38 no caminho pedido. A instalação Claude consultada registra v2.30.2. Dois agentes gpt-6.1-terra na análise por arquivo, com 4–16 chamadas e três arquivos lidos integralmente, e um agente do mesmo modelo na varredura de nove chamadas. Custo faturado indisponível._
