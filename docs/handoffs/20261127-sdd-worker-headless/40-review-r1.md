---
missao: 20261127-sdd-worker-headless
fase: REVIEW
rodada: 1
status: done
sessao: 01a23dcb-e970-7853-8676-2edc0025c9ac
data: 2026-12-03 18:48
gate: Em 1d0aad6ea37139e7a61f4e05c8ae1cf6a7bd7d72, tests/run-all.sh → suite green em 21 etapas, rc 0 e árvore limpa na medição. I1 e I2 verdes no replay. Error Handling e Test Coverage abaixo de A, com R1 e R2 pendentes.
reviewed_head: 1d0aad6ea37139e7a61f4e05c8ae1cf6a7bd7d72
---

# Review — rodada r1 — Operar uma campanha SDD full sem manter um terminal aberto

## TL;DR

A revisão completa reproduziu seis achados e abriu R1 e R2. Os dois Checks concluídos e a suíte passaram. Os dois achados de prosa foram para o backlog.

## Nota da rodada

Revisão `FULL` de `1b1d1d07ae65815e23ce1015389d2bcd70227ac9` a `1d0aad6ea37139e7a61f4e05c8ae1cf6a7bd7d72` na branch `feat/sdd-worker-headless`.
`bash tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md` → rc 0, I1 e I2 imprimiram `green`, com dois Checks `done` executados nesse HEAD.
No mesmo HEAD e com árvore limpa, `tests/run-all.sh` terminou com `suite green`, 21 etapas, rc 0. O lint do kit foi executado.

`python3 -B tests/check-worker-headless.py lifecycle` → rc 0. O dono publicado coincidiu com `show` e a tentativa por alias retornou 75. A sessão avançou depois que o lançador saiu, recebeu `TERM`, registrou o aviso e retomou após a morte do modelo. A fixture observou o runner do checkout e reconciliou o efeito uma vez.

`python3 -B tests/check-worker-headless.py full` → rc 0. O trace confirmou `EXEC1 < PLAN2 < retorno de EXEC1`, com o primeiro EXEC vivo na barreira e o relay em outro worktree. Os dois PRs de missão e o PR de acompanhamento passaram pelo remoto Git local. Cada SHA revisado foi o segundo pai do merge correspondente. As duas paradas da fixture entregaram um aviso e preservaram o estado remoto desde a fronteira verificada.

| PR da fixture desta revisão | Head revisado | Merge local |
|---|---|---|
| L1 | `5b556b48e60845f90109c29bde81adc42e763024` | `b00ae0714a692cb11ba49815c0dd41a97deeb6af` |
| Acompanhamento de L1 | `9e078c1f5271323e608f4dcede6fc48d5e748e74` | `4b62b95f23be4dbd84b1c9e8a14068cd0d3477eb` |
| L2 | `b1968621c9eb3cda16f9f8aa885d6d6fdda7e276` | `50c79b010f9d172aaf3084adbc0958d0e9eb28a1` |

**Vínculos de risco.**

- **Efeito perdido, I2.** O Check mede recuperação pelo PR e pelo head registrados. O remoto confirma os merges de L1 e do acompanhamento antes de devolver erro e as asserções finais contam um merge por PR. A suíte da base também mede a recusa pontual de `merge_recovery`. No fluxo headless, falta a asserção que exige manter a intenção e registrar o motivo específico quando a consulta do efeito fica inconclusiva, com zero mutações seguintes. Achado 3.
- **Recebimento do aviso, I1.** `tests/check-worker-headless.py:247` e `:266` leem o destinatário local e conferem os campos e o diagnóstico. `require_headless` verifica stdin em EOF, ausência de terminal controlador e ausência das duas variáveis de sessão gráfica. O canal operacional fica para o piloto, conforme o aceite.
- **Autorização operacional, I2.** A fixture assina a delegação e aciona os verbos reais. A fila conserva TODO-3 e a issue 103, mas falta verificar a prestação de contas do gasto conhecido e da exceção assinada no resultado final. Achado 4. O piloto exige autorização do mantenedor.

### Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 16 | 1690 | 0 | 0 |

### Cobertura e escopo

| Arquivo | Prova ou verificação |
|---|---|
| `bin/sdd-worker` | `tests/check-worker-headless.py` e `tests/check-worker.sh` passam pelo verbo público, pela delegação e pela publicação. |
| `bin/sdd-coordination.py` | `lifecycle` usa processos, sinais e locks reais. `tests/check-coordination.sh` passou na suíte. A queda do supervisor expôs a lacuna do achado 1. |
| `tests/check-worker-headless.py`, `tests/check-worker.sh` | A suíte executa os dois cenários. Os controles em fixture isolada distinguem as lacunas dos achados 1–4. |
| `commands/sdd-worker.md`, `docs/pipeline.md` | A ligação do procedimento com a entrada, o diretório de estado e o PATH foi validada. A consulta de posse depende de R1 na queda do supervisor. |
| Artefatos da missão e backlog | Missão, plano, aceite, checkpoint, handoff de EXEC, trechos de QA fornecidos no boot, spec, `TODO.md` e baseline conferidos. |

A varredura dos símbolos acrescentados e órfãos no diff, com inspeção das referências no repo e ferramentas `ruff` e `vulture` disponíveis, apresentou zero achados. A revisão usou os trechos de QA do boot e o replay. O diário de checkpoint ficou restrito ao registro da rodada.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A entrada reutiliza o helper de coordenação e os verbos de autoridade, com caminhos de lançamento e supervisão explícitos. |
| Type Safety | A | A leitura de metadados verifica o tipo e a identidade do processo, e o modelo vem dos termos copiados e validados. |
| Error Handling | B | A posse após a queda perde a identidade consultável, e a recusa tardia gera um diagnóstico de saída contraditório. |
| Security | A | A posse permanece exclusiva na queda do supervisor, a recusa tardia evita a sessão paga e os dois scanners apontaram zero credenciais. |
| Performance | A | A admissão usa flock sem espera por outro dono e os cenários confirmam sobreposição entre EXEC e PLAN. |
| Test Coverage | B | Os sensores passam, mas faltam asserções para queda do supervisor, recusa na admissão e dois vínculos de I2. |
| Documentation | B | As instruções copiáveis do plano falham no shell e o estado de aprovação está contraditório no artefato da missão. |
| **Overall** | **B** | O fluxo principal e as paradas originais passaram. R1 e R2 registram as condições de recuperação e evidência que ainda faltam. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Se o supervisor morre sozinho, a sessão continua com a trava e o operador perde a identificação verificável de quem a mantém. | `bin/sdd-coordination.py:489`, `:619`, `:635` |
| 2 | MEDIUM | Expiração entre a validação inicial e a admissão envia `delegation-refused` e registra uma saída bem-sucedida do Codex que não foi iniciado. | `bin/sdd-worker:2435`, `bin/sdd-coordination.py:538` |
| 3 | MEDIUM | O Check de I2 deixa a parada com leitura inconclusiva durante a reconciliação fora do cenário medido. | `tests/check-worker-headless.py:725`, `:1085` |
| 4 | MEDIUM | O Check de I2 valida os itens fora da fila, mas termina com subtotal conhecido e exceção assinada ausentes da prestação de contas. | `tests/check-worker-headless.py:835`, `:1014` |
| 5 | MEDIUM | As aspas escapadas nos comandos do plano viram caracteres do caminho e impedem a verificação. Achado de prosa. | `docs/handoffs/20261127-sdd-worker-headless/01-plano.md:70` |
| 6 | LOW | A prosa declara aprovação pendente depois de a aprovação humana ser registrada. Achado de prosa. | `docs/handoffs/20261127-sdd-worker-headless/00-missao.md:47` |

1. Em repo Git descartável, iniciei pelo verbo público, observei `CHECKOUT-OWNER` e matei o supervisor por pidfd. O Codex de fixture continuou vivo. `show` retornou rc 0 sem saída, e `headless` retornou rc 75 citando o PID morto. O controle liberou o processo órfão e recuperou a posse com o mesmo comando. Enquanto ele persistia, a consulta indicada para uma parada segura não identificava o processo que ainda conduzia a campanha.
2. Na mesma reprodução, o relógio avançou ao surgir o metadado de posse. O primeiro grant passou, a segunda verificação encontrou `expired`, e o destinatário recebeu exatamente um `delegation-refused`. O Codex de fixture registrou zero invocações. O log juntou o motivo `expired` a `Codex campaign session exited with rc 0`. O controle com delegação válida invocou o Codex uma vez, com saída zero e zero avisos. O rc 0 do lançador confirmou a posse inicial, como documentado.
3. Em cópia descartável da fixture, o remoto de teste integrou L1 e recusou somente a consulta posterior ao mesmo PR. `merge_recovery` devolveu rc 3 com o PR e o SHA. O cenário positivo caiu por asserção e o destinatário recebeu `codex-exit`. Houve zero mutações após a leitura e zero handoffs de L1. O Check atual mede os outros motivos de parada e não exige que o fluxo headless retenha o motivo desta leitura e a intenção sem confirmação.
4. Rodei `full` no mundo positivo com a fixture preservada para inspeção. `sdd-worker budget` reportou `campaign known US$ 0.00 of 10.00`, 14 sessões de custo desconhecido e ausência de estimativa. A linha final do diário apontou TODO-3 e issue 103. A linha final e os handoffs de L1 e L2 continham zero declarações do subtotal e da exceção assinada. O Check saiu com rc 0.
5. Copiei o `--check` com as barras do plano e medi `checkpoint not readable`, rc 94. O mesmo comando com `"$cp_missao"` usado como aspas de shell leu os dois incrementos, rc 0.
6. Comparei a frase `Aprovação pendente` com `aprovacao: humano-2026-12-03` no mesmo arquivo e com o commit `facaf28c`, que registra a aprovação humana.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1 | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    supervisor loss keeps a verifiable owner and allows safe recovery' <<< "$o"; then echo green; else echo red; fi` → `green` |
| R2 | 2–4 | `if a=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    delegation refusal after ownership records one stop without a success exit' <<< "$a" && b=$(python3 -B tests/check-worker-headless.py full) && grep -Fxq '  ok    ambiguous merge recovery retains the intent and stops before another mutation' <<< "$b" && grep -Fxq '  ok    final report records known spend and signed cost exception' <<< "$b"; then echo green; else echo red; fi` → `green` |

## O que virou incremento

- `R1` exige uma posse verificável após a perda do supervisor, exclusão mantida e parada e retomada seguras. O cenário `lifecycle` volta a caminhar e mede o caso novo.
- `R2` exige aviso único com diagnóstico coerente na recusa tardia, intenção de merge preservada na leitura inconclusiva sem mutação posterior, e relatório final com gasto conhecido e exceção assinada. Os cenários `lifecycle` e `full` voltam a caminhar.

`bash tests/check-checkpoint.sh --red` sobre a cópia descartável do checkpoint retornou rc 0. Os dois novos Checks imprimiram `red` no código de `1d0aad6e`.

## O que foi refutado

- Perder o supervisor abriria a trava de imediato. A reprodução do achado 1 obteve `CHECKOUT-BUSY`, rc 75, durante toda a sessão órfã. O defeito confirmado está na descoberta do dono vivo para recuperação.
- I2 não exercitaria a perda da resposta de merge. `tests/check-worker-headless.py:526` injeta a perda para os PRs 1 e 2, e as asserções de `:996` a `:1005` medem os três merges e seus SHAs. A lacuna é a leitura subsequente inconclusiva no fluxo headless do achado 3.
- As medições detalhadas do EXEC estariam sem evidência. O replay usado na análise por arquivo contém só os vereditos dos Checks. O stream de EXEC contém o `suite green` e os SHAs do handoff. O log de gate da missão em `.sdd/logs/20261127-sdd-worker-headless/gate-exec-test-20261203-171130-WjjiaJ.log` registra, em outra caminhada, a mesma ordem temporal, três merges locais e os dois avisos sem mutações posteriores. A nova caminhada neste HEAD confirmou as mesmas propriedades com SHAs próprios.

## Achados fora de escopo

- Achado 5 registrado em `TODO.md` › Saída humana e cosmética, no item sobre comandos copiáveis do plano.
- Achado 6 registrado na mesma seção, no item sobre a aprovação contraditória.

## Pendências / Decisions for a Human

Nenhuma para a rodada. A confirmação do canal operacional e dos termos assinados permanece no aceite de um eventual piloto.

### Ações da revisão

**Prioridade crítica**

Nenhuma.

**Prioridade alta**

- Executar R1 com um controle que mate somente o supervisor e confira a identidade do processo vivo antes de solicitar a parada.

**Prioridade média ou baixa**

- Executar R2 com as três regressões e a repetição dos dois cenários.

**Prosa adiada**

- Achados 5 e 6 no backlog.

_Escopo da skill: codereview 2.30.1 carregada, referências 2.30.2 da instalação com diferença apenas na versão do SKILL.md. Quatro agentes por arquivo em gpt-6.1-terra, zero verificadores, uma varredura no mesmo modelo, 11 leituras integrais reportadas, 3–19 chamadas por agente e 25 chamadas de shell até a distribuição._
