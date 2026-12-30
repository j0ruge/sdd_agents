# KAIZEN_LOG — `sdd_agents`

Registro de melhorias com **antes/depois medido**. Sem número, não entra.

---

## 2026-12-30 14:48 — Respostas verificadas e provas da rodada de revisão

Missão `20261229-l8e-respostas-e-rodada-de-revisao`.

| Medida | Antes | Depois |
|---|---|---|
| I1 · resultados e cenário do PR #674 | Uma frase para toda disposição. A confirmação terminal anterior à resposta impedia recuperar a prova. | Três frases verificadas. Na fixture do #674, uma única resposta com o fingerprint original, preservando o fechamento. |
| I2 e F1 · espera pelo Codex | O worker tinha 0 verbos para esperar o recibo. No primeiro conserto, quatro consultas de 8 s ultrapassavam os 3 s restantes. | 1 verbo que lê a edição do mesmo comentário. As quatro consultas lentas retornam `no-receipt` em 3 s cada. A prontidão ainda recusa o recibo com achados. |
| I3 e R2 · provas de junção | Sem exigência de resultado por SHA. Após F3, dois casos com cercas em listas invertiam o veredito. | Duas junções no briefing da fixture, cada uma com sua linha. A falta isolada de qualquer resultado impede prontidão. Em R2, prova ativa deu rc 0 e prova só de exemplo deu rc 1. |
| I4 · admissão | O Check editorial em `31e56cf6` contava 1 dos 4 textos no diff. | O Check conta os 4 textos, com saída `0 4 0`. A matriz de EXEC inclui os dois casos artificiais e os controles de uso real. |

A suíte integral `nice -n 10 tests/run-all.sh` foi de 516 s e 198 sondas do worker
em `d2640b61` para 518 s e 204 sondas em `0e8efdd4`, ambas com rc 0, 23 etapas e
1083 âncoras de mutação. São árvores distintas, com seis sondas a mais na segunda
medição. A QA conferiu os nove Checks e comparou 962 registros de rodadas reais
com o CommonMark, todos com o mesmo resultado.

Os casos reincidentes de conserto aberto por falha exclusivamente injetada viraram
regra de admissão no [modelo do TODO](templates/todo.pt-BR.md) e nos chapéus de
[QA](agents/sdd-qa.md) e [REVIEW](agents/sdd-reviewer.md), em `cd4d926b`.
O leitor exige registro em parágrafo próprio na coluna 1 e reconhece cercas
nessa coluna. Um exemplo na coluna 1 dentro de cerca recuada pode contar como
prova. O dono aceitou esse limite e reservou a decisão sobre retirar a checagem
para o caso de outro defeito confirmado no leitor.

[EXEC](docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/20-handoff-exec.md) ·
[QA](docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/30-handoff-qa.md#limites-do-leitor) ·
[REVIEW r3](docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/40-review-r3.md)

---

## 2026-12-29 13:20 — Retomada do runner, evidência dos sensores e simplificação

Missão `20261228-l8b-runner-sensores-e-chapeus`.

| Medida | Antes | Depois |
|---|---|---|
| I1 e R3 · link interno removido da árvore em avaliação | 0 violações novas, mascarando a perda da âncora | 1 violação nova. R5 também mede uma cadeia interna de 41 links |
| I2 · Check com descarte dos dois fluxos | o sensor recusava o descarte como mescla sem âncora | o sensor admite o descarte e continua cobrando a âncora quando há mescla real |
| I3 · retomada com F/R por concluir e retomada com arquivos gerados | 0 dos 2 casos admitidos no preflight | 2 casos admitidos com aviso. O primeiro lançamento continua exigindo árvore limpa e suíte verde, com a exceção de manifesto ausente já prevista. Sem F/R em `pending` ou `doing`, um vermelho ainda barra a retomada |
| I4 · missão com 2 ADRs | 1 ADR por aceite, 3 commits manuais no caso de campo | 2 ADRs aceitos em 1 commit. Vínculo inválido ou alteração alheia recusa a aprovação |
| I5 e F4 · fechamento | lista ausente com base em outro worktree. 4 entradas numéricas incompletas escapavam para a busca local | lista lida no commit recém-buscado, no escopo aceito. As 4 entradas foram recusadas sem consultar PR ou Jira |
| I6 · boot de EXEC, REVIEW e QA e lembrete de terceiros | lista em 2 chapéus, 0 lembretes | lista em 3 chapéus. O sensor confirma aviso aos 30 dias ou sem data comprovada e silêncio antes do prazo |
| Fixture do pool · corrida ao ler os descritores do processo pai | ensaio reproduziu `ENOENT` | 100 leituras bem-sucedidas no próprio leitor, com controle de slot herdado |

Foram conferidos 13 recibos de resolução. A r7 aprovou os 17 Checks e a suíte de 23 etapas.
O preflight registra o vermelho e seu log sem atribuir causa. O gate de EXEC exige a suíte
verde após os consertos. Em Codex, o caso de campo envolvia 4 de 18.810 testes que
precisavam de socket local. O lote evita uma execução adicional da suíte por incremento.
Com `CODEX_TEST_LOOPBACK=on`, EXEC registra a recusa exclusiva de socket local e o gate
mede a suíte com loopback ao final. O custo evitado foi contado em execuções, sem medir segundos.

As reincidências já têm regra no boot e nos chapéus. Diante de defeito confirmado em um
lugar com dois consertos concluídos, QA ou REVIEW abre ou reutiliza um único F/R de
simplificação. EXEC remove os remendos e preserva os testes. O texto da rule protegida foi
aplicado em `fd9e38f4`. Os limites aceitos de listagem com base ocupada e de leitura
da fixture do pool constam nos itens decididos do `TODO.md`.

[EXEC](docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/20-handoff-exec.md) ·
[QA](docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/30-handoff-qa.md) ·
[REVIEW r7](docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md)

---

## 2026-12-28 08:01 — Verificações reais e autorização inicial na instalação

Missão `20261228-l7f-install-e-marca-aplicada-da-docs`.

| Medida | Antes | Depois |
|---|---|---|
| Instalação com `bun.lock`, `lint` e `build`, sem `test` | 1 invocação de script ausente na cadeia terminada em `npm test` | 0 invocações de scripts ausentes. O instalador grava `bun run lint && bun run build` |
| Skill de REVIEW instalada e resolvida pelo preflight | 0 entradas iniciais, com pedido para acrescentar uma | 1 entrada válida na fixture, 0 pedidos de leitura para a skill. A reinstalação simples e com `--force` preservou o arquivo byte a byte |
| Link de plugin para um diretório ancestral, reproduzido na r1 | 1 arquivo alheio à skill coberto no controle de leitura | 0 arquivos alheios cobertos. O controle com link dedicado cobre a pasta da skill |
| Manifesto com `retries:01`, reproduzido na r1 | 1 comando ativo gravado apesar de `EJSONPARSE` no npm | 0 comandos ativos. `TEST_CMD="TODO"` com diagnóstico e recusa no preflight |
| Proposta aplicada na fixture da DOCS | 1 área pendente com `⛔ → aplicado em <SHA>` em `Status` | 0 áreas pendentes após commitar o checklist com `✅` em `Status` e o SHA em `Evidence`. A proposta permaneceu no relatório |

O sensor de preflight cobre a cadeia de scripts, a validação do manifesto e o alcance da leitura.
A orientação de aplicação está no [modelo do PR](templates/pr-body.md), no
[publisher](agents/sdd-publisher.md) e no [pipeline](docs/pipeline.md). O procedimento que a QA
percorreu inclui o commit do checklist. A revisão apontou que o texto omitia esse passo, e
`de355ef3` o explicitou nos três destinos.

[EXEC](docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/20-handoff-exec.md) ·
[QA](docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/30-handoff-qa.md) ·
[Reproduções da r1](docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/40-review-r1.md#achados-da-rodada)

---

## 2026-12-27 22:44 — Prontidão com prova do autor e fim de corrida honesto

Missão `20261227-l7e-threads-respondidos-e-textos-do-worker`.

| Medida | Antes | Depois |
|---|---|---|
| I1 · thread de bot resolvido por outra conta, sem resposta do autor do PR | aceito, rc 0 | recusado, rc 1, com o ID do thread |
| F1 · texto final de `run` e `status` com o PR já integrado | dizia PR aberto | diz `PR merged` e indica `sdd close` |
| Sensor das orientações, em `tests/check-worker.sh` | 342 linhas a mais que no R1, depois de sete consertos em mais de seis horas | versão do R1, com o limite declarado em três linhas |

**O que o último par ensinou:** da segunda à oitava rodada, a revisão só achou defeito em cópias que
ela mesma alterou. A regra do dono já mandava parar no terceiro conserto da mesma parte, mas o vigia da
corrida só avisava no fim. O worker passa a ler cada rodada quando ela termina.

[EXEC](docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/20-handoff-exec.md) ·
[QA](docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/30-handoff-qa.md) ·
[Consertos retirados](docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md#consertos-retirados-do-plano-r2-a-r8)

---

## 2026-12-27 06:04 — Kit fixo por chamada e suíte reaproveitada

Missão `20261227-l9b-kit-fixo-e-suite-reaproveitada`.

| Medida | Antes | Depois |
|---|---|---|
| I1 · gates de EXEC, QA e REVIEW numa corrida elegível do kit | 3 execuções reais de `TEST_CMD` | 1 execução real, 2 reúsos com o SHA e o log de origem, 3 gates verdes. A QA repetiu a jornada em 2 s com rc 0. Outro clone fez 3 execuções e 0 reúsos |
| I2 · edição do diário no checkout de origem durante uma corrida de projeto | 1 sessão, 1 parada `KIT-TOUCHED`, rc 3 em 1 s em `cc108b6f` | 2 sessões, 0 paradas `KIT-TOUCHED`, rc 3 em 1 s em `66d9ef91`, pela parada de falta de progresso prevista pela fixture |

Na L9c, 9 das 18 suítes dos gates foram repetições candidatas, cerca de 4.065 s. No
`expiry_guardian`, 21 paradas foram registradas em dezembro e 20 mantiveram o SHA. Esses números
dimensionam os problemas em campo. A economia acima foi medida em jornadas controladas.

A QA repetiu o isolamento com a origem em branch e destacada. Duas chamadas concorrentes
compartilharam uma cópia limpa. Cópias inválidas e agentes ligados divergentes produziram zero
sessões, e a edição da cópia ativa acionou a guarda. O `review-ci` simulado executou sua própria
suíte no SHA publicado da fixture. A prova de delegação confirmou uma sessão por comando
admitido, com o teto reduzido de US$ 60 para US$ 40.

A [operação](docs/pipeline.md#the-kit-a-project-runs) cobre inspeção e remoção manual, e o
[contrato dos gates](docs/pipeline.md#when-gates-reuse-a-green-suite) define o alcance da prova.
[EXEC](docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/20-handoff-exec.md) ·
[QA](docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/30-handoff-qa.md)

---

## 2026-12-26 23:14 — Menos código e menos repetição

Missão `20261226-l9c-menos-codigo-e-menos-repeticao`.

| Medida | Antes | Depois |
|---|---|---|
| Dez Checks da L9a, no par medido por I1 em `0cfb81fd` | 464 s a frio | 1 s após suíte verde de 466 s, mesmos dez vereditos e quatro sensores sem nova execução |
| Orientação de simplicidade e admissão de achados | 1 de 4 chapéus citava YAGNI. Os sete pontos tinham a regra incompleta | 4 de 4 chapéus orientam a menor mudança e 7 de 7 pontos aplicam a regra de admissão |
| Expiração real de um passo normal | 1 tentativa, suíte vermelha | 2 tentativas e 1 aviso. A fixture de recuperação passou em 4 s. Duas expirações deram suíte vermelha |
| Expiração real em mutante | 1 tentativa, rc 124 | 1 tentativa, rc 124 inconclusivo. O controle de saída própria 124 antes do prazo deu rc 1 em série, paralelo e mutante |

Os 446 s da REVIEW r9 da L9a são a referência histórica. O ganho de 463 s usa as duas levas
pareadas em I1. No fechamento após R5, QA registrou 23 passos verdes na suíte, dez Checks em
`0 1` e cinco jornadas CLI revalidadas no SHA `b5549094a382c6d94decedc02c0fce8a464f4cef`.

O reúso usa saídas individuais em `tests/pool.sh`, `tests/run-all.sh` e `tests/check-checkpoint.sh`.
O redesenho R3 retirou o ponteiro e a trava, com redução líquida de 22 linhas nos três arquivos
alterados pelo incremento, incluindo a sonda. O teste de R5 força a recusa de listagem com a pasta
legível. A sonda passou sob UID 1001 e UID 0 e reprovou quando a implementação ignorou o erro.
O prazo da barreira de F2 passou de 10 s para 60 s. A nova tentativa vale para o passo afetado.
A saída desse passo fica fora do reúso, e a dos vizinhos elegíveis continua disponível.

As sondas em `tests/check-health.sh` e `tests/check-hat.sh` sustentam a regra. Os textos ficam em
`agents/`, nos espelhos de instalação, em `commands/sdd-plan.md` e em `templates/todo*.md`.
O contrato operacional do reúso está na ADR 0039 e no manual.
[EXEC](docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/20-handoff-exec.md) ·
[QA](docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/30-handoff-qa.md) ·
[REVIEW](docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/40-review-r5.md)

---

## 2026-12-25 — Menos voltas e menos espera

Missão `20261224-l9a-menos-voltas-e-menos-espera`.

| Medida | Antes | Nesta missão |
|---|---|---|
| Volta de conserto | L8a R8 levou 1h31, com 7 suítes e 4 levas de Checks | A medir na primeira missão sobre o kit mergeado. Alvos de até 5 suítes e menos de 1h31 |
| Suíte integral na REVIEW | 38 suítes de gate do L7b ao L8a sem prova gravada pelo Codex. Na L8a, a REVIEW repetiu a suíte 5 vezes | O aviso cita commit e log. A REVIEW usa a execução quando o commit coincide e a árvore está limpa. Os gates continuam executando a suíte |
| QA reaberta só por registro | 2 reaberturas na L8a, de 684 s e 1 629 s | A sonda aceita os seis grupos de registros previstos e reabre para caminhos como subpastas de `docs/`, agentes e código. Alvo em campo de 0 reaberturas só por registro |
| Corridas de `review-ci` por rodada de bots | Até 3 no PR #647. Uma repetição de 34 min no PR #628 | O ato espera recibos, achados e respostas antes de rodar no head final. Alvo em campo de 1 corrida |
| Consertos no mesmo lugar | 11 dos 16 consertos da L8a tocaram `docs_checklist_rows` | O boot da QA e da REVIEW avisa a partir de 2 consertos no mesmo lugar e mostra até 5 locais. Alvo em campo de no máximo 2 consertos adicionais no mesmo lugar |

A prova antiga da suíte saiu com cinco funções, em um bloco de 135 linhas do `bin/sdd`.
Na r4, os 13 Checks consumiram 630,89 s depois de uma suíte de 444,46 s. A tentativa de
responder Checks pelo log custou 11 consertos em 7 h. O R8 a retirou e os Checks voltaram a executar as células ou usar o replay seletivo já existente, conforme
o contrato da REVIEW. O problema de custo segue no [TODO](TODO.md#custo-e-escala) para um desenho
mais simples. O aviso de suíte e a prova geradora da checklist são as medidas adotadas nesta
missão para a duplicação de suíte e os escapes de pendências.

QA revalidou a suíte de abertura em 23 passos e REVIEW r8 registrou os dez Checks verdes.
O worker mede o resultado de campo na primeira missão que rodar sobre o kit mergeado.
[Antes e alvos](docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/00-missao.md#métrica) ·
[Evidência de QA](docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/30-handoff-qa.md) ·
[REVIEW r8](docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r8.md)

---

## 2026-12-24 — A lista de achados só guarda o que voltou ou o que mente

Limpeza depois da L8a, com a triagem que o dono aprovou em 2026-12-22.

| Medida | Antes | Depois |
|---|---|---|
| Achados abertos no `TODO.md` | 81 | 47 |

Saíram 42: 11 consertados, 18 para os decididos (nove viraram limite escrito no cabeçalho do sensor) e 13 para as
[notas da campanha](docs/superpowers/campaigns/20261117-zerar-as-issues/notas.md). Entraram oito do fim da L8a.

A regra de entrada ficou escrita no `CLAUDE.md` e nos dois modelos de `TODO.md`: incômodo visto uma vez e
contornado fica nas notas até voltar. Falta medir quantos achados novos a próxima missão traz com ela.

---

## 2026-12-24 — A sessão não repete a suíte que o runner acabou de rodar

Pedido do dono: não repetir a suíte à toa. O gate roda o `TEST_CMD` para decidir a fase, e a sessão que ele
abria no mesmo commit rodava tudo de novo.

| Medida | Antes | Depois |
|---|---|---|
| Sessões de QA do L8a que repetiram a suíte | 11 de 11; em 10, sem nenhum commit depois da suíte do gate | a medir na próxima missão com esta versão |
| Preço de cada repetição | mediana de 31 min (21 suítes de gate do L8a); 442 s desde o #643 | zero, quando o commit é o mesmo e a árvore está limpa |
| O que o boot de EXEC e QA diz sobre a suíte do gate | nada | o commit e o log, em corrida real com sessão simulada |

A suíte da sessão às vezes corria ao lado de outro trabalho dela, então a soma das repetições é o teto do ganho,
não o ganho. O número real sai da próxima missão.

**Preço.** A sessão confia numa execução que não foi dela. Se ler errado, perde a própria base e não ganha nada:
todo gate continua rodando a suíte. Arquivo ignorado pelo git não é olhado. A REVIEW fica fora, com o contrato dela.

**Sensores:** `tests/check-autonomy.sh` (14 asserções, cinco mutantes `mut_BOOT_green_suite_*`) e `tests/check-hat.sh`.

---

## 2026-12-24 — Os reincidentes

Missão `20261221-l8a-os-reincidentes`.

| Medida | Antes | Depois |
|---|---|---|
| Aceite dos oito incrementos | Na base `3a439c4a`, oito Checks divergiam do esperado. | Na REVIEW r7, os 24 Checks concluídos passaram. O I7 confirmou duas provas independentes no mesmo conserto. |
| R8 da L5b, #533 | O handoff resumia 50 sabotagens, sem ligação individual com a evidência. | O inventário identifica 50 casos e 12 controles. Faltam SHAs executados, rc e saídas originais nos 62 registros. O comando da suíte consta em dois controles. |
| Pendências em relatórios da DOCS | No diferencial registrado para R10, 27 pendências escapavam em 16 mil relatórios gerados. | Zero pendência escapou no mesmo diferencial. Os dois verbos deram `1 1` no reteste de R10. |

O leitor passou a considerar todas as tabelas com coluna `Status`. A regra já está no agente
DOCS e no manual. O F7 reproduziu uma recusa a mais com tabelas em itens consecutivos. Esse caso
ficou fora dos 132 relatórios reais medidos e segue como limite aceito, com registro previsto
na limpeza pós-merge. A #533 permanece aberta até haver prova por caso e por controle.

[Base e critérios](docs/handoffs/20261221-l8a-os-reincidentes/00-missao.md) ·
[Checks e commits](docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md) ·
[Inventário](docs/handoffs/20261221-l8a-os-reincidentes/record-I2.md) ·
[Decisão sobre o F7](https://github.com/j0ruge/sdd_agents/commit/7c0dec214de11fa8f6b27bb50827e515438e6b31) ·
[REVIEW r7](docs/handoffs/20261221-l8a-os-reincidentes/40-review-r7.md)

---

## 2026-12-24 — A suíte e os Checks rodam lado a lado

**PR** #643. Pedido do dono: no L8a, a espera por teste passou do tempo de trabalho.

| Medida, na mesma máquina de 20 núcleos | Antes | Depois |
|---|---|---|
| Suíte inteira, 23 etapas | mediana de 31 min nas 20 conferências entre fases do L8a | 562, 421 e 442 s, rc 0 nas três |
| Checks do L8a (`--green`) | até 82 min, em série | 1002 s lado a lado (15 Checks), 499 s com o sensor compartilhado (19 Checks), todos verdes |
| Execuções de `check-worker.sh` e `check-gates.sh` numa leva do L8a | 17 | 2 |

Em dois dias, o L8a rodou a suíte ao menos 67 vezes: 20 nas conferências e 47 dentro das sessões, contadas
pelos comandos nos registros do harness. As medidas de 442 e 499 s são de `03c4f365`, com a máquina quase livre.

Duas das cinco medidas dos Checks deram vermelho falso por prazo curto, com a máquina cheia (carga de 46 e 57).
As esperas foram medidas de novo em `bc658e86` e `80dbee35`. As medidas seguintes passaram, mas com carga de até 24:
o prazo novo ainda não foi provado sob carga maior.

**Preço.** Um travamento de verdade no `check-worker.sh` leva até uma hora para aparecer, contra 11 min antes.
Um teste que falha só às vezes tem menos execuções numa leva para aparecer. `SDD_TEST_JOBS=1` volta à corrida em série.

**Sensores:** `tests/check-health.sh` (suíte, vagas e saída igual à da corrida em série) e `tests/check-checkpoint.sh`
(Checks, sensor compartilhado e recusa de quem escreve na árvore).

## 2026-12-21 — L7d esclarece quando retomar e quando aguardar

**Missão** `20261220-l7d-execucao-coordenacao-retomada`.

| Controle | Antes | Depois e sensor |
|---|---|---|
| #472, relance bloqueado | Na base `2703f7fa`, os relances de TICKET alcançavam o harness. Na reprodução de R1, forçar TICKET com Jira desligado abriu uma sessão e alterou HEAD. | `68b5b41a`, `7a2bd771` e `8777bbc7`: rc 3, zero sessões e um evento `handoff-blocked` da fase selecionada por relance bloqueado. F1 cobriu seis chamadas de QA com 20 ou 21 linhas no TL;DR. Sensor `tests/check-autonomy.sh`. |
| #479 e #485, retomada do incremento e do processo | O guia não tinha o caminho da decisão no plano nem o `-f` da receita destacada. | `5f4359b5`: o Check foi de vermelho a `1 1 1`. `tests/check-hat.sh` verificou PID distinto do launcher e recuperação de uma edição rastreada e um arquivo novo pelo stash identificado. |
| #480 e #484, teto e custo interrompido | Zero dos dois comandos apresentava o flag na ajuda. O stream órfão não gerava aviso de custo. | `f697d3f7`: ajuda em `run` e `retry`, um `LEFTOVER-COST` após o `LEFTOVER` do fixture, subtotal preservado. Sensores `tests/check-hat.sh` e `tests/check-dry-run.sh`. |
| #483, conferência final do PR | Zero dos dois caminhos de sucesso avisava que o runner continuava. | `c0575ee4`: aviso antes da conferência final nos dois caminhos, primeira tentativa e retry. Sensor `tests/check-autonomy.sh`. |
| #487, origem da TICKET | Aprovação em branch lateral não avisava que a TICKET cortaria da base. | `b356335d`: aviso antes da pergunta na lateral e aprovação silenciosa na base nesse cenário. `tests/check-gates.sh` verificou a branch e o conteúdo do commit. |
| #503, atraso do kit | A contagem de atraso juntava todos os commits. | `3ae3bafe`: no fixture com dois commits, o atraso misto avisou sobre um commit de comportamento no stderr. O atraso só de conteúdo foi informado em stdout. Sensor `tests/check-preflight.sh`. |
| #508, censo sem logs locais | O relatório terminava com rc 0 sem identificar a pasta ausente. | `537f1d57`: preservou rc 0 e boot bill, informou o caminho e o checkout correto. No checkout da execução, `tests/check-hat.sh` contou uma sessão EXEC, dois turnos e uma recusa. |

No fechamento técnico `2642242b`, os dez Checks e as 23 etapas da suíte passaram.
R2 mudou de `1 0 0 0 0` para `1 1 1 1 1`: a sonda de R1 passou a rejeitar cada um dos
quatro sensores complementares que imprime as asserções e termina com rc 23.
A fila de entrada tinha 76 registros. REVIEW acrescentou dois achados de documentação,
resolvidos no guia e na tabela de autonomia. A catraca registrou 78 itens antes da limpeza pós-merge.

[Provas de execução](docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/20-handoff-exec.md)
· [Checks e SHAs](docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md)

## 2026-12-17 — L7c confere o plano no aceite e na primeira execução

**Missão** `20261217-l7c-contrato-do-planner`.

| Controle | Antes | Depois |
|---|---|---|
| Grill, #481 | Duas marcas inválidas sumiam do total e duas recomendações do fixture saíam como alternativas. | A leitura mede quatro marcas, identifica duas inválidas e conserva as recomendações verificadas. |
| Posse, #486 | O comando do planner buscava processos na máquina sem resolver o checkout. | A consulta separa posse local, outro checkout livre e lock com dono inconclusivo. |
| Retomada, #488 | O identificador privado aparecia no status interrompido. | A saída pública indica a missão, e o mesmo identificador permanece no registro local usado para retomar. |
| Instalação, #496 | O primeiro plano alcançava o bloqueio de árvore suja após a instalação. | O fixture confirma três arquivos de setup no commit e preserva o índice do operador quando já tem trabalho. |
| Autocontenção, #499 | O gate aceitava aprovação sem parecer independente. | Um parecer APTO vinculado à versão permite avançar. O teste recusa a versão alterada e preserva o rascunho durante o registro. |
| Contexto externo, #500 | A ponta móvel podia invalidar a medição de um fato histórico. | Dois predicados ficam verdes após avançar a ponta, com os controles de objeto, ref e conteúdo incorretos em vermelho. |
| Check por registro, #523 | Um ID solto passava em um registro de outro assunto. | O comando fica vermelho nos dois casos de ID duplicado e verde apenas para o registro exato. |
| Âncoras, #524 | O aceite não gravava a referência Git das âncoras. | Cinco derivações ou ausências de prova param a primeira EXEC sem abrir sessão. O fixture também confere retomada e aceite legado. |

[Provas da execução](docs/handoffs/20261217-l7c-contrato-do-planner/checkpoint-notas.md)

## 2026-12-17 — L7b reforça as provas de aceitação

**Missão:** `20261216-l7b-sensores-e-provas`.

| Controle | Antes | Depois |
|---|---|---|
| Processo residual #520 | O atraso fez a fixture publicar um PID ainda em Bash. Check `1 0`. | O PID já executa sleep quando a fixture retorna. Check `0 1`. |
| Remoto de close #522 | Dois erros de preparo sem diagnóstico passaram à chamada de close. Check `1 0 0`. | Push e clone falham na respectiva operação, preservando o erro do Git. Check `0 1 1`. |
| Renome nas guardas #471 | A origem ficou fora da verificação nos dois controles de entrada. | As duas direções foram medidas, com o controle interno verde. Check `0 1 0 1`. |
| ADR concorrente #525 | Duas chamadas receberam 0001. Uma falha de gravação também deixou o número reservado. | Os worktrees receberam 0001 e 0002. No rollback, a chamada em espera recebeu 0001. Check `0 1 1`. |
| Check histórico #526 | A contagem global incluiu uma marca alheia e chegou a 18. | Os 17 pares planejados conferiram pelo título e pelo hash. Check `0 17`. |

A prova de fechamento conferiu os cinco pares antes e depois de um
merge de fixture, com a baixa prematura e o marcador incorreto em
vermelho. [Evidências de execução](docs/handoffs/20261216-l7b-sensores-e-provas/checkpoint-notas.md)

## 2026-12-16 — L6j conserva a vez do operador

**Missão:** `20261216-l6j-incremento-longo`. [Issue #376](https://github.com/j0ruge/sdd_agents/issues/376).

| Porta na rodada do operador | Antes | Depois |
|---|---|---|
| `sdd run` | 1 abertura do harness de fixture | 0 aberturas, rc 3 |
| `sdd run --phase EXEC` | 1 abertura do harness de fixture | 0 aberturas, rc 3 |
| `sdd retry` de EXEC | 1 abertura do harness de fixture | 0 aberturas, rc 3 |

A fixture completa registrou 2 sessões permitidas, I1 e I3. Entre
elas, I2 aguardou a evidência do operador. Após o commit do registro,
o runner abriu I3. [Prova](docs/handoffs/20261216-l6j-incremento-longo/20-handoff-exec.md)

## 2026-12-16 — L6i mantém o handoff da QA refutada

**Missão:** `20261216-l6i-preserva-achados-qa`, lote L6i. [Issue #396](https://github.com/j0ruge/sdd_agents/issues/396).

| Controle na fixture | Antes | Depois |
|---|---|---|
| Arquivo bloqueado | Zero arquivos de arquivo preservados. | Um blob arquivado com o mesmo ID de Git e todos os achados. |
| Retomada da QA | QA reabriu e avançou após receber o novo handoff. | QA reabriu em `QA:plan` e avançou a `REVIEW` com o arquivo preservado. |
| Corpo do PR sem o único marcador | `DONE`. | `PR`, com zero de um marcador. |
| Corpo completo | O arquivo removido não oferecia o item ao publisher. | Um marcador e duas continuações conferidos pelo comparador. `DONE`. |

A prova exercita o runner, o Git da fixture e o `gh` simulado.
A remoção de uma continuação mantém a contagem do gate, e a
comparação de texto detecta a perda. [Prova de execução](docs/handoffs/20261216-l6i-preserva-achados-qa/20-handoff-exec.md)

## 2026-12-16 — L6h autoriza o MCP do chapéu

**Missão:** `20261216-l6h-mcp-do-chapeu`, lote L6h.
[Issue #359](https://github.com/j0ruge/sdd_agents/issues/359).

| Controle | Antes | Depois |
|---|---|---|
| Chapéu com nome autorizado | O runner recusou a fase com rc 1 e zero lançamentos | As CLIs reais abriram uma instância declarada em cada backend |
| Chamada Codex declarada | O adaptador devolveu rc 1 ao evento MCP de fixture | A chamada do servidor selecionado retornou `pong` |
| Chapéu vazio ou tentativa alheia | A declaração preenchida já era recusada antes da sessão | Chapéu vazio iniciou zero servidores. A declaração seletiva iniciou um por backend e recusou a chamada alheia |

O reteste em `d75261a1668282c5287dc976ee28f7329b29222c` usou Claude e Codex reais, provedor
simulado em loopback e dois servidores STDIO inertes.
[Handoff de QA](docs/handoffs/20261216-l6h-mcp-do-chapeu/30-handoff-qa.md)

## 2026-12-16 — L6g confere o fast-forward externo de documentação

**Missão:** `20261216-l6g-kit-guard-docs`, L6g da campanha
`20261117-zerar-as-issues`. Achado [#311](https://github.com/j0ruge/sdd_agents/issues/311).

| Medição em fixture | Antes | Depois |
|---|---|---|
| Três integrações permitidas, com kit limpo, kit sujo estável e merge de sincronização | Três paradas com KIT-TOUCHED | Três avisos KIT-DOCS-FF e continuação |
| Leitura de status falha com HEAD estável | O controle abriu duas sessões sem kit-touched | O controle parou na primeira sessão com kit-touched |
| Descoberta da raiz e status falham no checkout real | O controle abriu duas sessões sem kit-touched | O controle parou na primeira sessão com kit-touched |
| A integração troca o diretório docs por um arquivo com o mesmo nome | A exclusão por nome autorizava o avanço e registrava KIT-DOCS-FF | O filtro de caminhos dentro de docs registra KIT-TOUCHED |

O sensor executou a matriz final com 27 cenários em `a0f5c76d792206d42825fad2a9fbfd3cd0912521`.
Uma edição do diário durante um avanço permitido continuou produzindo
o bloqueio. Os dois históricos reais da issue passaram na parte que
classifica os commits. A medição de continuação e de parada vem dos
repositórios do fixture.

[Provas da implementação](docs/handoffs/20261216-l6g-kit-guard-docs/20-handoff-exec.md)

No reteste R1, os cinco controles reproduziram quatro avisos indevidos
ou tardios e uma perda do par de SHAs com o journal sem escrita. A
correção `1f3f2742` fez os quatro casos divergentes pararem na
primeira sessão e preservou as duas pontas no aviso do caso permitido.
A matriz final mediu 32 cenários. A prova está no handoff EXEC da L6g.

## 2026-12-15 — L6f encaminha a regressão de lógica ao EXEC

**Missão:** `20261215-l6f-qa-sem-interface`, L6f da campanha
`20261117-zerar-as-issues`. Achado [#354](https://github.com/j0ruge/sdd_agents/issues/354).

| Medição local | Antes | Depois |
|---|---|---|
| Asserções da fronteira, da reprodução, do reteste e do boot | 4 falhas com o contrato anterior | 4 verificações verdes |
| Boot com a mensagem esperada e rc 42 | O sensor deu rc 0 | O sensor deu rc 1 com o rc 42 do boot |

Na ocorrência registrada pelo `magic_tutor`, a QA escreveu o sensor
em `tests/test_replays.py` e a fronteira parou a sessão com rc 3.
O contrato agora entrega a reprodução ao EXEC, que pode escrever
o teste da suíte. O Check preserva o reteste da jornada e a QA
registra a evidência do terminal no handoff.

A revisão confirmou a leitura do handoff em dois cenários. Em terminal, após F1
o reteste voltou a QA:close. Com interface simulada e sem BUG registrado, QA:exec
recebeu a referência do F1 e a projeção aceitou o relatório atualizado.

[Provas da implementação](docs/handoffs/20261215-l6f-qa-sem-interface/20-handoff-exec.md)

## 2026-12-09 — L5e: a REVIEW reaproveita provas verificáveis

**Missão:** `20261130-sdd-delta-checks`, L5e da campanha `20261117-zerar-as-issues`.

| Ensaio | Controle | Com reúso |
|---|---|---|
| Checks no segundo HEAD reconstruído da L5c (`6de9a41e`) | 10 executados em 818,479 s. Uma suíte de 21 etapas em 1.005,841 s. Soma de 1.824,320 s e janela de 1.005,841 s. | 9 executados em 804,850 s e I2 reaproveitado. R1 e R2 executaram. Uma suíte de 21 etapas em 1.006,977 s. Soma de 1.811,827 s e janela de 1.007,025 s. |
| Suíte no mesmo SHA (`eb472acf`) e contexto, com a seleção fixa em I1 | Duas invocações integrais. Produtor e revisor somaram 3.496,749 s de tempo observado. | Uma invocação integral. O produtor executou a suíte e o revisor validou a prova em 0,472 s. O trecho levou 1.800,504 s. |

Os dois modos conservaram o veredito verde em cada ensaio. No primeiro, os Checks consumiram
13,629 s a menos, a soma das etapas caiu 12,493 s e a janela observada aumentou 1,184 s.
Os processos do primeiro ensaio se sobrepuseram. O ensaio da suíte foi sequencial, na ordem
reúso, produtor de controle e revisor de controle. As contagens registram as execuções evitadas.
Aquecimento e contenção podem influenciar os tempos observados.
[Registro por Check e tempos](docs/handoffs/20261130-sdd-delta-checks/record-I1.md) ·
[Registro da suíte e ordem dos ensaios](docs/handoffs/20261130-sdd-delta-checks/record-I3.md).

**Padronização.** O replay compara arquivos inteiros e volta à execução quando a prova do Check
é insuficiente. A prova da suíte pertence à invocação, no mesmo checkout e contexto efetivo.
As fixtures medem a cadeia de provas, o retorno à execução integral e a suíte independente no
SHA de integração. R20 passou a validar o contrato do baseline diretamente com arquivos de dados
na sonda de saúde. [ADR 0029](docs/adr/0029-selective-review-check-replay.md) ·
[Manual da REVIEW](docs/pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose).

**Limite.** O piloto de Checks recompõe dois HEADs históricos da L5c. O piloto da suíte usa o
`TEST_CMD` real do kit. A integração foi exercitada com transporte GitHub simulado.
[QA](docs/handoffs/20261130-sdd-delta-checks/30-handoff-qa.md).

---

## 2026-12-04 — L5d: a campanha Codex continua após a saída do terminal

**Missão:** `20261127-sdd-worker-headless`, L5d da campanha `20261117-zerar-as-issues`.

| Medida | Antes | Depois |
|---|---|---|
| Lançamento e retomada | Em `eca027ca`, o procedimento destacava o runner de uma missão. Os dois Checks do plano estavam vermelhos pela ausência da entrada e do sensor de campanha. | Na QA em `51ce07a2`, a campanha progrediu com zero TTY após a saída do lançador, manteve um único dono sob dois pedidos por caminhos equivalentes e reconciliou um efeito uma única vez após queda. O destinatário local recebeu o aviso de `TERM`. |
| Dois lotes delegados | A base integrada já tinha planejamento antecipado e recibos por SHA. A ordem e os efeitos pelo lançamento headless ainda não tinham sido medidos. | Em `51ce07a2`, PLAN2 começou com EXEC1 ativo. A fixture confirmou dois merges de missão e um de acompanhamento pelos SHAs conferidos. Dois dos três itens TODO e duas das três issues foram resolvidos. As paradas por delegação expirada e recibo ausente tiveram um aviso cada e zero mutações remotas posteriores. |
| Troca de dono durante a parada | No replay pré-R5 em `ebad2939`, as duas janelas de pidfd acusaram ausência da posse enquanto a sessão ainda vivia. | Em `8609cf04`, as duas janelas orientaram consultar `show` ao mudar o dono. A saída completa e a recusa de permissão conservaram seus diagnósticos. O Check de R5 e as 21 etapas da suíte passaram. |

O [checkpoint](docs/handoffs/20261127-sdd-worker-headless/checkpoint.md) vincula os sete Checks
aos commits. A [QA](docs/handoffs/20261127-sdd-worker-headless/30-handoff-qa.md) guarda a ordem
e os SHAs da fixture. A [REVIEW r4](docs/handoffs/20261127-sdd-worker-headless/40-review-r4.md)
registra o replay final.

**Padronização.** `tests/check-worker.sh` chama os cenários `lifecycle` e `full` na suíte.
O procedimento cobre posse, parada e reconciliação, com links no README e no manual.
[Procedimento headless](commands/sdd-worker.md#headless-launch-and-recovery).

**Limite.** As medidas usam processos e Git reais, modelos e GitHub simulados e um destinatário
local. O mantenedor confirma a delegação e o canal de aviso do host antes de um eventual piloto.

---

## 2026-11-30 — L5c: a REVIEW relê os Checks e o publisher prova a mescla

**Missão:** `20261126-l5c-o-runner-as-notas-e-o-turno`, L5c da campanha `20261117-zerar-as-issues`.
O [aceite do plano](docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/aceite-do-plano.md)
registra oito Checks vermelhos em `8419a3ec`. A
[QA](docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/30-handoff-qa.md#o-que-foi-feito)
registrou nove disposições em oito incrementos. A
[REVIEW r2](docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/40-review-r2.md)
confirmou os dez Checks concluídos e as 21 etapas da suíte. O
[checkpoint](docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md)
conserva o comando, o esperado e o SHA de cada entrega.

| Medida | Antes | Depois |
|---|---|---|
| Tabela de notas e releitura | O runner contava linhas sem exigir os nomes, e o worker podia continuar depois da tabela. Nenhum Check concluído era reexecutado pelo procedimento de REVIEW. | Os dois exigem sete critérios e `Overall` na mesma tabela (`bceac57a`). O reviewer relê só as linhas `done` e o sensor mostra ID, esperado, obtido e rc (`7862a9cf`). A distinção entre critério ausente e árvore suja já tinha prova em `f7b8071`, do L5b. |
| TODO no envio | A prova no HEAD não media os arquivos combinados com a base. | Âncora fora do alvo ou número repetido reprova a projeção (`8016c436`). Os três caminhos de push usam o SHA medido e param sem push se a prova falhar (`af9bb52f`). O preflight verifica a capacidade do Git (`53fd54a8`) e o publisher recusa branch divergente antes do fetch (`c2a8db59`). |
| Provas do plano e da REVIEW | Os riscos podiam ficar sem vínculo, o relay aceitava rascunho novo sem versão e o sensor da REVIEW aceitava 32 asserções. | O vínculo identifica Check ou missão de destino (`6ca59ad5`). O relay Codex exige uma única declaração `risk_links: v1` ao materializar um rascunho novo e o piso do sensor da REVIEW passou a 34 (`c2a8db59`). O próximo aceite exige a chave e os planos já aprovados preservam o formato legado. |
| TODO e catraca | 66 itens, 66 âncoras medidas e nenhuma fora do alvo em `8419a3ec`. | 71 itens, 71 âncoras medidas e nenhuma fora do alvo após o R2. Os itens com `RESOLVED by` continuam contados até o pós-merge. |

**Padronização.** A releitura antes da nota e a prova por par antes do envio ficaram nos chapéus
de REVIEW e PR e na [ADR 0028](docs/adr/0028-review-checks-and-projected-merge.md).
O bloqueio de alterações externas entrou no `approve` (`59d02c78`). As duas orientações de Bash
passaram ao turno comum (`1b6f504b`), e o planner passou a escolher a forma de grill pela lista da
sessão (`5b0c3385`). Essas regras já têm sensores nos caminhos que as usam.

**Limite.** A QA mediu um par local. Essa prova não autoriza enviar ou mesclar outro par.
Se a base avançar após o envio, quem fizer o merge repete a medição. A contagem de 71 não
antecipa o resultado da limpeza, que será medido na base integrada.

---

## 2026-11-28 — L5b: o worker antecipa o próximo plano e exige prova para o merge

**Missão:** `20261126-l5b-o-worker-e-os-verbos-dele`, L5b da campanha `20261117-zerar-as-issues`.
O [checkpoint](docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint.md) liga cada
incremento ao comando, ao resultado esperado e ao commit.

| Medida | Antes | Depois |
|---|---|---|
| Disparos do sucessor antes da espera | 0 no procedimento de `run` em `8a56249f`. `next` só emitia a sugestão. | 1 com pedido válido e autorização, 0 sem os requisitos. A retomada concorrente reutilizou o plano e a fila simulada percorreu três lotes até `done`. |
| Retomada durante a leitura de orçamento | Em `283b863`, a segunda retomada recusava a reserva concluída e não consultava `status`. | Em `ada1e29`, a trilha foi `start, wait, status, wait`, com um único `start`. |
| Sonda do escopo de revisão | Em `283b863`, 13 cenários abortavam antes das asserções, mas a sonda anunciava verde. | Em `ada1e29`, os 13 passaram com verificação de resposta, código de saída e ordem das chamadas. |
| Pedido escrito depois de separador temático | A REVIEW r9 reproduziu 5 asserções vermelhas no blob anterior a R12. | 7 casos verdes no conteúdo de `8b093116`, com o resultado do runner preservado. |

A [QA](docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/30-handoff-qa.md#o-que-foi-feito)
conferiu os 18 marcadores locais dos pares TODO/issue. A suíte medida em
`1446b628` com `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` passou em 21 etapas,
com 114 sondas do worker e 3 casos Codex em `skipped`, conforme a
[REVIEW r9](docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/40-review-r9.md).
As jornadas usaram serviços simulados e não verificaram permissões reais no GitHub.

**Padronização.** As regressões de leitura do pedido escrito ficam na jornada pública de
`run`, com controles de título visível, oculto e duplicado e com a espera medida nos dois
resultados. Os Checks F1, F2 e R5–R12 exercitam o comportamento pelo procedimento que a
sessão usa. A regra operacional já está no procedimento e sua decisão na
[ADR 0027](docs/adr/0027-worker-campaign-evidence.md).

---

## 2026-11-26 — L5: a CLI diz o próximo passo e comprova a limpeza pós-merge

**Missão:** `20261121-l5-saida-humana-e-contrato-do-runner`, L5 da campanha `20261117-zerar-as-issues`.
A [missão](docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/00-missao.md#métrica)
fixa a métrica. As referências abaixo são os Checks do
[checkpoint](docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/checkpoint.md).

| Check | Antes | Depois |
|---|---|---|
| I1 | O maior ADR do checkout mascarava IDs já usados fora dele. | O próximo ID considera branches e worktrees visíveis e informa a origem externa. |
| I2 | O link dos agentes não instalava `/sdd-plan` e o preflight não avisava. | Os comandos do kit ganham links e o preflight avisa quando falta `/sdd-plan`. |
| I3 | A ajuda não dizia como deixar a corrida viva fora da sessão. | Mostra `setsid nohup`, o log por missão e `sdd status --no-gates`. |
| I4 | O Git podia regravar o índice durante uma consulta. | Status e prontidão do PR consultam com `GIT_OPTIONAL_LOCKS=0` nas portas medidas. |
| I5 | Um argumento como `-l` podia casar uma pasta por substring. | Opções não viram nomes de missão. A ajuda já funcionava antes. |
| I6 | A receita de Kaizen criava branch que rastreava a base. | O remédio inclui `--no-track`. |
| I7 | A recusa por checkout ocupado não apontava a leitura sem trava. | `CHECKOUT-BUSY` indica `sdd status --no-gates`. |
| I8 | Com app fora, o status mandava rodar de novo e escondia a QA já fechada em disco. | Ao detectar app fora ou errado, manda restaurar o app, dá o comando de status com a missão e distingue o relatório fechado da e2e não revalidada. Sem esse diagnóstico, segue indicando retomada. |
| I9 | A orientação acabava no merge. | Corrida concluída, status e corpo do PR indicam `sdd close` pós-merge, mesmo sem JIRA. |
| I10 | Só a ancestralidade da base liberava a limpeza. | Templates e juiz também aceitam ancestralidade do head de um PR confirmado `MERGED`. |
| I11 | O fechamento não dizia quais achados podiam sair. | Lista arquivo, linha, título e prova sem alterar o TODO. Sob squash só usa o PR da própria missão. |
| I12 | As referências a PR aberto envelheciam sem aviso. | O fechamento lista as linhas versionadas do PR confirmado como mergeado, fora dos handoffs. |
| I13 | O aviso de commit na base aparecia antes da TICKET que ainda ia cortar o branch. | O `run` derivado sem intervenção omite o aviso nesse caso. `retry`, `--phase` e `--budget-override` preservam o aviso porque podem commitar uma nota antes da TICKET. |
| I14 | O lembrete do juiz não mostrava o tamanho do backlog nem o custo possível. | Informa a contagem quando disponível e o teto configurado por sessão. |
| I15 | A instalação inicial sem idioma deixava a semente inglesa sem orientação. | Diz como trocar e substitui uma semente atual intocada de outro idioma, preservando arquivos editados. |
| I16 | A regra de âncora e a largura do TODO eram mais estritas na prosa que no sensor. | Os textos refletem o marcador do runner, a contagem que espera só zeros e a exceção da linha só de âncora. |
| I17 | Uma citação só pelo número podia parecer ADR do alvo. | Chapéus, comandos e templates citam o kit. `check-hat.sh` mede a regra. |

**Entrega medida.** Os 17 títulos do Gemba têm os hashes esperados de I1–I17 no TODO, todos
ancestrais de `04376a7`. A DOCS conferiu os pares um a um, sem usar a contagem global de I18.
A [QA em `9127882`](docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/30-handoff-qa.md#o-que-foi-feito)
registrou as 46 asserções do plano e os 28 mutantes catalogados. O reteste do R8
[comparado pela REVIEW r7](docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/40-review-r7.md#o-que-virou-incremento)
mostrou o leitor e a CLI excedendo o prazo de 10 s antes do conserto, com um milhão de linhas vazias.
Depois foram 0,53 s e 0,74 s, com a mesma prova e sem editar o backlog. Ao fim da revisão,
o checkpoint continha 26 incrementos `done`, de I1–I18 e R1–R8.

**Padronização.** As reincidências de alocação, instalação do comando, corrida destacada e
consulta do índice viraram comportamento ou ajuda da CLI, cobertos pelos Checks I1–I4.
A segunda prova e o alcance da alocação têm o [ADR 0025](docs/adr/0025-ids-across-refs-and-the-second-proof-of-a-resolution.md).
O mantenedor aceitou a segunda prova e os textos reservados. `CLAUDE.md` e a regra da
anatomia registram a convenção em `4110b42`.

**Custo da EXEC na série da campanha.** L1–L4 vêm das entradas respectivas deste log. Para L5,
foram somados os campos `dur=` das linhas `EXEC agent=sdd-executor` de
`.sdd/logs/20261121-l5-saida-humana-e-contrato-do-runner/pipeline.log`, que registra
`engine=codex`, `effort=medium` e `cost_usd=?`. Uma das 19 sessões do plano esgotou o prazo
(`rc=124`), e o tempo dela está no total. As outras oito sessões trataram R1–R8.
Os recibos `EXEC-*.json` não trazem cobrança nem estimativa numérica. Não dá para comparar em dólares.

| Lote | Effort da EXEC | Sessões (plano + R) | Duração total | Por sessão | Por item | US$ da EXEC | US$ por sessão | US$ por item | `R<n>` |
|---|---|---|---|---|---|---|---|---|---|
| L1 | `medium` | 10 (9 + 1) | 13 697 s | 1 370 s | 978 s | 13,21 | 1,32 | 0,94 (14) | 1 |
| L2 | `xhigh` | 7 (6 + 1) | 15 501 s | 2 214 s | 1 107 s | 24,04 | 3,43 | 1,72 (14) | 1 |
| L3 | `medium` | 10 (9 + 1) | 30 819 s | 3 082 s | 2 371 s | 27,32 | 2,73 | 2,10 (13) | 1 |
| L4 | `medium` | 14 (13 + 1) | 28 733 s | 2 052 s | 1 916 s | 34,51 | 2,47 | 2,30 (15) | 1 |
| L5 | `medium` | 27 (19 + 8) | 63 467 s | 2 351 s | 3 733 s | não aferido | não aferido | não aferido (17) | 8 |

O tempo acima é de sessão, sem as esperas entre elas. O lote, o motor e a quantidade de
rodadas mudaram juntos. A série não isola o efeito do effort. A remoção dos itens resolvidos
e o ajuste correspondente da catraca ficam no chore pós-merge.

---

## 2026-11-22 — O L4: o preflight mede o que afirma, e o `sdd run` para antes da sessão que será negada

**Missão:** `20261121-l4-preflight-health-e-sensores`, o L4 da campanha `20261117-zerar-as-issues`
(`adr: none`; uma linha datada na ADR 0019). EXEC em `medium`, como o L3. Treze incrementos do
plano e um `R<n>` (o R1 da r1, seis LOW num lote).

**Antes** (merge-base `86e16c0`, PR #458): os 15 itens do `TODO.md` sobre o `sdd preflight`, o que o
`sdd run` confere antes de gastar e quatro sensores, sem conserto. A sonda do `Bash` dava `ok` pela
resposta do modelo; o preflight não lia hooks, nem o `.skills` da `init`, nem a forma ou o preâmbulo
do `TODO_FILE`; o `sdd run` só descobria a skill sem regra de leitura com a REVIEW paga (US$ 5,61,
3 de 5 agentes parados); o juiz do `sdd kaizen` não passava pela guarda do chapéu;
`grep -c '^mut_' tests/check-mutation.sh` → **954**.

**Depois** (`cef90b1`, o merge do PR #464): os 15 itens com `RESOLVED by <hash>`; 46 asserções novas (as 41 do
plano e as 5 do R1) em `check-preflight.sh`, `check-dry-run.sh`, `check-kaizen.sh`, `check-hat.sh`,
`check-checkpoint.sh`, `check-health.sh`, `check-todo.sh` e `check-templates.sh`;
`grep -c '^mut_' tests/check-mutation.sh` → **986**, 32 a mais
(`git diff 86e16c0..cef90b1 -- tests/check-mutation.sh | grep -cE '^\+mut_[A-Za-z0-9_]+\(\)'`: os 31 do
plano e o `mut_KAIZEN_hat_guard_check_dropped` do R1), cada um provado por `--only`; `hat_crossed_escalation`
com 6 portas em vez de 4 (`grep -cE '^ +if [a-z_]+_escalation "\$phase"; then' bin/sdd` → 13 → 15).
A catraca não desce aqui (`todo-findings 91` antes e depois): os 15 saem no chore de depois do merge.

**O custo da EXEC ao lado do L3** (`~/.sdd/autonomy-log.jsonl`, linhas `session` com `phase: EXEC`
desta missão, somadas com `jq`):

| Missão | Effort da EXEC | Sessões (I + R) | Duração total | Por sessão | US$ da EXEC | US$ por sessão | US$ por item | `R<n>` |
|---|---|---|---|---|---|---|---|---|
| L3 | `medium` | 10 (9 + 1) | 30 819 s | 3 082 s | 27,32 | 2,73 | 2,10 (13) | 1 |
| L4 | `medium` | 14 (13 + 1) | 28 733 s | 2 052 s | 34,51 | 2,47 | 2,30 (15) | 1 |

O R1 sozinho foi a sessão mais longa (4 841 s, US$ 3,42): seis consertos, cada um com o seu mundo de
sabotagem numa cópia. A missão inteira até a REVIEW r2: 17 sessões, US$ 41,97, nenhuma parada. Até o merge, com a DOCS e as
duas sessões da PR: 20 sessões, US$ 46,51 e 34 518 s (linhas `session` da missão, `LC_ALL=C`), e uma
parada, o `handoff-blocked` da PR às 04:25, num conflito com a `main` que o worker resolveu com a
autorização do dono (`67d69db`).

**A rodada delta, terceira medida:** r1 inteira US$ 4,59, r2 delta (`base=74d35db`) US$ 1,63, razão
**0,35**, contra 0,39 no L3 e 0,36 no L2. Três corridas com o delta, as três abaixo de 0,4, e a mesma
forma nas três (r1 B com um R1 de lote, r2 A).

## 2026-11-21 — O L3: os gates do fim da linha leem o head que conferem, com a EXEC de volta a `medium`

**Missão:** `20261121-l3-gates-do-fim-da-linha`, o L3 da campanha `20261117-zerar-as-issues`
([ADR 0024](docs/adr/0024-the-end-of-line-gates-read-the-head-they-check.md)). Primeira corrida
depois do veredito do effort (entrada logo abaixo): EXEC em `medium`, o padrão do `.sdd/config.sh`,
lançada sem `EFFORT_*` no ambiente. Nove incrementos do plano e um `R<n>` (o R1 da r1).

**Antes** (merge-base `a0004df`): os 13 itens do `TODO.md` sobre os gates de EXEC, QA, REVIEW, DOCS
e PR e o corpo do PR sem conserto; o `gate_PR` pedia ao `gh` só `--json url`; nenhuma leitura do
código commitado depois da rodada de REVIEW; o K8 lia o `HEAD`; o `status: blocked` do `50-pr.md` e
da rodada não parava a linha; `grep -c '^mut_' tests/check-mutation.sh` → **926**.

**Depois** (`86e16c0`, o merge do PR #458): os 13 itens com `RESOLVED by <hash>`; as linhas `ok` de
`check-gates.sh`, `check-autonomy.sh`, `check-hat.sh` e `check-templates.sh` vão de **1 284 a 1 335**
(515 → 551, 503 → 505, 143 → 152 e 123 → 127: cada sensor numa cópia `git archive` de `a0004df` e de
`86e16c0`, e `grep -c '^  ok    '` na saída); `grep -c '^mut_' tests/check-mutation.sh` → **954**,
28 a mais (`git diff a0004df..86e16c0 -- tests/check-mutation.sh | grep -cE '^\+mut_[A-Za-z0-9_]+\(\)'`):
os 16 do plano, o `mut_PR_kit_lines_counted_in_fence` do R1, 9 dos consertos do CodeRabbit e 2 do
P2 do Codex no PR, cada um provado por `--only` (os 2 do Codex, pela r4 do worker, no
`check-gates.sh` sem `SDD_MUTANT`). A catraca não desce aqui (`todo-findings 91` antes e depois):
os 13 saem no chore de depois do merge.

**O custo da EXEC ao lado do L2 e do L1** (`~/.sdd/autonomy-log.jsonl`, linhas `session` com
`phase: EXEC`, somadas com `jq`; o L2 sem a sessão `3672ea89`, como na entrada abaixo):

| Missão | Effort da EXEC | Sessões (I + R) | Duração total | Por sessão | US$ da EXEC | US$ por sessão | US$ por item | `R<n>` |
|---|---|---|---|---|---|---|---|---|
| L1 | `medium` | 10 (9 + 1) | 13 697 s | 1 370 s | 13,21 | 1,32 | 0,94 (14) | 1 |
| L2 | `xhigh` | 7 (6 + 1) | 15 501 s | 2 214 s | 24,04 | 3,43 | 1,72 (14) | 1 |
| L3 | `medium` | 10 (9 + 1) | 30 819 s | 3 082 s | 27,32 | 2,73 | 2,10 (13) | 1 |

**Ressalva, e é ela que manda na leitura:** o L3 é código de gate com mutante, e cada sessão roda a
suíte inteira (uns 16 min nesta máquina, nota do I9) e o `--only` de cada mutante; o L1 e o L2 foram
prosa com asserção. A comparação não isola o effort: o L3 em `medium` custou menos por sessão que o
L2 em `xhigh` (2,73 contra 3,43) fazendo trabalho mais pesado, e mais que o L1 em `medium` (2,73
contra 1,32), que era mais leve. O veredito de voltar a `medium` não é refutado, e também não é
provado por esta corrida.

**A rodada delta, segunda medida** (a entrada abaixo pedia "o próximo lote com duas rodadas"): no L3
a r1 do runner (inteira) custou US$ 4,02 e a r2 (delta, `base=58c1274`) US$ 1,58, razão **0,39**,
contra 0,36 no L2 e 0,61 e 0,97 nos L1 e L1b sem delta. Duas corridas com o delta, as duas abaixo de
0,4: confirma a direção, com a mesma forma nas duas (r1 B com um R1 de lote, r2 A).

## 2026-11-21 — O veredito do effort da EXEC (volta a `medium`) e a rodada delta medida em dinheiro

**Origem:** o chore pós-merge do L2 (`20261120-l2-o-sdd-plan-e-o-planner`, PR #456), campanha
`20261117-zerar-as-issues`. Duas medidas que a missão deixou para depois do merge, lidas do ledger
(`~/.sdd/autonomy-log.jsonl`, `LC_ALL=C`, linhas `session`) e do log da corrida.

**1. O effort da EXEC.** O critério foi escrito antes do resultado (2026-11-20 20:40, pedido do dono:
*"quando fechar esse vamos voltar ao exec com esforço medium se passar na análise"*). O `xhigh` fica
só se o L2 fechar a REVIEW com 0 `R<n>` e em até 2 rodadas, um ganho de qualidade que pague o custo
por item maior.

| Missão | Effort da EXEC | Sessões de EXEC (I + R) | Duração total | US$ da EXEC | US$ por item | `R<n>` | REVIEW do runner |
|---|---|---|---|---|---|---|---|
| L1 | `medium` | 10 (9 + 1) | 13 697 s | 13,21 | 0,94 | 1 | 2 sessões, US$ 3,41 |
| L1b | `medium` | 6 (5 + 1) | 12 841 s | 11,29 | (1 item) | 1 | 2 sessões, US$ 4,40 |
| L2 | `xhigh` | 7 (6 + 1) | 15 501 s | 24,04 | 1,72 | 1 | 2 sessões (r1 B → R1 → r2 A), US$ 5,16 |

Fora da conta: a sessão `3672ea89` (2 710 s, US$ 3,85), que consertou os dois sensores que herdavam o
`EFFORT_EXEC` exportado no lançamento.

**Veredito pelo critério:** o L2 teve 1 `R<n>`, como o L1 e o L1b, e a mesma forma de REVIEW. O
`xhigh` custou 1,8× por item e não comprou a qualidade que o critério mede. A medida aqui é **por
item**, e não por sessão como na entrada do L2 logo abaixo (2,6× por sessão, com o I7 dentro), porque
foi o "por item" que o critério fixou antes do resultado. O veredito vale pelas duas, porque ele lê a
contagem de `R<n>`. A EXEC volta a `medium`
do L3 em diante, lançada sem exportar `EFFORT_*` e sem o `CLAUDE_EFFORT` do ambiente da sessão
interativa. A comparação é observacional, com a ressalva da entrada do L2: o trabalho e o número de
incrementos diferem entre os lotes.

**2. A rodada delta (ADR 0023) em dinheiro.** No L2 a r2 do runner custou US$ 1,36 e a r1 US$ 3,80:
uma razão r2/r1 de **0,36**. O "antes" que o § 3 da `.claude/rules/anatomia-do-agente.md` cita, 1,0 a
1,5, vem da missão do worker, que era código novo com 22 `R<n>`. Os dois lotes da própria campanha
anteriores ao delta são o controle mais próximo, pelo mesmo ledger (runners sem o `079bc39`, o
primeiro com delta: `git merge-base --is-ancestor 079bc39 <runner_sha>` → rc 1 nos dois):

| Missão | Runner | r1 | r2 | r2/r1 |
|---|---|---|---|---|
| L1 | `cc8509a`, sem delta | US$ 2,11 | US$ 1,30 | 0,61 |
| L1b | `336640e`, sem delta | US$ 2,24 | US$ 2,16 | 0,97 |
| L2 | `079bc39`, com delta | US$ 3,80 | US$ 1,36 | **0,36** |

O L1 já caía sem o delta (0,61), e o número de consertos da r1 não explica por quê: o L1b, também
com um `R1` só, ficou em 0,97 (`grep -oE '^\| *R[0-9]+ ' docs/handoffs/<missão>/checkpoint.md` → `R1`
nos três). É uma corrida com o delta, e o próximo lote com duas rodadas confirma ou refuta.

## 2026-11-20 — O L2: quinze regras do `/sdd-plan` e do planner ganham texto e asserção, com o EXEC em `xhigh`

**Missão:** `20261120-l2-o-sdd-plan-e-o-planner`, o L2 da campanha `20261117-zerar-as-issues`,
segunda corrida do worker sobre o kit: `sdd run` no worktree ligado, EXEC com `EFFORT_EXEC=xhigh`
vindo do ambiente do lançamento (o padrão do `.sdd/config.sh` segue `medium`), DOCS em `medium`, QA
e REVIEW nas settings. Seis incrementos do plano, um I7 nascido do gate vermelho e um `R<n>` (o R1
da r1).

**Antes** (medido no merge-base `079bc39`):
- **14** itens abertos no `TODO.md` sobre o `/sdd-plan` e o `sdd-planner`, mais um 15º sem linha (o
  chapéu dizia "Runs on Fable" e nenhum `agents/*.md` tinha `model:`); **0** asserções sobre essas
  frases;
- o `--red` só media inteiro: nenhum modo de listar sem rodar nem de rodar uma parte;
  `PROBE_FLOOR=412` no `tests/check-checkpoint.sh`;
- `tests/check-todo.sh --count` → **98**.

**Depois** (medido no head da DOCS, em 2026-11-20 23:08):
- **19** asserções novas: 16 `pass` em `tests/check-hat.sh` (o sensor imprime **140** linhas `ok`,
  0 `FAIL`), 2 em `tests/check-templates.sh` e a linha `rule:` do `--red --list`/`--only` no
  selftest do `check-checkpoint.sh` (`PROBE_FLOOR=447`, com os 4 probes do R1);
- `model: fable` no frontmatter do chapéu, espelho igual (`cmp -s` rc 0); o efeito no subagente
  só se mede no primeiro `/sdd-plan` depois do merge (pendência 4 do `00-missao.md`);
- **15** itens com `RESOLVED by` (os 14 do lote e o dos sensores do `EFFORT_*`), mais o de prosa do
  `docs/plan-only.md`, fechado na DOCS; `--count` → **105**, todas as âncoras no alvo (os 7 a mais
  são achados que a corrida registrou; a catraca desce no chore de depois do merge).

**No merge da branch** (`6198b68`, medido em 2026-11-21), os dois números andaram depois da DOCS:
- `PROBE_FLOOR=450`: o `00b8fad` somou os 3 probes do `--only` que o CodeRabbit pediu no #456;
- `--count` → **106**: o merge `4b60b47` trouxe da `main` o item do #455, e o delta da própria
  branch segue +7 (99 no merge-base de então, `daf51f9`, para 106).

**A corrida, lado a lado** (ledger `~/.sdd/autonomy-log.jsonl`, linhas `session`, somadas com `jq` e
`LC_ALL=C awk`; os números do L1 e do worker foram reconferidos no mesmo ledger e batem com o
`00-missao.md`):

| Medida | L1 (EXEC em `medium`) | L2 (EXEC em `xhigh`) | Worker (EXEC em `xhigh`) |
|---|---|---|---|
| Relógio, do lançamento ao `sdd run rc=` | 6 h 22 min | 16:20 → 23:05 até abrir a DOCS (6 h 45 min); o total fecha no diário da campanha | 16 h 44 min |
| Sessões e custo | 15, US$ 20,22 | 11 até a DOCS, US$ 34,56 | 26, US$ 127,77 |
| Minutos por sessão de EXEC | 22,8 (10 sessões) | **37,9** (8 sessões, 5 h 04 min) | 40,7 (18 sessões) |
| US$ por sessão de EXEC | US$ 1,32 (US$ 13,21) | **US$ 3,49** (US$ 27,89) | US$ 4,83 (US$ 87,03) |
| Rodadas de REVIEW e incrementos | 9 I e 1 R; r1 B → R1 → r2 A | 6 I, 1 I do gate e 1 R; r1 B → R1 → r2 A (Documentation B, prosa) | 11 I e 22 R |
| Do PR aberto ao merge | 1 h 44 min (#446) | fecha depois do merge, no diário | cerca de 27 h |

QA 1 sessão (US$ 1,50), REVIEW 2 (US$ 5,16). Nenhuma parada (`kit-touched`, `hat-crossed`,
`foreign-commit`, `session-died`, `budget-exhausted`); **2** linhas `DENIED` no journal, as duas em
`/tmp` (um `Read` e um `Write` de sabotagem).

**Leitura:** com o mesmo gênero de trabalho e a mesma quantidade de laços de revisão (uma volta de
`R<n>`, duas rodadas), o EXEC do L2, em `xhigh`, custou **1,66×** o tempo e **2,6×** o dinheiro por sessão do
L1. Uma das 8 sessões de EXEC (o I7, US$ 3,85, 45 min) existiu por causa da própria variável: dois
sensores liam o `EFFORT_*` herdado, e a suíte ficou vermelha sob `EFFORT_EXEC=xhigh`.

Duas ressalvas (a primeira corrige a do `00-missao.md`, que dizia que o L2 contra o L1 isolava o effort):
- **A comparação é observacional e não isola o effort.** O L2 e o L1 são do mesmo gênero (prosa com
  asserção), da mesma semana e da mesma suíte, mas o trabalho e o número de incrementos diferem, e
  dividir por sessão não controla isso (CodeRabbit no #456). O worker foi código novo e entra para
  mostrar onde o tempo foi (o laço de revisão: 22 R, 27 h do PR ao merge).
- Cada `gate_EXEC` roda a suíte inteira, que cresce com o tempo, e os lotes não têm o mesmo número de
  incrementos (9 no L1, 6 no L2): por isso a medida é **por sessão**, nunca o total.

---

## 2026-11-19 — O L1, primeiro lote que o worker roda sozinho: 14 achados de prosa ganham frase e asserção

**Missão:** `20261117-l1-a-prosa-do-chapeu`, o L1 da campanha `20261117-zerar-as-issues` e o piloto
do worker (ADR 0022): rodou por `sdd run` no worktree ligado do kit, sob a delegação `pr` só do L1
assinada às 15:15, com o executor e a DOCS em effort `medium` e a QA e a REVIEW nas settings.
Nove incrementos do plano e um `R<n>` da REVIEW (o R1 da r1).

**Antes** (medido no merge-base `cc8509a`):
- **14** itens abertos no `TODO.md` cujo conserto é uma frase num chapéu, num doc do operador, nas
  sementes do `TODO.md` ou na ajuda do `sdd why`; **0** sensores sobre essas frases (o catálogo de
  mutação sabota `bin/sdd` e não alcança prosa);
- **0** itens com `RESOLVED by` no `TODO.md`.

**Depois** (medido no head da DOCS, em 2026-11-19 21:32):
- **16** asserções novas, cada uma vermelha antes da sua frase: 14 em `tests/check-hat.sh` (as 13 do
  plano mais a do R1; o sensor imprime **119** linhas `ok`) e 2 em `tests/check-templates.sh` (uma por
  semente);
- **14** itens com `RESOLVED by <hash>`, títulos byte a byte iguais; `tests/check-todo.sh --check` →
  103 achados, todas as âncoras no alvo; catraca sem mudar (desce no chore de depois do merge);
- os cinco chapéus editados iguais ao espelho (`cmp -s` rc 0); suíte verde em todo gate.

**A corrida** (`pipeline.log` da missão, 16:00 → 21:17): **13** sessões, **US$ 17,82**, 4 h 34 min de
sessão: EXEC 10 sessões, US$ 13,21 (as 9 do plano e a do R1); QA 1, US$ 1,20; REVIEW 2, US$ 3,41 (r1
com nota B e um MEDIUM, r2 com nota A). **Nenhuma** parada (nenhuma `kit-touched`, `hat-crossed`,
`foreign-commit`, `session-died` ou `budget-exhausted`), **0** linhas `DENIED` no journal. Para
comparar: a missão anterior no mesmo arranjo (`20261117-o-worker-orquestrador`, código) fez 24
sessões e US$ 119,74 até a r4.

**O que a execução ensinou:** o teto da chamada `Bash` do harness (120 s por padrão, 600 s no
máximo) apareceu três vezes na mesma missão: é o item N (o `sdd why … EXEC` cortado aos 2 min), o
executor teve de rodar a suíte destacada no I6 e no I9 porque ela não cabe em 590 s, e o R1 nasceu de
a receita de espera do revisor, escrita no I3, não subir o `timeout` da própria chamada. É lição
reincidente: vira linha `⛔` no `45-docs.md` desta missão, com texto proposto para o `turn_rule` do
`boot_prompt()` em `bin/sdd`, que fala a toda fase e que esta missão não pode editar (decisão 1).

**O fecho** (2026-11-19 23:50, nota do chore de pós-merge): a DOCS e a PR somaram 2 sessões
(US$ 1,95 e US$ 0,45), e a corrida fechou com **15** sessões e **US$ 20,22**, saindo com rc 2 só pelo
carimbo, que missão do kit dispensa. O ato `review` do worker consertou os 6 achados do CodeRabbit em
`729fbf6`, com 3 asserções novas. A rodada delta r3 deu A em todo critério, o recibo do Codex veio
limpo no `4fc4ddd`, e o PR #446 entrou por merge commit em `91a7524`, com o sim do dono, porque a
delegação na `main` era `pr`. Três Minor do CodeRabbit sobre o `4fc4ddd` e 4 dos 5 LOW da r3 foram para o
chore de pós-merge, junto com os 14 itens e a catraca. Fica para medir o lote seguinte, que a campanha
compara com este.

---

## 2026-11-18 — A delegação deixa de ser palavra: seis verbos que respondem por artefato

**Missão:** `20261117-o-worker-orquestrador` ([ADR 0022](docs/adr/0022-the-worker-is-a-session-orchestrator.md)),
a primeira missão do kit executada por `sdd run` num worktree ligado, pelo `sdd` do PATH (decisões 6
e 12 do `00-missao.md`). Onze incrementos do plano, dois `F<n>` da QA e dezoito `R<n>` da REVIEW,
contados em 2026-11-19: R1 e R2 da r1, R3 e R4 da r2, R5 da r3, R6 a R10 da r5, R11 a R13 da r6,
R14 e R15 das decisões do dono sobre as pendências da r6, R16 e R17 da r7 e R18 da r8 (a r4 não abriu
nenhum).

**Antes** (medido em `5221477`, o corte da branch, e no merge-base `7ea43e3`):
- `bin/` com `sdd`, `sdd-coordination.py` e `sdd-link-agents`; `commands/` só com `sdd-plan.md`:
  **0** verbos do worker. Do roadmap W1–W7, só o W1 no código;
- a delegação era **palavra**: valia "nesta sessão", a cadeia do Plano 7 do `dotp-remake` precisou de
  um SIM novo do dono quando a janela virou (M26), e a da 5a foi marcada "usada e esgotada" à mão
  numa memória do agente;
- os juízos que decidem um merge eram leitura do modelo, e erraram **4** vezes no registro (M1, M13,
  M23, M24 do `2026-11-16-o-worker-merge-delegado.md`);
- **16** sensores (`ls tests/check-*.sh`); catálogo com **813** mutantes, nenhum `mut_WORKER_*`.

**Depois** (medido no `444f1d9`, o head da REVIEW r4, em 2026-11-18):
- `bin/sdd-worker`, **6** verbos (`delegate`, `level`, `allows`, `budget`, `next`, `pr-ready`), 932
  linhas, e `commands/sdd-worker.md`, o laço da sessão, 215 linhas;
- a delegação é um **arquivo** por campanha (`delegation.md`), assinado por `sdd-worker delegate` com o
  digest das seis chaves e do teto de cada lote; ausente, ilegível, sem assinatura, editada, vencida
  ou sem pager, vale `assisted`;
- `tests/check-worker.sh` sozinho: **45** linhas `ok`, 0 `FAIL`, `worker verbs: 44 probe(s)`, 38 s;
  **17** sensores; **41** mutantes `mut_WORKER_*`, catálogo **854**, todos aplicando (`--anchors` no
  `e0e6fcf`, pela r4);
- a campanha do kit, 83 itens em 6 lotes: `bin/sdd-worker level
  docs/superpowers/campaigns/20261117-zerar-as-issues` → `level assisted — illegible` (prazo e tetos
  são do dono, e não há assinatura).

**A corrida** (ledger desta máquina e `pipeline.log` da missão, até a REVIEW r4): **24** sessões,
**US$ 119,74**: EXEC 18 sessões, US$ 87,03; QA 2, US$ 8,42; REVIEW 4, US$ 24,29. Nenhuma parada pelo
arranjo (nenhuma `kit-touched`, `hat-crossed`, `foreign-commit` nem `session-died`). Uma parada às
09:34: a r3 deu B com o teto de rodadas esgotado (`budget-exhausted`, `REVIEW_MAX_ITER=3`), e a r4
rodou por `--phase REVIEW`. As r1, r2 e r3 deram B em Error Handling pela mesma classe em três sítios:
o worker não lia o `.sdd/config.sh` que o `sdd run` lê — primeiro nenhum (o teto, R1), depois só o do
checkout da campanha, quando o runner lê o do worktree da missão (o teto, R3; o pager, R5). **18** negações no journal: 8 `Write` de rascunho em `/tmp`, 6 `Read`
nas `references/` do `codereview` (o `READ_EXTRA` do kit é vazio), 3 `Bash` e 1 `Read` em `/tmp`.

**O que a execução ensinou** (notas e rodadas da missão): o pedido da r3 ao executor, "feche a classe,
não o sítio", foi o que parou o laço: o R5 reusou o `checkouts_of` do `budget`, e a r4 conferiu os
quatro chamadores do `config_key`. Sítio consertado um a um tinha custado duas rodadas.

**O que fica para medir** (pendente): o PR e o merge desta missão; a primeira campanha assinada (o L1
do kit); e o `sdd health` da série, quando a catraca zerar.

---

## 2026-11-12 — As 13 reincidentes do `TODO.md` ganham conserto e sensor

**Missão:** `20261112-as-reincidentes-primeiro`, o lote 1 de zerar a catraca. O recorte são os itens
abertos que já tinham voltado pelo menos uma vez (a linha `RECURRED`), um incremento por item e o H em
dois: prosa do `/sdd-plan`, do planner e do publisher (I1–I7), o `check-todo.sh` (I8) e o runner
(I9–I14). Executada à mão num worktree ligado, pelo `superpowers:executing-plans`, fora do `sdd run`; sem
`sdd health` nem carimbo de mutação, por decisão do humano (decisão 6 do `00-missao.md`).

**Antes** (medido em `a48cf3c`, 2026-11-12, e no `796ec91`, o commit do grill):
- **13** itens abertos com `RECURRED`, somando **25** voltas em quatro projetos (`dotp-remake`,
  `magic_tutor`, `warehouse_explorer_web`, `sdd_agents`), nenhum com conserto no código: **10** itens e
  **22** voltas em `a48cf3c`, e mais 3 itens com uma volta cada, que o grill desta missão registrou
  (`796ec91`, as três `RECURRED 1: sdd_agents/20261112`); a maior, o `/sdd-plan` sem saída para o
  agente não registrado, com **10** voltas;
- `ok` por sensor, rodado sozinho: `check-hat.sh` 96, `check-templates.sh` 113, `check-gates.sh` 484,
  `check-preflight.sh` 162, `check-dry-run.sh` 87, `check-todo.sh` 15;
- `tests/check-mutation.sh --anchors`: `all 792 mutants still apply and leave valid code`.

**Depois** (medido em `59b5f96`, o último commit de código dos incrementos, e nas três revisões
abaixo, cada uma no seu sha; a suíte rápida rodou verde num clone de rascunho a cada um a seis
incrementos, oito corridas de 604 a 670 s):
- **13** itens com `RESOLVED by <hash>`, o hash do incremento que consertou cada um
  (`grep -cE 'RESOLVED by [0-9a-f]{7,40}' TODO.md` → 13); a catraca segue em 86 até o chore pós-merge
  (88 com os dois achados registrados depois: o do `gh pr edit` no fecho, e o do lint no codereview);
- `ok` por sensor, do mesmo jeito: `check-hat.sh` 103 (+7), `check-templates.sh` 114 (+1),
  `check-gates.sh` 488 (+4), `check-preflight.sh` 167 (+5), `check-dry-run.sh` 90 (+3),
  `check-todo.sh` 16 (+1);
- `--anchors`: `all 808 mutants` (+16, todos de `bin/sdd`, cada um provado com `--only` contra o
  sensor que o mata). Dois mutantes antigos foram reapontados porque a linha deles mudou de forma
  (`COORD_owner_hidden`, `BOOT_reason_dropped`), e seguem pegos;
- a revisão final do branch, por um revisor novo, achou uma Important e nove Minor. A Important virou
  o R1 (`215fd54`): o boot deixou de chamar de sessão morta a sujeira sem stream órfão. Com ele,
  `check-dry-run.sh` 91 (+4 contra o antes) e `all 810 mutants` (+18);
- a revisão do PR #391 (CodeRabbit e Codex; o Copilot ficou sem cota) pediu três consertos com probe:
  R2 e R3 (`820787e`) e R4 (`5ee401c`). Com eles, `check-gates.sh` 490 (+6 contra o antes),
  `check-preflight.sh` 168 (+6) e `all 812 mutants` (+20);
- o `codereview:codereview` do branch inteiro (`a48cf3c..f400350`), que a missão tinha tirado do
  runner, achou 4 MEDIUM e 21 LOW, sem CRITICAL nem HIGH. Os MEDIUM viraram R5–R8: os 3 avisos de
  lint que a suíte pulou, medidos com o `shellcheck` 0.11.0 do cache do `uv` (4 na base, 7 no head,
  4 depois do R5); o stream de uma sessão morta, que nunca se aposentava (R6, `3636961`); o parágrafo
  da sobra no executor, lido depois do `TEST_CMD` (R7, `2e4b0b3`); e este registro. Com eles,
  `check-dry-run.sh` 92 (+5 contra o antes), `check-hat.sh` 104 (+8) e `all 813 mutants` (+21).

**O que a execução ensinou** (notas da missão): o `--only` roda um controle sem sabotagem antes do
mutante, e foi esse controle que achou o regime 8 do `check-autonomy.sh` vermelho no I14: um leitor novo
do `pipeline.log` imprimia o erro cru quando o journal não se lê. O "nearest" do `check-todo.sh
--anchors` nem sempre é a linha para onde a âncora foi: no I12, 7 das 32 sugestões apontavam outra
ocorrência do símbolo, e o mapa do `git diff -U0` respondeu certo.

**O que fica para medir** (pendente): o `sdd health` da série, quando a catraca zerar, mede os 808
mutantes de uma vez; e o `Monitor` liberado ao planner (I3) só se prova num `/sdd-plan` real.

---

## 2026-10-26 — O `sdd health` pula o catálogo com a chave já medida

**Missão:** `20261026-health-pula-catalogo` (ADR 0021), que fecha dois achados do `TODO.md`: o de
prioridade (`RESOLVED by 6dbd63c` e `11fe1fe`) e o do mapa no checkout (`RESOLVED by 4ae37c9` e
`3e728d6`). O carimbo vira um conjunto de chaves medidas verdes, um arquivo por chave em
`<git-common-dir>/sdd-mutation/stamps/`, e o mapa dos matadores passa a morar em
`<git-common-dir>/sdd-mutation/killers.tsv`. O checkout principal e toda worktree ligada do clone leem e
gravam esse lugar. O `sdd health` pula o catálogo quando a chave do conteúdo já está no conjunto, e o
`--full` força. Executada de forma interativa numa worktree ligada: cinco incrementos, o ciclo de QA 1
(F1, F2) e o R1 da REVIEW r1.

**Antes** (`00-missao.md` § Problema, medido em 2026-10-25):
- o `sdd health` rodava os 775 mutantes sempre: **10 h 58 min**, 775 de 775 pegos, sem mapa, para o
  PR #327, cujo diff era só `TODO.md` e catraca, os dois fora da chave. 34 de 40 commits de primeiro pai
  da `main` não movem a chave;
- dos 10 checkouts do kit na máquina, só o principal tinha carimbo, e velho (`b04da602` contra
  `05dc39fc`), e só ele tinha o mapa;
- a volta do mapa e do carimbo ao checkout principal era passo **manual**, escrito no
  `docs/failure-modes.md` e repetido ao humano pelo `/sdd-plan` (`commands/sdd-plan.md:49–54` no
  `c114e36`);
- asserções `skip:` no `check-health.sh`: **0**; `stamp: gate_PR reads the key a linked worktree
  stamped…` no `check-gates.sh`: **0**; `killers:` no `--anchors`: **0**.

**Depois** (suíte do relay no `093a02b`: `tests/run-all.sh` rc 0, 539 s, 2059 `ok`, 0 `FAIL`,
`anchors: all 792 mutants still apply`):
- com a chave no conjunto, o `sdd health` chama a suíte **sem** `--with-mutation` e diz
  `catalogue skipped … ./bin/sdd health --full measures it again`. As asserções `skip:` vão de **0 a
  5**, e uma delas é a worktree ligada que pula sobre a chave que o checkout principal mediu;
- o lugar compartilhado: `stamp: gate_PR reads the key a linked worktree stamped, and the old
  .sdd/logs/mutation-stamp alone opens nothing` (**0 → 1**) e `killers: the map lives in the git common
  dir a linked worktree shares…` (**0 → 1**);
- a volta manual vira **nenhuma**: o `/sdd-plan` manda não copiar nada para a worktree e não pede nada
  de volta (`20ea32e`). A probe `command: /sdd-plan says the killer map and the stamp outlive git
  worktree remove` segura a frase e a ausência das duas ordens velhas, e o verbete do
  `docs/failure-modes.md` perdeu a receita da união e da cópia (`3684fdd`);
- o catálogo vai de 775 a 792 mutantes. A catraca `todo-findings` é a da `main` (62, depois do #329), e
  a missão não acrescentou item.

**O que fica para medir** (pendente, não medido): a M3. O primeiro `./bin/sdd health` no checkout
principal depois do merge tem de imprimir a linha do pulo e terminar em **≤ 20 min**, contra as
10 h 58 do #327. A suíte rápida, que é o que o pulo custa, deu 672 s com a máquina ociosa e 539 s no
`093a02b`. Antes da M3 vem o carimbo do operador, depois dos bots, que paga o catálogo desta branch com o
mapa de 775 linhas da worktree como semente. Se outro PR mover a chave entre o carimbo e o merge, a M3
se mede no merge seguinte que não a mova.

**Limites declarados** (ADR 0021, Consequences): a chave só cobre conteúdo, então troca de máquina ou de
ferramenta passa sem ser vista, e o remédio é o `--full`; o conjunto nunca é podado; dois catálogos no
mesmo instante podem perder uma linha do mapa; outro clone mede de novo; a semente traz de volta, com a
linha velha, um slug que a gravação tirou (tempo, nunca veredito); e até o primeiro catálogo depois da
branch não há mapa compartilhado.

---

## 2026-10-21 — A sessão lê o que o boot manda ler

**Missão:** `20261020-a-sessao-le-o-que-o-boot-manda` (F9, ADR 0019), o plano que o veredito de
`bad6168` deixou. Toda sessão que o runner abre (fase, `sdd close` e a sonda do `sdd preflight`)
recebe `Read(/$SDD_HOME/templates/**)`, só de leitura, mais uma regra por entrada do `READ_EXTRA` do
projeto; cada negativa do harness vira uma linha `DENIED` no journal; e o preflight prova a regra
numa sessão sem settings. Executada de forma interativa num worktree ligado: seis incrementos e a
rodada de conserto da revisão final (R1, R2). Os três achados da janela entraram no `TODO.md` pelo
chore #309 (decisão 4 do grill), e não pelo I2 que a entrada do veredito, abaixo, previa.

**Antes** (janela de `bad6168`: `05-verdict.md` e `01-plano.md`, § Contexto verificado): `Read`
negado fora do repo em **13 de 47** logs de sessão do lighthouse e **4 de 23** do jrc-libs; **54**
leituras negadas nas referências da `codereview` (40 + 14); **6 + 2** negativas nos próprios
templates; um TICKET parado (`handoff-blocked`) e uma intervenção, destravados à mão com
`additionalDirectories`. A sonda de rascunho sob as flags do `run_phase` e sem settings respondia
`DENIED` (11:41 em 2.1.296; remedida no grill em 2.1.304). O `sdd preflight` dizia "ok" nos três
casos, e nesta máquina o `additionalDirectories` do operador lia o template sem regra nenhuma (p4).

**Depois** (medido pelo relay em 2026-10-20, Claude Code 2.1.304, worktree em `d8ef2aa`, o código
dos incrementos; R1 e R2 só mudaram avisos do preflight):
- sonda isolada (`--setting-sources ""`, cwd num `mktemp -d`, haiku), às 22:59: com a regra
  `Read(//home/joruge/repos/sdd_agents-f9/templates/**)`, o `Read` de `templates/handoff.md`
  devolveu `---` e `permission_denials: []` (US$ 0,00197); sem a regra, `DENIED`, com a negativa do
  `Read` (US$ 0,00047); a escrita no mesmo diretório, com a regra, `DENIED`, com a negativa do
  `Write` e o arquivo não criado (US$ 0,00125). Leitura **`DENIED` → lida**; escrita **`DENIED` →
  `DENIED`**;
- `./bin/sdd preflight` no worktree, 23:00–23:07: rc 0 e a linha `ok   a session with no settings
  reads the kit templates under the phase flags (the kit's read rule works)`, numa máquina cujas
  settings já liberam os templates; a mesma corrida numa cópia do kit com o `kit_read_rules`
  sabotado (`return 0`): a projeção perde a regra (`--allowedTools Bash`) e o preflight sai rc 1,
  `1 check(s) failed`, na linha `fail  a session with NO settings … was DENIED reading
  …/templates/handoff.md`. Preflight **verde sem a regra → vermelho sem a regra**;
- `tests/run-all.sh` verde em `259222b`: 2027 linhas `ok`; catálogo de mutação 716 → 742 mutantes
  (`--anchors`, todos se aplicam). O carimbo (`./bin/sdd health`) fica para depois da revisão do PR.

**O que fica para medir** (pendente, não medido): na próxima janela do juiz, **0** `Read` negados em
`$SDD_HOME/templates/` nos logs de sessão dos alvos (eram 6 no lighthouse e 2 no jrc-libs), **0**
TICKET `handoff-blocked` por leitura negada, e toda negativa restante nomeada como `DENIED` no
`pipeline.log` da missão (item 4 da Verificação end-to-end do `01-plano.md`). As negativas nas
referências das skills só caem quando cada alvo declarar o `READ_EXTRA` (o yokoten das Pendências);
até lá o preflight nomeia cada skill descoberta, com a entrada a declarar.

**Limites declarados** (ADR 0019, Consequences): uma regra `deny` nas settings do alvo bloqueia a
fase e não a sonda isolada; a gramática do `READ_EXTRA` segura o nome e não o alcance (uma entrada
igual a `$HOME` passa e vira `Read(//home/<usuário>/**)`); um symlink redirecionado durante a sessão
falha fechado; e as duas sondas pagas do preflight têm teto de custo, nenhum de tempo.

---

## 2026-10-20 — O veredito da janela do lote 7: `melhorou` sobre `bad6168`

**O que foi julgado:** o lote 7 (PR #252, ADR 0018), a única versão de comportamento desde `0270727`.
Foi medido em quatro missões reais de três repositórios (`sales_quote` 2, `jrc-libs` 1 e
`lighthouse_project` 1), todas em harness 2.1.296. A janela absorveu sete merges do kit que não
tocaram `bin agents templates config` (os lotes 8, 9 e 10 e os chores), sem partir: é a ADR 0014
funcionando.

**Antes → depois** (`sdd kaizen --series`, `previous` = `0270727` → `latest` = `bad6168`):
- `advance_rate` 0,98 → 0,97;
- `outcomes` 65/1/0 → 99/2/1 (advanced/churned/idle), sobre 66 → 102 sessões;
- rótulos 25/0/2 → 20/0/4 (ok/leve/refez);
- escaladas `handoff-blocked` + `hat-crossed` → `handoff-blocked` + `increment-blocked` +
  `kit-touched` ×2;
- custo US$ 192,06 → 353,08;
- intervenções (`sdd autonomy --all-repos --by-mission`) 5 em 5 missões → 8 em 4 (6, 2, 0, 0).

**Por que `melhorou` com agregados parados:** a fonte de intervenção que o lote atacou secou. As
linhas `manual` de QA foram de 3 a 0. A missão com `qa: skipped` fechou a QA em uma sessão de
US$ 1,44 e um lançamento só. O reteste depois de `F<n>` rodou três vezes pela rota nova, e as
chamadas a `Skill` nas 15 sessões de QA são 0. Os 19 carimbos `data:` caem dentro da janela da
sessão. As duas missões do `sales_quote`, o pedaço comparável, fecharam com 0 intervenções e 12
células `ok`.

Os quatro `refez` têm causa fora do lote:
- `kit-touched` ×2: o operador puxou merges só de docs para o checkout do kit no meio da corrida;
- `handoff-blocked`: o harness negou ao TICKET a leitura dos templates;
- `increment-blocked`: um Jidoka bom, que achou um defeito real do driver.

**Limites declarados:** mistura diferente (dois projetos novos); harness diferente entre as fatias
(2.1.291 × 2.1.296); o eixo não lê `commands/`; o comparável repo com repo são duas missões.
Veredito e análise em `docs/handoffs/20261020-a-sessao-le-o-que-o-boot-manda/05-verdict.md`.

**O que a janela ensinou e virou plano:** o `boot_prompt` manda toda fase ler `$SDD_HOME/templates/`,
e sob as flags do `run_phase` (`--allowedTools Bash`) o `Read` fora do repo é negado. Reproduzido
às 11:41, em 2.1.296. Nos logs de sessão, 13 de 47 no lighthouse e 4 de 23 no jrc-libs têm `Read`
negado, com 54 negativas só nas referências da `codereview`. No `sales_quote` são 0 de 33, porque ele
tem `"Read(*)"` posto à mão. A missão nascida na mesma pasta dá à sessão uma regra só de leitura
(medida às 11:42: a escrita continua negada, e o `--add-dir` a liberaria), nomeia toda negativa no
journal e põe o `sdd preflight` para ler um template. Os três achados que não cabem nela vão ao
`TODO.md` pelo I2 da própria missão.

---

## 2026-10-16 — Lote 10: as cinco livres

**Missão:** `20261016-lote-10-as-cinco-livres`, a leva dos cinco itens do backlog que só tocam `tests/` e
`commands/` (#277, #278, #279, #280 e #281) e por isso não partem a janela do juiz do lote 7
(`./bin/sdd kaizen --series` às 20:01: `latest.kit_sha: bad6168`, `missions: 1`, `guard.sufficient: false`,
`window_broken: false`). Três saem por conserto (#278, #280, #281) e dois por decisão (#277, #279).

**Antes** (remedido no fecho): a família da regra 2 do `tests/check-checkpoint.sh` não convergia sob revisão
adversária. O Codex fez **6 rodadas** no PR #267 (lote 8; 6 P2 e 1 P1) e **5** no PR #274 (lote 9; 7 P2, todos
grafias novas da regra 2), contadas pela API do GitHub às 20:00. O sensor foi de **1811** linhas e
`PROBE_FLOOR=128` (`9c13855`) para **3254** e `398` (`3208161`). No corpus de **67** checkpoints (30 do kit, sem o
desta missão, e 37 dos alvos: `lighthouse_project` em `3794fc9`, `sales_quote` em `a1ad4b74`), **0** linhas de
tabela escrevem uma grafia aberta da família (`>(`, terceiro descritor, `2>$f`, `/dev/./stdout`, `/dev/stdout`,
`/proc/…/fd/1`, `grep () `, `POSIXLY_CORRECT`, `exec N>&1`; grep às 20:00), e a forma do #279 (padrão entre aspas
duplas com expansão depois da âncora) só aparece na I10 de `20261002-onde-o-comando-do-humano-escreve` e na I20
de `20261003-lote-3-a-catraca-desce`, ambas fechadas. A substituição de processo da stderr (#278) passava calada:
com o sensor da `3208161`, a célula `` `o=$(bash tests/check-a.sh 2> >(cat)); grep -c 'caso' <<< "$o"` → `1` ``
sai `0 under the anchor rule` com rc 0, e o mesmo com `2>>`, `2<>` e `2>  >(tee /dev/null)` (fixtures no
`--check` às 20:00); o `2>|` só se mede em processo, porque o `|` cru na célula já é recusado pela regra do
pipe, nos dois sensores. O passo 2 do `/sdd-plan` mandava abrir o worktree "on the branch the mission will
declare in `branch:`" antes de o grill decidir o id (#280), e o planner herdava o cwd do checkout principal: no
lote 9 um `2>e` relativo gravou `?? e` ali (#281). `check-hat.sh`: **11** linhas `command:`;
`check-checkpoint.sh --selftest`: **8** linhas `rule:` (as duas da `3208161` num `git archive`, às 19:30).
Catraca **17**.

**Depois** (sensor do HEAD, mesmos comandos): as quatro grafias que cabem numa célula saem rc 1 com
`0 of 1 pattern(s) anchored`, e o `2>|` fica vermelho em processo (`mg_merges`, nota do I2): **0 de 5 → 5 de 5**.
Os controles (`> >(cat)`, `1> >(cat)`, `12> >(cat)`, `2>/dev/null`) seguem `0 under the anchor rule`. Nos alvos,
**106 → 106** recusas (sensor da base e do HEAD na mesma corrida, 19:29:18–19:29:29, 37 checkpoints, mesmos
shas), com a saída do `--check` idêntica byte a byte; a varredura do kit segue limpa (`199 cell(s) under the
rule, 266 row(s) in 32 file(s)`, já com o checkpoint desta missão). Linha nova `rule: a process substitution
that takes stderr counts as a merge`: `--selftest` **8 → 9** linhas `rule:`, `RULE_FLOOR` 8 → 9, `PROBE_FLOOR`
398 → 412, o sensor 3254 → 3308 linhas. No I2, 16 sabotagens e 13 mortas; as vivas são os pisos baixados
sozinhos e a guarda do grupo em `-ge`, que só decide com a regra quebrada, declaradas no cabeçalho (nota do
I2). O `/sdd-plan` corta `-b <provisional>` e o planner a renomeia com `git branch -m` na decisão do id,
enquanto ela não tem upstream; o relay exige `cd <worktree> &&` em todo comando do planner e confere
`status --porcelain` e `HEAD` do checkout principal a cada devolução: `check-hat.sh` **11 → 13** linhas
`command:`, 12 sabotagens no I3, 12 mortas (nota do I3). O FAIL do par `--no-track` passou a nomear as duas
causas que o literal mede (`fbe202e`). A catraca vai a **15** na branch (#277 e #279 viram registros
decididos, `d8a6290`) e a **12** depois do chore pós-merge, que apaga #278, #280 e #281 pelo `RESOLVED by`.

**Por que parar de remendar:** o critério que fecha a família é uma Check real do corpus (decisões 1 e 5 do
grill). O #278 é barato e decidível pelo texto. O #277 (o que só o runtime decide) não tem dono: no PLAN a
asserção ainda não existe, o gate não executa texto de modelo e o planner está congelado. Recusar o #279
deixaria vermelhos 2 checkpoints fechados do kit. Grafia nova da regra 2 achada no PR vai para os limites
declarados no cabeçalho, sem item; da 4ª rodada em diante vai ao `TODO.md`, e o humano decide o merge.

**Achados:** nenhum novo. O item congelado "A devolução do planner ao relay não tem regra de idioma" citava
`commands/sdd-plan.md:89`, que já era a `:92` na `3208161` e é a `:111` desde o I3; a citação passou a nomear a
seção pelo título, com o literal (`31cfc09`).

---

## 2026-10-16 — Lote 9: o papel de cada palavra

**Missão:** `20261016-lote-9-o-papel-de-cada-palavra`, a leva dos três itens do backlog cujo conserto
mora só em `tests/check-checkpoint.sh` (#269, #270 e #272, todos na regra 2) e que por isso não parte a
janela do juiz do lote 7 (`./bin/sdd kaizen --series` às 11:42: `latest.kit_sha: bad6168`, `missions: 1`).

**Antes** (o sensor da `9c13855`, remedido no fecho às 11:41 com `lighthouse_project` em `3531a42` e
`sales_quote` em `a1ad4b74`): o `--check` sobre os 36 checkpoints dos dois alvos recusava **114**
células pela regra 2 (16 + 98), **2** delas na LH-4. A regra via 2 das 13 grafias que mesclam a
stderr na stdout (`2>&1` e `2>&1-`): `&>`, `>&` e `&>>` passavam calados. Guardava as palavras do grep em
duas listas soltas, então um argumento de opção (`--label='^  ok    x'`) ou um FILE com nome de âncora
contava como padrão, e não lia a opção entre aspas (`'-v'`, `"-F"`), o `--fixed-regexp` nem o `-z`: seis
falhas abertas, 0 de 6 recusadas, e dois fechados por acidente (o padrão ancorado escrito com escape e o
FILE chamado `grep`), 0 de 2 aceitos. E recusava o `grep -c` de esperado `0` sobre a saída mesclada de
um build, que nunca fica verde sobre uma linha `FAIL` que o padrão casa (a I8 da LH-4).

**Depois** (os mesmos comandos, na mesma hora, sensor do HEAD): **105** células (15 + 90) e **1** na
LH-4, a I9, que lê `^Total:` sem marca de "passou". As 9 células liberadas são todas do I4: a I8 da LH-4 e
oito do `sales_quote`. O I1, o I2 e o I3 deixaram a saída do `--check` idêntica byte a byte nos 36 alvos e
a varredura do kit igual: os fail-opens e os fechados por acidente do #270 não ocorrem no corpus. O
protótipo do planner previa 103; as I10 e I11 de `papeis-consultor-admin` têm o grep do par de zero
isento, mas caem na regra da célula pela captura que mescla. A varredura do kit segue limpa (197 células
sob a regra, 262 linhas em 31 arquivos), e os 30 checkpoints de missão do kit não têm recusa nenhuma, com
o sensor da base e com o do HEAD. Quatro linhas `ok` novas, uma por incremento (`RULE_FLOOR` 4 → 8):

- `rule: every spelling that merges stderr into stdout puts the cell under the anchor rule`;
- `rule: each word of a grep is read by its value, quotes and escapes removed`;
- `rule: grep's argv is read as getopt_long reads it, and only a pattern owes the anchor`;
- `rule: a counting grep whose pair expects only zeros owes no anchor`.

`grep -c '^  ok    rule: '` dá **9**, não os 8 do plano: a linha da proibição do `|` também abre assim.
O selftest foi de **128 para 316 probes** (+31, +65, +51, +41), com a tabela do GNU grep 3.11 medida no
`/usr/bin/grep` (427 prefixos longos, 62 letras e 7 matchers, 0 divergências) e o golden das 50 opções
longas e das 48 letras escrito como probe. **321 sabotagens** (34, 130, 73 e 84), cada uma ancorada em
código com a contagem exata e aplicada numa cópia privada; no fim só sobrevive o piso baixado sozinho,
que é um mínimo por construção. Oito sobreviveram primeiro: no I1 duas, que viraram probe (o branco
depois do `/dev/null` e o operador no índice 0); no I2 três (o ANSI-C que deixou de recusar virou
probe; um probe e uma linha da tabela apagados passavam sob o piso de 200, que subiu para 224); no I3
duas (o argv ilegível depois de um `-e`, que virou probe, e um `amb=0` inalcançável, que saiu); no I4
uma (o `cs` do backtick, escondido por um `;` na prosa de um fixture, que virou `, and`). Listar as
degradações antes de rodá-las pediu mais 9 probes (4 no I2, 5 no I4), e a 1ª rodada do I4, mais 2.

**Rodada 2 do Codex no PR #274** (13:43, `lighthouse_project` em `fdaab6f`, `sales_quote` em
`a1ad4b74`; nos mesmos 36 checkpoints o sensor da base dá **114** e o da `a25cba6`, **105**): **106**
células (15 + 91), e **1** na LH-4, ainda a I9. O par de zeros isentava o grep contador sem ler o resto
do comando, e um `grep -c '['` que falha não imprime contagem: em `grep -c '[' <<< "$o"; echo 0` → `0`
quem imprimia o zero era o `echo`. Agora todo comando no topo do par é um grep contador ou uma
atribuição, e o esperado tem um zero por grep, então um grep que falha deixa a saída uma palavra mais
curta, e vermelha. A célula que voltou é a R1 de `20260927-breadcrumb-numero-cotacao` (`sales_quote`):
`grep -c ' failed'` e `grep -cE '[0-9]+ passed'` no mesmo comando contra um `0` só. O `1` do segundo
está fora do par, na prosa (`` → `0` e `1` ``), então o grep que conta passes era isento sem esperar
zero. As células liberadas pelo I4 caem de 9 para 8. A varredura do kit segue limpa (197 células, 262
linhas, 31 arquivos). O selftest foi de 341 para **361 probes** (o grupo do par de zeros, de 41 para 61),
e o leitor de palavras compostas saiu: com a regra nova, apagá-lo deixava todo probe verde. **60
sabotagens**, 56 mortas; as 4 vivas só decidem com outra peça quebrada (o piso baixado sozinho, o teste
do controle negativo, a guarda da regra da célula no `zr_rule2`) ou repõem as mesmas linhas (o teste
do grep que o `r2_grep_word` guarda).

**Por que um modelo e não um remendo:** na regra 2, a revisão final do lote 8 achou a indireção e o
segundo padrão, e o Codex no PR #267 achou mais quatro em quatro das seis rodadas (o `-F` com o `-v`, o
ANSI-C, o `--fixed` e, na 6ª, o argumento de opção contado como padrão). O lote 8 já tinha parado de
remendar uma vez, modelando a abreviação do getopt_long; a 6ª rodada mostrou que faltava o resto do
estado. O lote 9 o modelou: a palavra (o valor, com aspas e escapes removidos, e o redirecionamento fora
dela) e o papel dela (o argv lido como o getopt_long o lê, com a tabela do GNU grep 3.11), e só o padrão
deve a âncora.

**Achados:** nenhum novo no EXEC; a catraca segue em 15 (o achado de `commands/` registrado depois do
aceite, `6e20c92`). O #271 ganhou uma linha com as regras do lote 9 que a prosa congelada não sabe.

---

## 2026-10-15 — Lote 8: a leva que não parte a janela

**Missão:** `20261015-lote-8-a-leva-que-nao-parte-a-janela`, a leva do backlog que só toca `tests/` e
`commands/` e por isso não parte a janela do juiz do lote 7 (1 de 3 missões em 2026-10-15).

**Antes** (o sensor da `fec0cca`, remedido em 2026-10-15): o `--check` sobre os 36 checkpoints dos dois
alvos recusava **122** células (24 no `lighthouse_project`, 98 no `sales_quote`), **10** delas na LH-4,
todas Checks que leem o `✓` do vitest; a linha de 125 caracteres que só carrega a âncora era recusada
pelo teto do `check-todo.sh`; o `/sdd-plan` cortava a branch da missão rastreando `origin/main` e não
dizia o que fazer com a devolução que um recado superou.

**Depois** (os mesmos comandos, sensores do lote 8): **114** células (16 + 98) e **2** na LH-4. A I9 lê
`^Total:` sem marca de "passou"; a I8 grepa o aviso do build numa captura mesclada, recusa da própria
regra da decisão 5 — a M1 previa no máximo 1, e o protótipo do planner tinha descartado a I8 como
artefato. O `sales_quote` não se moveu: das 98, 48 leem só a linha de resumo do runner (fora pela
decisão 5), 29 têm um grep de esperado `0` como o da I8 e 21 são outras formas. A linha de 125
caracteres passa. Cinco linhas `ok` novas (as regras do I1, do I2 e do I3 e os dois pares do
`/sdd-plan`), 74 probes novos nos selftests e 103 sabotagens, todas vermelhas no fim; 10 sobreviveram
primeiro e viraram probe ou apertaram um fixture. A revisão final da branch reproduziu duas falhas
abertas da regra 2 (um nome lido por indireção e um segundo padrão no mesmo `grep`) e o Codex no PR
#267 uma terceira (`grep -F`, com o `-v` da mesma família); a 2ª rodada dele, uma quarta no I3 (a
isenção de largura aceitava um URL e prosa separada por TAB); a 3ª, uma quinta na regra 2 (um padrão
em aspas ANSI-C, cujo `\n` vira um segundo padrão sem âncora); a 4ª, uma sexta (o GNU grep aceita
`--fixed` por `--fixed-strings`) e uma regressão do lote (um `egrep` ancorado recusado), todas
fechadas antes do merge. Três rodadas na mesma vizinhança pediram estado, não remendo: o leitor
passou a modelar a regra de abreviação do getopt_long.

**Achados:** quatro itens novos no `TODO.md`, catraca 15 → 19: a prosa congelada mais estrita que os
sensores (decisão 7), o grep de esperado `0` na saída mesclada de um build, a mescla escrita `&>`,
que a regra 2 não vê (falha aberta, anterior ao lote), e o papel de cada palavra do grep — a 6ª
rodada do Codex no PR #267 achou um argumento de opção contado como padrão, e o humano escolheu
registrar em vez de escrever o parser de argv dentro do PR.

---

## 2026-10-14 — Lote 7: a rota da QA e o aceite que lê o plano

**Missão:** `20261012-a-rota-da-qa` (ADR 0018, PR de docs #247), nascida do veredito `melhorou`
sobre `0270727` e replanejada com o humano no grill e em 17 rodadas de revisão (D1–D23).

**Antes** (o veredito ao lado, cinco missões do `sales_quote`): 3 de 5 missões fizeram a QA à mão
(`sdd note-manual … QA`), e esse ritual foi 3 das 5 intervenções da fatia; o reteste depois de um
`F<n>` foi improvisado em duas missões, cinco vezes, pela ferramenta `Skill`; dois carimbos de hora
inventados, com até 5 h de erro (`10-ticket.md` 12:10 × sessão 17:03); a entrada do `KAIZEN_LOG` do
L4 escrita à mão depois do PR, sobre um K8 que a prometia à DOCS.

**Depois** (linhas `ok` dos Checks, na suíte): M1 — `qa: skipped` com interface projeta
`QA:close=sdd-qa` (era `QA:exec`); M2 — nove mundos do reteste, cada um com o seu mutante; M3 — o
frescor do handoff em 5 asserções, nos dois caminhos; M4 — 19 mundos do K8 (a chave literal, a
entrada como bloco, o id inteiro), 13 mutantes; M5 — a hora de `date` em 5 de 5 fases (era 0);
M6 — os probes do aceite, do planner, do `sdd-qa` e do `sdd-docs`, cada frase sabotada; M8 — o id
fora de `^[0-9]{8}-[a-z0-9-]+$` recusado em todo comando; M9 — a missão na base que promete o K8
recusada no PLAN e na DOCS. Catálogo de 687 para 716 mutantes.

**M7** é a medida da próxima janela do juiz, no uso real: nenhuma linha `manual` de QA em missão
com `qa: skipped`, nenhuma sessão `sdd-qa` chamando `Skill`, nenhum `data:` fora da janela da
sessão, e a contagem das respostas recomendadas legível pelo leitor da D22.

---

## 2026-10-12 — O veredito da janela do lote 6: `melhorou` sobre `0270727`

**O que foi julgado:** os lotes 5 e 6 (`b411239`, `fc32329` e `0270727` — PRs #237, #243 e #244),
uma mudança lógica só para o juiz, congelada no merge do lote 6 e medida em cinco missões reais do
`sales_quote`, todas em harness 2.1.291.

**Antes → depois** (`sdd kaizen --series`, `previous` = `94123a4` → `latest` = `0270727`):
`advance_rate` 0,91 → **0,98**; `outcomes` 10/1/0 → **65/1/0** (advanced/churned/idle) sobre 11 → 66
sessões; rótulos 3/1/1 → **25/0/2** (ok/leve/refez); escaladas `kit-touched` → `handoff-blocked` +
`hat-crossed`, as duas paradas boas da mesma missão; custo por sessão ≈ US$ 5,02 → ≈ 2,91.
Intervenções: sem antes/depois por missão, porque a `previous` é meia missão. O `--by-mission`
contava as 22 sessões dela, 11 fora da fatia; lida por `kit_rev` no ledger, a fatia `94123a4` tem 3
lançamentos, 2 a 3 intervenções. A `latest` tem **5 em 5 missões**, 3 delas o ritual da QA
(corrigido na revisão do PR #247).

**Limites declarados:** `previous` de uma missão só, com 11 das suas 22 sessões; harness diferente
entre as fatias (2.1.289 × 2.1.291); `window_missions_stranded: 3`; e três das cinco missões gravaram
a QA à mão (`sdd note-manual`), por decisão do grill e por uma lacuna do kit. Veredito e análise em
`docs/handoffs/20261012-a-rota-da-qa/05-verdict.md`.

**O que a janela ensinou e virou plano:** 3 das 5 intervenções da fatia foram o mesmo ritual — o
`qa_substep` não tem rota headless para o `skipped` que o grill decidiu quando há interface — e o
reteste depois de um `F<n>` só acontece porque a sessão `sdd-qa` chama a skill de improviso. A
missão nascida na mesma pasta dá rota às duas; dois achados `kit:` menores foram ao `TODO.md`
(catraca 0 → 2).

---

## 2026-10-08 — Lote 6: as quatro que faltam

**Problema (Gemba):** o lote 5 fechou com quatro achados no `TODO.md`, espelhados nas issues #236,
#238, #239 e #240, e a gaveta guardava um quinto (F8). Três sensores falhavam abertos sem caso real
e um quebrava alto: o censo do `GIT_DIR` não via o git chamado por caminho nem por `$GIT`; os dois
leitores de bug alternavam a cerca em qualquer marcador, e um `## Decision` de exemplo depois de um
`~~~` dentro de crases contava como a decisão humana; a guarda de kit passava o kit sujo inteiro por
variável de ambiente, e com ~1000 caminhos sujos o `sdd run` de um alvo morria antes da sessão, pelo
mesmo canal que partia um nome com `\n` e deixava a edição dele calada. O `sdd kaizen` rodava no
checkout que todos os `sdd run` dos alvos executam e commitava ali (o vetor da ADR 0016 §2).

**Medição** (antes: `fc32329`; depois: topo da branch, comandos rodados em 2026-10-08):

| Fato | Antes | Depois |
|---|---|---|
| Controle negativo do censo do `GIT_DIR` (mundo de 8 arquivos) | `SENSOR-BROKEN`, rc 90: leu `check-late.sh check-none.sh` | os 4 errados nomeados, `check-gitdir.sh` (só `GIT_DIR`, `.git`, `/git-core`) não |
| Exemplo cercado com `~~~` dentro de crases, ou fecho mais curto, nos dois leitores de bug | `REVIEW\|REVIEW`: a decisão citada contava, o cabeçalho citado virava o gênero | `REVIEW\|QA`; os três leitores leem uma cerca só (`FENCE_AWK`) |
| Kit com 1000 executáveis e 700 symlinks sujos, nomes de ~200 B (regime 2k) | `sessions:0 … rc:126`, nas duas corridas | `kit-touched` na edição, calado deixado em paz |
| Nome sujo `notes<LF>draft.md` editado durante a fase de um alvo (regime 2l) | `no-progress` nas duas corridas: a edição passava calada | `kit-touched`, nomeado `notes\ndraft.md` |
| `sdd kaizen` no checkout para onde o `sdd` do PATH resolve | `rc:3 named:0 sessions:2` | `rc:1 named:1 sessions:0`; `--dry-run` avisa e projeta |
| Catraca `todo-findings` | 4 | 4 na branch, todos com `RESOLVED by`, N = 0 nascidos → 0 depois do chore |
| Catálogo de mutação | 676 | **687** (`grep -cE '^mut_[A-Za-z0-9_]+\(\)'`), `anchors: all 687 mutants still apply` |
| `tests/check-autonomy.sh` sozinho | 3:22 (no Red do I5, com o 2k) | 2:06 (com o 2k, o 2l e o índice do 2j) |
| Suíte (`tests/run-all.sh`) | 548 s em `fc32329` (medido no planejamento) | 566 s, 1930 linhas `ok`, 0 FAIL, em `4dfb0be`, depois da 2ª rodada do Codex (carga 1,2–2,4) |

**Contramedida:** o lote foi executado de forma interativa, um incremento por vez, no worktree ligado
`~/repos/sdd_agents-lote-6` (ADR 0016 §2). Cada incremento seguiu o mesmo roteiro: o Check do plano
rodado antes do conserto, o probe com o `FAIL` visto pelo motivo que o plano mediu, o conserto, e a
sabotagem de cada linha que o diff final acrescenta ou muda, **depois** do refactor (#243), numa cópia
do worktree com um controle sem sabotagem. Mutantes provados por `--only`: 30 no I2, 11 no I3, 15 no
I5 e 22 no I6, todos pegos. Re-âncora do `TODO.md` em todo commit que deslocou um símbolo designado,
como a frase do F8 manda.

**O que a sabotagem achou e mudou a forma:**
- I2: o mundo `a ~~~ fence hides the quote just as a ``` fence does` não media o til desde a issue 63
  (a linha em branco fechava o bloco do cabeçalho antes da cerca), e uma cerca que só reconhecesse
  crases passava; o corpo passou a citar um cabeçalho inteiro. O valor de retorno do `fence_line` era
  inobservável (`fence { next }` já pula toda linha que ele nomeava) e saiu;
- I3: a segunda frase do lembrete do `sdd kaizen` mudava sem asserção que a lesse;
- I5: com `printf '%s\n'` a árvore anterior sempre trazia um registro, e `FILENAME == ARGV[1]` era
  indistinguível de `NR == FNR`; com `printf '%s'` o kit limpo vira arquivo vazio, e um regime novo
  (kit limpo que ganha um caminho) separa os dois;
- I6: com o `enc()` aplicado em quatro sítios, os de links e executáveis não teriam regime; a forma
  ficou chave crua em todo lado e uma codificação só, na linha publicada. O ramo do CR só decide o
  que o motivo imprime e ficou declarado.

**Revisão final da branch:** um revisor de contexto novo leu `fc32329..5176f20` (só leitura; a suíte e
o `--anchors` rodaram numa cópia por `git archive`): 0 Critical, 1 Important, 4 Minor. Consertados
numa leva, com vermelho medido (`bae95dd`): a recusa de identidade do `sdd kaizen` mandava o humano
para o `$SDD_HOME`, o checkout que a porta nova recusa; e um Minor regradeado para Important pelo
efeito — num arquivo CRLF a cerca nunca fechava, regressão desta leva nos dois leitores de bug (o
toggle antigo fechava ali). Os outros três minors foram ao humano.

**Rodada dos bots (PR #244):** o CodeRabbit leu o range inteiro sem comentário acionável; o Copilot
estava sem cota. O Codex achou dois P2, consertados com vermelho medido (`fbaae50`): o censo do
`GIT_DIR` não contava `"${GIT:-git}"` (o minor (c) da revisão final, agora com outro autor), e o comando
que a recusa do `sdd kaizen` nomeia partia uma raiz com espaço — os operandos de caminho saem por
`printf '%q'`. A 2ª rodada do Codex refutou uma decisão minha da 1ª: eu tinha deixado o `origin/<base>`
sem aspas por "nenhum mundo exercitar" um nome de branch que as pedisse, e o git aceita `release&prod`
(`4dfb0be`). A 3ª rodada do Codex veio limpa; a revisão incremental do CodeRabbit achou 1 Minor de prosa.

**Carimbo:** `./bin/sdd health` no worktree depois da 3ª rodada do Codex (limpa), 2026-10-08 23:35 →
2026-10-09 00:36, ~61 min com carga ~1: `score: 687 caught, 0 known gap(s), of 687`, `mutation stamp
written`, `kit healthy`, sobre o conteúdo de `4dfb0be` (os commits depois dele são prosa, fora da chave).

**Ainda não medido:** o uso real — a primeira guarda de kit de uma máquina com milhares de caminhos
sujos, o primeiro `sdd kaizen` recusado no checkout dos alvos. O kit **congela no merge** deste lote
até o veredito do juiz (decisão 6).

---

## 2026-10-06 — Lote 5: o que o lote 4 deixou

**Problema (Gemba):** o lote 4 fechou com 11 achados no `TODO.md`, e o planejamento do lote 5 achou
mais dois (#235, e o `sdd kaizen` no checkout principal, que ficou para desenho próprio). Seis
protótipos, cada um num clone de `89df2e5`, reproduziram os 12 com o probe escrito e a linha `FAIL`
vista antes do conserto. Seis sensores falhavam abertos — a linha curta da tabela sumia dos dois
leitores, `deferred` passava sem a decisão escrita, o relatório de outra missão contava quando ela
editava este checkpoint, a guarda do kit não via kit já sujo editado de novo, o `red_norm` expandia
array vazio sem guarda, e a suíte herdava o `GIT_DIR` de quem a chamava (o incidente de 2026-10-05,
reparado à mão). A nota `intervention:` era contada numa corrida que não abriu sessão, e a missão do
kit era escrita no checkout que os `sdd run` dos alvos executam.

**Medição** (antes: `89df2e5`; depois: topo da branch, comandos rodados em 2026-10-06):

| Fato | Antes | Depois |
|---|---|---|
| Catraca `todo-findings` | 11 na `main` (13 com os dois do planejamento) | 16 na branch, 12 com `RESOLVED by`, N = 3 nascidos (#238, o minor 2 da revisão final; #239 e #240, P2 do Codex) → 4 depois do chore |
| Sensores sozinhos que movem uma isca sob `GIT_DIR` | 12 de 16 (o `check-autonomy` trocava o `.git` por um gitfile para um temporário apagado) | 0 de 16, todos rc 0; a suíte inteira sob o veneno, `suite green` e isca intacta (461 s) |
| `check-hat.sh` sozinho sob o `GIT_DIR` de um worktree ligado | gravava `user.email` na isca e saía 0 | isca intacta, rc 0 |
| `--red` sobre Check mudo, docker `bash:4.3` | `grep -c "unbound variable"` → 1 | 0 |
| Linha `\| I2 \| slice \| pending \|` no checkpoint, com ou sem o `\|` inicial | some; `gate_EXEC` passa a QA | `increment I2 has no Status`; `--check`/`--red` rc 1 |
| Bug `deferred` sem `## Decis…` | passa a QA | barra e é nomeado no motivo |
| Relatório de outra missão que editou este checkpoint (mundo j) | `REVIEW\|0` | `QA\|1` |
| Kit já sujo editado de novo durante a fase de um alvo | rc 0, 0 linhas | `kit-touched`, com o caminho nomeado; também só o bit, só o alvo do symlink, só o blob ou o modo do índice |
| Nota `intervention:` sem sessão (`--phase PLAN`, `--phase PR` no carimbo, retry no teto, override em volta parada) | gravada e commitada | nenhuma; a da override carrega a fase da sessão comprada |
| Catálogo de mutação | 619 | **676** (`grep -cE '^mut_[A-Za-z0-9_]+\(\)'`), `anchors: all 676 mutants still apply`; 7 re-ancorados |
| Suíte (`tests/run-all.sh`) | 351 s em `5df5176` | 359 s, 1904 linhas `ok`, 0 FAIL, em `a63896f`, depois da 7ª rodada dos bots do PR #237 (TMPDIR curto; carga da máquina não controlada: 350–570 s nas rodadas 4–6) |

**Contramedida:** o lote foi executado de forma interativa, um incremento por vez, no worktree ligado
`~/repos/sdd_agents-lote-5` (ADR 0016 §2): nada escrito no checkout principal enquanto alvos rodavam.
Cada incremento seguiu o mesmo roteiro. Primeiro o Check do plano, rodado antes do conserto e
anotado (0 em todos). Depois o probe aplicado sozinho, com o `FAIL` visto pelo motivo que o plano
mediu, e só então o conserto. Cada mutante novo e os vizinhos que o plano nomeia foram provados por
`--only`: 129 re-provas, todas pegas. Sabotagem nos sensores que o catálogo não alcança: 8/8 no I1,
8/8 no I2, 2/2 no I3 e 10/10 no I10. Re-âncora do `TODO.md` em todo commit. Os protótipos entraram
hunk a hunk; onde divergiram do plano, o plano mandou e a nota do checkpoint registra o desvio.

**O que travou e como se resolveu:**
- duas premissas mudaram com a medição antes do plano: a #223 não aborta o sensor (é ruído no
  stderr e risco latente), e a #226 não se conserta só no `run-all.sh`;
- a #229 ganhou desvio medido da direção do item: calar só sem linha `session`;
- três protótipos não traziam o que o plano pedia: o `GIT_OPTIONAL_LOCKS=0` do I6 (medido: sem ele o
  `git status` reescreve o índice do kit), a frase do `./bin/sdd` do I10 e a numeração 11a do I7;
- cinco `--only` do I6 deram `HARNESS-BROKEN` porque o nome do mutante no `TMPDIR` empurra a frase
  além do corte de 200 do ledger, um limite já declarado. Com `TMPDIR` curto, todos foram pegos.

**Revisão final da branch:** um revisor de contexto novo achou 1 Important e 7 Minor. Consertados
numa leva, com vermelho medido: o swap do vim parava o `sdd run` de um alvo num kit já sujo, sem nada
salvo (`3b1c4dc`: temporários de editor no `.gitignore` do kit, regime 2c, verbete `kit-touched` no
`failure-modes.md`); o plural pt-BR `## Decisões`, reclassificado de Minor para Important pelo efeito
(`875538b`); e o README da dica do `sdd status` (`0d6c165`). Um minor foi recusado com prova (a
admissão já exige `CONFIG_PROC_CHILDREN`); quatro foram ao humano, que decidiu na rodada dos bots.

**Rodada dos bots (PR #237):** o Codex achou 1 P1 e o CodeRabbit, 2 Major e 3 Minor; o Copilot não
tinha cota. A decisão do `deferred` valia só pelo título, e agora precisa de uma data na seção — as 18
seções reais dos alvos têm, nenhum veredito muda (`06e0235`). O aviso do supervisor copiava a
`cmdline`, com credencial possível no stderr, e um stderr fechado o matava antes do `ECHILD`, soltando
a trava (`592a74f`). Os minors do humano: o `(no longer dirty)` inteiro e na ordem do git
(`f2ef238`), a prosa do cabeçalho (`d7ddf46`) e a #238. A própria leva achou que a sandbox do
catálogo não levava o `.gitignore` que o regime 2c lê: todo `--only` contra o `check-autonomy.sh`
dava `HARNESS-BROKEN`, e o `sdd health` teria parado antes do primeiro mutante (`8c8be78`). A 2ª
rodada do Codex achou mais um caminho da #233: num caminho já sujo, só o bit de execução trocado
deixava a guarda calada; o bit entrou na árvore do kit (`6a93d14`). A 3ª achou o symlink
reapontado para um arquivo idêntico, e o digest virou a identidade que o git dá à entrada — tipo,
modo e conteúdo (`a55b53c`). A 4ª mostrou que o remendo por dimensão não tinha parado: num caminho
`MM`, a entrada do índice trocada passava calada. A guarda passou a ler os lugares, não as
dimensões — o HEAD no carimbo, o índice e a árvore (`b3a9e12`) —, e o catálogo pegou um regime que
media o blob quando dizia medir o modo (`update-index --chmod` relê o arquivo). O outro P2 da 4ª
virou a #239. A retro consertou uma corrida no probe de SIGINT do `check-coordination.sh` que daria
mutante pego por acaso (`ef19862`). A 5ª achou dois furos de canal, não de dimensão: um nome com
`-` na frente virava opção do `md5sum` e cegava o lote inteiro (`2282442`), e o aviso do supervisor
imprimia o `argv[0]`, que quem chama escolhe (`2dbc8b5`, agora o `comm` do kernel). A 6ª, mais um
canal: o registro escapado do md5sum para nomes com `\`, que era limite declarado e falha aberta
(`93fac25`); e a linha `4913` do `.gitignore`, que escondia esse nome da guarda e não comprava nada
(`d8e5bee`). A 7ª achou um P1 numa decisão do próprio plano: a linha curta sem `|` inicial, recusada
no K3 para proteger prosa colada à tabela, carregava um pendente para além do gate_EXEC; o humano
inverteu a decisão, pelo princípio de ler como o GFM renderiza (`b0c34f8`). O P2 da 7ª (o limite do
ambiente com milhares de caminhos sujos) virou a #240.

**Carimbo:** `./bin/sdd health` depois da rodada 8 do Codex (limpa), 2026-10-07 12:27 → 13:31, ~64 min
com carga ~18: `score: 676 caught, 0 known gap(s), of 676`, `kit healthy`. Oito rodadas do Codex no
PR: depois da 1ª, 1 P1 e 9 P2 — dois registrados como achado (#239, #240), os outros consertados com
regime e mutante; a 8ª, limpa.

**Ainda não medido:** o uso
real — a primeira parada `kit-touched` com o "what changed", o primeiro supervisor nomeando um
processo, a primeira missão do kit aberta pelo passo 2 do `/sdd-plan`.

---

## 2026-10-05 — Lote 4: a catraca zera

**Problema (Gemba):** o `TODO.md` do kit fechou o lote 3 com **23 achados abertos** (`todo-findings 23`
em `fe9441d`), quase todos decisões de desenho que a leva 3 deixou para trás. Quatro verificadores
reproduziram os 23 e refutaram três premissas antes do plano; cinco designers prototiparam cada
incremento num clone, com o vermelho medido. Três custos tinham número: o carimbo de mutação rodado
**dentro** da sessão de PR (US$ 39,13 e 4,6 h em 19 sessões, e um carimbo descartado pelo primeiro
achado de bot); 22 de 35 `sdd run` do kit carimbando mais de um `kit_sha` sem nada que nomeasse o
runner; e a fase feita à mão invisível para o ledger (0 linhas para o PR de
`20260916-destino-frete-cif`).

**Medição** (antes: `fe9441d`; depois: topo da branch, comando rodado em 2026-10-05):

| Fato | Antes | Depois |
|---|---|---|
| Catraca `todo-findings` | 23 | 24 na branch: 16 com `RESOLVED by` + N = 8 nascidos (5 minors da revisão final, 2 da rodada dos bots do PR #222, 1 do carimbo) → 8 depois do chore pós-merge |
| Saídas sem código | — | 7: Y7 (#88) e Y8 (#218) no `CONTEXT.md`, 5 decididos (#130, #155, #109, #180, #135) |
| Consertos com `RESOLVED by` | — | 16, em 20 commits de incremento (I3–I23 menos o I6, que não fecha item) |
| Catálogo de mutação | 593 | **615** (`grep -cE '^mut_[A-Za-z0-9_]+\(\)'`): 612 no fecho do EXEC, +3 dos consertos da revisão final; 3 re-ancorados no I17 |
| Âncora podre que passa (modelo do I5, `coverage*.py`) | 26,1% (qualquer crase, itens de `fe9441d`) | 12,7% (símbolo designado, mesmos itens); sobre os 16 de hoje: 27,2% → 14,3% |
| `sdd run` do kit com mais de um `kit_sha` | 22 de 35, sem campo que nomeie o runner | toda linha carrega `runner_sha`; 0 linhas reais ainda (nenhum `sdd run` desde o I15) |
| Linhas do ledger para fase feita à mão | 0, sem porta | `sdd note-manual` (nota + linha `manual`); 0 linhas reais ainda |
| Sessão de PR esperando o health | US$ 39,13 e 4,6 h em 19 sessões | o `sdd run` para com rc 2 sem sessão (probe do `check-gates.sh`); custo real não medido |
| Leitura do `.sdd/config.sh` por run | 1, antes do laço (SQ-141: 4 sessões, US$ 5,93) | 1 por volta, com a foto do ambiente; 3 mutantes |
| Régua de idioma em `docs/` | enumerada; `docs/plan-only.md` com bloco pt-BR e `0 of 56` | censo: 19 docs na superfície, 310 declarados, `0 of 59` |
| ADRs com `ADR_CHECK` | `warn`, 14 missões indecisas | `block`, rc 0; ADR 0015 aceita, 4 emendas (0004, 0011, 0013, 0014) |
| Suíte (`tests/run-all.sh`) | 306 s, 1790 linhas `ok` | 485 s, 1837 `ok` (veja abaixo) |

O tempo da suíte variou de 312 a 488 s entre os incrementos desta sessão, e o handoff já registrava
340–460 s nos I1–I15; isolados no topo, os sensores mais pesados medem o mesmo de antes
(`check-autonomy.sh` 156 s contra 151 s no I16, `check-gates.sh` 120 s). Não há regressão atribuível
a um incremento; a carga da máquina não foi controlada.

**Contramedida:** um incremento por sessão de trabalho, cada um com o Check do plano rodado antes
(vermelho pelo motivo que o plano mediu), probe ou sensor antes do código, mutante provado por
`--only` e, onde a dúvida era o motivo da morte, aplicado numa cópia sob `SDD_MUTANT` para ver a
asserção que cai. Os protótipos dos designers entraram hunk a hunk, comparados com o texto do plano;
onde divergiram, o plano mandou e a decisão ficou como `Ruling:` na nota do checkpoint. Re-âncora do
`TODO.md` (`remap.py`, `xref.py`, `--anchors`) em todo commit que deslocou linha.

**Achados nascidos na leva (régua D15 na hora):** 8 itens novos no `TODO.md`: os 5 minors da revisão
final (catraca 16 → 21, ver abaixo), 2 da rodada dos bots do PR #222 (21 → 23) e 1 do carimbo (23 → 24:
a suíte herda `GIT_DIR` de quem a chama). Limites declarados
no lugar em que valem: o reset do `GATE_PR_STAMP_WHY` sem probe e o `sdd retry PR` que não para no
carimbo (I13); config quebrado no meio do run morre pelo mesmo `die` do lançamento, sem probe
próprio (I16); o ledger da dica do `sdd status` é por máquina (I19); três casos que falham
fechado no `tip_add_carries_mission` (I20); apagar um padrão não-docs do `SURFACE_SPECS` e o
controle negativo do censo sozinho (I21); o sensor de chave da série mede nomes, não unidade (I23).
E uma lição de planejamento, na gaveta (F8, `2dd7683`): o plano mediu deslocamentos de âncora
contra `fe9441d`, não contra os incrementos anteriores — o I17 dizia "nenhuma âncora desloca" e
deslocou cinco.

**Revisão final da branch:** um revisor de contexto novo achou 1 Important (o `sdd note-manual`
deixava o humano na branch gasta de uma missão mergeada) e uma regressão do I16 (chave `readonly`
matando o run com o erro cru do bash), os dois reproduzidos e consertados com vermelho medido
(`091012c`, `16a0d64`); os 5 minors restantes viraram itens do `TODO.md` por decisão do humano. Depois deles a suíte deu 1839 `ok` em 377 s.

**Ainda não medido:** o carimbo do `sdd health` com 615 mutantes, que roda depois dos bots; e os
efeitos de uso real — a primeira linha `runner_sha` divergente, a primeira `manual`, o primeiro
`sdd run` parado no carimbo.

---

## 2026-10-04 — Lote 3: a catraca desce

**Problema (Gemba):** o `TODO.md` do kit tinha **57 achados abertos** (`todo-findings 57` em
`5d55571`), 24 deles de agosto — o núcleo que sobreviveu a todos os lotes. A triagem cética de
`20261003-lote-3-a-catraca-desce` separou 13 consertos mecânicos (5 fail-open: #63, #87, #113, #127,
#169), 22 decisões de desenho (ficam para a leva 4), 20 saídas pela régua D15 e 2 refutados. E o
`/sdd-plan` mandava delegar o grill a um subagente que não alcança o humano.

**Medição** (antes: `5d55571`, e a suíte depois do I3, que só mexeu em prosa; depois: topo da branch):

| Fato | Antes | Depois |
|---|---|---|
| Catraca `todo-findings` | 57 | 36 na branch (35 + N, N = 1: o `kaizen_reminder`) → 23 depois do chore pós-merge |
| Saídas sem código | — | 22: 15 decididos, 2 YAGNI (`CONTEXT.md` Y5, Y6), 5 limites declarados em cabeçalho |
| Consertos com `RESOLVED by` | — | 13, os 5 fail-open entre eles |
| Catálogo de mutação | 580 | **593** (13 novos, o último da revisão final; 1 re-ancorado) |
| Sensores que o `calibrate()` enxerga | 9 de 16 | 16 de 16 |
| `check-todo --check ~/repos/ui24-agent/TODO.md` | 10 violações, vermelho para sempre | `--baseline HEAD`: `0 new … (10 inherited)` |
| Controles do catálogo | 1, na ordem usual | 1 + 1 por assassino distinto do mapa (10 locais, 10/10 verdes, 300 s em paralelo) |
| Mexer num sensor e saber o que ele mata | o catálogo inteiro (~40 min) | `--touched`: 6ad41f7 → 14 mutantes; o fixture, 2 de 2 em 4 s |
| Chaves de caminho do config | cruas (`TODO_FILE='*'` alargava todo chapéu) | normalizadas e validadas no `load_config`, recusa pelo nome |
| Suíte (`tests/run-all.sh`) | 285 s, 1755 asserções `ok` | 293 s, 1788 em `60d4287`; 1790 no topo, depois da revisão final |

**Contramedida:** cada conserto entrou com Red medido, sabotagem (mutante provado por `--only`, ou
passada de sabotagem do selftest onde a mutação não alcança) e re-âncora do `TODO.md`. As saídas sem
código foram para onde a próxima sessão as encontra: seção decidida, cabeçalho do sensor, tabela
YAGNI. O `/sdd-plan` ganhou o protocolo de repasse e o aviso de trabalho longo.

**Achados nascidos na leva (régua D15 na hora):** 1 item no `TODO.md` (o `kaizen_reminder`, irmão do
#121); 1 limite declarado no `check-autonomy.sh` (a frase do kit-guard cai além do corte de 200 do
`gate_why` sob um `TMPDIR` longo — falha fechada); 1 defeito da própria leva consertado nela (o SC1010
do I7, `3cf0d0a`, que só a suíte inteira viu).

**Ainda não medido:** o carimbo do `sdd health` com 593 mutantes, que roda depois dos bots — e a linha
`with each of the N killer(s) of the map first`, que só ele imprime.

---

## 2026-10-02 — Onde o comando do humano escreve

**Problema (Gemba):** os comandos do começo e do fim da missão escreviam no lugar errado, e a suíte
reprovava ou travava pelo ambiente de quem a chamava. Reproduzido sobre `5e75fdc` num repo de
rascunho: o `sdd approve` commitou **na `main`**, com 1 arquivo, e deixou `01-plano.md` e o checkpoint
como `??`. O `sdd close` sem JIRA ficou na branch da missão. Cada nota de intervenção deixava um
`/tmp/sdd-ck-*` vazio (13 713 apagados em 2026-10-01). O approve e o `install --force` escreviam
através de symlink. A suíte deu rc 1 sob `GIT_REFLOG_ACTION=sdd:REVIEW:…` e lançada com `&`, e não
tinha prazo em passo nenhum.

**Medição** (antes: Gemba do `00-missao.md`; depois: jornadas da QA sobre `baea108`, `30-handoff-qa.md`):

| Fato | Antes | Depois |
|---|---|---|
| Commit do approve, com `branch: feat/x`, partindo da `main` | na `main`, 1 arquivo | em `feat/x`, os 4 arquivos da missão; `main` parada; arquivo sujo alheio fora |
| `sdd close` com `JIRA_ENABLED=false` | fica em `feat/x` | volta à `main` |
| `sdd-ck-*` novos em `/tmp` por suíte | 1 | 0 (52 → 52) |
| approve sobre `00-missao.md` symlink | link trocado por arquivo, alvo sem `aprovacao:` | `die`, link e alvo intactos, sem commit |
| `install --force` sobre agente ligado | destino do link sobrescrito | `warn … not touched`, destino intacto, link quebrado incluído |
| Suíte sob rótulo REVIEW / lançada com `&` | rc 1 / rc 1 | verde / verde (`signal status: 2`) |
| Passos da suíte com prazo | 0 | todos (`step_timeout`); estouro em mutante = `TIMED-OUT`, nunca pego |
| Suíte (`tests/run-all.sh`) | 271 s | 298–310 s |
| Catálogo de mutação (âncoras) | 532 | **542** |

**Contramedida:** portas irmãs chamam a mesma definição — `ensure_mission_branch` no approve,
`close_return_home` nos dois ramos do close —, o `run()` recusa passo sem prazo, os sensores armam
o próprio veneno, e cada porta ganhou probe e mutante.

**Ainda não medido:** o carimbo `N de N` do `sdd health` final, que o humano roda depois desta fase.

---

## 2026-10-01 — A janela não se parte: a identidade do kit passa a ser o que ele executa

**Problema (Gemba):** registrar um achado (princípio 5) colidia com duas identidades largas demais.
O eixo do juiz era o `HEAD` cru (`kit_sha`): o PR #184 (`6323c6f`) mudou só `TODO.md` e uma linha de
`tests/health-baseline.txt`, cunhou versão nova e mandou a janela 2 inteira para `previous` — **3
missões e US$ 110,18** encalhados, veredito `indeterminado`. No ledger real, **10 das 17** versões de
alvo eram commit de chore/docs. E a chave do carimbo de mutação lia a catraca: todo achado
registrado custava outro `sdd health` (~18 min) antes do `gate_PR` (#117).

**Medição:** o par `5b98087` → `6323c6f` (o commit que partiu a janela), cada lado num worktree
limpo, as duas regras aplicadas ao mesmo conteúdo:

| Fato | Antes (regra de `c19e987`) | Depois (ADR 0014) |
|---|---|---|
| Eixo do juiz nos dois lados | `5b98087` ≠ `6323c6f` (duas fatias) | `kit_rev` `8dd5080` = `8dd5080` (uma fatia) |
| Chave do carimbo nos dois lados (`find` × `git ls-files -c` menos a catraca) | `27c54e9d` ≠ `e6d16990` (carimbo morto) | `57ba9896` = `57ba9896` (carimbo de pé) |
| Fixture de 3 missões atravessando um commit sem comportamento | — | `sufficient: true`, `window_missions_stranded: 0`; o gêmeo sem `kit_rev` responde `window_broken: true` (asserções `kit-version:`) |
| `tests/debug.log` ignorado dentro de `tests/` | movia a chave | não move (asserção `stamp-key:`) |
| Raiz sem um dos quatro caminhos | carimbava listagem parcial em silêncio (#107) | nunca carimba, e diz qual falta |
| Catálogo de mutação (âncoras) | 515 | **532** |
| Suíte (`tests/run-all.sh`) | 259 s | 284 s |

**Contramedida:** poka-yoke no escritor, não regra escrita — toda linha do ledger grava `kit_rev`
(último commit de primeiro pai em `bin agents templates config`) e `kit_rev_dirty`, e os dois
leitores agrupam por eles com uma definição jq só, mostrando os shas crus em `kit_shas_raw`. A guarda
do kit fica no par cru (regime 1 + mutante provam que não estreitou). A chave do carimbo passa a
`git ls-files -c` dos quatro caminhos menos a catraca, cada caminho obrigatório, motivo nomeado para
toda chave vazia, e kit sem git só leva `warn`. Não é retroativo: o `indeterminado` da janela 2
fica.

**Ainda não medido:** o dólar poupado em janela real — a próxima janela do juiz abre no primeiro
carimbo de alvo depois do merge, e é ela que dirá se algum achado registrado no meio dela deixou de
partir a fatia.

Missão `20261001-a-janela-nao-se-parte`, commits `85039c7`, `eedc6d3`, `162e923`, `89d8e62`,
`f8c2a86`; [ADR 0014](docs/adr/0014-a-identidade-do-kit-e-o-que-ele-executa.md).

---

## 2026-10-01 — O sub-passo da QA que andou deixa de contar como desperdício

**Problema (Gemba):** a rubrica de `outcome` do ledger tinha braços de progresso para o laço do EXEC
(incremento) e do REVIEW (rodada), e nenhum para a QA, que também é laço desenhado: `qa_substep`
roteia `plan → exec → close` e o `gate_QA` reprova com `missing 30-handoff-qa.md` até o `close`. O
`QA:exec` que fechou o relatório — o que o desenho manda — lia `churned`: **7 das 9** sessões
`churned` da janela 2 (`5b98087`) eram QA.

**Medição:** `sdd autonomy --all-repos` sobre as **mesmas linhas** do ledger real, com o `bin/sdd` de
antes (`74996fa^`) e o desta missão, e `diff` das duas saídas:

| Fato | Antes | Depois |
|---|---|---|
| `sales_quote/20260929-aviso-diretoria-por-email` | `18 advanced · 3 churned` | `19 advanced · 2 churned` |
| `sales_quote/20260930-e2e-local-diz-por-que-caiu` | `13 advanced · 2 churned` | `14 advanced · 1 churned` |
| `sales_quote/20260930-justificativa-pedido-alcada` | `16 advanced · 4 churned` | `17 advanced · 3 churned` |
| Fatia `5b98087` (janela 2) | `44 advanced · 9 churned · 16% waste` | `47 advanced · 6 churned · 11% waste` |
| Outras linhas do `--by-mission` que mudaram | — | **0** (só as três que tinham `QA:exec`) |
| Linhas QA lidas pelo caminho histórico | — | 28, contadas na tela; **22** depois do `R1` (só a mesma corrida é testemunha, nenhum balde muda) |
| Catálogo de mutação | 495 | **513**; **515** depois do `R1` |

**Contramedida:** um campo novo (`step_after`) na linha QA, escrito nas três portas; o braço do
sub-passo escrito positivamente (sub-passo desconhecido não conta); o laço QA⇄EXEC (`F<n>` escrito
no `close`) lido pela foto de `pending` só em linha nova — o `gate_why` antigo não prova que a
sessão os escreveu, e inferir seria lisonja. Linha antiga recupera o sub-passo pelo `step` da
próxima linha QA da mesma `(repo, missão)` **e da mesma corrida** (`run_id`), por caminho contado na tela.

**Ressalva:** a régua de `outcome` mudou; número lido antes de 2026-09-30 não se compara com um lido
depois sem dizer isso (pendência humana: refazer a janela 2 ou abrir a próxima depois desta missão).

---

## 2026-09-28 — Os achados da janela: a QA fecha com o relatório da própria missão, e quatro recusas passam a dizer a verdade

**Problema (Gemba):** a janela do juiz (LH-4, SQ-145, SQ-146 sobre `4fd0f31`) deixou oito achados
`kit:` medidos. Cinco custaram sessão, humano ou uma fase inteira: a QA fechando com o relatório de
outra missão (duas das três missões), o preflight aprovando o dev server de outro produto na mesma
porta, a DOCS contornando pelo Bash a negativa do harness em `.claude/rules/` (e, quando não
contornava, girando num `⛔` sem saída), o `sdd close` deixando a base atrás do merge e o
`CHECKOUT-UNAVAILABLE` sem dizer qual Python caiu. Os outros três ficaram registrados.

**Medição:** os seis fatos da métrica do `00-missao.md`, cada um lido por asserção da suíte nos dois
lados — vermelha antes do código, verde depois, pelo motivo certo — e cada mutante novo aplicado
numa cópia do kit e morto pela asserção que o nomeia.

| Fato | Antes (`3d350ed`) | Depois |
|---|---|---|
| Único relatório `closed` adicionado antes da branch da missão | `qa_substep` → `close`; o `gate_QA` aprova | `exec`; o gate recusa nomeando o relatório e o merge-base (`121a696`) |
| Página na `APP_URL` sem o `APP_EXPECT` declarado | "something is listening"; e2e vermelho = duas sessões e `no-progress` | preflight reprova com `E2E_CMD`; o `gate_QA` escala `app-down` na primeira sessão (`4423bb0`) |
| Sessão DOCS que escreve em `.claude/rules/` | passa calada (caminho no `writes:`) | `hat-crossed`; `⛔` com texto proposto que nomeia o documento passa em voz alta, sem proposta reprova (`1ffee16`) |
| `sdd close` com a base local atrás do upstream | fica atrás | fast-forward; divergida, sha intacto e aviso; já na base, também anda (`c320630`) |
| `python3` do PATH sem `os.pidfd_open` | a lista de requisitos e o erro cru | o requisito, o interpretador do PATH, o `sys.executable` e o remédio `PATH=/usr/bin:$PATH` quando o `/usr/bin/python3` serve (`fbaf9a1`) |
| `todo-findings` | 83 | **86** (achados 1, 2 e 5 registrados, `48e89b7`) |
| Catálogo de mutação | 422 | **440** (18 novos — 13 dos incrementos e 5 da revisão final —, cada um vermelho pela asserção que o nomeia) |

**Contramedida:** poka-yoke onde coube. A pertença do relatório é artefato do git (uma função, dois
leitores, recuo no range vazio); o contorno da DOCS deixou de ser frase e virou fronteira do chapéu;
o app errado reusa o marcador e o `kind` que já existiam, sem porta nova. As duas decisões de
contrato entre fases estão na ADR 0013.

**Custo:** a missão rodou inline, numa sessão interativa (`superpowers:executing-plans`), e não por
`sdd run` — o ledger de autonomia não tem linha de sessão dela, e o custo fica fora da série do juiz.

---

## 2026-09-28 — O veredito da janela do juiz: `melhorou` sobre `4fd0f31`

**O que foi julgado:** o lote de seis merges entre `5cb0101` e `4fd0f31` (#167, #168, #170, #166,
#171, #172), congelado para a janela e medido em 3 missões de alvo reais — `lighthouse_project`
(LH-4) e duas do `sales_quote` (SQ-145, SQ-146), todas em harness 2.1.283.

**Antes → depois** (`sdd kaizen --series`, `previous` → `latest`): `advance_rate` 0,76 → **0,89**;
`moved_rate` 0,92 → **1,0**; `idle` 2 → **0**; rótulos 8/1/2 → **15/1/2** (ok/leve/refez); escaladas
`no-progress` + `no-work` (sessão que não andou) → `handoff-blocked` + `hat-crossed` (fronteiras que
pararam a linha antes do dano); custo por missão ≈ US$ 26 → ≈ 21,80. Intervenções
(`sdd autonomy --all-repos --by-mission`, launches − 1): 4 em 2 missões → **2 em 3**, com duas
missões sem mão humana nenhuma.

**Limites declarados:** misturas diferentes (1 repo × 2), harness diferente entre as fatias
(2.1.282 × 2.1.283), `window_missions_stranded: 7`. Veredito e análise em
`docs/handoffs/20260928-os-achados-da-janela/05-verdict.md`. Os oito achados `kit:` da janela viram
a missão da mesma pasta, replanejada no grill: ela conserta cinco (3, 4, 6, 7 e 8) e registra três
(1, 2 e 5) no `TODO.md`.

---

## 2026-09-26 — A carona antes do congelamento

**Problema (Gemba):** o último PR antes de congelar o kit para a janela do juiz levava seis frentes
medidas em `3c44df8`: as issues #50, #51 e #52, as lacunas 2 e 3 de portabilidade (F4) e a faxina
pós-#57 (F2). Todas falhavam do mesmo jeito caro: um vermelho falso ou um verde falso que compra
uma volta paga, culpa o dono errado ou corrompe a base de um repo novo por omissão.

**Medição:** cada fato binário da métrica do `00-missao.md`, lido por asserção da suíte nos dois
lados (vermelho observado antes do código, verde depois), e cada mutante novo provado pela receita
M numa cópia do kit.

| Fato | Antes (`3c44df8`) | Depois |
|---|---|---|
| `**Spec:** <caminho>` e caminho entre crases no ADR | reprova: "points somewhere else" (valor lido `**` ou com as crases) | passa, como `**Spec**:` |
| Valor de `Spec:` que não é caminho (ou vazio) | "points somewhere else" / "has no 'Spec:' line" | "not a path", com o remédio |
| Nota `` `A` `` no `gate_REVIEW` | REVIEW, "Security = `A`" | DOCS; `` `B` `` segue reprovando como `Security = B` |
| Status `` `✅` `` / `**n/a**` no `gate_DOCS` | pendentes | completos; `` `✗` `` segue pendente |
| `sdd approve` sem nenhum caractere no stdin | rc 0, "not approved" (igual a um N) | **rc 66**, nada escrito; `n` e Enter seguem rc 0 |
| Commit sem o rótulo da sessão, fora do `writes:` | `hat-crossed` (o chapéu levava a culpa) | **`foreign-commit`**, com sha e assunto no journal; com o rótulo, `hat-crossed`; sem reflog, como antes |
| `JIRA_ENABLED=false` e `branch:` vazio ou placeholder | EXEC, commitando onde o humano estiver | **PLAN**, com o remédio; com o Jira ligado, TICKET |
| stdin do `TEST_CMD` | herdado do runner (o probe lia a linha e saía 4) | `/dev/null` nos gates, no `E2E_CMD` e no preflight |
| ADRs 0010, 0011, 0012 | `proposed` | `accepted` |
| `todo-findings` | 82 | **83** (−1 pago em `3245bfd`, +2 lacunas 4 e 5) |
| Catálogo de mutação | 406 | **422** (16 novos — 13 do plano e 3 da revisão r1 —, cada um vermelho pela receita M) |
| `sdd health` do PR | carimbo `b4ab72e1…`, 406/406 | **422 caught of 422**, kit healthy, 21 min 52 s (21:49 → 22:11), carimbo válido sobre `0c3d24c` |

**Contramedida:** poka-yoke primeiro. A grafia idiomática vira regra (`ADR_LINK_POST` com o `**`
dos dois lados, a crase tirada do valor, da nota e do Status); "ninguém respondeu" vira rc; a
atribuição do commit vira artefato — `GIT_REFLOG_ACTION=sdd:<passo>:<sid8>` em toda sessão
(`session_git_label`) e a janela lida do reflog de `HEAD` (`hat_reflog_window`), ADR 0012; a lacuna
2 vira gate, no dono do campo (`sdd-planner`, com o humano); a lacuna 3 vira uma redireção no único
ponto por onde os três caminhos passam. A regra da lacuna 2 derrubava 296 asserções num protótipo
por fixtures sem `branch:` — consertados os fixtures, em seis sensores, nenhuma asserção afrouxada.

**Achados durante a execução:** (1) o mutante do `core.quotePath`, ancorado só no diff do
`hat_guard_check`, teria sobrevivido, porque o regime do nome não-ASCII passou a andar pela janela
do reflog — a saída foi uma definição só (`hat_diff_names`) para a janela e o fallback; (2) a
diferencial do aviso de branch base comparava duas projeções e o rótulo carrega o sid fresco — o
`no_uuid` normaliza os 8 hex, e o passo continua comparado; (3) a regra do session id no
`check-dry-run.sh` casava o prompt ("in this session:") e contava zero com o código certo — âncora
na linha do cabeçalho; (4) o slug desta missão não entra na prosa inglesa, porque `antes` é
stopword do `check-lang.sh`.

**Achados da revisão r1 (revisor fresco, antes do PR):** (5) a primeira versão da janela somava as
entradas uma a uma, mais larga que o diff líquido — uma ida-e-volta de checkout virava `hat-crossed`
falso, a acusação que o #51 existe para acabar, causada pelo próprio conserto; hoje a atribuição é
cortada ao diff `<antes>..<agora>` e o caminho que nenhuma entrada alheia explica fica com a sessão;
(6) o `rebase` da sessão grava `<rótulo> (start|pick|finish): …` e virava `foreign-commit` — o limite
que esta entrada declarava ("`rebase` e `pull` sobrescrevem o `GIT_REFLOG_ACTION`") era falso, medido;
(7) um Status só de markup (`**`) passava o `gate_DOCS` como célula vazia. Três probes, três mutantes.

**Limite declarado:** o rótulo é atribuição, não prova — um git que gravasse mensagem própria no
lugar do rótulo trocaria o `kind` e nunca a parada (nenhum medido no git 2.43); sujeira **não commitada**
de um escritor concorrente segue atribuída ao chapéu; a guarda de kit não lê o rótulo (o item do
`kit-touched` segue no `TODO.md`).

---

## 2026-09-25 — O sensor para no primeiro FAIL

**Problema (Gemba):** depois do #168 cada mutante roda primeiro o passo que o matou da última vez,
mas **dentro** desse passo o sensor seguia rodando toda asserção depois do primeiro `fail()`. O
catálogo só lê o rc da suíte, e um sensor que chamou `fail()` uma vez já o decidiu: o resto é pago
e ninguém lê. Medido em 24 mutantes de `8f2f2a9`: o 1º FAIL sai, na mediana, na metade do sensor
assassino. O carimbo levava 37 min 42 s e é a última coisa de todo merge do kit.

**Medição:** amostra fixa de 24 mutantes de `8f2f2a9` (semente `20260925`), cada um numa sandbox
igual à do `run_mutant`, 12 jobs, três rodadas.

| | Antes (`8f2f2a9`) | Depois |
|---|---|---|
| Soma do passo assassino nos 24 mutantes | 1328,7 s | **570,9 / 570,5 / 574,0 s** (−57%) |
| autonomy · gates · kaizen · preflight (1ª rodada) | 846,4 · 404,4 · 28,2 · 49,7 s | 400,8 · 144,1 · 11,8 · 14,1 s |
| Controle do catálogo | serial, antes do pool (~3,9 min) | 1º job do pool, **rc 0 ×3** num pool de 12 |
| Órfãos · linhas FAIL por mutante | — | 0 ×3 · 1 em cada uma das 26 rodadas |

**Catálogo inteiro** (`sdd health`, 406 mutantes, 16 jobs, 406 de 406 e kit healthy nas duas):

| | Antes | Depois |
|---|---|---|
| `sdd health` | 37 min 42 s (`cc03abd`, o último carimbo da `main`) | nº 1 **18 min 56 s** (`7bb0762`, ainda na ordem do catálogo) · nº 2 **18 min 14 s** (`f5f6aba`, o mais longo primeiro, carimbou) |

**2,07× mais rápido** que o último carimbo da `main`. O mais longo primeiro rendeu só 42 s sobre o
nº 1, e o mapa diz por quê: os 406 mutantes somam **12 031 s** (≈ 12,5 min em 16 jobs) e o mais
longo leva 86 s, então a cauda do pool já era curta. O que sobra é a soma dos mutantes mais os
~3,5 min da suíte rápida que o `sdd health` roda antes do catálogo: daqui em diante o ganho vem
de baratear o mutante (P1 e P4 da gaveta), não de reordená-lo.

**Contramedida:** sob `SDD_MUTANT` os nove sensores que rodam dentro de mutantes saem no primeiro
`fail()` **depois de imprimi-lo** (oito `fail()` em bash e o `check()` do `check-coordination.sh`,
cujo `finally` solta o helper e o lock), então o log do mutante ainda nomeia o assassino. Um censo
comportamental no `check-health.sh` lê a população na própria suíte (`SDD_MUTANT=1 run-all.sh
--list`, com as linhas continuadas juntadas), chama cada primitiva sob a variável definida, ausente
e vazia, e mede a si mesmo em cinco mundos de resposta conhecida antes do laço; 13 sabotagens o
deixam vermelho. O controle virou o 1º job do pool, e o mapa de assassinos ganhou a 3ª coluna (os
segundos de cada mutante), com o mais longo lançado primeiro. Duas probes novas na `pool_selftest`,
nascidas da revisão dos bots, seguram o controle ocupando uma vaga (`JOBS=1`) e o controle que morre
sem rc parando o pool.

**Achado durante a execução:** o controle negativo do `check-coordination.sh` chama `check(False)`
de propósito e precisa que ele volte. Com a cláusula, `SDD_MUTANT=1 run-all.sh` ficou vermelho no
kit intacto **e mudo**. Regra no `CLAUDE.md`: quem chama a própria primitiva de falha de propósito
chama fora do mutante.

**Achado consertando a revisão:** um job de fundo que termina antes de um `wait` sem argumento
deixa o status na tabela, e o `wait -n` seguinte o devolve na hora (1 ms contra 300, bash 5.2).
Com a vaga esperada antes do lançamento, o controle vermelho da `pool_selftest` sobrava assim no
mesmo shell do pool real e contaria como vaga livre. `run_pool` começa por `jobs >/dev/null`.

**Limite declarado:** `check-entrypoint.sh` e `check-templates.sh` rodam dentro de mutantes sem
primitiva única de falha e ficam fora do censo (declarados em `CENSUS_EXEMPT`, ~0,5 s cada). Um
`fail()` chamado dentro de um subshell pararia só o subshell; hoje não existe nenhum, e o censo não
enxerga o ponto de chamada. O filho do hook que ignora SIGTERM é solto também no `finally` do
coordination, provado por reprodução e **sem** probe durável: o mundo pede um mutante e um vermelho
forçado ao mesmo tempo.

---

## 2026-09-25 — O catálogo roda primeiro o passo que matou o mutante

**Problema (Gemba):** desde o PR #59 cada mutante para no primeiro passo vermelho da suíte, mas os
passos rodam sempre na mesma ordem. Um mutante que só o preflight mata pagava antes templates,
gates, dry-run, autonomy, kaizen e health. O carimbo levava 1h21 com 392 mutantes e cresce a cada
missão (406 hoje).

**Medição:** amostra fixa de 40 mutantes sorteados de `583b3c3` (`shuf` com semente), cada um
numa sandbox igual à do `run_mutant`, com carimbo de tempo por linha e 16 jobs. Assassinos: gates
16, autonomy 12, kaizen 7, health 2, preflight, coordination e dry-run 1 cada; nenhum sobrevivente.

| | Antes | Depois |
|---|---|---|
| Relógio da amostra, 16 jobs | 389 s (duas medições: 389 e 389) | **171 s** |
| Soma da suíte nos 40 mutantes | 4 796 s / 4 828 s | **1 959 s** |
| Mediana por mutante | 146 s / 149 s | **49 s** |
| Vereditos diferentes (rc mutante a mutante) | — | **0 de 40**, e o mesmo passo assassino em todos |

**Catálogo inteiro** (`sdd health`, 406 mutantes, 16 jobs, todas as rodadas 406 de 406 e kit
healthy): a 1ª rodada, que aprende o mapa, levou **1h27** (12:45 → 14:12); as duas seguintes,
já com ele, **40 min 07 s** sobre `0a56d5f` e **37 min 42 s** sobre `cc03abd` (o conserto da
revisão final). **2,2 a 2,3× mais rápido**, na linha da amostra (389 → 171 s). A de 40 min dividiu
a máquina com ~10 rodadas do `check-health.sh` num clone (~5 min de um núcleo, de 20).

**Contramedida:** `run-all.sh` percorre a lista de passos duas vezes quando recebe
`SDD_MUTANT_FIRST` dentro de um mutante: primeiro só o passo nomeado, depois os outros. O
`check-mutation.sh` lê o assassino do log de cada mutante e regrava o mapa no fim do catálogo.
Quatro probes `surface:` no `check-health.sh`, e cada uma das três sabotagens manuais (rodar o
passo duas vezes, rodar tudo na 1ª passada, honrar a variável fora de mutante) deixa um vermelho.
A guarda `FIRST_RAN` foi escrita e removida sem probe que a deixasse vermelha: não se construiu um
mundo em que o nome case numa passada e não na outra, o que não prova que ele não exista — o
comentário do `run-all.sh` diz qual seria (uma condição do `steps()` lendo estado que um passo escreve).

**Limite declarado:** o ganho aparece a partir da 2ª rodada, porque a 1ª aprende o mapa. As probes
provam que o CONJUNTO de passos de um mutante não muda; que a ORDEM não mude veredito foi medido
(o kit sem sabotagem, sob `SDD_MUTANT`, cada um dos 13 passos nomeado primeiro: 13 de 13 verde) e
não tem sensor — um passo vermelho só por rodar primeiro leria sobrevivente como pego, e o item está
no `TODO.md`. O próximo degrau é o P2(b) da gaveta (parar no primeiro assert dentro do sensor):
gates e autonomy sozinhos ainda custam 55 a 92 s por mutante.

---

## 2026-09-25 — O sensor lê o que a âncora diz: a âncora do achado passa a ser medida, e o teto de linhas perde o atalho

**Problema (Gemba):** medido em `5cb0101`, das 85 âncoras `arquivo:N` do `TODO.md` do kit, **63**
apontavam código errado — e a regra "existe e está no intervalo" reprovaria **0**, porque o
`check-todo.sh` nunca abria o arquivo. O teto de 8 linhas contava linhas físicas: um item de 1794
caracteres numa linha só passava. O selftest sobrevivia a cinco sabotagens do #70. E o `TEST_CMD`
era certificado por grafia: config que não parseia virava "declares no TEST_CMD", `--list` depois
de TAB ou entre aspas passava pelas duas regras, e o greenfield sem `package.json` levava `fail`.

| | Antes | Depois |
|---|---|---|
| Âncoras fora do alvo (`--anchors TODO.md`) | 69 de 100 (a auditoria manual: 63 de 85) | **0 de 89**, cobrado no lint; mais 8 que a regra aceitava por uma crase genérica, re-ancorados à mão na revisão final |
| Item de 1794 caracteres numa linha física | aceito, rc 0 | recusado (`cap is 120`, contando caracteres) |
| Sabotagens do #70 sobrevivendo ao selftest | 5 (a, c, d, b1, b2) | 0 — b4/b5 declaradas (só mudam a mensagem) |
| Sensores com o `ok` calibrado pelo `calibrate()` | 8 | 9 (`CALIBRATE_FLOOR` 4 → 9) |
| `TEST_CMD` com TAB ou aspas antes de `--list` | certificado pelas duas regras | recusado por um predicado só |
| Config que não parseia, nos 7 sítios de leitura por chave | engolido (`>/dev/null 2>&1`) | dito, com o diagnóstico do `bash -n` |
| Catálogo de mutação (âncoras) | 392 | 396 |

**Achado durante a execução:** a primeira versão da regra tomava a primeira crase com forma de
caminho da cabeça **com o título**, e um título citando `` `.sdd/config.sh` `` ou `` `bin/sdd` ``
virava âncora de arquivo inteiro — seis itens escondiam a âncora real assim. A âncora passou a ser
buscada depois do título (`9a123fa`), e os seis apareceram fora do alvo.

**Re-verificar o conteúdo pagou mais que re-ancorar:** oito itens descreviam defeito já consertado
por commits que estavam na `main` havia semanas (apagados), dois viraram registro decidido e um foi
fundido; a catraca foi de 100 para 89 com os sete `RESOLVED by` desta missão ainda na seção aberta.

**Limite medido na revisão final:** 48 dos 89 itens passam por um símbolo só, e uma crase genérica
(`` `warn` ``, `` `true` ``, `` `repo` ``) satisfaz a distância perto de quase qualquer linha — foi assim
que oito âncoras erradas passaram. A regra prova proximidade, não pertinência; a leitura humana do
alvo continua sendo a outra metade.

**Contramedida:** a regra vive no lint (`check_file`), então uma missão que move código sob uma
âncora fica vermelha na mesma corrida que fecha o gate da fase — medido no próprio I10, que empurrou a âncora
do item do #70 e a viu apontada. ADR 0011.

---

## 2026-09-22 — O motivo da fase: o runner diz por que abriu a sessão, e para quando ela não tem trabalho

**Problema (Gemba):** na `20260921-amep-backend-0-1-0` (`lighthouse_project`, kit em `ea39868`)
uma célula de commit veio com crase (`` `19c2c89` ``) entre 27 nuas. O `checkpoint_rows` aparava
espaço e não crase, o `gate_EXEC` respondia "does not exist", a fase derivada ficava em EXEC, o
motivo morria no `$(current_phase)`, e o executor abria sem nenhuma linha `pending` e sem saber
por quê — fazia commit no-op, o HEAD andava, `moved=true` comprava a volta seguinte. Duas sessões
(US$ 0,978 + US$ 0,964 = **US$ 1,94**) até um humano matar a terceira; sem ele, só o
`BUDGET_MISSION_USD` parava. Issues #54, #55 e #56.

**Contramedida:** poka-yoke primeiro — a crase sai da célula Commit no único leitor; célula sem
forma de SHA ganha motivo próprio e o marcador `GATE_EXEC_CELL`; `derive_phase` chamada publica
fase e motivo (journal `PHASE <X> reason="…"`, boot `Why this phase:`); `kind: "no-work"` para a
linha **antes** da sessão em três portas. Depois o texto: executor (zero `pending` e hash nu),
template, `docs/pipeline.md`, ADR 0010.

**Antes → depois, medido:**

| Métrica | Antes | Depois |
|---|---|---|
| Sessões EXEC compradas por uma célula com crase (replay no fixture) | ≥ 2 pagas, sem teto até `BUDGET_MISSION_USD` (fixture: **4** + `budget-exhausted`) | **0** — a crase é lida como o SHA e a fase derivada avança |
| Sessões abertas sobre célula com SHA inexistente | laço até o teto de fase (fixture: **4**) | **0**, rc 3 `no-work` |
| Linhas `PHASE <X> reason=` no journal por fase derivada | 0 | **1** |
| Boot que diz por que a fase foi aberta | nenhuma fase | **toda fase de missão** (uma linha no `boot_prompt`; o KAIZEN retorna antes dela — não tem fase derivada) |
| Execuções de `TEST_CMD` numa volta derivada × forçada (mesmo mundo) | 3 × 2 | **2 × 2** |
| Portas `no-work` (`grep -cE '^ +if no_work_escalation "\$phase"; then' bin/sdd`) | 0 | **3** |
| Catálogo de mutação (definidos, `grep -cE '^mut_[A-Za-z0-9_]+\(\) \{'`) | 346 | **357** (11 novos) |

**Achado no caminho:** a chave (fase, motivo) do plano para a forma (a) parava **todo QA com
interface** depois de `QA:plan` — o `gate_QA` diz `missing 30-handoff-qa.md` depois do plano e da
caminhada. Achado pelo primeiro probe, levado ao humano (Jidoka do plano), chave trocada para
(passo, motivo). E a exclusão "motivo que cita log" hoje é inalcançável (todo log é `mktemp` por
execução) — declarada sem probe, não apagada.

---

## 2026-09-18 — Um checkout, um dono: a recusa acontece antes do efeito

**Problema (Gemba):** duas invocações simultâneas de `sdd run` no mesmo checkout chegavam à
abertura de sessão. Na mesma auditoria, uma branch existente aceitava plano antigo, um teto
positivo de US$ 0,50 era tratado como desabilitado e o hook de escalada via o ledger ainda sem o
evento; se o hook travasse, a persistência também travava.

**Contramedida:** igualdade byte a byte dos dois artefatos aprovados antes e depois do checkout;
zero de orçamento decidido numericamente; ledger antes do hook com prazo para toda a árvore; e
um `flock` por checkout físico mantido por supervisor local até o reap do último descendente. A
reentrada exige lock, ancestralidade e identidade viva, enquanto concorrentes recebem rc 75 e
`CHECKOUT-BUSY` antes de config, branch, artefato, gate ou sessão.

| Métrica | Antes | Depois medido |
|---|---|---|
| Donos simultâneos que alcançam sessão no mesmo checkout | **2** | **1**; concorrente recusado sem efeitos |
| Plano divergente em branch existente | aceito e executado | recusado antes do checkout e revalidado depois |
| Teto `0.50` com US$ 1,00 já gasto | abria outra sessão | para antes da sessão |
| Evento visível de dentro do hook | ausente | presente antes da notificação |
| Prazo do hook e descendentes | sem limite efetivo para filho com `setsid` | **5 s + 1 s** de encerramento forçado |
| Regressões do sensor de coordenação | 0 | **154/154** na suíte final em `d12ace4` |
| `adr new --repo B` com B ocupado | escrevia em B sob lock de A | recusa antes de config/efeitos em B |
| `--spec` externo por `../` ou symlink | alterava outro checkout ocupado | recusa sem efeitos nos dois checkouts; aliases internos aceitos |
| Drift escondido por clean filter/EOL | hashes concordavam apesar de bytes diferentes | recusa pré-checkout ou parada após troca, conforme o ponto de drift |
| Handler INT de filho foreground | ausente apesar de rc 130 | executa antes de KILL; posse mantida durante limpeza |
| Scripts de sensor | **15** | **16** |
| Catálogo de mutação | **346** | **373** definições e entradas únicas |

**Jidoka:** a primeira rodada RED do novo sensor tinha isolamento incompleto e abriu uma sessão
real do Claude num fixture temporário. Houve um único `tool_use` (`echo sdd-preflight-ok`) e o
preflight também alcançou o probe de leitura `gh auth status`; não há evidência de escrita externa
nem de missão real. O custo não foi preservado e é **desconhecido**. A correção tornou a resolução
das CLIs fail-closed e acrescentou controles negativos antes de qualquer chamada ao runner. A
entrega, portanto, não afirma zero chamadas reais.

**Custos conscientes:** a vida de órfãos com `setsid`/double-fork exigiu Python 3.9+, procfs e
Linux `PR_SET_CHILD_SUBREAPER` nos comandos coordenados. A entrega de sinais à família ativa
agora requer Linux 5.3+ com syscalls pidfd permitidas, inclusive sob seccomp, e recusa antes de
config se a capacidade faltar. Hooks que iniciem trabalho em background também têm essa árvore
encerrada no prazo de 5+1 segundos; descendentes comuns mantêm posse até terminar. Specs externos
antes aceitos agora precisam estar no checkout alvo; aliases internos continuam aceitos, sem
introduzir lock multi-raiz.

**Estado da evidência:** a revisão integral encontrou lacunas que os GREENs parciais não mediam.
F1/F3 deram 12 falhas no novo RED; F2 deu cinco falhas por filtros/EOL. A seleção de filhos de
outra thread teve RED de quatro falhas antes de fechar. A primeira suíte congelada sobre
`f11bf27` terminou rc 0, `suite green`, coordenação 148/148. O complemento `--spec` teve seis
falhas no RED e GREEN focado 154/154; sua nova suíte em `d12ace4` terminou rc 0, `suite green`,
coordenação 154/154, com runtime imutável durante toda a execução.
Oito mutantes novos e um existente foram aplicados, tiveram sintaxe válida e foram detectados
pelos motivos nomeados. A re-revisão final aprovou F1/F2/F3 sem novos achados. A primeira
certificação foi descartada: terminou 372/373, sem carimbo, e uma aplicação acidental do patch do
fixture no checkout compartilhado quebrou o congelamento. O erro foi admitido, informado e
corrigido deliberadamente em `d159a9d`; `8875643` fechou também a omissão na ajuda.

A recertificação inteira, iniciada do zero em `8875643`, terminou rc 0 em **6707.956 s**:
**373/373 capturados, 0 gaps conhecidos**, suíte e controle sob 16 workers verdes, zero drift e
`kit healthy`. HEAD e status ficaram estáveis; chave antes/depois e carimbo são
`d15d55d80f67c0b6f77ee8f3a2f32796`. Os 27 mutantes novos e o sobrevivente antigo foram
auditados; quatro grupos com traceback/timeout/command-not-found têm as falhas comportamentais
independentes registradas, sem alegar suítes individuais livres de diagnósticos incidentais. O handoff em
[`docs/handoffs/20260918-confiabilidade-dos-agentes/entrega.md`](docs/handoffs/20260918-confiabilidade-dos-agentes/entrega.md)
preserva comandos, snapshots, decisões e limites.

---

## 2026-09-18 — A exceção do chapéu e o gênero diferido: o kit para de parar trabalho certo

**Problema (Gemba):** duas famílias com a mesma forma — o dado certo existe e o instrumento não
sabe lê-lo. (1) O `writes:` é constante do **kit** e a obrigação que o cruza é do **alvo**: três
ocorrências medidas no `sales_quote` em 2026-09-17 — QA de 759 s / **US$ 11,32** por tocar
`.github/workflows/e2e-staging.yml` (que a regra daquele repo *obriga* a rever ao acrescentar
spec), DOCS de 916 s / **US$ 6,24** por 18 linhas certas em `.claude/napkin.md`, e uma terceira
consertada com **remendo literal** (`796e334` pôs `PRODUCT.md` no `writes:` de todo projeto que
instala o kit — a lista que cresce um nome por projeto). (2) `Closable by:` tinha dois valores e
modelava *"quem pode fechar"*; na SQ-129 a pergunta era *"quem paga"*, e nenhum dos dois servia:
`agent` devolvia quatro bugs decididos ao gate da missão em voo, `human` os escondia para sempre.
Nasceu uma convenção de rodapé, e a troca de volta virou incremento manual da missão seguinte.
(3) `grep -rn Closable ~/.claude/skills/qa-*` → **0**, e o template local do alvo também não tinha
o campo: em repo-alvo novo **todo** bug nasce bloqueando a Âncora 3.

**Contramedida:** `HAT_WRITES_EXTRA` (uma chave, por chapéu e por caminho, guarda literal no molde
do `adr_dir_ok`, validada no `load_config` — nunca no ponto de uso, que é substituição de comando
onde o `die` cairia no subshell e devolveria a lista vazia, que é a grafia de *"escreve em qualquer
lugar"*); `Closable by: deferred` (terceiro valor no MESMO campo e mesmo extrator, **nomeado no
motivo do gate em toda avaliação** — visibilidade, não silêncio, que é a resposta à objeção da ADR
0006); e o `sdd install --force` semeando o campo no template com o `sdd preflight` cobrando.

**Antes → depois, medido:**

| Métrica | Antes | Depois |
|---|---|---|
| Sessões corretas paradas pelo chapéu (reproduzíveis no fixture) | 3 | **0** |
| Custo dessas três sessões | US$ 11,32 + US$ 6,24 + 1 não medida | **0** |
| Valores do gênero `Closable by:` | 2 | **3** |
| Bug decidido: visível **e** não bloqueante | impossível (um ou outro) | **sim**, nomeado por avaliação |
| Chaves de config que descrevem obrigação **do projeto** | 0 | **1** |
| Campo `Closable by:` no template de bug de um repo novo | 0 (à mão, bug a bug) | **1**, semeado pelo `install` |
| Caminhos no `writes:` de TODO projeto por causa de um só | 1 (`PRODUCT.md`, `796e334`) | **0 novos** — a chave é por projeto |
| Catálogo de mutação (definidos, `grep -cE '^mut_[A-Za-z0-9_]+\(\) \{'`) | 332 | **339** (7 novos) |
| ADRs | 8 | **9** (a 0006 ganha `Amended by: 0009`) |
| Achados abertos (`todo-findings`) | 105 | **106** (4 marcados `RESOLVIDO`, 1 nascido) |

**Jidoka:** a chave **alarga** permissão e o valor vira glob de shell no `case` do
`hat_path_allowed`, então toda frouxidão da guarda falha **aberta** — a direção que `ADR_DIR=*`
tomou quando montou `*/**` (CWE-863, PR #45). Por isso a passada de sabotagem é parte do contrato:
**9 mutações, 9 pegas, 0 sobreviventes**, e ela achou um defeito real — a cláusula de caminho
absoluto era **redundante** (um caminho absoluto abre com `/`, logo o primeiro componente é vazio e
a cláusula `''` já o recusa). A regra saiu; o **probe ficou**, porque mede a propriedade e não a
linha, e uma décima sabotagem o deixa vermelho.

**Yokoten:** o desdobramento no `sales_quote` é passo do humano, depois do merge — duas linhas no
`.sdd/config.sh` e um `sdd install --force`. `DESIGN.md` **não** entra na chave: ninguém o mediu
ainda, e a chave existe exatamente para que ele entre no dia em que bloquear.

---

## 2026-09-18 — A sessão morreu e o gate levou a culpa: o runner mede o que a sessão SOFREU

**Problema (Gemba):** todo campo que o `run_phase` destila do `result` terminal nasceu no dia em
que um consumidor apareceu — `cost_usd` pela D12, `turns` pela dieta — e a **causa da morte** nunca
teve um. Então uma sessão que o ambiente matou chegava ao operador como `warn claude exited 1`,
uma linha entre dezenas; o gate recusava pelo motivo **dele**; o runner comprava um retry cego; e o
ledger registrava `kind: no-progress`, que o `docs/pipeline.md` classifica como *pure friction* e a
D12/D16 leem como o kit girando em falso. **Um token expirado entrava no instrumento do juiz como
desperdício do próprio kit** — fail-open com consumidor fora da suíte, a classe que a régua D15
manda consertar.

Medido em 2026-09-16 no `sales_quote`: 35 turnos e **US$ 4,56**, mais o retry que morreu em 1 turno
por US$ 0, mais o operador que leu a recusa do gate como a última palavra da tela e passou a tarde
fechando **cinco bugs do registry que não tinham nada a ver**. E mais **US$ 0,86 + 43 s** por
invocação do `sdd close`, que parava para perguntar a um humano que não estava lá; e duas esperas
de **120 s** só para responder *"em que fase estou?"*.

**A conta dos regimes, que é o que decidiu a regra.** As 11 sessões com `is_error: true` dos quatro
repos-alvo caem em exatamente três grupos, e a morte que a missão existe para pegar chega com
`subtype: "success"`:

| regime | n | `subtype` | `result` | o que o runner faz hoje |
|---|---|---|---|---|
| morte com causa nomeada | 2 | **`success`** | 72 chars | **para a linha** (`session-died`) |
| teto de orçamento | 3 | `error_max_budget_usd` | `null` | segue — é o laço **normal** do kit |
| morte sem causa | 6 | `error_during_execution` | `null` | segue, e o campo diz `null` |

Logo, regra ancorada em "subtype de erro" erraria o primeiro grupo **e** dispararia no segundo.
Escrita como `not <o teto>`, o quarto regime entraria por omissão no dia em que o harness inventar
um. Está escrita **positivamente**: `is_error == true` **e** `result` string não-vazia.

| | Antes | Depois |
|---|---|---|
| Sessões compradas numa morte nomeada (fixture) | 2 | **1** |
| `kind` no ledger para essa morte | `no-progress` | **`session-died`** |
| O mesmo para o teto de orçamento (controle) | `no-progress`, 2 sessões | **inalterado** |
| Campos do `result` que o runner lê | 3 (custo, turnos, cache) | **4** (`session_error`) |
| Causa da morte na tela | ausente | antes do ponteiro para os arquivos |
| `TEST_CMD` rodado por uma pergunta de estado | 1 (a suíte + a e2e) | **0** (`sdd status --no-gates`) |
| Portas da escalada, com probe e mutante cada | — | **2** |
| Prompt do `sdd close` | `/ticket close <issue>` nu | carrega a autorização já dada |
| Achados abertos no `TODO.md` | 99 | **105** |
| Catálogo de mutação | 326 | **331** |

**O que foi medido fora da suíte, porque nenhum stub podia responder.** O conserto do CLOSE punha
prosa **depois** de um slash command, e uma expansão que guardasse só o comando apagaria cada
palavra dela em silêncio. Um `claude -p` real com `/ticket close ZZZ-0` na primeira linha e uma
instrução quatro linhas abaixo **obedeceu a instrução** (US$ 0,0475, haiku, um turno). A prosa
chega; o fallback `--append-system-prompt` que o plano nomeava não é preciso, e o comentário no
código guarda a medição em vez do palpite.

**O que ficou declarado em vez de calado.** O `SESSION_DIED_WHY=""` na entrada do `run_phase` **não
tem mutante**: removê-lo foi medido numa cópia e a suíte inteira ficou verde, porque o setter roda
em toda sessão real e as portas só são alcançáveis depois de uma. A linha fica — ela decide *qual*
falha uma porta futura produz — com a ausência de probe escrita na própria linha, e o catálogo diz
por que ela não está lá. Registrar um mutante que nada pega seria um sobrevivente permanente no
score. Pelo mesmo critério, `cmd_retry` e `cmd_close` ficam **sem porta**, com o limite no cabeçalho
da função.

**O que a régua D15 mandou para o `TODO.md` em vez de para esta missão:** os cinco achados não
escolhidos (#2, #3, #4, #6, #7), a observação do revisor (`Test Coverage = A` não implica caso
negativo) e um achado estrutural nascido no gemba — `grep -rn Closable ~/.claude/skills/qa-*`
responde **zero**, então em repo-alvo novo a Âncora 3 do `gate_QA` roda inteira em regime
"ausente ⇒ bloqueia". O #4 foi **fundido** com o irmão vivo sobre `writes:`, não duplicado; o #2
registra por escrito que a direção dele **contradiz a ADR 0006/D17**, senão a próxima missão
implementa contra uma decisão já tomada.

---

## 2026-09-17 — O número do ADR deixa de ser prosa: alocado por comando, lido por sensor

**Problema (Gemba):** **nada** alocava id de ADR, aqui ou no repo-alvo. `grep -c traceab bin/sdd`
respondia `0`; a única menção a `docs/adr` no runner era a varredura de `RELEASE_FORBIDDEN_WORDS`.
Os 7 ADRs daqui e os 40 de lá foram numerados **à mão**, lendo o diretório e somando um — uma
convenção, e convenção vale o que valeu a última pessoa que a seguiu. A conta chegou: uma nota
declarou "ADR 0030" em 2026-08-25 e o `docs/adr/0030-…` real foi aceito para **outra** decisão em
2026-08-26. O vínculo, onde existia, corria num sentido só: ADR → spec no alvo, spec → ADR **zero**;
aqui, 2 de 13 specs citavam ADR, uma por caminho e outra por número solto. O kit já tinha pago a
classe uma vez (`CONTEXT.md:55`, referências penduradas a "ADR 0004" consertadas à mão).

**Contramedida:** dois verbos e um par. `sdd adr new` reserva o próximo id livre sob `set -C`
(O_EXCL, uma syscall) e escreve **os dois lados** do vínculo numa chamada; `sdd adr check` lê de
volta, em dois escopos, com **uma** gramática que serve aos dois dialetos já em disco. Três chaves
(`ADR_CHECK`, `ADR_DIR`, `SPEC_DIR`) governam o quanto os gates cobram, e a recusa mora no **PLAN**
— a única fase com humano na sala.

| | Antes | Depois |
|---|---|---|
| Alocadores de id no kit | 0 | 1 (`sdd adr new`, O_EXCL) |
| Sensores em `tests/run-all.sh` | 14 | 15 |
| Probes de rastreabilidade | 0 | 55 |
| Catálogo de mutação | 309 | 317 |
| Missões do kit com `adr:` declarado | 0 de 16 | 1 de 16 (esta; as 15 anteriores são contadas, não reprovadas) |
| Vínculo spec → ADR neste repo | 0 | 1, e o sensor reprova se ele apontar para outro lugar |

**Como a regra (d) foi decidida — e por que não pelo caminho fácil.** A especificação dizia que um
`ADR NNNN` solto sem arquivo reprova em `01-plano.md`. Medido no próprio repo: o `01-plano.md`
**desta** missão cita `ADR 0042` (nome de um probe) e `ADR 0030` (o ADR do outro repo, o assunto da
missão). A regra teria deixado o `sdd adr check` vermelho no kit no dia em que nasceu, e o conserto
teria sido reescrever um artefato **aprovado** até o detector calar. Decisão humana: reprova dentro
do `SPEC_DIR` (onde o número é reivindicação, porque aquela árvore carrega linhas `**ADR**:`) e
conta num handoff (onde é narrativa). A segunda metade da regra — "plano co-localizado citando id
diferente do declarado reprova" — **não** foi implementada, com o porquê no cabeçalho do sensor:
este plano declara 0008 e cita 0003, 0004 e 0007, todos corretamente.

**Limite declarado, não calado:** `docs/superpowers/{specs,plans}` deste repo **não** é varrido —
o layout não é `<SPEC_DIR>/<dir>/spec.md`. Está no cabeçalho do `tests/check-adr.sh`, no
`config/schema.md` e na seção de limites do `docs/pipeline.md`. O namespace local `specs/*/adr/`
do repo-alvo, idem: unificar ou declarar é decisão daquele repo.

**O que a passada adversarial pagou.** Trinta e poucas sabotagens, e **seis** regras passaram sem
probe na primeira rodada — todas viraram probe ou limite escrito:

- o ramo de missões do escopo de repo podia virar `:` inteiro (nenhum probe levava missão declarada
  por ali);
- `[ -n "$SPEC_DIR" ]` podia virar `true` porque o fixture guardava a spec um nível abaixo do que o
  fallback alcança — o probe media a **forma do fixture**, não a guarda;
- a última linha do `adr_check_repo` podia virar `return 0` porque o `cmd_adr` lia `ADR_FAILS` uma
  **segunda** vez: dois leitores de um fato só ⇒ sabotar um deixa o outro respondendo, e **nenhum**
  dos dois é pegável;
- o `hat_expand` **não tinha leitor nenhum** — o planner era o único chapéu a declarar `$ADR_DIR` e
  o PLAN não passa por `run_phase`. Fechado dando o placeholder também ao `sdd-docs` (que passa) e
  escrevendo um probe que chama a função direto;
- três regras do `cmd_run` (one-shot, guarda de `--dry-run`, reset do marcador) sobrevivem a toda
  sabotagem **hoje**, e o cabeçalho do sensor diz **qual mundo não consegui construir** em cada
  uma, nunca que o mundo não existe — a distinção que o `CLAUDE.md` já pagou com uma regressão.

**Efeito colateral honesto:** o `check-lang.sh` ganhou uma terceira exceção. A linha `Spec:
docs/handoffs/<missão>/00-missao.md` do ADR 0008 é **dado** — é a string exata que o `sdd adr check`
lê de volta, e `docs/handoffs/` está fora do escopo daquele sensor por declaração própria —, mas o
slug em `OUTPUT_LANG` fazia um ADR inteiro em inglês ser reportado como português. A linha é
**apagada**, não removida, para o `grep -n` continuar dando o número real, e a exceção tem probe
diferencial (rc 95) com as duas sabotagens vermelhas.

---

## 2026-09-12 — A régua D15 aplicada: dez verdades saem do backlog e viram limite declarado

**Problema (Gemba):** o `TODO.md` cresce por acúmulo de **verdades**, não de problemas — 16 itens
fechados contra 29 nascidos em duas missões, e o arquivo em 105 achados. A régua D15 já estava
escrita (`CLAUDE.md`): um item entra quando o sensor **afirma medir o que não mede** (fail-open) ou
quando o defeito tem **consumidor fora da suíte do kit**. Fora disso é dívida **declarada**, e o
lugar dela é o cabeçalho do sensor dono. A régua ataca a taxa de nascimento; o estoque só desce
quando alguém a aplica num diff com autor.

**Contramedida:** dez itens auditados um a um contra os dois casos da D15 e movidos para onde quem
lê o código os encontra — nenhum apagado, nenhum perdido:

| Item | Por que não é achado | Foi para |
|---|---|---|
| `pushd "$(…)"` tem o bug de CDPATH | zero população; `grep` no comentário re-deriva | `tests/check-pipefail.sh`, `NOT MEASURED (3)` do `CD_RE` |
| `cdpath:` não vê `cd --` nem quebra com `\` | zero população; as **três** regras leem linha física, por desenho | idem, `NOT MEASURED (4)` |
| regra 3 nomeia o comando errado com dois greps | a linha **é** reportada (fail-closed); separar os comandos pede parser de shell | comentário de `maxc_violations()` |
| "the four silent aborts" contra cinco mutantes | os dois mutantes são pegos; o cabeçalho é que subconta | cabeçalho de `tests/check-health.sh`, asserções 8-11 |
| censo `guard:` conta captura em COMENTÁRIO | falha **fechada** — não certifica nada de errado | bloco de limites declarados do `guard:` |
| "all ten assertions" contra 14 probes | a frase fala de **todas**; número escrito nasce velho | comentário do cross-check de `tests/check-entrypoint.sh`, com o `grep` ao lado |
| `reviewscope_files()` sem limite declarado | trunca o **diagnóstico**, e a asserção fica vermelha, não verde | `DECLARED LIMIT:` sobre a função, forma que o arquivo já usa |
| espelho global de vereditos (JSONL) | YAGNI: ausência de consumidor | `CONTEXT.md`, Y1 da tabela **Decisões adiadas por YAGNI** |
| multi-missão por `git worktree` | idem | `CONTEXT.md`, Y2 |
| `sdd digest` para o vault Obsidian | idem | `CONTEXT.md`, Y3 |

**Depois, medido:**

| O que | Antes | Depois | Comando |
|---|---|---|---|
| achados abertos no `TODO.md` | **105** | **95** (−9,5%) | `bash tests/check-todo.sh` |
| catraca do backlog | `todo-findings 105` | `todo-findings 95` | `tests/health-baseline.txt` |
| adiamentos por YAGNI com **evento que os reabre** escrito | 0 de 3 | **3 de 3** | tabela Y1–Y3 do `CONTEXT.md` |

⚠️ Nada foi afrouxado: os 95 que ficam incluem todo fail-open e todo item com consumidor externo,
e a catraca segue mordendo nos dois sentidos. A seção que se chamava *"Adiados por YAGNI"* ficou
sem nenhum adiamento e foi renomeada dizendo isso — heading que mente sobre o próprio conteúdo é a
mesma classe de defeito que os dez itens acima descrevem.

---

## 2026-09-06 — O chapéu sem Bash: o harness passou a ler o frontmatter, e o kit não sabia

**Problema (Gemba):** o Claude Code subiu de 2.1.259 para 2.1.263 dentro da janela 4 e passou a
honrar o `disallowedTools:` do arquivo do agente — como **nomes** de ferramenta, que é o contrato
documentado. As três regras `Bash(git push:*)`/`Bash(gh pr …:*)` que os oito chapéus carregavam
ali tiraram o **Bash inteiro** de toda fase com `--agent`. Medido em 2026-09-06:

| O que | Medido | Comando |
|---|---|---|
| sessões de TICKET sem Bash na `20260906-o-contato-sobrevive-ao-notfound` | **3** (US$ 1,26 + 1,21 + 0,92 = **US$ 3,39**), parada por `no-progress` e não por `blocked` | ledger `~/.sdd/autonomy-log.jsonl` |
| `tools` da linha `init` sob `--agent sdd-ticket` | 7 (`Edit Read Skill TaskOutput TaskStop ToolSearch Write`), **sem Bash** | `jq` no `TICKET-*.stream.jsonl` |
| `sdd preflight` na madrugada | **verde** — o probe rodava sem `--agent` e dizia "the same flags as run_phase" | `bin/sdd:3805` (antes) |
| probes headless (haiku, projeto temporário) | frontmatter `Bash(git push:*)` → Bash **não**; só na CLI → Bash **sim** e `permission_denials: 1` | F1–F5, ver `docs/pipeline.md` |

**Contramedida:** `permissionsDeny:` (chave do kit) para as regras, `disallowedTools:` só com nomes,
`hat_disallowed` junta as duas na flag; `tests/check-hat.sh` R3/R4 recusam a mistura (16 probes,
sabotagem medida nas três regras); o `sdd preflight` dispara o chapéu do executor com as flags reais
e lê `Bash` na `init` (par diferencial com a `init` real de 2.1.263, 2 mutantes); `gate_TICKET` arma
o marcador de bloqueio (1 mutante); a linha `session` do ledger e a série carregam `harness:`
(2 mutantes).

**Depois, medido:** sessão real sob `--agent sdd-executor` em 2.1.263 lista **12** ferramentas com
Bash, sem Monitor, sem Task, sem MCP; `sdd preflight` no kit responde `ok headless session under
the sdd-executor hat executes commands`; no fixture, um `10-ticket.md` bloqueado para em **1**
sessão (`handoff-blocked`, fase `TICKET`) onde antes gastava 2 e caía em `no-progress`. O que fica
para o `TODO.md`: o juiz ainda não recusa uma fatia com duas versões de harness — só a vê.

---

## 2026-09-04 — A dieta de contexto: o boot manda um orçamento, o runner aplica (missão `20260904-a-dieta-de-contexto`)

**Problema (Gemba):** a rule 3 da anatomia declarava "sem dieta", e o instrumento para medi-la não
existia — a frase *"`turns` e cache-read já estão no ledger"* estava meio errada (cache-read só
vivia no `.sdd/logs/`, gitignored). Medido em 2026-09-04, depois de o I1 entrar:

| O que | Medido | Comando |
|---|---|---|
| relido de `docs/handoffs/` em `20260901-o-revisor-so-acha` | **2 494 272 B** de um diretório de 327 KB | `sdd census` (por arquivo, novo) |
| `checkpoint.md` sozinho | **1 114 571 B, 160 leituras, 44,7%** de tudo; 6,2× por sessão de EXEC | idem |
| itens 1–3 do boot (00 + 01 + checkpoint) | **72,6%** de tudo que a missão releu | idem |
| notas dentro do `checkpoint.md` | **67 166 B de 97 865 (69%)**, 128 notas, 524 B cada | `awk` sobre a seção |
| `boot bill` no pior ponto (`20-handoff-exec.md`, 49 641 B) | **214 222 B** | `sdd census` → `boot bill  worst point` |
| piso mecânico da releitura | **1 por sessão**: em `claude -p` headless o `Edit` recusa arquivo não lido; em sessão interativa **passa** | probe haiku, US$ 0,045 |
| `CLAUDE.md` + rules do alvo, por turno | **50 180 B** aqui (~73% do prefixo fixo) | `sdd preflight` → `context bill` (novo) |

**Contramedida (cinco alavancas, todas no runner):** notas fora do checkpoint
(`checkpoint-notas.md`, append-only; o boot inlina as últimas `BOOT_NOTES_TAIL=10`); handoff
**nomeado** (`mission_latest_handoff`) com só `## TL;DR` + seção de boot inlinadas e teto de 20
linhas cobrado pelos gates de EXEC/QA/REVIEW; templates da **fase** (`phase_templates` — a quinta
alavanca, admitida na sessão porque sem ela o desenho dava 112 891 B e perdia o teto por 7,5 KB);
sensor do `CLAUDE.md` do alvo no preflight, nunca corte; frase dos subagentes fora do executor,
`Agent` negado. Alvo fixado **depois** da baseline e **antes** do corte: `boot bill` ≤ 105 000 B no
pior ponto, vinculante. Dois mundos: missão começada antes do split não migra.

**Antes/Depois, sobre o MESMO conteúdo** (a `20260901` copiada para dois fixtures, um por layout):

| Métrica | Antes | Depois | Δ | Regime |
|---|---|---|---|---|
| `boot bill`, pior ponto | 214 222 B | **102 016 B** | **−52,4%** | estático, `sdd census`, grátis — **o alvo** (teto 105 000, margem 2 984 B) |
| `checkpoint.md` | 97 865 B | **30 699 B** | −68,6% | idem |
| `cache_read`, 1 sessão EXEC | 270 432 tok | **116 529 tok** | **−57%** | probe haiku, n=1 por braço, kit da `main` × este |
| turnos / custo da mesma sessão | 9 / US$ 0,224 | 7 / US$ 0,179 | −22% / −20% | idem |
| bytes relidos sob `docs/handoffs/`, mesma sessão | 143 364 B | 148 141 B | **+3%** | idem — o depois abriu o `20-handoff-exec.md` inteiro porque o TL;DR o mandou lá; o antes nunca achou o handoff |
| `checkpoint-notas.md` aberto pela sessão? | — | **0 vezes** | | o "não leia" segurou |
| US$ por missão | — | — | **aberto** | **janela 4**, como a fronteira |

A coluna de dólar fica declaradamente aberta: a janela 4 abre no `kit_sha` que a primeira missão
do `sales_quote` carimbar, e julga o pacote D22 + anatomia + fronteira + dieta.

**O que a missão achou no caminho, e onde ficou:** (1) o `Edit` interativo × headless — verbete
*Dieta de contexto* e rule 3; (2) a RULE 1 do `check-pipefail.sh` lê `a || grep -q` como pipe —
falso positivo, fail-closed, cabeçalho do sensor (D15); (3) dois números da spec nasceram
estimados e foram corrigidos por medição antes do commit (`0098371`); (4) **sete mutantes
escaparam na primeira rodada** — cada um achou um probe frouxo meu, e cada probe foi apertado
até o mutante morrer (a lição do `CLAUDE.md` sobre asserção que aceita os dois mundos, medida
sete vezes numa missão só); (5) a linha do pior ponto somava o PLAN, e descrevia um boot que não
existe — corrigida com o porquê no comentário.

**O que fica aberto (declarado):** `## Boot da próxima fase` (8 829 B, terceiro maior termo) sem
teto; as 318 pendências mudaram de dono por escrito para a triagem do `sdd kaizen` (rule 5); o
espelho do `sales_quote` está stale em quatro chapéus — PR de espelho lá antes da próxima missão
do alvo.

---

## 2026-09-04 — A janela 3 partiu antes do piso, e o veredito é `indeterminado` por escrito (chore `20260904-faxina-do-backlog`)

**Problema (Gemba):** a janela 3 (D22) abriu em `2e48a87` com a missão
`20260902-o-rascunho-legado-fala-cru` e nunca recebeu a segunda. Medido em 2026-09-04, tudo
read-only:

| O que | Medido | Comando |
|---|---|---|
| missões sobre o eixo `2e48a87` | **1** (18 sessões, US$ 174,11, 76% no laço de revisão), piso 3 | `./bin/sdd kaizen --series \| jq .guard` → `sufficient: false` |
| commits do kit depois da primeira linha | **24** (anatomia do agente + fronteira do chapéu) | `git log --oneline 2e48a87..main \| wc -l` |
| `codereview`, que roda dentro de toda REVIEW (`agents/sdd-reviewer.md:45`) | **1.17.x → 1.19.0** em 2026-09-03 | `~/.claude/plugins/installed_plugins.json` |
| custo de uma invocação da `codereview` | **US$ 11–16 → 5,92–6,62**, medido pela loja sobre 16 sessões REVIEW deste pipeline | `CHANGELOG.md` da 1.19.0 |
| `guard.degenerate_axis` | `false` — o guard não vê nada disso | idem à primeira linha |

Pela regra do verbete *Janela de medição* do `CONTEXT.md`, commit no kit depois da primeira linha
parte a janela em dois e o piso de 3 não fecha em nenhum lado. E o instrumento mudou de unidade
no meio: a base da janela 2 (29% · 57%) foi lida com a `codereview` 1.17.x, e toda missão nova
rodaria na 1.19.0, que corta 45–60% de um custo que mora dentro da sessão de REVIEW. Uma melhora
lida agora seria atribuída à D22 quando parte dela vem de um terceiro — a classe que este arquivo
já nomeia (mexer no que se mede depois de saber o resultado), só que aqui quem mexeu foi um insumo
externo, sem ninguém do kit decidir nada.

**Decisão (humana, 2026-09-04, entre quatro opções escritas):** aceitar e declarar. Veredito da
métrica da D22 sobre a janela 3: **`indeterminado`** — eixo partido e instrumento de unidade nova.
O alvo **não se move** (mediana ≤ 25%, máximo ≤ 50%). A janela 4 abre no `kit_sha` que a próxima
missão do `sales_quote` carimbar depois do merge deste chore, com a 1.19.0 dos dois lados desde a
primeira linha. Emenda na linha da D22 e no verbete da janela, no `CONTEXT.md`.

Recusadas, com o porquê: **re-congelar** e rodar três missões (US$ 45–175 cada) para responder o
que a janela 4 responde de graça; **descontar o termo da `codereview`** no instrumento, que
redefine a métrica depois de conhecer o resultado; **aposentar a janela**, que pede ADR e não é o
que os dados dizem — a régua não falhou por desenho, falhou por disciplina.

**O que aprendemos:** a janela é uma regra escrita em prosa sem sensor. Dois lotes do kit foram
mergeados dentro dela (PRs #35 e #36) e nenhum instrumento disse — `guard.degenerate_axis` fala
do recorte, nunca de uma janela declarada; quem viu foi um humano lendo `git log`. O achado está
no `TODO.md` (a série carregar o sha de abertura e contar commits do kit entre ele e cada linha).
Não há número de "depois" nesta entrada, e é o ponto: ela existe para que o próximo veredito não
leia `ok` sobre uma base contaminada.

## 2026-09-03 — A fronteira do chapéu (missão `20260903-a-fronteira-do-chapeu`)

**Problema (Gemba):** a sessão headless herda o harness inteiro do humano. Medido nos logs de 43
sessões de duas missões (`sdd census`, apêndice da spec): **0 negações de permissão**, **9
servidores MCP** visíveis a toda fase — `atlassian` com escrita em Jira e Confluence, `playwright`,
`stitch`, e os conectores da conta claude.ai do humano: Gmail, Google Drive, Google Calendar —,
**104 ferramentas** (29 nativas + 75 MCP), nenhum MCP usado por fase nenhuma; o revisor read-only
escreveu 3× um teste de rascunho na árvore de código e o runner só avisou (`REVIEW-EDITED-CODE`).
`--tools`/`disallowedTools:` no frontmatter valem só para subagente na sessão principal.

**Contramedida:** cada `agents/sdd-*.md` declara `disallowedTools:`, `writes:` e `mcp:`; o runner
passa `--disallowedTools` (base + chapéu) e `--strict-mcp-config` por fase; `hat_guard_check` lê
commits e árvore contra `writes:` e `hat_crossed_escalation` para a linha em quatro portas
(`hat-crossed`; `KIT-TOUCHED` vira `kit-touched`); a linha `init` do stream entra no ledger
(`mcp_seen`, `tools_leaked`, `denials`); `sdd-ticket` nasce; `sdd census <missão>` é o
instrumento; ADR 0007 + `sdd health --release` são o placar da aptidão.

| Medida | Antes | Depois | Comando |
|---|---|---|---|
| servidores MCP por sessão | 9 | **0** (probe sob as flags do executor) | `sdd census <missão>` → `mcp_seen`; `init` do stream |
| ferramentas nativas visíveis ao executor | 28 | **14** | idem, `.tools \| length` na `init` |
| negações registradas | 0 em 43 sessões | em aberto — `denials` no ledger da 1ª missão pós-merge | `sdd census`, `sdd autonomy` |
| arquivos tocados fora do chapéu | 1 (revisor, 3 escritas), aviso | **a linha para** (`hat-crossed`) | `grep HAT-CROSSED .sdd/logs/<missão>/pipeline.log` |
| prefixo fixo por turno (haiku, `sales_quote`) | 70 718 tokens | 66 537 (−6%, probe J) | apêndice da spec |

⚠️ **Coluna "depois" em aberto para a missão real, de propósito:** os números de MCP e ferramentas
saíram de probes sob as flags reais, não de uma missão; quem preenche é `sdd census` na primeira
missão do `sales_quote` depois do merge, e a linha 3 do `sdd health --release`.

## 2026-09-03 — Hipótese refutada por medição: tirar `user` do `--setting-sources` (missão `20260903-a-fronteira-do-chapeu`)

**Problema (Gemba):** a auditoria da anatomia (seção 2) apontava `--setting-sources
user,project,local` como a porta por onde as skills e plugins do humano entram na sessão headless,
e a hipótese natural era cortá-lo.

**Medição antes de qualquer plano** (probe `claude -p "Reply with the single word: ok" --model
haiku --max-turns 1`, `sales_quote`, env do harness apagado):

| Flags | Tokens no 1º turno |
|---|---|
| hoje (`user,project,local`, `--agent sdd-executor`) | 70 718 |
| `project,local` | 69 268 (**−2%**) |
| `--safe-mode` (piso do harness) | 17 874 |
| diretório vazio (skills + plugins + MCP do humano) | 23 520 |

Tirar `user` poupa 1,4K tokens e **quebra três fases**: `codereview` (REVIEW), `ticket` (TICKET) e
`qa-report`/`qa-execution` (QA) moram no escopo `user`. O prefixo é 73% `CLAUDE.md` + rules do
**alvo**, que o kit não corta — vira sensor no preflight, na missão da dieta.

**Decisão:** não mexer; a rota é a linha 2 do ADR 0007 (origem instalável de cada skill). Uma
hipótese refutada por US$ 0,25 de probes, antes de virar incremento.

## 2026-09-01 — O revisor só acha, e o executor conserta (missão `20260901-o-revisor-so-acha`)

> ✅ **Coluna Depois preenchida em 2026-09-02 pela fase DOCS**, com os comandos e as saídas no
> `45-docs.md` desta missão. O aviso abaixo fica de pé porque explica **por que** ela nasceu vazia.
>
> ⚠️ **Entrada com a coluna Depois em aberto, de propósito.** O "antes" abaixo foi medido no I4,
> **antes** de a fase REVIEW desta missão rodar — e é a REVIEW desta própria missão o primeiro
> teste real do desenho novo (M2 do `00-missao.md`). Quem preenche o Depois é a fase DOCS, com os
> comandos de `01-plano.md § Para a fase DOCS`. Preenchê-lo aqui agora seria previsão com roupa de
> medição, que é exatamente o que este arquivo recusa.

**Problema (Gemba):** a fase REVIEW é a mais cara do pipeline e ninguém sabia dizer **onde** o
dinheiro ia. Medido em 2026-09-01 sobre o ledger real (`~/.sdd/autonomy-log.jsonl`, todos os
repos): **REVIEW = 27 sessões, US$ 636,66 de US$ 1.635,48 — 38,9%**, mais que o EXEC (92 sessões,
US$ 563,34) com **um terço** das sessões. Por rodada (`.sdd/logs/*/REVIEW-*.json` + `.stream.jsonl`,
6 rodadas lidas turno a turno): US$ 29–37, 100–170 turnos, 135–345 chamadas `Bash`, 11–46 execuções
da suíte, pico de contexto 263–366k tokens e **zero compactações** em qualquer fase. O corte que
importa: **tudo depois do primeiro `Edit`** — o laço de **conserto** — responde por **70–95% do
cache-read da rodada**; achar responde por 5–30%. A saída da suíte é só **1–7%** dos bytes de
`tool_result` (as sessões já fazem `tail`), então "disciplina de suíte" foi **medida e refutada**
antes de virar plano. A causa raiz é um **chapéu duplo**: `phase_task REVIEW` mandava *"review and
fix, INSIDE this session"*, então cada conserto carregava a exploração inteira da revisão em cada
turno — e a nota A da r1 era o revisor dando A ao próprio conserto.

**Contramedida:** um chapéu por agente, espelhando o laço QA⇄EXEC que o kit já tinha uma fase
antes. O `sdd-reviewer` vira **read-only sobre o código**: roda `codereview`, reproduz, refuta com
evidência, escreve `40-review-r<N>.md` com a nota **honesta** e transforma cada achado a consertar
num incremento `R<n>` do `checkpoint.md`; o `sdd-executor` conserta em TDD numa sessão de contexto
**zerado**; a rodada seguinte re-avalia de forma independente. Nada muda em `gate_*`,
`current_phase()`, `checkpoint_tally` ou no teto de rodadas — `gate_EXEC` já é agnóstico ao prefixo
do ID e o executor já pega a primeira linha `pending`. Entram **dois instrumentos e uma guarda**:
`turns` na linha do ledger (`88432ee`), `review loop US$ X (N%)` por missão no
`sdd autonomy --by-mission` (mesmo commit), e o aviso `REVIEW-EDITED-CODE` no `pipeline.log`
(`c8c8ec7`) — guarda, **não** fronteira: registra a rodada que voltou a consertar, e não a impede.

**A régua, reprodutível — os comandos e as saídas de hoje.** O instrumento do `review loop` nasceu
neste diff, então ele já lê a janela 2 inteira, retroativamente:

```
$ ./bin/sdd autonomy --all-repos --by-mission | grep 'review loop'
  sales_quote/20260830-invariante-do-frete-no-agregado   … review loop US$ 11.09 (25%) · US$ 44.43
  sales_quote/20260830-o-rascunho-fantasma-do-mount      … review loop US$ 13.49 (29%) · US$ 47.11
  sales_quote/20260830-a-tela-que-mente-o-pagamento      … review loop US$ 47.81 (57%) · US$ 84.42
  sdd_agents/20260829-o-incremento-que-andou             … review loop US$ 35.98 (39%) · US$ 91.56
  sdd_agents/20260831-a-rodada-que-andou                 … review loop US$ 66.34 (50%) · US$ 132.57
```

⚠️ **Uma correção de número, registrada antes de o resultado ser conhecido:** o `00-missao.md`
cita a janela 2 como `25 · 29 · 60` (mediana 29%, máximo **60**%), com o 60% calculado à mão sobre
um denominador de US$ 79,00. O instrumento lê **57%** para a mesma missão, porque o denominador
dele é o custo de **todas** as sessões da missão (US$ 84,42). O alvo da M1 é lido pelo instrumento,
então a linha de base honesta da janela 2 é **mediana 29%, máximo 57%** — e o alvo (mediana ≤ 25%,
máximo ≤ 50%) **não se move** por causa disso.

| Medida | Antes (`35863d9`, 2026-09-01) | Depois |
|---|---|---|
| Contrato da sessão REVIEW (`phase_task`) | `review and fix, INSIDE this session, until every criterion is Grade A` | `review, reproduce and grade honestly; every finding that must be fixed becomes an R<n> increment in the checkpoint — you do NOT fix the code` (`03187e8`) |
| `review loop` da janela 2 (mediana · máximo), pelo instrumento | **29% · 57%** (25 · 29 · 57) | **inalterado, e é o ponto:** a janela 2 é histórica e a M1 só fecha na **janela 3**, que abre no sha do merge desta missão (D19). O que a missão entrega para ela é o instrumento que lê a célula — o próprio número do "Antes" foi lido por ele, retroativamente. |
| REVIEW no ledger inteiro | 27 sessões · US$ 636,66 · **38,9%** de US$ 1.635,48 | **31 sessões · US$ 684,51 · 38,8%** de US$ 1.765,28 (medido 2026-09-02, com as 4 rodadas desta missão dentro). A parcela **não se moveu**, e a razão está nas duas linhas abaixo: o que saiu da fase REVIEW entrou na EXEC — o laço mudou de lugar antes de mudar de tamanho. |
| Turnos por sessão REVIEW (6 rodadas recentes) | 27 · 97 · 104 · 140 · 150 · 154 (mediana **122**) | **48 · 107 · 63 · 66** (r1–r4, mediana **64,5**) — alvo M2 (**≤ 60**) fecha só na r1. ⚠️ Lido de `.num_turns` em `.sdd/logs/<missão>/REVIEW-*.json`, **não** do ledger: 3 das 4 linhas trazem `turns: null` pela janela cega do runner velho, e só a r4 — que um `sdd run` novo lançou — carrega o campo (66, idêntico ao JSON). A r4 chamou esta metade de "inaferível por construção"; ela é inaferível **no ledger**, e a fonte de onde o ledger a lê estava em disco o tempo todo. |
| US$ por sessão REVIEW (as mesmas 6) | 16,90 · 29,24 · 30,91 · 35,98 · 37,10 · 37,30 (média **31,24**) | **17,92 · 16,38 · 6,71 · 6,83** (média **11,96**, −62%) — alvo M2 (**≤ 15**) fecha em **2 de 4**, e a trajetória cai monotonicamente depois da r2. É a metade da M2 que o desenho novo entregou. |
| `review loop` da missão do kit anterior (`20260831`) | **US$ 66,34 (50%)** | esta missão: **US$ 102,39 (68%)** de US$ 150,42 — alvo M2 (**≤ US$ 40**) **não fecha, e piorou**. O que move o número não é a rodada de achar: são as **10 sessões EXEC posteriores à 1ª linha REVIEW, US$ 54,55, média US$ 5,46 por incremento** — 3 a 5× o "US$ 1–2 por boot" com que a decisão 6 do grill desenhou a régua de lote. A alavanca dominante passa a ser **quantas linhas `R<n>` uma rodada escreve**. |
| Cache-read gasto **depois** do 1º `Edit` da rodada | **70–95%** | **5% · 76% · 33% · 17%** (r1–r4) — ⚠️ e o **corte mudou de significado**, então o número sozinho engana: o 1º `Edit` de cada rodada é agora o próprio relatório (r1, r3, r4) ou um harness de reprodução em `/tmp` (r2), nunca um conserto. O proxy morreu junto com a causa que ele media; quem o substitui é a linha abaixo, que mede o fato em vez de estimá-lo. |
| Arquivos de **código** tocados por uma rodada de REVIEW | por contrato, a rodada consertava — ninguém contava | **0, em 4 de 4 rodadas.** `git diff --name-only <head de abertura> <head de fechamento>` devolve só `40-review-r<N>.md` e `checkpoint.md` nas quatro; nos streams, todo `Edit`/`Write` das 4 sessões caiu no diretório da missão, mais **um** arquivo em `/tmp` (o harness da r2). É a evidência direta de que o contrato pegou, e não uma inferência do custo. |
| Campos da linha de sessão do ledger | sem `turns` | **`turns`**, lido de `LAST_PHASE_TURNS` como o `cost`; escalada e `gate_pass` não o carregam |
| Sessão REVIEW que commita fora do diretório da missão | ninguém registrava | `REVIEW-EDITED-CODE` no `pipeline.log`, em **três** portas (`cmd_run` ×2 + `cmd_retry`) |
| Asserções de `tests/run-all.sh` | 842 | **866** (+24), `suite green`, rc 0, 106,65 s de relógio |
| Catálogo de mutação | 218 | **227** (+9): `LEDGER_turns_not_written`, `AUTONOMY_review_loop_counts_every_exec`, `RUN_review_fixes_inline`, `RUN_review_scope_blind`, `RUN_review_scope_handoff_dir_verbatim`, `RUN_review_scope_quotepath_default`, `RUN_journal_write_stops_the_line`, `RUN_journal_raw_redirection_error`, `RUN_ledger_raw_redirection_error` |
| Superfície do `tests/check-lang.sh` | piso 37 contra 40 reais (3 de folga) | piso **41** sobre 41 reais, com `docs/graphify.md` dentro |

**O veredito imediato (M2), preenchido pela fase DOCS — e ele está partido ao meio.** O contrato
**pegou**: 4 rodadas, 0 arquivos de código tocados, a nota da r4 dada por quem não escreveu o
patch. A rodada de achar **ficou barata**: média US$ 11,96 contra 31,24, com r3 e r4 abaixo do teto
de US$ 15. E o laço inteiro **piorou**: US$ 102,39 (68%) contra os US$ 66,34 (50%) da missão de kit
anterior, contra um alvo de US$ 40. As duas metades não se contradizem — elas dizem onde a próxima
missão tem de mexer. O custo não estava na fase REVIEW, estava no **laço de conserto**, e movê-lo
para a EXEC o tornou visível em vez de menor: 10 sessões `R<n>`, US$ 5,46 cada, contra os US$ 1–2
por boot com que a decisão 6 do grill dimensionou a régua de lote. **A alavanca que sobra é quantas
linhas `R<n>` uma rodada escreve**, e é isso que a janela 3 tem de medir. Registrado aqui, e não só
no relatório da rodada, para que ninguém reescreva o alvo depois de saber o resultado.

**O que ISTO NÃO PROVA.** (1) Nenhum número de custo tinha mudado quando esta entrada foi escrita:
o diff é contrato, instrumento e guarda — o efeito é a **próxima** rodada de REVIEW, e a M1 só fecha
na janela 3, com 2–3 missões reais do `sales_quote` sobre o sha do merge desta missão. ⚠️ **A DOCS
mediu a M2 e o parágrafo acima é a emenda, não a substituição:** os números desta missão são de
**uma** missão de kit, no repo que constrói o kit, com um `sdd run` cujo processo carregava o
runner pré-`88432ee` — nenhum deles é a M1, e a linha de base de comparação (`20260831`) é uma
missão só. (2) A estimativa declarada no grill é
**20–35%** no laço, não 50%: missão que já fechava em A na r1 não tem laço para cortar, e por isso
a M1 mede **mediana e máximo**, não a média. (3) O desenho novo gasta **duas rodadas** no caminho
normal (r1 é B por desenho quando há o que consertar), então `rounds` entre janelas deixa de ser
comparável — régua declarada aqui, no `CONTEXT.md` (D22) e no `config/schema.md`. (4) A guarda
`REVIEW-EDITED-CODE` **avisa**, não impede; e o que ela não consegue computar é o diff contra um
HEAD anterior **já podado** do ODB — não o `commit --amend` em si, que responde certo (medido nos
dois sentidos; limite declarado no cabeçalho da função). (5) `turns` é um contador do harness, não uma
medida de contexto: ele correlaciona com o cache-read (a regressão do gemba deu corr 0,94 sobre 28
rodadas, R² 0,36 — ordem de grandeza), e não o substitui.

---

## 2026-08-31 — O ledger diz se a rodada andou, e a fase que fechou de graça para de ler `refez` (missão `20260831-a-rodada-que-andou`)

**Problema (Gemba):** a janela de medição 2 fechou e produziu a **primeira fatia da história do kit
com `guard.sufficient: true`** — `kit_sha bf001fe`, 3 missões do `sales_quote`, 23 sessões,
US$ 175,96, `escalations: {}`. Dezoito células de rótulo, **16 `ok`**. As **duas** que não eram `ok`
não descreviam fricção nenhuma: eram as duas metades do mesmo defeito, **o instrumento não sabia ler
o que aconteceu**.
**(a)** Célula `leve`, REVIEW de `20260830-a-tela-que-mente-o-pagamento`: 2 sessões,
`1 advanced · 1 churned`, **US$ 47,81** — a célula mais cara da fatia inteira, na fase que consome
**41% de todo o gasto** (US$ 72,39 de US$ 175,96). O REVIEW é laço **por desenho**
(`REVIEW_MAX_ITER=3`, rodadas derivadas do disco por `review_rounds_on_disk()`), e uma r1 que pousou
`40-review-r1.md` com achados reais sem alcançar Grade A **avançou uma rodada** — mas o único braço
de progresso que o `def outcome` conhecia era o `pending_after < pending_before` do EXEC. É, letra
por letra, o defeito que `20260829-o-incremento-que-andou` consertou uma fase antes, vivo na fase
mais cara do pipeline.
**(b)** Célula `refez`, QA de `20260830-o-rascunho-fantasma-do-mount`: 1 sessão,
`0 advanced · 1 churned`. `refez` é o sinal de fricção **mais forte** da rubrica, e ali era falso —
`escalations: {}`, **1** lançamento na missão inteira, REVIEW/DOCS/PR todos com sessão e todos `ok`
depois dela. O `gate_QA` passou mais tarde **sem gastar sessão**, e passagem que não compra sessão
não escreve linha nenhuma: a rubrica perguntava *"a última **sessão** passou no gate?"* querendo
dizer *"a **fase** fechou?"*.

**Contramedida:** três campos aditivos na linha REVIEW (`rounds_before` — foto tirada pelo
`cmd_run`/`cmd_retry` **antes** do `run_phase`, fora da guarda `[ -z "$force_phase" ]`;
`rounds_after` e `rounds_max`, publicados pelo `gate_REVIEW` assim que o arquivo da rodada é
**resolvido**, assimetria deliberada com o `pending_after` porque o `N` está no nome do arquivo e
ninguém o auto-declara). `def outcome:` ganha o braço da rodada com a **mesma guarda de não-nulo**
do EXEC (`jq` ordena `null` abaixo de todo número, então sem ela `2 > null` é verdade e a sessão
cujo gate recusou o artefato leria como o progresso mais alto do ledger). `def historic_rounds:`
recupera a rodada do `gate_why` das linhas anteriores ao esquema, por caminho **datado, declarado e
contado na tela**. E o runner passou a **gravar o fato** de que uma fase fechou de graça —
`event: "gate_pass"`, terceira forma de linha —, em vez de deixar o juiz inferi-lo da ausência.
`v` continua `1`; nada é migrado, nada é reescrito.

**A régua, reprodutível — os dois comandos e as duas saídas.** Mesmo ledger real (195 linhas), dois
binários:

```
$ git show bf001fe:bin/sdd > /tmp/sdd-base.sh
$ bash /tmp/sdd-base.sh autonomy --all-repos > antes.txt    # 134 linhas
$ ./bin/sdd     autonomy --all-repos         > depois.txt   # 135 linhas
$ diff antes.txt depois.txt
22c22
<   d89ea43  1 session(s) · 0 advanced · 1 churned · 0 idle · 100% waste · 1 mission(s) · US$ 15.11
---
>   d89ea43  1 session(s) · 1 advanced · 0 churned · 0 idle · 0% waste · 1 mission(s) · US$ 15.11
56,57c56,57
<   e9a3681  1 session(s) · 0 advanced · 1 churned · 0 idle · 100% waste · 1 mission(s) · US$ 19.91
<   353b4b1  1 session(s) · 0 advanced · 1 churned · 0 idle · 100% waste · 1 mission(s) · US$ 25.16
---
>   e9a3681  1 session(s) · 1 advanced · 0 churned · 0 idle · 0% waste · 1 mission(s) · US$ 19.91
>   353b4b1  1 session(s) · 1 advanced · 0 churned · 0 idle · 0% waste · 1 mission(s) · US$ 25.16
124c124
<   080f503  1 session(s) · 0 advanced · 1 churned · 0 idle · 100% waste · 1 mission(s) · US$ 37.10
---
>   080f503  1 session(s) · 1 advanced · 0 churned · 0 idle · 0% waste · 1 mission(s) · US$ 37.10
134c134,135
<   (53 EXEC row(s) older than the pending fields read their progress from gate_why)
---
>   (51 EXEC row(s) older than the pending fields read their progress from gate_why)
>   (19 REVIEW row(s) older than the round fields read their round from gate_why)
```

**O diff inteiro tem cinco hunks e é a medição** — as 128 linhas de tabela batem dos dois lados, o
que é o piso contra "um dos leitores quebrou".

| Medida | Antes (`bf001fe`, régua de 2026-08-29) | Depois (`d337c25`) |
|---|---|---|
| `d89ea43` (US$ 15,11) — REVIEW `40-review-r1.md`, `Test Coverage = B` | `0 advanced · 1 churned · 100% waste` | **`1 advanced · 0 churned · 0% waste`** |
| `e9a3681` (US$ 19,91) — `40-review-r1.md`, `Code Quality (Zen) = C` | `0 advanced · 1 churned · 100% waste` | **`1 advanced · 0 churned · 0% waste`** |
| `353b4b1` (US$ 25,16) — `40-review-r2.md`, `Code Quality (Zen) = C` | `0 advanced · 1 churned · 100% waste` | **`1 advanced · 0 churned · 0% waste`** |
| `080f503` (US$ 37,10) — **a r1 do REVIEW desta própria missão**, gate reprovado em Grade B | `0 advanced · 1 churned · 100% waste` | **`1 advanced · 0 churned · 0% waste`** |
| `bf001fe` — a fatia julgada da janela 2 | `23 session(s) · 21 advanced · 2 churned · 0 idle · 8% waste · 3 mission(s) · US$ 175.96` | **idêntica** — e é o esperado; ver ⚠️ abaixo |
| `churned`, somado em todo o ledger | 23 | **19** |
| `advanced`, somado em todo o ledger | 144 | **148** |
| versões a `100% waste` | **14** de 128 | **10** de 128 |
| linhas de tabela que se movem | — | **4**, e nenhuma das outras 124 |
| linhas REVIEW que leem a rodada da prosa | n/a (não existia) | **19**, impressas na tela pelo próprio comando |
| a frase do caminho datado do EXEC | `(53 EXEC row(s) …)` | `(51 EXEC row(s) …)` — ligada sobre `comparable`, fechando o item aberto do `TODO.md` (`c7c2e2e`) |
| asserções de `tests/run-all.sh` | 779 | **842** |
| `check-autonomy.sh` / `check-kaizen.sh` | 254 / 146 | **291** / **172** |
| catálogo de mutação | 195 | **218** (+23) |
| a própria missão, por missão | n/a | `7 session(s) · 6 advanced · 1 churned · 0 idle · 2 launch(es) · 0 reopened · US$ 117.96` — medida pela régua que ela conserta |

**A métrica (2), por sensor**, que é a metade que o ledger real **não** consegue provar hoje:

```
$ o=$(bash tests/check-kaizen.sh 2>&1)
$ grep -c '^  ok    a phase that closed without a session does not read refez' <<< "$o"
1
```

A QA re-mediu a mesma promessa no leitor **real** (não só na suíte), com `SDD_STATE_DIR` apontado
para um ledger de fixture carregando o laço QA-reprova → EXEC → `gate_pass`: a fase QA lê **`leve`
com a linha e `refez` sem ela**. É a promessa letra por letra — `refez` deixa de ser **afirmado** —,
e não o `ok` falso que a métrica proíbe: a sessão sobrevivente continua churn pela sua própria
conta. Trocar um rótulo falso por outro seria o mesmo defeito com o sinal invertido.

⚠️ **A métrica (1) como o plano a escreveu foi FALSIFICADA, e a linha parou para o humano decidir.**
A previsão era `bf001fe` → `22 advanced · 1 churned · 4% waste`. Medida no ponto de corte do I3, a
fatia não se moveu **um dígito** — e o I3 não falhou: a única REVIEW reprovada de `bf001fe` tem
`gate_why: "no 40-review-r<N>.md"`, ou seja **não pousou rodada nenhuma**. Recupera 0, `0 > 0` é
falso, e ela segue `churned` **por mérito**. Fazê-la ler `advanced` violaria a métrica (2) do
próprio plano. O I4 virou `blocked` no ponto de corte, o humano escolheu reescrever o alvo para a
medição real, e o `00-missao.md`/`01-plano.md` foram corrigidos em `e320d21`/`5eb6de7` **antes** de
a linha andar. Mexer no alvo *depois* de saber o resultado seria o modo de falha que a métrica (2)
existe para nomear; mexer nele com a medição na mesa e a decisão registrada é outra coisa.

**Vinte e três mutantes entram (195 → 218)**, e a passada de sabotagem é quem os justificou:
`RUN_review_rounds_photo_missing` e `LEDGER_rounds_leak_across_phases` (a foto e o vazamento dos
três campos para fora do REVIEW), quatro do braço do `outcome` — incluindo
`LEDGER_outcome_rounds_unguarded`, que é o fail-open do `null` na direção da **lisonja** —, quatro
do caminho datado, `AUTONOMY_historic_sentence_before_comparability`, três das portas do escritor
(`RUN_gate_pass_row_missing`, `_ignores_own_session`, `_off_the_derived_branch`), seis dos leitores
do evento novo e três das portas do `cmd_retry` que a r1 deixou passar. **Sete** deles nasceram de
achado de revisão e não do plano — dois na r1, cinco na r2.

⚠️ **O que ISTO NÃO PROVA.** (1) O I4 é **inerte hoje**: há `0` linhas `gate_pass` no ledger real, a
métrica (2) só existe por fixture, e os dois `bin/sdd` respondem idêntico sobre produção. É
exatamente por isso que as **duas HIGH da r2** teriam embarcado caladas — uma linha `gate_pass`
**cunhava uma versão** no eixo do juiz (`latest` numa fatia de `sessions: 0`, `gate_KAIZEN`
derivando dali o sha esperado: gate insatisfazível) e só acordaria na primeira fase que fechasse de
graça, com o eixo já errado. (2) O caminho datado depende de o `gate_REVIEW` não mudar a frase que
carrega `40-review-r<N>.md`: é **dado**, não contrato, e sai do ar quando as 19 linhas saírem da
janela — a frase na tela é o sinal de apagamento. (3) A rubrica ainda **não** conserta o `refez` da
sessão reprovada quando ela e a closure caem em `kit_sha` diferentes, que é o caso normal no repo
que constrói o kit; limite declarado no `bin/sdd` e no `docs/pipeline.md`. (4) E a régua mudou pela
**terceira vez em quatro dias** (2026-08-28, 08-29, 08-31): número desta entrada não é comparável
com número de handoff anterior sem dizer com qual `bin/sdd` foi lido — inclusive os da janela 2, cujo
aviso já está escrito no `05-verdict.md` da missão.

---

## 2026-08-29 — O ledger diz se o incremento andou, e o laço desenhado deixa de ser desperdício (missão `20260829-o-incremento-que-andou`)

**Problema (Gemba):** um dia depois de `20260828-instrumento-honesto` mergear a tri-estado
`advanced · churned · idle`, o instrumento parou de lisonjear e passou a **acusar** — nas duas
direções, errado. Uma sessão de EXEC executa **um** incremento e o `gate_EXEC` reprova com
`"N of M increment(s) still to execute"` até o último: é o laço **desenhado** do pipeline. Como
`outcome` lia o veredito do gate, cada uma dessas sessões caía em `churned`. Medido sobre o ledger
real em 2026-08-29 (151 linhas, 13 missões com EXEC): das **72** sessões EXEC, `19 advanced ·
46 churned · 7 idle`, enquanto o churn de verdade — o `N` que **não** caiu em relação à sessão EXEC
anterior da missão — eram ~5 sessões em 13 missões, e a missão de 15 sessões
`20260816-runner-sem-dividas` tinha **zero**. A tabela por versão imprimia **49 de 107 versões a
`100% waste`**; a rubrica do juiz (`gate: fail` na fase ⇒ ao menos `leve`) carimbava `leve` em toda
fase EXEC de 2+ incrementos, e `advance_rate` lia `0.10` sobre uma fase que andou dez vezes sem
tropeçar. Raiz única: **o `outcome` não tinha como saber se o incremento andou** — o fato que o
gate já calcula só saía como **prosa**, em `gate_why`.

**Contramedida:** três campos na linha EXEC (`pending_before`, `pending_after`,
`increments_total`), esquema **aditivo** com `v` ainda `1` e zero migração. O "antes" é uma
**foto**, tirada pelo `cmd_run`/`cmd_retry` antes do `run_phase` (depois da sessão a pergunta é
irrespondível — o executor já editou o checkpoint); o "depois" é um **veredito**, publicado pelo
`gate_EXEC` só após a validação, para que rótulo sem artefato (`done` sem commit) deixe o par nulo.
`checkpoint_tally()` passa a ser a **única** contagem de status do runner. `def outcome:` ganha o
braço `pending_after < pending_before` **com guarda de não-nulo** (`jq` ordena `null` abaixo de todo
número, então `null < 2` é verdade: sem a guarda, a sessão cujo gate recusou o checkpoint leria como
o progresso mais alto do ledger — fail-open na direção da lisonja). As linhas anteriores ao esquema
recuperam o mesmo fato do `gate_why` por `historic_progress`, caminho **datado, declarado e contado
na tela**, nunca migração. O juiz lê `outcome` no rótulo e no `advance_rate` — uma régua, os mesmos
dois leitores, paridade por asserção diferencial.

| | Antes (régua `gate`, 2026-08-29 em `ebe9702`) | Depois (2026-08-30, I4 em `7cc0210`) |
|---|---|---|
| `runner-sem-dividas`, por missão | `15 session(s) · 5 advanced · 10 churned · 0 idle` | **`15 session(s) · 14 advanced · 1 churned · 0 idle`** — o alvo exato da métrica; o `1` é a r1 do REVIEW, reprovada por `Test Coverage = B`, churn de verdade |
| `eixo-do-juiz`, por missão | `13 · 5 advanced · 8 churned · 0 idle` | `13 · 9 advanced · 4 churned · 0 idle` |
| `frete-cif-fob` (SQ-108), por missão | `23 · 6 advanced · 13 churned · 4 idle` | `23 · 11 advanced · 8 churned · 4 idle` |
| sessões EXEC lidas `churned`, todo o ledger | **46** de 72 (e `50` de 76 pela régua velha sobre o ledger de hoje, que cresceu 4 linhas) | **2** de 76 |
| versões a `100% waste` (`sdd autonomy --all-repos`) | **49** de 107 | **10** de 111 |
| linhas EXEC que leem o progresso da prosa | n/a (não existia) | **53**, impressas na tela pelo próprio comando |
| `frete-cif-fob` · EXEC, no juiz | `leve` (7 sessões, 5 reprovações) | **`ok`** — `advanced: 7 · churned: 0`; ver ⚠️ abaixo |
| grupos de fase com sessão não-`advanced` (⇒ `leve`) | n/a | **19 de 68** sobre o ledger global de **158 linhas**, agrupando por `[repo, mission, phase]` toda sessão que carrega `moved` — o controle continua de pé. Seis grupos EXEC, dos quais **dois são missões reais** (`cif-forma-pagamento`, `lote-facil`) e quatro são fixtures de teste que dividem o mesmo ledger global |
| asserções de `tests/run-all.sh` | 666 | **700** (692 no I5, 694 na entrada da r1 do REVIEW, +6 na rodada) |
| `tests/check-autonomy.sh` / `check-kaizen.sh` | 223 / 143 | **254** / **146** |
| catálogo de mutação | 179 | **195** (192 no I5, 193 no F1, 195 depois da r1 do REVIEW) |
| a própria missão, por missão | n/a | `4 session(s) · 4 advanced · 0 churned · 0 idle · 1 launch(es) · US$ 26.67` — a primeira medida pela régua que ela conserta |

⚠️ **A segunda metade da métrica 3 do `00-missao.md` NÃO se confirmou, e é a lição desta missão.**
O plano previa que a fase EXEC de `frete-cif-fob` continuaria `leve` por ter "1 churn real". Medida
com a definição do próprio runner (`ledger_outcome_defs` extraída por `sed`, nunca uma cópia), ela
lê `ok`: a linha que o planejador contou como churn é a de `22:30`, `7→2/7`, e o total havia crescido
de 4 para 7 porque a QA escreveu incrementos de fix — a regra "`M` mudou ⇒ compara com o `M` novo"
a lê como o incremento de fix que ela é. **A regra tem asserção e mutante; a contagem à mão do
planejamento não tinha.** O que a métrica queria provar (que a régua nova ainda acusa) continua de
pé pelos **19 de 68** grupos da linha acima — o mesmo número da tabela, e não outro: contagem de
controle citada duas vezes com dois valores é o defeito que esta missão inteira existe para não
cometer.

**Treze mutantes entram (179 → 192), cada um com o assassino nomeado**, e a passada de sabotagem é
quem os justificou: `LEDGER_progress_not_written`, `EXEC_tally_counts_done`,
`LEDGER_progress_leaks_across_phases` (os três campos vazando para fora do EXEC — `GATE_EXEC_PENDING`
sobrevive ao gate por construção), `AUTONOMY_progress_ignored`, `AUTONOMY_progress_null_blind` (o
fail-open do `null < 2`), quatro do caminho histórico (o caminho inteiro; `M` mudou; `pass` zera a
memória; a guarda `.pending_before == null`), `KAIZEN_label_reads_gate` e
`KAIZEN_advance_rate_reads_gate` (**diferenciais entre si**: um move só o rótulo, o outro só a
manchete — o que prova que são duas leituras de uma régua só), mais
`KAIZEN_label_auto_retry_blind` e `KAIZEN_label_idle_blind`. Dois re-ancorados
(`AUTONOMY_outcome_reads_moved_only`, `KAIZEN_churn_reads_ok`) e um re-escrito para **sombrear** em
vez de apagar o splice (`KAIZEN_outcome_inlined_old`, que passara a matar dez asserções por CRASH).

**Mais três depois do I5 (192 → 195), um por defeito que a suíte do próprio I5 não pegava:**
`EXEC_blocked_publishes_count` (F1 — o `gate_EXEC` publicava o par sobre um checkpoint com
incremento `blocked`, e desistir baixava `pending` igual a terminar), `RUN_retry_pending_before_null`
e `AUTONOMY_progress_outranks_moved` (r1 do REVIEW — o retry inline nascia com `pending_before:
null` e caía no caminho histórico; e a inferência do caminho histórico creditava até a sessão que
não mexeu no disco). Os três falhavam **abertos, na direção da lisonja** — a mesma família que a
missão existe para fechar, achada três vezes depois de o incremento que a fecha estar `done`.

⚠️ **O que ISTO NÃO PROVA.** A sessão que fecha o último incremento sobre uma suíte vermelha lê
`advanced` pela contagem enquanto a volta que ela compra lê `churned` — limite declarado, o gate é
o artefato da volta seguinte. O caminho histórico depende de o `gate_EXEC` nunca mudar a frase
`N of M`; é dado, não contrato, e sai do ar quando as 53 linhas saírem da janela. E a régua mudou
pela **segunda vez em dois dias**: número desta entrada não é comparável com número de handoff
anterior a 2026-08-29 sem dizer que o instrumento mudou (ADR 0001 — régua mecânica é código, datada
no histórico).

---

## 2026-08-28 — O ledger passa a dizer o que a sessão fez, não só se ela escreveu (missão `20260828-instrumento-honesto`)

**Problema (Gemba):** a pergunta do dono do kit é *"está maduro para projeto real?"*, e o
instrumento que deveria respondê-la respondia errado — **na direção que lisonjeia o kit**. `stalled`
estava definido como `moved == false`: "a sessão não escreveu nada", que não é "a fase não avançou".
Censo das 145 sessões do ledger real, antes de qualquer edição: 64 `pass/true`, **68 `fail/true`**
(escreveu algo, o gate reprovou, o runner comprou outra sessão — **invisíveis**), 13 `fail/false`
(`stalled`). Sobre `20260827-condicoes-pagamento-mesmo-cliente`, que o handoff descreve como
*"~8 resgates humanos"*: `6 session(s) · 0 stalled · ? intervention(s)` — três `run_id` distintos
na mesma missão, e `?` porque a contagem da D16 lia linhas `- intervention:` de um checkpoint que
ninguém escreveu (0, 1 e 0 notas nas três missões do piloto). O juiz lia `ok` para o EXEC de
`frete-cif-fob`: 7 sessões, 5 reprovações, cada uma commitando algo.

**Contramedida:** uma definição de "o que a sessão fez" (`ledger_outcome_defs`, jq impresso),
costurada nos dois leitores como `ledger_row_is_local` já era, com paridade provada por asserção
diferencial; `launch(es)` (= `run_id` distintos) como o número da D12, sobre **todas** as sessões
locais da missão; `reopened` pela definição "fase abaixo de outra cujo gate já passou"; a cláusula
de churn na rubrica (`leve`). Nenhum campo novo na linha, `v` continua 1, zero migração — as 145
linhas se releem com a régua nova. D16 emendada no `CONTEXT.md`; achado do `sdd close` no
`TODO.md`. Spec em `docs/superpowers/specs/2026-08-28-instrumento-honesto-design.md`.

| | Antes (régua `moved`) | Depois (régua `gate` + `moved`) |
|---|---|---|
| `condicoes-pagamento` (SQ-111), por missão | `6 session(s) · 0 stalled · ? intervention(s) · US$ 68.87` | `6 session(s) · 5 advanced · 1 churned · 0 idle · 3 launch(es) · 1 reopened · US$ 68.87` |
| `frete-cif-fob` · EXEC, no juiz | `ok` | `leve` — aplicando a rubrica à mão às 7 sessões (5 `fail`, 0 escaladas, 0 `sdd retry`, 0 `auto_retry`, 0 `moved:false`, último gate `pass` → `ok` antes, `leve` depois), como o handoff §5 já diz; a série (`sdd kaizen --series`) só expõe as duas últimas versões do kit e essa fase fica fora da janela |
| `25d4e1c` (latest), série | `moved_rate: 1, labels: {ok:5, leve:0, refez:1}` | `outcomes: {advanced:5, churned:1, idle:0}, advance_rate: 0.83`; `labels` **não** muda — o único grupo com reprovação nesta fatia já lia `refez` pela última sessão |
| `lote-facil` | `9 session(s)` | `4 launch(es) · 2 reopened` — bate com a contagem à mão de `20260828-o-gate-sabe-que-o-app-caiu-handoff.md` §9 |
| `?` na tabela por missão (`--all-repos`) | **5** missões (`grep -c '?' before-by-mission.txt`: `jornada-qa`, `placeholder`, `cif-forma-pagamento`, `frete-cif-fob`, `condicoes-pagamento`) | **0** |
| `waste` da versão mais recente do kit (`25d4e1c`) | **0%** (`idle`/`stalled` sozinho — a régua antiga) | **16%** (`churned + idle` = 1 + 0 sobre 6 sessões — a régua mudou, não a sessão) |
| asserções de `tests/run-all.sh` | **637** | **666** (663 ao fechar a execução; a revisão final acrescentou os dois fixtures de query e fragment sem path, e `efa10c9` já havia somado uma) |
| `tests/check-autonomy.sh` / `check-kaizen.sh` | **202** / **137** | **223** / **143** |
| catálogo de mutação | 166 de 166 | **179** de 179 (173 ao fechar a execução; a revisão final acrescentou um mutante por strip do parser de URL, o do braço IPv6, o do userinfo e o da guarda das notas) |
| achados abertos no `TODO.md` | 77 | 78 (o `sdd close`) |
| 145 sessões, todos os repos — tabela de versão do instrumento (`sdd autonomy --all-repos`, soma sobre as sessões **comparáveis**, 133 de 145) | `8 stalled` | `64 advanced · 61 churned · 8 idle` |

⚠️ **A linha "145 sessões" mede duas populações, e nenhuma célula acima mistura as duas.** A
tabela de versão do próprio instrumento só soma as sessões **comparáveis** — 133 das 145, excluindo
kit sujo e `sha`/`moved` nulos — e é dela que saem os `8 stalled` / `64 advanced · 61 churned ·
8 idle` acima. O censo do §2 da spec, sobre as **145** linhas do ledger real (comparáveis **e**
não comparáveis), lê `13 fail/false · 68 fail/true · 64 pass/true` — a mesma leitura que abre esta
entrada, em **Problema**. As duas contagens são medições corretas de populações diferentes; a
tabela nunca soma 145 porque ela, por desenho, não é o censo.

**Sete mutantes entram, cada um com o assassino nomeado:** `AUTONOMY_outcome_reads_moved_only` (o
histograma exato de `check-autonomy.sh` — a paridade sozinha NÃO o pega, porque os dois leitores
erram juntos), `KAIZEN_outcome_inlined_old` (a paridade — é o que prova que ela é medida e não
afirmada), `KAIZEN_churn_reads_ok`, `AUTONOMY_waste_idle_only`, `AUTONOMY_launches_counts_rows`,
`AUTONOMY_reopened_ignores_gate`, `AUTONOMY_reopened_comparable_only`.

⚠️ **O que ISTO NÃO PROVA.** `launches` subconta por construção (piso, não teto). `pass/false` é
classificado `advanced` sem fixture. A mudança da rubrica não é emenda da ADR 0001: é o caso que
ela desenhou — régua mecânica é código, datada no histórico. E o `sdd close` continua fora do
ledger — achado, não conserto.

---

## 2026-08-26 — A ADR 0005 sai do papel, e o teto de fase passa a contar sessões (`60fe724`…`ee6404e`)

**Problema (Gemba):** dois defeitos independentes, ambos medidos e nenhum deles visível de dentro.

O primeiro: a [ADR 0003](docs/adr/0003-judge-axis-evidence-from-target-repos.md) decidiu, em
2026-08-17, que a evidência de veredito vem de **repo-alvo de verdade** — no repo que CONSTRÓI o
kit toda sessão commita e a seguinte cai num `kit_sha` novo, então o eixo degenera por construção.
Ela ficou **carta morta por nove dias** porque nunca disse *como o juiz LÊ* essas linhas: o
`kaizen_series` filtrava por repo, `sdd kaizen` só roda no repo do kit, e o filtro deixava o juiz
olhando exatamente para o único repo que a 0003 declarara inservível. Medido na `main`, sobre o
ledger real: `excluded.other_repo: 38`. Na primeira missão de repo-alvo de verdade
(`20260825-frete-cif-fob`) eram **21 linhas comparáveis e US$ 144,88** que a leitura padrão do juiz
não via — e três missões planejadas sobre um sha congelado que teriam respondido `indeterminado`
para sempre. O próprio runner dizia isso na última linha da corrida, e ninguém tinha o que fazer
com o aviso.

O segundo: `attempts["$phase"]` sobe **uma vez por volta do laço**, antes do primeiro `run_phase`
daquela volta, e o retry **dentro** da volta abre uma segunda sessão sem encostar no contador. O
teto lia `attempts`, então um orçamento de N comprava até 2N sessões: o `QA_MAX_ITER * 3` = 9 da QA
era um teto de **18**. O `config/schema.md` prometia sessões (*"the phase session cap is
QA_MAX_ITER × 3"*) desde que a chave nasceu — a prosa estava certa e o código contava outra coisa.
Na `20260825-frete-cif-fob` o teto **funcionou** (9 voltas, exatamente o limite) e 3 dessas voltas
compraram retry: 12 sessões, US$ 11,27. A fase não estava descontrolada; o medidor lia a unidade
errada.

**Contramedida:** as três partes da [ADR 0005](docs/adr/0005-judge-reads-every-repo-with-visible-composition.md)
e o conserto do teto.

1. **O juiz lê todos os repos** (`28af7ea`). `LEDGER_ALL_REPOS=1` no topo do `cmd_kaizen`, uma vez,
   para o processo inteiro — `--series`, `gate_KAIZEN`, `kaizen_axis_note` e o bloco novo de
   composição leem UMA fatia. `--all-repos` continua aceito e vira **no-op** ali; no `sdd autonomy`
   ele decide tudo, porque a pergunta daquele comando é mesmo "quanto ESTE projeto custou".
2. **A série publica a composição da fatia** (`0a84833`), derivada sobre as linhas que a **guarda
   admite** — sessões E escaladas — e nunca sobre `event: session`: três dos sete repos do ledger
   real só contribuem escalada, e o primeiro rascunho da ADR, que contou sessões, respondeu "quatro
   repos" sobre sete e ficou escrito lá dentro dizendo isso de si mesmo. É o que torna a parte 1
   segura: contaminação vira coisa que se **vê**, e não coisa que o runner adivinha.
3. **O runner recusa o ledger real para checkout sob `$TMPDIR`** (`60fe724`). Cinco dos sete repos
   do ledger real são fixture e os cinco moram sob `/tmp`; os cinco vieram de corridas **manuais**
   que esqueceram `SDD_STATE_DIR`, nunca da suíte, que exporta a variável desde sempre. O mecanismo
   existia e funcionava — o que vazou, vazou por disciplina, e por isso virou instrumento.
4. **O teto conta sessões** (`ee6404e`). Passa a ler `sessions[$phase]`, o contador que o laço já
   mantinha nos DOIS sítios de sessão e que a manchete de `BLOCKED` já lia. `attempts` continua
   dono do campo `attempt` do ledger, então nenhuma linha muda de forma.

| | Antes (`606643f`) | Depois (`ee6404e`) |
|---|---|---|
| `excluded.other_repo` na leitura padrão do juiz (ledger real) | **38** | **0** |
| composição da fatia do eixo | não existia | `[{repo, missions, missions_with_session}]`, em `latest` e em `previous`, impressa também no terminal |
| repo com só escalada numa versão do kit | invisível em qualquer contagem por sessão | aparece na composição, com `missions_with_session: 0` |
| `sdd run` de checkout sob `/tmp` sem `SDD_STATE_DIR` | escreve no `~/.sdd` real, calado | `die`, rc 1, nenhuma linha escrita |
| `sdd run` de checkout **fora** dos dois raízes temporárias | escreve | escreve — inalterado, e é o controle que separa "recusa fixture" de "recusa" |
| teto da fase EXEC no fixture do sensor (orçamento 4) | **8** sessões | **4** sessões, mesma escalada `budget-exhausted` |
| teto de sessões da QA com `QA_MAX_ITER=3` | até **18** | **9** (limite superior 10: o teto é testado uma vez por volta) |
| asserções de `tests/run-all.sh` | 592 | **606** |
| `tests/check-autonomy.sh` | 189 `ok` | **197** |
| `tests/check-kaizen.sh` | 131 `ok` | **137** |
| catálogo de mutação | 154 de 154 | **158** de 158 |
| relógio da suíte | 48,5 s | 51,1 s |
| achados abertos no `TODO.md` | 74 | 74 |

**Cinco mutantes entram e um sai.** Entram `LEDGER_tmp_repo_allowed`,
`KAIZEN_composition_session_unit`, `KAIZEN_composition_unprinted`,
`KAIZEN_series_default_per_repo` e `RUN_qa_ceiling_counts_laps`. Sai
`KAIZEN_prompt_series_unflagged`, e a razão é a régua desta casa e não conveniência: ele ancorava na
maquinaria `ledger_flags`, que propagava a flag da invocação para a linha de comando escrita no
prompt do agente. Com **uma** leitura, o gate e o prompt não conseguem cair em séries diferentes —
o defeito que ele reproduzia é inalcançável por construção, e re-ancorado ele **sobreviveria**
medindo nada. Quem ocupa o lugar é o `KAIZEN_series_default_per_repo`, pego por cinco asserções em
dois sensores.

**Duas seções de sensor afirmavam a decisão ANTIGA e foram reescritas, não apagadas.** Uma seção
removida é uma propriedade que ninguém mede: a `== series: the ledger is global, the readers are
not ==` do `check-kaizen.sh` passou a cobrar que o juiz responda **a mesma série byte a byte** de
qualquer um dos dois repos **e** que o `sdd autonomy` sobre o mesmo arquivo continue filtrando —
dois comandos, duas respostas, um ledger, comparados um com o outro. O par `all-repos` do
`check-autonomy.sh` passou a cobrar que a flag **não mova nada** na série do juiz, com o controle de
que ela ainda move a tabela do humano.

⚠️ **O que ISTO NÃO PROVA.** O conserto do teto nunca correu contra missão de verdade — a prova é a
próxima missão de repo-alvo. E a composição só ganha valor quando a fatia tiver mais de um repo:
hoje, no ledger real, `latest` é uma missão de um repo só, que é exatamente o eixo degenerado que a
ADR 0003 descreve. O número que motivou a parte 1 (US$ 400 de evidência que o juiz não contava)
volta a ser mensurável na reabertura da janela, não aqui.

---

## 2026-08-26 — A fase QA para de girar em bug que ninguém tinha permissão de fechar (missão `20260826-o-laco-da-qa`)

**Problema (Gemba):** a primeira missão de repo-alvo de verdade (`20260825-frete-cif-fob`, no
`sales_quote`) custou US$ 144,88 em 23 sessões, e a **fase QA sozinha** levou US$ 73,32 em 12
sessões — mais que EXEC + REVIEW + DOCS + PR + TICKET somados (US$ 71,56 em 11). **Sete daquelas
doze estavam num laço que nenhuma delas podia vencer**, e as duas engrenagens eram contrato, não
código.

A primeira: a Âncora 3 do `gate_QA` exigia zero `Status: open` no registry, e a linha `Status:` é
das skills `qa-report`/`qa-execution`. O `sdd-executor` não sabe que o registry existe
(`grep -c 'qa/bugs\|Status:' agents/sdd-executor.md` → **1**, e é sobre o `checkpoint.md`); o
`sdd-qa` é proibido por regra não-negociável. Para bug **sanável** o ciclo fecha pelo `F<n>`; para
bug que espera **decisão de produto** não havia caminho nenhum — e a âncora barrava por ele do
mesmo jeito, enquanto o `§ 5` do `agents/sdd-qa.md` prometia por escrito que ele *"does not block
the pipeline"*. A promessa era falsa e o gate era a prova.

A segunda: "moveu o disco" era lido como progresso. Só **duas** sessões seguidas sem mexer no disco
disparavam `BLOCKED … no-progress`. Numa fase insatisfazível, todo achado honesto virava commit e
**todo commit comprava a volta seguinte** — as instruções *"não commite"* das iterações 3, 4 e 6
foram todas desobedecidas, **com razão**, porque cada uma achou algo real.

**Contramedida:** o campo `- **Closable by:** <agent | human>` no arquivo de bug, que a âncora
passa a ler, mais a escalada imediata do handoff que declara `status: blocked` — token que já
significava exatamente isso desde sempre (`bin/sdd:1602`), e que só faltava ser obedecido na
primeira sessão em vez de na segunda. **Nenhum agente ganhou permissão de escrever `Status:`**: o
gênero é a única linha do arquivo que é do agente, e é justamente porque o `Status:` continua sendo
das skills que o gênero precisou existir.

| | Antes (`main`, `6e82acb`) | Depois (`4ec3850`) |
|---|---|---|
| bug `open` que espera decisão de produto | barra o `gate_QA` **para sempre** — ninguém no pipeline pode fechá-lo | passa marcado `Closable by: human`; segue `open`, no registry e no PR |
| bug `open` sanável por agente | barra | barra — inalterado, e é o ponto: para ele o ciclo `F<n>` fecha |
| bug `open` **sem** o campo | barra | barra — fail-safe deliberado, para o registry legado inteiro |
| sessões que um handoff `status: blocked` custa até escalar | **2** | **1** |
| `sdd run --max-phases 1` sobre handoff `blocked` | rc **0**, sem linha de ledger e sem `pipeline.log` | rc **3**, `kind: handoff-blocked` no ledger + `BLOCKED` no journal |
| valores do enum `kind` do ledger | 4 | **5** |
| asserções de `tests/run-all.sh` | 577 | **592** |
| `tests/check-gates.sh` | 129 `ok` | **139** |
| `tests/check-autonomy.sh` | 184 `ok` | **189** |
| catálogo de mutação | 148 de 148 | **154** de 154 |
| achados abertos no `TODO.md` | 72 | **74** |

⚠️ **O antes/depois que MOTIVOU a missão não está nesta tabela, e não pode estar.** O número que
importa — quanto custa a fase QA de uma missão de repo-alvo — só reaparece na próxima missão de
repo-alvo; a missão inteira rodou no kit, cujo registry está limpo (6 arquivos, 5 `verified`, 1
`fixed`, **0 `open`**), então o regime consertado nem sequer é reproduzível fora de fixture. O que a
tabela mede é a **condição** que produzia o laço, uma linha por regime, e é o que dá para medir hoje
sem inventar número.

**Três defeitos que a própria missão criou e as suas fases pegaram**, o que é a razão de esta
entrada existir e não só a contramedida:

- **A QA achou dois no que a EXEC tinha acabado de escrever.** O gênero casava por **prefixo**
  (`humano` — a grafia pt-BR, num repo que declara `OUTPUT_LANG=pt-BR` — lia como `human` e deixava
  de barrar) e casava em **qualquer linha** do arquivo (um bug cujo campo dizia `agent` parava de
  barrar no instante em que o corpo CITAVA a linha humana — e o `§ 5.1` imprime essa linha exata
  para o agente copiar, então o primeiro alvo provável era um bug arquivado SOBRE o campo). Os dois
  respondiam `registry clean`.
- **A QA achou o terceiro no conserto da segunda engrenagem**: com uma porta só, o marcador
  sobrevivia à **volta** em vez de ao gate, e a escalada saía `{phase: EXEC, kind: handoff-blocked}`
  sobre um `20-handoff-exec.md` que dizia `done` — alcançado pelo pipeline obedecendo as próprias
  instruções, porque o `§ 4` manda a QA responder bug sanável com uma linha `F<n> pending`, e linha
  pendente é exatamente o que manda a volta seguinte para a EXEC.
- **A REVIEW achou o quarto no teto**: a porta nova estava ABAIXO do `--max-phases`, então
  `sdd run --max-phases 1` sobre um handoff `blocked` pagava a sessão e devolvia **0**, calado. As
  duas Jidokas irmãs sempre estiveram acima do teto; esta nasceu abaixo, e o resultado era o laço
  que a missão existe para apagar, vestindo um rc verde.

**A lição de processo, e ela é a régua e não a anedota:** *verificável por comando* é metade do
princípio 1. A outra metade é **quem, dentro do pipeline, pode escrever o artefato que o gate
exige** — se a resposta é "ninguém", o gate não para a linha, faz ela girar. Está escrita no
`CLAUDE.md`, com o verbete "Gate insatisfazível" no `CONTEXT.md` e a decisão (com as duas
alternativas recusadas, uma delas por dado: dos quatro `wont-fix` que desbloquearam a missão 1,
**dois eram P1**) no [ADR 0006](docs/adr/0006-qa-anchor-reads-genre-blocked-handoff-stops-the-line.md).

⚠️ **Correção de um número que dois handoffs desta missão registraram errado:** o `40-review-r1.md`
dá 581 asserções *"quando a missão começou"*. 581 é a medição da QA, tirada **depois** do I1–I4. A
base real é **577**, medida nesta fase num worktree de `main` (`git worktree add`, `./tests/run-all.sh`
→ rc 0). Os 592 de hoje são +15 sobre a base, não +11.

---

## 2026-08-25 — O fecho, a guarda do kit e a régua da própria revisão (missão `20260825-a-regua-vale-para-o-kit`)

**Problema (Gemba):** o piloto M2 devolveu três defeitos que nenhum instrumento tinha visto.
`sdd close` imprimiu `ok SQ-108 closed` sobre uma issue em "Em andamento" — lia o `rc` da sessão, e
esse `rc` é COMPARTILHADO entre a sessão que fecha e a que apenas **pede confirmação**. O stub
`- intervention:` do `templates/checkpoint.md` casava o contador do `sdd autonomy`, então toda
missão nascia devendo uma intervenção fantasma. E uma sessão de EXEC cujo alvo era outro repo
commitou um achado de kit direto na `main` daqui (`2d28d13`), deixando a suíte vermelha fora de
qualquer revisão.

**Contramedida:** um sensor por defeito, e o `sdd close` deixou de ser "consertado" para ser
reprojetado — a pergunta que verifica virou o **pré-cheque**, antes da sessão. Verdito inalcançável
não é motivo para gastar orçamento primeiro e só então admitir que nunca se poderia ter checado.

**A parte que a revisão pagou, e é a razão desta entrada:** a primeira rodada deste trabalho
declarou dois "consertos" que não eram. O `--dry-run` foi **deliberadamente** desarmado do
`kit_guard_check` com o argumento de que *"nenhuma sabotagem de uma guarda de DRY_RUN poderia fazer
um probe ficar vermelho"* — e o probe existe, tem quatro linhas, e fica vermelho. E o pré-cheque do
`sdd close` verificava `command -v`, que não enxerga auth expirada — que é exatamente o mundo cujo
fixture a mesma missão tinha capturado.

| | Antes da revisão | Depois |
|---|---|---|
| Avisos de ledger numa projeção (kit como cópia simples) | 1 — sobre linhas que a projeção nunca escreve | 0, e o par diferencial exige 1 na corrida real |
| Sessão paga gasta com auth expirada | 1 por invocação | 0 — recusa antes, e diz o comando para conferir à mão |
| Sessão paga gasta sobre issue já `Done` | 1 | 0 — uma chamada de acli e o veredito |
| Portas que abrem sessão e ficam de fora da guarda do kit | 1 (`sdd close`) | 0 — quatro portas, quatro probes |
| Regimes `close:` | 6 | 10, e um deles fixa o pré-cheque ABAIXO do gate do JIRA |
| Regime de controle da guarda sem piso anti-vacuidade | 1 (verde com a corrida apagada) | 0 |
| Mutantes da família close/kit-guard | 3 | 8 |

**Como as duas frestas apareceram:** sabotagem, e não leitura. Levantar o pré-cheque para cima do
gate do `JIRA_ENABLED` deixava a suíte inteira verde enquanto `sdd close` passava a morrer com
`rc 1` em todo repo sem JIRA e sem acli. Apagar a construção do mundo de controle da guarda **e a
corrida inteira** deixava a asserção "a sessão que não mexe no kit não é acusada de nada" dizendo
`ok`. As duas hoje ficam vermelhas.

**Contramedida de processo:** a régua que o kit aplica ao repo-alvo passou a valer para o kit —
comentário que afirma que uma regra é indispensável, ou que nenhuma sabotagem a alcança, vale
exatamente o que vale o probe ao lado dele. Dívida declarada continua sendo limite: a quarta
fixture de terceiro (`tests/fixtures/acli-*.json`) não tem sensor de drift, e isso está escrito no
cabeçalho do `health_provenance` em vez de calado.

**Efeito colateral honesto, não escondido:** `cd49351` corrige a intervenção fantasma para as
missões NOVAS. As antigas continuam com o stub no checkpoint, então o `sdd autonomy --by-mission`
tem um degrau de −1 entre antes e depois — comparável dentro de cada lado, não entre eles. Não
alcança o veredito automático: `kaizen_series` não lê intervenções, só `cmd_autonomy` as imprime.

---

## 2026-08-24 — O log que o runner manda ler é o log que ele apaga

**Problema (Gemba):** o nome do arquivo de log carregava tempo com resolução de segundo e mais
nada, então a segunda sessão de uma fase caía no caminho da primeira. Retentar é justamente o que
põe duas sessões no mesmo segundo — o runner retenta sozinho quando a sessão não moveu o disco —,
e a fase que mais custa é a que mais retenta. O journal registrava as duas sessões, com dois ids,
apontando para UM arquivo: é assim que a perda é provável em vez de suspeita
(`BUG-20260821-session-log-overwritten-in-the-same-second`, Data-Loss/P0).

A família tinha **três** sítios e não um. O `run_check_cmd` — dono do log que o `GATE_WHY` manda o
operador ler — era pior: carregava a hora **sem data**, então dois dias no mesmo horário colidiam
também. Consertar um sítio não fecharia a classe.

**Contramedida:** o nome passa a nomear a INVOCAÇÃO. Em `run_phase`, `${sid:0:8}` — e `$sid`, nunca
`${resume_sid:-$sid}`: duas retentativas de uma mesma sessão retomada compartilham `resume_sid` e
voltariam a colidir. Em `run_check_cmd`, `mktemp` e não um contador, porque TODO leitor pega a fase
como `"$(current_phase)"` e substituição de comando é subshell: o incremento morre com o fork e o
pai reusa o número. O sensor CONGELA o relógio para exatamente os dois formatos de que um nome de
log é feito, com piso provando que o veneno está armado — a colisão passa a ser o regime em que a
asserção roda toda vez, em vez de uma corrida que ela normalmente perde.

| | Antes (`ba1653c`) | Depois (`7395c78`) |
|---|---|---|
| duas sessões de uma fase no mesmo segundo | **1** transcript em disco, 2 linhas de journal apontando para ele | **2** transcripts, cada linha apontando para o seu |
| execuções do `TEST_CMD` num `sdd run` × arquivos de log | 4 × **1** | 4 × **4** |
| bugs `open` em `docs/qa/bugs/` | 1 de 6 (trancava o `gate_QA` deste repo) | **0** de 6 |
| catálogo de mutação | 129 de 129 | **138** de 138 |
| achados abertos no `TODO.md` | 75 | **74** (D15 tirou 2, o memo do `run_check_cmd` acrescentou 1) |

⚠️ **O `sdd health` cobrou o preço que ele existe para cobrar, na mesma missão.** A primeira
passada respondeu `score: 136 caught, 0 known gap(s), of 138` — e os dois faltantes **não** eram
sobreviventes: eram `did not apply`. O I6 partiu o parágrafo de exclusão do `sdd autonomy` em duas
metades e o array deixou de terminar em colchete, apodrecendo a âncora de
`mut_AUTONOMY_exclusions_split` e `_glued`. Duas mutações que não sabotavam nada, com cara de
cobertura. É a mesma classe do `103 caught of 104` que ficou dias na `main` entre os PRs #12 e #13,
e desta vez foi pega antes do PR — que é exatamente o que o carimbo de `c962e2e` comprou.

---

## 2026-08-19 — Os quatro instrumentos que certificam o fecho de uma missão param de afirmar o que não mediram

**Problema (Gemba):** quatro instrumentos decidem se uma missão do kit fechou, e **três deles
falharam abertos** quando a sessão de planejamento os sondou um por um contra a `main` em
`7957a85` — afirmaram ter medido o que não mediram. Nenhum é hipótese; os três foram reproduzidos
no terminal, e o quarto tem instância na história do repo:

- `sdd health` exigia `0 known gap` e **nunca** comparava `caught` com `of`, então
  `score: 103 caught, 0 known gap(s), of 104` — um catálogo com sobrevivente vivo — imprimia `ok`,
  na linha que o operador lê no comando que virou o dono único do catálogo;
- `gate_REVIEW` lia a coluna `Grade` e nunca a `Rationale`: `A` em toda linha com `PREENCHER` em
  toda justificativa comprava o selo. Instância viva no próprio repo —
  `docs/handoffs/20260818-lote-facil/40-review-r1.md:8` registra, no campo `gate:`, que a r1
  deixou `PREENCHER` nas sete;
- `tests/run-all.sh --list` imprimia uma linha que não é passo e saía 0 tendo rodado nada: um
  `TEST_CMD` com `--list` faria **todo gate do runner** passar na hora, com log plausível;
- e **nada automático rodava o catálogo** desde que ele virou opt-in. A conta chegou entre os PRs
  #12 e #13: `f6ecf73` apodreceu a âncora de `mut_HEALTH_grade_table_blind`, os gates rodaram a
  suíte rápida, responderam verde, e a `main` carregou `103 caught of 104` por dias — até alguém
  digitar o comando.

Os quatro são o mesmo mecanismo, e é o que este repo mais paga: **rótulo aceito no lugar de
artefato**, dentro dos próprios instrumentos que existem para recusar rótulo.

**Contramedida:** três apertos locais e um desenho. O `sdd health` compara os dois números do mesmo
`score:` e ganha piso de tamanho (catálogo esvaziado não certifica nada); o `--list` imprime só
passos e um `TEST_CMD` que o carregue é recusado; o `awk` do `gate_REVIEW` passa a ler `f[4]` e a
recusar placeholder — na tabela e no campo `gate:` do frontmatter. O quarto troca rótulo por
artefato: `sdd health` **carimba** o conteúdo que mediu, `gate_PR` **exige** o carimbo. O gate não
roda o catálogo — foi isso que `4c86712` desfez —, ele pede o recibo. Desenho e alternativas
descartadas em [`docs/adr/0004`](docs/adr/0004-mutation-catalogue-owner-stamp-not-ci.md).

| | Antes (`7957a85`) | Depois (`3407fe3`) |
|---|---|---|
| `sdd health` sobre `score: 103 caught, 0 known gap(s), of 104` | `ok` | `health_bad`, nomeando os dois números |
| `sdd health` sobre `score: 0 caught, 0 known gap(s), of 0` | `ok` — **e gravava carimbo** | `health_bad`, pesando o `of N` contra as definições `mut_*()` em disco |
| `gate_REVIEW` sobre `A` em toda linha + `PREENCHER` em toda `Rationale` | **passa** | recusa, nomeando o critério ofensor |
| `tests/run-all.sh --list` com um `PATH` sem `shellcheck` | 1 linha da saída não é passo | toda linha é passo (o aviso foi para a stderr) |
| `TEST_CMD="tests/run-all.sh --list"` | aceito | recusado pelo `sdd health` |
| quem cobra o catálogo de mutação | ninguém automático | `gate_PR`, pelo carimbo, como último requisito |
| catálogo | **104** mutantes | **118**, `score: 118 caught, 0 known gap(s), of 118` |
| gates com mutação no catálogo | 8 de 8 | 8 de 8 (mantido; 14 mutantes novos) |
| `TEST_CMD` | 1m24s | **1m41s** (+20%), 487 asserções `ok`, rc 0 |
| catraca `todo-findings` | 72 | **89** |
| achados fechados com `RESOLVIDO por <hash>` | — | **4** (`7a6653b`, `2f71646`, `9fa5b0b`, `c962e2e`) |

**O que a missão descobriu sobre si mesma, e é o número que mais vale:** a fase QA andou as
jornadas que os quatro incrementos criaram e achou **três defeitos dentro do próprio diff**, todos
da classe que a missão existe para acabar — um piso que fazia o `sdd health` carimbar sobre um
catálogo vazio (`score: 0 caught … of 0` respondia `ok`), um carimbo escrito numa árvore e cobrado
noutra (`gate_PR` insatisfazível **para sempre** em worktree), e um selo de rodada que uma tecla
vencia (`TODO:` com dois-pontos não era `TODO`). A r1 do REVIEW achou mais sete, **um deles criado
pela própria rodada**. Sete incrementos, não quatro. O laço QA⇄EXEC pagou por si.

⚠️ **O relógio subiu 20% e nenhuma asserção foi cortada.** A tabela de riscos do plano previa
converter em achado um `TEST_CMD` acima de ~60 s; o limiar já estava vencido **antes** da missão
começar, então media a coisa errada e foi registrado como tal em vez de virar corte. Quase todo o
delta está em invocações reais de `sdd health` e `sdd phase` dentro dos fixtures — asserção
diferencial que anda o CLI de verdade custa relógio, e é exatamente por isso que ela mede.

**Custo:** 9 sessões pagas até o fim da REVIEW, **US$ 113,57**
(`jq` sobre `.sdd/logs/20260819-fecho-que-nao-mente/*.json`). A rodada completa do catálogo levou
**20 min** para 118 mutantes nesta máquina, contra 30 min para 110 medidos na fase QA — cresceu o
catálogo e caiu o relógio, e a diferença é contenção de CPU, não melhoria. Nenhum dos dois números
serve como estimativa de runner de CI, que segue sendo decisão do humano.

---

## 2026-08-19 — A mutação sai do `TEST_CMD`, e a fase REVIEW volta a caber numa sessão

**Problema (Gemba):** a entrada abaixo mede a suíte em **17 a 21 minutos** e chama a decisão sobre
o alvo "<30 s" da D7 de pendência do humano. Ela deixou de ser cosmética no mesmo dia: **três
sessões de REVIEW seguidas morreram encerrando o turno com as palavras *"waiting for the suite"***.
Numa sessão headless `claude -p`, terminar o turno **é** terminar a sessão — o agente dispara a
suíte, a ferramenta devolve "rodando em background", ele diz "aguardando", e não há quem o acorde.
As três tinham feito o trabalho analítico e morreram antes de commitar: **US$ 104 de revisão que
não compraram revisão**. Observado num gate real: `tests/run-all.sh` segurando a árvore por
**10m39s** depois de a fase que o pediu já ter terminado. A causa é estrutural e está no código —
`tests/check-mutation.sh:1401` verifica **cada** mutante rodando a suíte inteira numa sandbox.

**Contramedida:** o catálogo passa a ser **opt-in** (`tests/run-all.sh --with-mutation`) e ganha um
dono único: o `sdd health`, que é o comando escrito para perguntar se o kit ainda mede o que diz
medir. **Nada foi afrouxado** — as 102 asserções continuam todas, e todas continuam sendo cobradas.
Muda **quem** cobra e **quando**. O precedente já estava escrito no `CLAUDE.md`, com o mesmo
argumento, para a catraca do backlog.

| | Antes | Depois |
|---|---|---|
| `TEST_CMD` — o que todo gate roda | a suíte completa | **44,3 s**, `suite green`, rc 0 |
| suíte completa, agora só no `sdd health` | — | **298 s** (4m58), rc 0 |
| quem cobra o catálogo | todo gate, toda fase, toda missão | `sdd health`, uma vez |
| catálogo | `100 caught of 101` — **VERMELHO** | `102 caught, 0 known gap(s), of 102` — **verde** |
| asserções `surface:` | 0 | **2**, com 3 probes adversariais e 1 mutação |

⚠️ **O relógio, com as condições ao lado — e elas não batem.** A entrada abaixo mediu a mesma suíte
completa em **1051,60 s e 1268,31 s**; as três medições desta seção deram **298–306 s**. É 3,4×, e
a diferença é a máquina: aquelas foram tiradas com sessões do pipeline rodando, estas com a máquina
parada. Nenhum dos dois números está errado e nenhum foi apagado — a nota abaixo já avisava que
esse par oscila ~2× sob carga, e este é o terceiro ponto confirmando que **o número da suíte não é
uma constante, é uma função da carga**. O que muda de verdade não é o relógio da suíte cheia: é que
o **caminho crítico** (todo gate de toda fase) deixou de contê-la.

**O vermelho da entrada abaixo está fechado, e o conserto foi a lição 3 dela.** O
`mut_LEDGER_repo_root_cdpath_leak` sabotava só o caminho rápido, e o fallback pré-2.31 — que
carrega o próprio `CDPATH=''` — reparava a sabotagem. Agora ele sabota **as duas grafias**, porque
a propriedade defendida ("nenhum `cd` desta função lê `CDPATH`") tem dois sítios. Provado nos dois
sentidos em sandbox fiel: controle rc 0, mutante rc 1 matando **as duas** asserções `cdpath:`.

**A lacuna que este movimento abre, dita em voz alta:** este repo não tem `.github/workflows/`, então
o catálogo passa a rodar **só quando alguém digita `sdd health`**. Não é hipótese — aconteceu dentro
desta própria sessão: a suíte rápida respondeu `suite green` rc 0 enquanto o catálogo estava
vermelho, e só o `sdd health` viu. Está no `TODO.md` com a direção (CI, ou `gate_PR` chamando
`sdd health` uma vez por missão).

**A lição, escrita para não renascer:** **um instrumento que não cabe na paciência de quem o roda
deixa de ser instrumento.** O alvo "<30 s" da D7 parecia higiene e era um requisito de
funcionamento: passado certo limite, a suíte não fica "lenta" — ela torna uma fase inteira
**insatisfazível**, e o modo de falha não se parece com lentidão, se parece com um agente
desistindo. O sintoma custou US$ 104 e três sessões antes de alguém perguntar quanto tempo a suíte
levava. Instrumento tem orçamento de tempo como tem orçamento de dinheiro, e ele se mede.

---

## 2026-08-19 — O `sdd health` para de morrer calado, duas classes somem do repo, e o lote barato prova que barato não é

**Problema (Gemba):** o comando que existe para responder *"o kit ainda mede o que diz medir?"*
**morria na atribuição** e não dizia nada. `cmd_health` capturava saída com `out="$(cmd)"` sob
`set -euo pipefail`, então qualquer `cmd` com rc≠0 matava o script uma linha antes do `health_bad`
que existia para relatar — e para `grep`/`find`/pipeline com `pipefail`, "rc≠0" é só "não achou
nada". Quatro sondas com o runner real (kit copiado, controle verde antes de cada sabotagem)
mostraram o pior caso: **com a suíte vermelha, `sdd health` imprimia uma linha de cabeçalho e saía
rc 1**, e os quatro checks seguintes nunca rodavam. A suíte vermelha é exatamente o caso que ele
existe para relatar. Junto vinham 17 outros achados do backlog barato, agrupados **por mecanismo**.

**Contramedida:** cinco incrementos, cada um varrendo uma família inteira com a asserção morando
num sensor que já existia — e a regra transversal de que asserção nova entra **com mutação**.

| | Antes (`9207b4d` = `main`) | Depois (HEAD `chore/lote-facil`) |
|---|---|---|
| `sdd health` com a suíte vermelha | **uma linha, rc 1**; checks 2–5 nunca rodam | diz `suite red` **e segue** — os 4 modos de falha ditos em voz alta |
| Capturas desguardadas na região do `sdd health` | 5 conhecidas — e 11 que ninguém tinha visto | **0 de 16 censuradas**, com a regra `guard:` enumerando a região inteira |
| `cd` relativo sem `CDPATH=''` | consertado em 1 função; **19 sítios vivos** no repo | **0**, com scanner durável (RULE 2 do `check-pipefail.sh`) |
| `ledger_repo_root` | 2 `cd` + `pwd -P` + guarda de `CDPATH` | caminho rápido sem `cd` (`--path-format=absolute`), grafia antiga como fallback pré-2.31 |
| Artefato com gate e **sem** template | 1 — o `40-review-r<N>.md` | **0** — `templates/review.md`, 23 asserções derivadas do próprio `gate_REVIEW` |
| Asserções `abort:` / `cdpath:` / `output:` / `covered:` / `rule:` / `guard:` | 0 / 2 / 6 / 0 / 0 / 0 | **4 / 4 / 9 / 5 / 5 / 1** |
| Catálogo de mutação | `score: 81 caught, 0 known gap(s), of 81` — **verde** | `score: 100 caught, 0 known gap(s), of 101` — **VERMELHA** (abaixo) |
| Achados abertos no `TODO.md` | 56 | **74** — 18 fechados, 36 nascidos, catraca movida em todo commit |
| `sdd preflight` em git < 2.31 | não olhava | `warn` com o remédio certo; o kit responde correto pelo fallback |
| `tests/run-all.sh` — mesma máquina, em sequência, nada mais rodando | **1268,31 s** (21m08s) | **1051,60 s** (17m32s) — mais rápido com 20 mutantes A MAIS |

⚠️ **O relógio: um par não é tendência, e o que vale é o absoluto.** O `CONTEXT.md` já registra que
esse mesmo par oscilou ~2× entre passadas dos MESMOS commits sob carga, então "ficou 17% mais
rápido" não é conclusão que este número sustente. O que ele sustenta é a ordem de grandeza, e ela
é sólida nos dois lados: a suíte leva **17 a 21 minutos**, ou seja **~35×** o alvo "<30 s" da D7 —
não os 4,9× que o `CONTEXT.md` dizia nem os "~3m30s" que o `01-plano.md` desta missão registrou
como contexto verificado, que estavam **6× errados**. Como todo gate roda a suíte, `sdd phase` e
`sdd why` bloqueiam por ~20 minutos. A decisão de subir o alvo ou aposentá-lo continua do humano.

**O número que reprova, e ele fica aqui porque medir só o que deu certo é o oposto de kaizen:**
a suíte está **vermelha no HEAD**. `mut_LEDGER_repo_root_cdpath_leak` sobrevive — ele sabota
apenas o **caminho rápido**, e o fallback que o conserto da r2 (`75c9d2a`) acrescentou **repara a
sabotagem**: a guarda de forma esvazia o valor envenenado e o fallback resolve a identidade certa
com `CDPATH=''`. Reproduzido em sandbox com o `sed` provado antes de qualquer conclusão: sã e
mutante dão saída **byte a byte idêntica** no `check-autonomy.sh`, rc 0 nas duas. A asserção virou
decoração — o modo de falha que o catálogo existe para pegar, e ele pegou. **Três medições
independentes**, não uma: duas suítes completas (rc 1, `100 of 101`, sempre o MESMO sobrevivente) e
o par diferencial em sandbox. Registrado no `TODO.md` com a reprodução; a linha para aqui.

> **FECHADO** pela entrada de cima, no mesmo dia e na mesma branch: o mutante passou a sabotar as
> duas grafias e o catálogo voltou a `102 caught, 0 known gap(s), of 102`, rc 0. O parágrafo acima
> fica como está — ele é o registro de que o instrumento pegou a si mesmo, e apagá-lo trocaria a
> prova pelo resultado.

**Custo:** **US$ 176,48** em 11 sessões de fase (5 EXEC + 1 re-entrada + 1 QA + 4 REVIEW), contra
US$ 48–88 das seis missões anteriores do kit sobre si mesmo. **Duas a três vezes mais caro**, e o
motivo é medido: 4 sessões de REVIEW a ~US$ 34 cada, porque o diff que a revisão tinha de ler era
de 28 arquivos e +3.566 linhas.

**As três lições, escritas para não renascerem:**

1. **Probe por sítio prova os sítios que têm probe.** O I1 fechou cinco capturas uma a uma e
   declarou a família varrida; a r2 achou **onze** ainda vivas no mesmo comando, três reproduzidas
   ponta a ponta. A saída não foi um sexto probe — foi **enumerar a região**, que é o que torna a
   classe irreinstaurável: quem escrever uma captura pelada ali reprova na linha que escreveu.
   Vale igual para o `cd` relativo: o item do backlog contava 14 sítios e havia 19.
2. **A re-derivação acha MAIS trabalho, não menos, e o plano tem de contar com isso.** As 18
   âncoras foram re-derivadas no planejamento (8 estavam podres, a pior por ~615 linhas) e mesmo
   assim **cada incremento achou sítio extra**: I1 fechou 5 e não 4, I2 fechou 19 e não 14, I3
   precisou de 5 mutações e não 3, I4 de 7 e não 5. Alvo de backlog escrito como número absoluto
   (56 → 38) é frágil por construção: o lote fechou seus 18 exatamente como prometido e o arquivo
   terminou em 74, porque os instrumentos da própria missão acharam 36 coisas novas — 29 delas numa
   rodada de revisão só. O que o plano previu certo foi o **risco**; o que ele escreveu errado foi
   a **métrica**.
3. **Conserto que restaura um caminho antigo tem de restaurar a mutação junto.** A r2 estava certa
   em trazer a grafia velha de volta como fallback — devolver vazio era um segundo defeito com a
   roupa do primeiro, e matava o ledger em git 2.25/2.30. O que faltou foi perguntar **o que o
   caminho novo tornou inobservável**: com o fallback consertando a sabotagem, o mutante que
   guardava a classe deixou de medir. Caminho de código que só roda num ambiente que a máquina de
   teste não tem precisa da mutação sabotando **as duas grafias**, ou de duas entradas.

---

## 2026-08-18 — O Lote 0 do backlog barato: dez itens saem, e três deles por decisão, não por código

**Problema (Gemba):** a triagem de 2026-08-17 (`docs/handoffs/lote-facil-20260817.md`) separou dos
66 achados abertos os que satisfazem quatro critérios ao mesmo tempo — defeito já **localizado e
reproduzido**, direção mecânica, sensor já existente onde a asserção vai morar, e nenhuma decisão
humana pendente. Dez deles não tocam lógica nenhuma: são prosa, comentário e registro.

Um era **insatisfazível em sessão headless**: o `.claude/napkin.md` é lido toda sessão, afirmava
uma catraca vencida (`~33s` e `mutação 30/30` contra os `~3m30s` e `81/81` reais) e **nenhuma fase
consegue editá-lo** — o harness barra `.claude/` como caminho sensível, e duas fases DOCS já
queimaram sessão descobrindo isso. Runbook que afirma um score menor do que o real convida a
próxima sessão a aceitar o menor. Por isso este lote foi feito à mão, com humano presente, **antes**
de a missão do lote grande ser planejada.

**Contramedida:** sete itens fecharam por conserto e três por **decisão registrada aqui**. Item
aberto não tem memória durável em nenhum outro lugar — apagá-lo sem escrever o motivo é exatamente
como o mesmo achado renasce daqui a três missões, e foi esse o argumento que já recusou uma
política de expiração automática para o `TODO.md`.

| | Antes (`48fa034` = `main`) | Depois |
|---|---|---|
| Achados abertos no `TODO.md` | 66 | **56** |
| `todo-findings` em `tests/health-baseline.txt` | 66 | **56**, movido no mesmo commit |
| Itens fechados por conserto / por decisão registrada | — | **7 / 3** |
| `.claude/napkin.md` | versionado, com número vencido e ineditável por qualquer fase | **fora do versionamento** — runbook local, por máquina |
| A rubrica do auto-teste do `CLAUDE.md` | `grep -l selftest tests/` responde **6** para uma frase que afirma **cinco** | `grep -l '^selftest()' tests/*` → **5**, com o sexto (`jobs_selftest()`, do escalonador) nomeado |
| `KAIZEN_LOG.md:261` — asserções `ok` | `490`, a contagem solta `^  ok` | **435**, pela âncora de 4 espaços, com o comando escrito ao lado |
| Como sincronizar `.claude/agents/` | dito só na mensagem de falha do preflight | **na regra**, com `sdd install --force` nomeado |
| "Contexto não é gargalo" | fé — medido no piloto SQ-97 e nunca escrito | **registrado** em `docs/pipeline.md` e `config/schema.md`: picos de 184k–289k tokens, **zero compactações**, `--autocompact` como alavanca disponível e não usada |
| Âncoras podres re-derivadas antes de editar | — | **2 de 7** — `bin/sdd:1533`→`:2301` (~768 linhas de defasagem) e `check-gates.sh:229`→`:265` |

**As três decisões, escritas para não renascerem:**

1. **A regra da âncora do `check-todo.sh` é satisfeita por código inline no título — fica como
   está.** Apertá-la exige uma forma que os dados reais não sustentam: `git worktree` e
   `KAIZEN_LOG` são âncoras legítimas e não têm `arquivo:linha`. Medido no achado original, **45
   dos 46 itens passariam com o `file:line` apagado** — mas o custo de discriminar é reescrever a
   âncora de todos num formato que boa parte dos casos recusa. O que de fato importa (achado
   fechado escondido no arquivo) já é coberto pela regra 2 e pela lista-branca. Reabrir só se
   aparecer um caso real de âncora inventada passando despercebida.
2. **O corte UTF-8 de `${var:0:200}` (`bin/sdd:756,777`) segue sem asserção.** O risco **degrada
   em vez de quebrar alto**: no jq 1.7 o byte inválido vira U+FFFD e sobrevive. Alcançar um
   `gate_why` longo e multibyte pelo caminho real exige fixture com ID de incremento gigante, e o
   próprio achado já dizia que pode não valer o custo. Reabrir se esse corte passar a alimentar
   algo que quebre alto em vez de degradar.
3. **O `def usd` com entrada negativa (`bin/sdd:2524`) é inalcançável hoje.** `round` e `floor` de
   fato não fecham — `-1.5` sai `-2.50`, `-0.005` sai `-1.99` —, mas **nenhum escritor do ledger
   produz `cost_usd` negativo**. Guardar contra um mundo que o escritor não produz custa um fixture
   que só um teste consegue montar, para proteger uma linha ilegível no caso em que alguém edite o
   ledger à mão. Reabrir no dia em que um custo negativo tiver origem legítima (estorno, crédito).

**Custo:** 1 sessão com humano, **zero sessões de fase** — nenhum `sdd run`, nenhum gate, nenhum
token de agente. É o argumento do lote: item barato fechado à mão não paga o pedágio de uma missão,
e o que sobra para a missão são só os 18 itens que precisam de código e sensor.

⚠️ **A catraca cobra este lote nos dois sentidos, e isso é o desenho.** Ao passar de 66 para 56 o
`sdd health` reprova por `finding outside the baseline` **e** por `stale baseline` até
`todo-findings` descer para 56 no **mesmo commit**.

## 2026-08-17 — O backlog para de crescer calado, e o `sdd health` ganha o primeiro sensor da sua vida (missão `20260817-catraca-do-backlog`)

**Problema (Gemba):** a triagem de 2026-08-17 comparou `git show 8ca54b8:TODO.md` contra o HEAD e
achou o kit registrando dívida ~1,8× mais rápido do que a fecha:

| | itens | linhas |
|---|---|---|
| início da sessão (`8ca54b8`) | 56 | 449 |
| HEAD daquele dia (`6d68dfc`) | **68** | 544 |

**16 itens foram fechados e apagados** com prova por `git merge-base` (5 do PR #4, 7 do #5, 4 do
#6) e o arquivo mesmo assim cresceu, porque **29 nasceram**. Duas missões completas, 24 sessões,
US$ 234,07 — e **nenhum instrumento dizia**: `tests/check-todo.sh` mede forma, âncora, data e teto
de 8 linhas com 75 probes, e passa verde em 68 itens exatamente como passaria em 680.

O lugar certo para a catraca era o `sdd health`, e ele tinha um buraco próprio: **nenhum sensor da
suíte executava `cmd_health`**. Os dois hits de `grep -l 'sdd health' tests/` eram comentário. O
comando que existe para responder "o kit ainda mede o que diz medir?" era o único do runner sobre
o qual ninguém perguntava a mesma coisa — e já tinha mordido: duas checagens dele nasceram com a
lógica invertida pelo `pipefail` e foram pegas à mão, não por sensor.

**Contramedida:** zero mecanismo novo. `cmd_health` extrai o número da linha que o `check-todo.sh`
já imprime na stdout da suíte que ele **já** captura, chama `health_finding "todo-findings $N"`, e
o `health_ratchet` que já existia faz o resto **nos dois sentidos**. A catraca mora no `sdd health`
e **não** no `TEST_CMD`, de propósito: um teto dentro da suíte reprovaria `gate_EXEC`/`QA`/`REVIEW`
de toda missão em voo, inclusive a que acabou de registrar o achado. Antes disso, o sensor que
faltava — sem ele a catraca nova nasceria como código não medido, que é a falha aberta que esta
casa proíbe.

| | Antes (`6d68dfc` = merge-base de `main`) | Depois (`8535a3a`) |
|---|---|---|
| Sensores da suíte que executam `cmd_health` | **0** — os 2 hits em `tests/` eram comentário | **1** (`tests/check-health.sh`, 8 asserções + 6 probes de regra de documento) |
| Contagem de achados abertos do `TODO.md` | medida a cada suíte, **nunca congelada**: 56 → 68 em duas missões sem nada dizendo | congelada como `todo-findings 76`, catraca mordendo nos dois sentidos |
| Checks numerados do `cmd_health` | 7 | **8** |
| Dívidas conhecidas na baseline | 6 | **7** |
| Score de mutação | 70 caught, 0 gap, of 70 | **81 caught, 0 gap, of 81** |
| Sensores na suíte | 12 | **13** |
| Asserções de sensor numa passada verde (`grep -c '^  ok    '`) | 509 | **534** |
| Suíte, passadas sequenciais na mesma máquina quieta | 155,97 s | **210,81 s** |
| `sdd autonomy`, coluna de dinheiro | `US$ 2` e `US$ 1.5` — casas variáveis | `US$ 2.00`: **0** células fora de duas casas |
| `sdd autonomy`, ordem das versões | lexicográfica, **e discordando do juiz** sobre qual é a mais recente | ordem de primeira aparição na população do juiz (`on_axis`) |
| `sdd autonomy`, recusa de ledger ilegível | **uma** frase para dois defeitos distintos | duas (`malformed row` × `unreadable row … valid JSON but not an object`) |
| `sdd autonomy`, bloco "no data" | duplicado byte a byte em dois pontos | um helper, uma voz (`autonomy_no_data`) |
| Achados fechados com hash no corpo | — | **10**, os 10 verificados ancestrais de HEAD |

**A catraca cobrou a própria missão, três vezes, e é esse o resultado.** A contagem foi de 68 para
**76**: o EXEC registrou 4 achados novos (dois abortos calados do `sdd health` com o fixture
hermético, um terceiro na checagem do `score:`, um `moved` sem asserção), a REVIEW r1 registrou 3 e
a fase DOCS 0. Cada um deles moveu a baseline **no mesmo commit** — que é a regra funcionando, sem
exceção para a sessão que a escreveu. Os 10 itens fechados **continuam contando**: eles saem na
varredura pós-merge, provados por `git merge-base --is-ancestor <hash> main`, e é lá que a catraca
cobra a baseline de novo. O número que este arquivo registra é o real medido, nunca o desejado.

**⚠️ A linha das asserções vale 509 → 534, e não 490 → 589.** É a mesma armadilha de instrumento
que a entrada anterior catalogou, e ela reapareceu **dentro desta missão**: o `40-review-r1.md`
registrou "589 asserções `ok` (eram 533 no fim do EXEC)" comparando `grep -c '^  ok'` com a âncora
de **quatro** espaços. `589 − 534 = 55`, exatamente as linhas `  ok   ` de **três** espaços que o
runner imprime dentro dos fixtures. Os dois lados desta tabela foram medidos com a âncora de quatro
espaços, em passadas sequenciais, `main` num worktree descartável — e o handoff da r1 ficou
anotado em vez de reescrito. O item que pede o comando ao lado do número segue aberto.

**⚠️ E o custo do sensor novo também estava medido no instrumento errado.** O EXEC registrou a
suíte indo de 2m34s para **7m15s** e concluiu contenção super-linear. Não reproduz: em máquina
quieta e passadas sequenciais o par é **155,97 s → 210,81 s** (+55 s), já com 11 mutações a mais no
mesmo diff. O mecanismo é real — sensor novo é **multiplicador**, roda uma vez por mutante —, mas o
número que decide o alvo da D7 é este, e o item do `TODO.md` foi corrigido em vez de duplicado.

**O que ficou sabido e não foi consertado:** quatro abortos calados da mesma família dentro do
`sdd health` (`find` em diretório ausente, baseline sem linha viva, a checagem do `score:` e a
suíte vermelha imprimindo só o cabeçalho) — todos com âncora e direção no `TODO.md`, nenhum
alcançável pelo escopo desta missão, e todos achados **pelo fixture hermético do sensor novo**, que
é o argumento do I1 se pagando na primeira volta.

**Problema (Gemba):** o `sdd kaizen` julga a mudança anterior do kit e dá à luz a missão seguinte.
O julgamento estava **morto na água**, medido no ledger real em 2026-08-16:

```
latest    kit_sha 818b800 · 1 sessão · fase PR   · US$ 1,48
previous  kit_sha 4126b50 · 1 sessão · fase DOCS · US$ 7,31
guard     missions_after_change 1 · sessions 1 · sufficient false
```

`latest` e `previous` eram **a mesma missão**, duas fases consecutivas. Comparar isso não media kit
nenhum: media que publicar é mais barato que documentar. A causa é estrutural, não um bug —
`autonomy_kit_stamp` carimba `kit_sha` = `HEAD` do kit no instante de cada linha, e a fase EXEC
commita no `bin/sdd` **entre** sessões: 24 shas distintos no ledger, todos com exatamente 1 sessão,
nenhum com 2. E o humano lia só `sufficient: false`, indistinguível de "faltam missões" — a leitura
que convida a afrouxar o piso. Mais três defeitos adjacentes na mesma vizinhança: `--all-repos` não
existia (o ledger é global **para** comparar projetos e nenhum leitor conseguia mais), worktree
partia a identidade do repo (`--show-toplevel` é por worktree, e o kit recomenda worktree), e linha
sem `repo` contava como local em **todo** repo — 3 delas bastavam para virar `sufficient: true`
sobre o nada.

**Contramedida:** um ADR **primeiro** (0003: evidência de veredito vem de repo-alvo real; o eixo não
muda; o piso `>= 3` não afrouxa) e quatro incrementos que fazem o runner **dizer** isso —
`guard.degenerate_axis` citando o ADR na saída, `--all-repos` explícito ligando o predicado único
que os três leitores compartilham, identidade de repo derivada do `.git` **comum** no escritor e nos
leitores, e `excluded.no_repo` como quinto balde. A régua não foi tocada em ponto nenhum: a resposta
ao "a série nunca enche" foi explicar, não baixar o piso.

| | Antes (`96a9bf1` = `main`) | Depois (`5056709`) |
|---|---|---|
| `sufficient: false` no repo do kit | número pelado — "faltam missões" e "este eixo não funciona aqui" liam igual | **`degenerate_axis: true`** + frase impressa citando **ADR 0003** |
| Pergunta entre projetos (a razão de o ledger ser global) | **inacessível** — nenhum dos três leitores | `--all-repos` nos dois comandos, um predicado; `other_repo` **11 → 0**, 57 linhas → 68 |
| Missão rodada em `git worktree add` | `repo` por worktree ⇒ série **vazia** no checkout principal, em silêncio | worktree do mesmo repo **é** o mesmo repo (escritor e leitores por `ledger_repo_root`) |
| 3 linhas de sessão sem `repo` | `sufficient: true` — a guarda dizendo "já dá para julgar" sobre o nada | `excluded.no_repo: 3`, `sufficient` **permanece** `false` |
| Baldes de `excluded` (nos dois produtores da shape) | 4 | **5** |
| Ledger com uma linha ilegível | `gate_KAIZEN` lia string vazia como "ainda não julgado" e **gastava uma sessão opus** | morre antes da sessão, rc 1, com o remédio nomeado |
| ADRs | 2 | **3** |
| Score de mutação | 55 caught, 0 gap, of 55 | **70 caught, 0 gap, of 70** |
| Asserções de sensor numa passada verde (`grep -c '^  ok    '`) | 435 | **509** |

⚠️ **A linha das asserções não é comparável com a da entrada anterior, e o motivo é o
instrumento.** Aquela entrada registrou **490** para um `main` que é código-idêntico ao desta
(`git diff c821ade..96a9bf1 -- tests/ bin/sdd` é **vazio**: só docs mudaram entre os dois), e este
`main` mede **435**. Não caiu nada: `490` é a contagem de `^  ok`, que soma às asserções de sensor as
**55** linhas `  ok   ` de **três** espaços que o `sdd install` e outros comandos do runner imprimem
dentro dos fixtures. A âncora certa é `^  ok    ` com **quatro** espaços — a mesma que o
`templates/checkpoint.md` e a `CLAUDE.md` obrigam nos Checks, e pelo mesmo motivo: a forma solta
responde "a linha existe", nunca "a asserção passou". Os dois lados desta linha foram medidos com a
âncora de quatro espaços, em passadas sequenciais, `main` num worktree descartável. Fica registrado
em vez de silenciosamente corrigido, e virou item do `TODO.md`: uma linha do `KAIZEN_LOG` cujo
instrumento não está fixado é a "número que se move sem nada explicando por quê" que este arquivo
cataloga desde a missão do ledger — só que aplicada a ele mesmo. A série 408 → 457 → 490 das entradas
anteriores **não** foi reescrita: recontar tree antigo custa uma suíte por entrada e o degrau já está
nomeado aqui, com o comando que o distingue.

⚠️ **`missions` não subiu no ledger real sob `--all-repos`, e isso não é a flag falhando.** O sha
corrente tem uma missão só — é exatamente o eixo degenerado que o I2 acabara de expor. Quem mede a
subida é o fixture de dois repos do sensor, com as duas saídas comparadas **entre si**. Uma métrica
que só pode ser observada onde o defeito que a missão descreve não está presente precisa dizer isso
em voz alta, ou o próximo leitor conclui que a flag não funciona.

### A métrica planejada dizia 55 → 60; o real foi 70

Um mutante por incremento previa 60. Vieram dez extras, e nenhum é escopo que vazou — são defeitos
que a missão só podia descobrir **depois de existir**, cada um medido no caminho que o achou:

| Origem | O que provaram |
|---|---|
| Os 5 incrementos planejados | o previsto: um por fatia |
| Fix da QA (`c5c9a9f`) | a flag chegava ao gate e **não** ao prompt do juiz: duas séries, dois `latest`, e a fase virava **insatisfazível** — não "número errado". Duas sessões opus compravam uma linha `blocked` |
| REVIEW r2 (`913cb3f`, `d0a3b59`) | a primeira grafia da identidade tomava o **pai** do `.git` e fundia submódulos irmãos e bares vizinhos numa identidade só, em silêncio; e `CDPATH` colapsava **todos** os repos da máquina numa identidade, alcançável por variável de ambiente |
| REVIEW r3 (`3ef0753`, `b03d2f8`) | duas HIGH **dentro do campo que esta missão criou**: a janela contava SESSÕES onde o piso conta MISSÕES (uma retentativa bastava para calar o sensor), e a ordem-de-arquivo da janela **não tinha probe** — `sort` deixava os dois sensores verdes porque toda fixture usava shas cuja ordem lexical coincidia com a de arquivo |

A leitura kaizen é a mesma que a missão anterior registrou e que se confirmou de novo: métrica de
catálogo é **previsão, não meta**. Cravar 60 e parar ali teria transformado dez achados reais em
dívida — dois deles fail-open, e um deles um fail-open sobre a propriedade central do conserto da
rodada **anterior**. O número que vale é `0 known gap(s)`, que se manteve nas dez entradas.

### O conserto trocou a unidade, e a fonte da verdade driftou de si mesma

O achado desta fase DOCS, e o mais barato de repetir: o F1 da r3 trocou a unidade do
`degenerate_axis` de **sessões** para **missões** — porque é `missions_with_session` que o piso
conta, e duas sessões da mesma missão deixavam o piso igualmente insatisfazível enquanto calavam o
campo. O `jq` mudou, com comentário medido. Tudo o que o **enuncia**, não: **oito** dos dez lugares
seguiam dizendo "exactly one session" horas depois — e quatro deles estão dentro do `bin/sdd`. O
comentário duas linhas **acima** do predicado dizia sessões, e o `warn` que o humano lê imprimia "the
recent kit versions each bought exactly one session" enquanto o código ao lado contava missões.

| | Antes (`5056709`) | Depois (esta fase) |
|---|---|---|
| Lugares que enunciam a unidade do eixo | 6 conhecidos | **10** nomeados: `docs/failure-modes.md` estava fora do inventário, e contar `bin/sdd` como **um** era grosseiro — ele a enuncia em três comentários e na frase que imprime |
| Deles com a unidade certa | **1 de 10** (só o `jq`; o `CONTEXT.md` não enunciava nenhuma) | **10 de 10** |
| Vezes que o item "schema sem sensor de drift" cobrou preço | 5 | **6** |

A r3 fechou em Grade A afirmando "os seis lugares dizem a mesma coisa", e estava de boa-fé: ela
consertou o sexto que a r2 deixara velho. O que nenhuma rodada podia ver é que o **próprio conserto
dela** criou drift novo em oito — mudar unidade é mudar contrato, e contrato quebrado em N lugares
é o modo de falha mais caro deste kit, escrito na `CLAUDE.md` desde a primeira missão. Duas leituras
que valem mais que "revisar melhor":

- **um arquivo não é um lugar.** "O código é a fonte da verdade" some quando o mesmo arquivo carrega
  cinco enunciados da mesma regra — o predicado, três comentários que o explicam e a frase que imprime.
  Foi um comentário mentiroso a **um `sed -n` de distância** do predicado que sobreviveu a três
  rodadas de review, e a frase impressa é a única das nove vozes que o humano lê;
- **âncora podre pagou por si.** Os dois drifts de dentro do runner apareceram porque uma âncora
  `bin/sdd:2735` do `TODO.md` estava velha e caiu **no comentário errado**. Seguir uma âncora até o
  lugar errado achou o que a leitura dirigida não achou.

E a conclusão estrutural é a mesma de sempre: **este repo não tem sensor de drift entre os campos do
`jq` e o que os promete**, e enquanto não tiver, a conta volta. Sexta cobrança, com as dez âncoras e
a direção no `TODO.md`.

### O que ficou sabido, e não foi consertado

- **A quinta métrica do `00-missao.md` não foi cumprida, e isso é registro, não omissão.** O plano
  previa 5 itens do `TODO.md` com `RESOLVIDO por <hash>`; são **4**. O quinto — o lembrete
  pós-pipeline que manda o humano a um comando que enxerga números diferentes — **não é fechado por
  `--all-repos`**: o lembrete só é chamado de `cmd_run`, e `sdd run` não tem a flag. Estampá-lo
  seria rótulo sem artefato, exatamente o que o kit existe para proibir. O item segue aberto com o
  motivo escrito nele, e fechá-lo exige responder se o juiz pode pesar linha de outro projeto —
  possível **ADR 0004**, e é ele que destrava o I13.4.
  - *Nota corretiva (2026-08-21, missão `20260820-missao-porteira`):* o número **0004** foi
    consumido depois disto pela decisão do carimbo de mutação
    ([`docs/adr/0004`](docs/adr/0004-mutation-catalogue-owner-stamp-not-ci.md)). A ADR do eixo do
    juiz segue **adiada, sem número**, para depois do piloto — o registro acima fica como está,
    porque é histórico.
- **Um marcador de fechamento estava invisível para a triagem.** O `RESOLVIDO por` do item do eixo
  degenerado tinha quebra de linha entre as duas palavras, e a triagem do kaizen grepa a frase
  inteira: item fechado que a próxima sessão leria como aberto. Reencapado nesta fase. A lição é a
  de sempre nesta casa — convenção lida por `grep` precisa de sensor, e esta não tem.
- **O `sdd kaizen` recusa rodar de um worktree do próprio kit** pela mesma pergunta por worktree que
  o ledger acabou de deixar de fazer, noutra porta (`bin/sdd:2735`). Está no `TODO.md`, achado pela
  EXEC do I4 — a classe fechada num sítio e viva no vizinho.
- **O `TODO.md` aceita duplicata, e a fase DOCS provou isso contra si mesma.** Abri um item sobre a
  contagem de `selftest` da `CLAUDE.md` (cinco escritos, seis medidos) e ele **já estava lá**, aberto
  pela fase DOCS da missão anterior um dia antes. O `tests/check-todo.sh` mede forma, âncora, data e
  teto — nunca duplicata —, então as duas teriam ficado verdes lado a lado, cada uma parecendo
  confirmar a outra. Retirado. A conduta cabe numa linha e não precisa de sensor: **grepar o tema
  antes de abrir item.**
- **Este arquivo não fixa os instrumentos das próprias linhas**, e a linha das asserções já pagou por
  isso (⚠️ acima). Item aberto com direção: nomear o comando ao lado do número, do jeito que a linha
  do score já faz de graça ao citar `score:`.

**Custo:** 10 sessões, **US$ 105,48** até o fim da REVIEW — 3 rodadas de review (US$ 69,03, 65% do
total) sobre 5 incrementos + 1 fix de QA. O preço das rodadas é o preço de achar duas HIGH e uma
CRITICAL **antes** do merge, num campo que a missão acabara de criar.

---

## 2026-08-17 — As portas entre humano e runner ganham dono (missão `20260816-portas-do-humano`)

**Problema (Gemba):** quatro pontos onde humano e runner se tocam estavam sem instrumento, os
quatro conferidos com `arquivo:linha` antes de virar incremento:

- **aprovar um plano era editar frontmatter à mão.** Destravar o `gate_PLAN` exigia digitar
  `aprovacao: humano-YYYY-MM-DD` no formato exato que o gate grepa — sem ver o que se aprovava, sem
  data automática, sem commit. Convida a errar o formato ou a delegar à sessão, que é justamente
  quem não pode decidir;
- **ninguém lia o campo `branch:`.** Ele só existia no `templates/missao.md`. No piloto SQ-97 isso
  custou cinco fases commitando na branch de outro PR — 16 commits, ~US$ 45 de `rebase --onto` —, e
  o primeiro passo repetiu em 2026-08-16 com o humano trocando de branch à mão;
- **`sdd retry` commitava na base em silêncio.** Era a quarta porta que commita e a única sem
  `warn_if_on_base_branch`;
- **plano nascido do `sdd kaizen` podia se auto-aprovar.** O `gate_PLAN` aceitava `auto` sem olhar
  a origem, e "o laço nunca aprova o próprio plano" vivia só na prosa de dois agentes.

A fase QA achou os dois defeitos que existem **entre** os incrementos, onde nenhum sensor de
incremento podia enxergar: o remédio que o gate novo nomeia (`sdd approve`) lia `auto` como "já
aprovado" e desistia — recusa e remédio formando um laço infinito, nunca "às vezes" —, e o próprio
`sdd approve` nasceu sendo a **quinta** porta que commita, em silêncio, na mesma missão que fechou
o silêncio da quarta.

**Contramedida:** quatro incrementos e dois fixes, todos com **uma definição por regra** onde havia
leitura repetida — `plan_approves_itself()` para o `gate_PLAN` e o `cmd_approve` (o defeito ERA dois
pontos lendo a mesma regra e discordando), `ensure_mission_branch()` para o `cmd_run` e o
`cmd_retry`, `warn_if_on_base_branch` para as cinco portas. `sdd approve` imprime o plano inteiro,
pergunta `[y/N]`, escreve com `frontmatter_write` (só dentro do bloco entre os dois primeiros `---`)
e commita **um** arquivo. Falha de checkout mata alto, com a mensagem do git: adivinhar por cima de
uma árvore que o git recusou é como se perde o trabalho de outra pessoa.

| | Antes (`c2c8e73` = `main`) | Depois (`c821ade`) |
|---|---|---|
| Aprovar um plano | editar o frontmatter à mão, no formato que o gate grepa | **`sdd approve <missão>`** — imprime, pergunta `[y/N]`, escreve `humano-<data>`, commita 1 arquivo |
| Campo `branch:` do plano | decorativo: nenhuma linha do runner o lia | **lido antes do primeiro gate** de `sdd run` e `sdd retry` — checkout, ou `-b` a partir da atual |
| Portas que commitam avisando a branch base | 3 de 4 | **5 de 5** |
| `aprovacao: auto` em plano kaizen-born | aceito pelo gate | **recusado**, nomeando `sdd approve` como saída |
| Score de mutação | 44 caught, 0 gap, of 44 | **55 caught, 0 gap, of 55** |
| Asserções `ok` numa passada verde — `grep -c '^  ok    '` na saída de `tests/run-all.sh` | 457 (⚠️ instrumento não registrado) | **435** |
| Suíte, mesma máquina, duas passadas por lado | 1:45,74 / 1:47,49 | **2:27,10 / 2:27,59** (+39%) |
| Os 4 itens da métrica no `TODO.md` | abertos | **RESOLVIDO por** `96a1f68`, `b3b8c2f`, `3ffa586`, `2510c3c` |

⚠️ **A linha das asserções foi corrigida em 2026-08-18: dizia `490`, mede `435`.** `490` saiu da
contagem solta `^  ok`, que soma 55 linhas de **três** espaços impressas pelo runner *dentro* dos
fixtures; a grandeza desta casa é a âncora de **quatro** (`grep -c '^  ok    '`), a mesma que o
`templates/checkpoint.md` exige dos Checks. O tree é o mesmo — `git diff c821ade..96a9bf1 --
tests/ bin/sdd` é vazio —, então o degrau era do instrumento, não do trabalho. O offset é
**estrutural e estável**: medido de novo em 2026-08-18, num tree bem diferente (81 mutantes contra
55), a passada verde dá `589` solto contra `534` na âncora — **os mesmos 55 de diferença**, o que
confirma o `490 → 435` por medição independente em vez de por afirmação. O `457` do "Antes"
vem da entrada de `20260816-kit-como-alvo` e **não foi re-medido**: a série `408 → 457` não é
comparável com o `435` desta linha. É exatamente por isso que toda linha nova deste arquivo nomeia
o comando ao lado do número, como a do `score:` já fazia de graça.

Os tempos foram medidos nesta máquina, `main` num worktree descartável contra o HEAD noutro, os
quatro **em sequência e sem nada mais rodando**, suíte verde nos quatro. O **+39% é catálogo, não
desperdício** — 11 mutantes novos são 11 suítes inteiras a mais —, mas o alvo `<30 s` da D7 está
agora **4,9× distante**: a decisão de subir o alvo ou aposentá-lo por escrito segue no `TODO.md`, e
a pergunta aberta do `CONTEXT.md` recebeu a terceira medição consecutiva que a confirma.

⚠️ **A primeira tentativa desta medição produziu números inventados, e o sintoma foi ela discordar
de si mesma.** Rodadas feitas enquanto outra suíte rodava deram `main` 3:12,87 e HEAD 4:18,70 — e
uma terceira, do MESMO HEAD, 2:25,87: mais rápida que o "antes", o que é impossível se o número
mede o que diz medir. Duas suítes concorrentes, cada uma com pool de 8, disputando a mesma máquina
(`load average` 24). Refeitas em sequência, as duas passadas de cada lado ficam dentro de 2 s uma
da outra, e o `main` bate em **1:45,74** contra os **1:45,17** que a missão anterior registrou para
o mesmo commit — é essa reprodutibilidade, não a plausibilidade do número, que separa medição de
palpite. Tempo de relógio medido sob carga alheia não é medição: é a mesma classe do "vermelho pelo
motivo errado" que este arquivo cataloga desde a missão do ledger.

### A métrica planejada dizia 44 → 48; o real foi 44 → 55

O plano previu **um mutante por incremento**. Vieram onze, e os sete extras não são escopo que
vazou — são defeitos que a missão só podia descobrir depois de existir, cada um medido no caminho
que o achou:

| Origem | Mutantes | O que provaram |
|---|---|---|
| Os 4 incrementos planejados | `RUN_approve_writes_auto`, `RUN_branch_switch_dead`, `RETRY_base_branch_warn_dead`, `PLAN_kaizen_born_blind` | o previsto: um por fatia |
| Fixes da QA (`5c3d118`, `88ae514`) | `RUN_approve_bails_on_kaizen_born`, `APPROVE_base_branch_warn_dead` | os dois defeitos **entre** incrementos |
| Rodada de REVIEW em voo (`1cc6c34`) | `RUN_branch_option_name`, `PLAN_remedy_unnamed` | o gate que não nomeia o remédio, e o nome de branch parecendo opção |
| Resgate da árvore suja (`7f9e660`) | `RUN_branch_orphan_blind` | cinco asserções de branch concordando sobre uma propriedade que nenhuma podia ver |
| Fecho da REVIEW r1 (`ad0c89d`) | `RUN_branch_order_swap`, `FRONTMATTER_write_unscoped` | dois **fail-open**: a suíte inteira verde com o defeito dentro |

A leitura kaizen: uma métrica de catálogo é previsão, não meta. Cravar 48 e parar ali teria
transformado sete achados reais em dívida — e dois deles eram fail-open, o modo em que um
instrumento afirma ter medido o que não mediu. O número que vale é `0 known gap(s)`, que se manteve
em todas as onze entradas.

### O que ficou sabido, e não foi consertado

A métrica do `00-missao.md` diz "a classe SQ-97 morre" sem ressalva, e a ressalva é real: com
`JIRA_ENABLED=true` a branch nasce na fase TICKET e mora no `10-ticket.md`, que ninguém copia para
o campo que o runner lê. A classe morre **no caminho sem JIRA** — o único que esta missão andou.
Está no `TODO.md` com direção, no glossário do `CONTEXT.md` e na seção nova do `docs/pipeline.md`:
registrado em três lugares em vez de corrigido por decreto num.

## 2026-08-16 — Quatro instrumentos param de afirmar o que nunca mediram (missão `20260816-kit-como-alvo`)

**Problema (Gemba):** o kit foi desenhado para rodar em repo-alvo e passou a rodar em si mesmo.
Nesse regime — e **só** nele — quatro instrumentos afirmavam ter medido algo que nunca mediram, os
quatro verificados com âncora e comando antes de virar incremento:

- o ledger é global e **nenhum** dos três leitores filtrava por repo, com o campo `repo` já escrito
  e ninguém lendo: um `sdd run` de fixture com sandbox em `/tmp` pôs 3 linhas no ledger de produção
  e o juiz passou a ler `66% waste · 2 mission(s)` onde o verdadeiro era `0% · 1` — a **fonte da
  verdade do juiz**, contaminável por qualquer teste;
- o preflight comparava a **existência** do agente instalado e então imprimia `N kit agent(s)
  checked` por cima — rótulo sobre uma comparação que nunca aconteceu, e o harness carrega a cópia;
- `main "$@"` era a última linha sem guarda, num runner cuja fase EXEC o edita **em voo** (10× na
  missão anterior). Reproduzido: edição in-place faz o bash reexecutar o entry point, com rc `0`;
- o aviso "você está na branch base" morava só no preflight, enquanto `sdd run` e `sdd kaizen`
  abrem sessão que commita — e o kaizen escreve veredito + três artefatos onde você estiver.

A fase QA achou o **quinto** da mesma família, e era o instrumento com que a própria missão se
media: o Check do checkpoint grepava o texto solto da asserção sobre `2>&1`, e `fail()` imprime o
mesmo texto que `pass()` — o comando devolvia `1` com a asserção **vermelha**.

**Contramedida:** quatro consertos dentro do contrato existente, com **predicado único por
programa** onde havia repetição — `ledger_row_is_local()` para os três leitores,
`warn_if_on_base_branch()` para as três portas — e o mutante sabotando a **definição**, nunca uma
chamada: é o que prova que os três passam mesmo por ela (medido: derrubar uma chamada mata um
sensor e deixa os outros verdes). Mais o incremento `F1`, nascido da QA: os Checks ancoram em
`^  ok    `, `templates/checkpoint.md` e o `sdd-planner` ensinam a regra, e `tests/check-checkpoint.sh`
a mede em **todo** checkpoint do repo.

| | Antes (`df18c88` = `main`) | Depois (`bb5333f`) |
|---|---|---|
| Os 4 Checks da métrica | `127` · `0` · `0` · `0` | **`0` · `1` · `1` · `1`** |
| Instrumentos conhecidos que afirmam sem medir | 4 (+1 achado pela QA) | **0** |
| Score de mutação | 40 caught, 0 gap, of 40 | **44 caught, 0 gap, of 44** |
| Sensores da suíte | 10 | **12** (`check-entrypoint.sh`, `check-checkpoint.sh`) |
| Asserções `ok` numa passada verde | 408 | **457** |
| Suíte, mesma máquina e mesma sessão | 1:17,62 | 1:45,17 (**+35%**) |
| Achados no `TODO.md` | 52 | **65** (+13 novos, 4 fechados com hash) |
| `sdd health` | verde | **verde**, 8 gates com mutação |

Os dois tempos foram medidos nesta máquina e nesta sessão, `main` num worktree descartável contra o
HEAD, suíte verde dos dois lados. O **+35% é catálogo, não desperdício** — 4 mutantes novos são 4
suítes inteiras a mais. Mas o alvo `<30 s` da D7 está agora **3,5× distante** e ninguém o defende:
subir o alvo ou aposentá-lo por escrito é decisão do humano, e o item vive no `TODO.md`.

### O sensor criado para caçar fail-open nasceu com três

A lição cara não é nenhum dos quatro consertos — é que `tests/check-entrypoint.sh`, escrito
**nesta** missão exatamente para matar instrumentos que afirmam o que não mediram, passou pela r1
com três fail-open dentro, e todos os três eram a mesma propriedade faltando:

> os probes mediam o **parser**; o caminho de "existe defeito" até "a suíte fica vermelha" não
> tinha probe nenhum.

Medido, não deduzido: com `check_file` sempre devolvendo `0`, o arquivo imprimia cinco
`SENSOR-BROKEN:` na stderr, o `ok` por cima deles e **rc 0** — que é o que `tests/run-all.sh` lê. E
apagar as três chamadas de topo deixava tudo verde sem rodar o diferencial. O conserto foi a
propriedade, não os sintomas: contabilidade de falha com sítio próprio (`harness_selfcheck`) e as
chamadas de topo viradas **lista**, porque lista é o que um probe consegue contar.

| Passada adversarial do sensor novo | r1 | r2 |
|---|---|---|
| Degradações aplicadas | — | 25 |
| Morrem no próprio sensor | — | **20** |
| Fail-open reproduzidos e abertos | 3 | **0** |
| Survivors nomeados no cabeçalho | — | 5 (2 medidos como cobertos pelo catálogo) |

⚠️ E a regra que fecha: **a última linha de um sensor é a linha sobre a qual ele não consegue
asseverar.** Os dois survivors que são fail-open de verdade foram provados pelo catálogo de
mutação **nos dois sentidos** — sensor íntegro `44 caught of 44` rc 0, composição neutralizada
`43 caught` + rc 1 —, nunca por uma esperança escrita no comentário.

**O segundo achado, no `check-checkpoint.sh`:** fixture derivado da regra **afrouxa junto com ela**.
Abrir o âncora de `^  ok    ` para `ok` deixava o selftest verde, porque os probes constroem os
fixtures a partir do próprio valor sob teste. A saída não foi mais um probe e sim uma **testemunha
independente** — `calibrate()`, que deriva o prefixo das linhas `pass()` dos sensores reais e o
compara com o âncora. 44 degradações em 4 rodadas, 4 sobreviventes, os 4 viraram probe.

**Sensores duráveis:** `tests/check-entrypoint.sh` e `tests/check-checkpoint.sh`, permanentes no
`run-all.sh`, mais 4 mutantes no catálogo (`RUN_entrypoint_unguarded`, `RUN_ledger_no_repo_filter`,
`PRE_agent_presence_only`, `RUN_base_branch_warn_dead`), todos sabotando a **definição**. Os quatro
Checks foram observados vermelhos no `df18c88` antes de qualquer implementação — `127`/`0`/`0`/`0`.

**Padronizado em** (confirmado abrindo cada arquivo): `docs/pipeline.md` (§ "The autonomy ledger"
ganha "the file is global; the READING is per repo" com as três consequências; `repo` vira o campo
que os leitores filtram; `excluded` com os quatro baldes nos dois produtores da mesma shape),
`README.md` (preflight byte a byte; `sdd autonomy` "for THIS repo"), `CLAUDE.md` (doze sensores,
quatro com auto-teste; a regra do âncora `^  ok    `; a passada de sabotagem cobrindo as três
camadas), `templates/checkpoint.md` + `agents/sdd-planner.md` (as duas regras da célula do Check),
`agents/sdd-kaizen.md` (citar `other_repo` como os outros baldes), `CONTEXT.md` (verbetes "Ledger
de autonomia" e "Série", e o novo número do alvo `<30 s`) e `docs/failure-modes.md` (dois modos
novos: agente `stale` no preflight, série vazia por leitura em outro repo).

---

## 2026-08-16 — O kit trabalha no próprio backlog (missão `20260816-runner-sem-dividas`)

**Prova de fogo:** primeira missão em que o `sdd-planner` é exercitado de verdade e o kit anda
sozinho da aprovação do plano ao PR. O alvo era a seção **"Runner — defeitos e dívidas"** do
`TODO.md` — 11 itens acumulados, cada um uma dívida conhecida do `bin/sdd`.

| | Antes (`7045e0f`) | Depois (fecho da REVIEW r2) |
|---|---|---|
| Itens na seção "Runner — defeitos e dívidas" | 11 | **0** — a seção não existe mais |
| Score de mutação | 30 caught, 0 gap, of 30 | **38 caught, 0 gap, of 38** |
| Sensores da suíte | 9 | **10** (`check-pipefail.sh` nasce) |
| Lint | só `bin/sdd` | **`bin/sdd` + `tests/*.sh`** (12 caminhos, piso `LINT_FLOOR`) |
| `SC2318` reais vivos na suíte | 1 (invisível ao lint) | **0** — e o lint agora o veria |
| Log de fase enquanto a sessão roda | **0 bytes por ~10 min** | `.stream.jsonl` vivo, `tail -f`-ável |
| Suíte no default, mesma máquina e sessão | 33,95 s | 44,55 s (**+31%**) |
| `sdd health` | verde nos 5 checks, ratchet 6 | **idêntico** |
| Âncoras `arquivo:linha` erradas no `TODO.md` | 15, em 11 itens | **0** (medido e corrigido na fase DOCS) |

Os dois tempos foram medidos nesta máquina e nesta sessão, `7045e0f` num worktree descartável
contra o `HEAD`, suíte verde dos dois lados. O **+31% é catálogo, não desperdício**: os 8 mutantes
novos são 8 suítes inteiras a mais, e o alvo `<30 s` segue como item próprio em "Custo e escala".
Cortar mutação para recuperar relógio é o que o I13.2 existe para proibir.

### O achado que se repetiu três vezes: o item descrevia o sintoma barato

A lição cara desta missão não é nenhum dos 11 consertos — é que **o texto do achado subestimou o
dano em três dos onze**, e só a asserção escrita para medi-lo revelou o tamanho real:

- **I3 (`sdd install`)** — o item dizia que o defeito era o rótulo `ok` sobre um arquivo vazio. Sob
  `set -e` o `sed` já matava a primeira rodada; o dano real é o `.sdd/config.sh` de **0 byte** que
  sobra, porque o `sdd install` **seguinte** o encontra e imprime `ok … already exists (preserved)`
  com rc 0 — o repo-alvo segue sem `TEST_CMD` e nenhum gate reclama.
- **I9 (giro pós-degradação)** — o item falava em desperdício de voltas. Medido: o run terminava
  escalando `budget-exhausted` na fase **PR**, que nunca esteve acima do orçamento, por um teto que
  REVIEW estourou três voltas antes. Ledger, `sdd autonomy` e o juiz herdavam a **culpa trocada**.
- **I2 (`sort -V`)** — o comentário afirmava que os sites de QA eram indiferentes à ordenação e
  citava como prova uma fixture que exercita **outro glob**. As duas metades eram falsas: entre dois
  relatórios do mesmo dia, `sort` e `sort -V` escolhem arquivos diferentes, e nomear relatório como
  `<data>-<escopo>.md` é o caso ordinário, não o canto.

Regra que sai daí: **o item do `TODO.md` é hipótese, não medição.** Quem for consertá-lo mede o dano
antes de escolher o conserto — três vezes aqui o dano real estava numa camada acima do sintoma
registrado, e duas delas o conserto "óbvio" teria sido um no-op declarado vitorioso.

### O arnês de sabotagem errou três vezes, e sempre para o lado verde

A passada de sabotagem adversarial é a regra da casa, e nesta missão ela cobrou o próprio preço: em
I6, I7 e I10 o **arnês** estava quebrado e produzia vereditos que eram dele, não da sabotagem —
range de `sed` terminado em `/^$/` cortando o relatório do `shellcheck`; sandbox copiando só
`bin`+`tests`, forma em que o `check-autonomy.sh` fica vermelho por conta própria; `/proc/self/fd/1`
resolvendo para o pipe da substituição em vez do arquivo do runner. Nos três casos o sintoma foi o
mesmo — **verde (ou vermelho) pelo motivo errado** — e a correção idêntica: julgar pelo **nome da
asserção que cai**, nunca pelo `rc`, e rodar o controle positivo antes de acreditar em qualquer
morte. É o espelho exato da regra que a casa já tinha para testes, aplicada ao instrumento que mede
os testes.

Duas regras menores confirmadas pelo uso: sabotagem que **não consegue** quebrar uma regra é
detector de duplicata (o I5 e o I10 colapsaram um par cada), e quando o conserto muda o número que a
testemunha anti-vacuidade lê, **a testemunha muda de grandeza, não de constante** (I9).

### Triagem antes de conserto, fechamento por artefato

Dos 11 itens, **1 já estava resolvido** — o do `gate_DOCS`, fechado por `0f50fad`, provado ancestral
de `main` com `git merge-base --is-ancestor` e apagado sem uma linha de código. Os outros 10 foram
re-verificados um a um contra o `HEAD` e **todos seguiam vivos**; nenhum incremento virou no-op. O
plano previa esse risco e ele não se materializou além do primeiro caso.

**Padronizado em** (confirmado abrindo cada arquivo): `CLAUDE.md` § "TDD aqui dentro" (dez sensores,
três com auto-teste; o lint cobre `tests/`), `config/schema.md` (`PUBLISH_ON_REVIEW_BLOCKED` — o PR
draft tem **uma** chance), `docs/pipeline.md` (os dois arquivos de log por sessão; `kind` sem o giro;
`missions_with_session` na lista de campos do grupo **e** na guarda), `docs/failure-modes.md` (como
ler um ledger antigo com `budget-exhausted` em PR; o novo modo de falha do `sdd install` sem
`starter.conf`, com a arqueologia do config de 0 byte), `CONTEXT.md` (verbetes "Degradação" e
"Guarda das 3 missões", e o número do alvo `<30 s`), `agents/sdd-kaizen.md` + a cópia em
`.claude/agents/` (shape do `guard`).

## 2026-08-16 — A mutação para de pagar por barreira e por constante

A suíte inteira roda a cada avaliação de gate (`TEST_CMD`), então cada segundo dela é pago
dezenas de vezes por missão. Dois desperdícios no `tests/check-mutation.sh`, os dois de
escalonamento e nenhum de medição:

1. **`JOBS=4` constante** — a máquina tem 20 núcleos; uma de 2 seria oversubscrita pela mesma
   constante. Agora o default deriva: `min(núcleos, 8)`, piso 1, detecção em cadeia
   (`nproc` → `getconf` → `sysctl` → 4) por comportamento, o padrão do preflight. Env explícito
   vence sempre; lixo no env é recusado por nome (`0` chegava ao `i % JOBS` como divisão por
   zero, `08` estourava a aritmética como octal).
2. **Barreira a cada leva** (`[ i % JOBS -eq 0 ] && wait`) — cada leva custava o mutante mais
   lento dela com os slots já livres parados. Agora é pool (`wait -n`, bash 4.3+, com fallback
   **declarado** para a barreira onde não houver).

| | Antes (`90841cf`) | Depois |
|---|---|---|
| Suíte no default, mediana de 3, mesma sessão | 54,13 s (53,60 / 54,13 / 54,58) | **32,87 s** (32,26 / 32,87 / 32,99) — **−39%** |
| Score | 30 caught, 0 gap, of 30 | **idêntico** (paralelismo mexe no relógio, nunca no veredito) |
| `SDD_MUTATION_JOBS=4` explícito | levas de 4 | **pool de 4** — o override segue mandando |
| Alvo D7 (< 30 s) | estourado (54 s) | **ainda estourado** (32,9 s) — o item no `TODO.md` encolhe, não fecha |

A resolução do JOBS não é alcançável pelo catálogo (mora no harness, não no `bin/sdd`), então
carrega selftest próprio — e a passada de sabotagem adversarial fez o que sempre faz: das 7
sabotagens, 1 sobreviveu **duas vezes**. Primeiro porque o probe só lia o rc, que é compartilhado
entre recusa nomeada e recusa por acidente (`[ abc -ge 1 ]` erra sozinho); exigir o texto do ramo
certo não bastou, porque os **dois** ramos de validação emitiam o mesmo texto — eram redundantes
entre si. A saída foi a que o CLAUDE.md manda: remover a regra redundante, não escrever probe
para ela. A validação virou UMA regra, e as 7 sabotagens morrem.

## 2026-08-16 — O arquivo de achados para de crescer (5S no `TODO.md`)

**Problema medido:** o `TODO.md` chegou a **861 linhas / 75.331 bytes**, e o custo não era só de
leitura humana — o prompt de boot da fase KAIZEN (`bin/sdd:655`) manda a sessão paga de triagem
**ler o arquivo inteiro**. Duas causas, ambas de processo e não de conteúdo. (1) O contrato
mandava o item com `RESOLVIDO por <hash>` descer para "Feito" depois do merge do PR que o cita, e
ninguém executava a descida: **14 itens fechados** ocupavam a seção Aberto, incluindo cinco numa
**segunda convenção de fechamento não documentada** (`- [x]` com `[FEITO em <hash>]` no título) —
invisível para a triagem do kaizen, que procura `RESOLVIDO por` no corpo. (2) O formato prescrevia
uma linha por achado desde sempre; a prática eram corpos de até 31 linhas com análise completa,
reproduções e blocos "Atualização (data)" — profundidade que já existe no handoff que cada item
cita.

| | Antes (`fc304bf`) | Depois (`c5f5beb`, fecho do 5S) |
|---|---|---|
| Linhas / bytes do `TODO.md` | 861 / 75.331 | **362 / 26.566** (−58% / −65%) |
| Itens fechados parados na seção Aberto | 14 | **0** |
| Convenções de fechamento | 2 (uma não documentada) | **1** |
| Mediana / máximo de linhas por item | 10 / 31 | **6 / 8** |
| Itens no arquivo | 64 | **45** (14 resolvidos + 4 de "Feito" apagados, 2 fusões, 1 split) |
| Sensor sustentando a forma | 0 | **1** (`check-todo.sh`, 20 probes de selftest) |
| Suíte no default | 66,02 s | 67,08 s (o sensor custa **23 ms**; o resto é ruído de carga) |

Todas as linhas medidas na mesma máquina e na mesma sessão, `fc304bf` num worktree descartável
contra o `HEAD`, `./tests/run-all.sh` verde nos dois lados (mutação 30/30).

**A causa raiz não era o tamanho, era não haver dono do apagar.** A regra existia — em um lugar
só, um blockquote no meio do próprio arquivo — e dependia de alguém lembrar dela depois de um
merge, que é exatamente o momento em que a atenção está no PR seguinte. Por isso o conserto tem
duas metades, e a segunda é a que importa: a regra mudou de "desce para Feito" para **"é
apagado"** (a memória durável já existe em `git log -S`, `KAIZEN_LOG.md` e nos handoffs, e o item
cita o hash que o fecha), e a **triagem do `sdd-kaizen` virou o gatilho recorrente** — ela já lia
o arquivo corpo a corpo para não replanejar o que está fechado; agora também confere
`git merge-base --is-ancestor <hash> main` e lista os resolvidos a apagar no plano nascido. Sem
gatilho, um sweep manual seria pico isolado; com ele, o arquivo encolhe a cada volta do laço.

**Apagar prova por artefato, nunca por rótulo.** Os 14 hashes foram confirmados ancestrais de
`main` antes de qualquer remoção, e os identificadores ficaram anotados no corpo do commit
`c0193a7` — a rede de segurança mais barata que existe, e que só serve se for escrita antes.

**Padronizado em** (confirmado abrindo cada arquivo): `CLAUDE.md` § princípio 5 (teto de ~6
linhas, fechado é apagado, `- [x]` proibido), `agents/sdd-kaizen.md` § 5 e o espelho
`.claude/agents/sdd-kaizen.md`, `CONTEXT.md` (glossário "Triagem kaizen"), `.claude/napkin.md`
(itens 1 e 5), o cabeçalho do próprio `TODO.md` e o `CLAUDE.md` § "TDD aqui dentro" — onde a lista
de sensores voltou a bater com o disco (5 listados, 9 reais) e a regra do auto-teste passou de
"sensor que se auto-exclui" para "sensor que o catálogo de mutação não alcança", que é a
formulação que cobre os dois casos de hoje.

**O que o sensor ensinou sobre si mesmo.** Duas decisões saíram diferentes do plano, as duas por
medição e não por gosto. A primeira: todas as regras do `check-todo.sh` são **estruturais**
(pontuação, crase, data `(YYYY-MM-DD)`), nunca uma palavra em português — um sensor amarrado a
"descoberto por" quebraria num repo-alvo com `OUTPUT_LANG="en"` e alargaria o buraco de cobertura
que o próprio `TODO.md` registra contra a `surface()` do `check-lang`. Com isso o arquivo novo
**não** precisou de entrada na `lang-allowlist` nem de exclusão da superfície, ao contrário do que
o plano previa. A segunda: o `check-lang` reprovou a primeira versão deste sensor por **duas
citações em português nos meus próprios comentários** — o sensor de idioma pegou o autor do
sensor de forma, que é o laço funcionando.

⚠️ **O alvo de 300 linhas não foi atingido: foram 362 no fecho.** As sete seções `###` custaram
~46 linhas e ficaram porque agrupar por natureza (sensores, contrato, runner, saída humana,
comentário, custo, YAGNI) é o que torna dezenas de itens navegáveis. Registrado como número, não
como sucesso.

⚠️ **Toda linha desta tabela é medida NO COMMIT que o cabeçalho nomeia, não "hoje".** O `TODO.md`
é arquivo vivo: um achado novo entra e o número sobe no mesmo dia — como aconteceu horas depois
deste fecho. Três correções seguidas desta entrada tiveram a mesma causa raiz (medir num commit e
rotular outro), então a âncora agora está no cabeçalho e a prosa fala no passado.

⚠️ **A primeira versão desta tabela trazia "Achados abertos 47 → 46", e os dois números estavam
errados** — corrigidos para 64 → 45 pela revisão de código. Duas causas somadas, e as duas
instrutivas. A primeira: o "antes" foi medido no commit do próprio sweep (`c0193a7`), não no
`fc304bf` que o cabeçalho da tabela promete — baseline errada sob rótulo certo. A segunda: o
contador era um `grep -cE '^- \[[ x]\] '` que conta também o exemplo de formato dentro do bloco
cercado do cabeçalho do `TODO.md`, então inflava **os dois** lados em um. O mesmo `grep` estava no
`check-todo.sh` recém-escrito, ao lado de um parser awk que pula cercas corretamente — dois
mecanismos respondendo à mesma pergunta, que é a família de defeito que este repo já pagou três
vezes (os dois leitores do ledger, as duas definições de comparabilidade, e agora o contador).
Consertado com um parser só em dois modos (`lint`/`count`) e um probe fim-a-fim que reprova se a
contagem reportada divergir da que o parser vê.

**A lição mais cara da sessão: selftest verde prova as regras que têm probe, e só essas.** Depois
de a auto-revisão desta sessão dar Grade A ao sensor, uma leitura **adversarial independente**
achou **17 defeitos** — 2 CRITICAL, 5 HIGH, todos com reprodução. Os dois piores eram da mesma
espécie e a pior que existe num sensor: **falhar aberto**. Um `TODO.md` existente mas ilegível
fazia o `awk` imprimir nada, e contagem vazia num teste numérico é erro de sintaxe do `[` (rc 2)
que, sem `set -e`, cai fora do `if` — o run terminava em `ok 0 finding(s)`, rc 0. E uma única
cerca ``` sem fechamento travava o latch do parser e pulava **todas** as regras até o fim do
arquivo, também verde. Nos dois casos o sensor dizia "medi e está limpo" sobre o que não mediu.

| | Auto | 1ª | 2ª | 3ª | 4ª | 5ª | 6ª | 7ª | 8ª | 9ª | 10ª | 11ª | 12ª |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Defeitos achados | 0 | 17 | 9 | 11 | 11 | 11 | 11 | 10 | 5 | 3 | 5 | 7 | **3** |
| Herdados de rodadas anteriores | — | 17 | 2 | 3 | 5 | 4 | 5 | 5 | 3 | 0 | 1 | 6 | **3** |
| Probes do selftest | 14 | 20 | 30 | 37 | 45 | 49 | 48 | 58 | 63 | 67 | 69 | 75 | **75** |
| Linhas do parser `awk` † | 47 | 62 | 71 | 84 | 107 | 107 | 75 | 82 | 79 | 74 | 126 | 132 | **132** |
| Estado de cerca no parser | sim | sim | sim | sim | sim | sim | não | não | sim | não | não | não | **não** |

Procedência das três colunas novas, porque metade delas é derivada e não medida. **Probes** e
**linhas** saem do commit de cada rodada (`e339baf`, `0552110`; a 12ª não commitou conserto, então
repete a 11ª). **Defeitos** e **herdados** das rodadas 10 e 11 são contados do corpo do commit —
os relatórios daquelas rodadas não foram persistidos, e é por isso que o da 12ª está em
[`docs/handoffs/20260816-todo-enxuto/`](docs/handoffs/20260816-todo-enxuto/r12-caixa-partida.md).

† A linha de tamanho do parser serve à **tendência, não à comparação coluna a coluna**: as colunas
Auto–9ª foram medidas ao longo da sessão e não reproduzem do commit sob nenhuma definição única
(o programa `awk` entre aspas casa a 7ª; o bloco `todo_awk()` inteiro casa a 5ª e a 6ª; as demais,
nenhuma das duas). As colunas 10ª–12ª usam o bloco `todo_awk()` inteiro, que é o número maior — o
salto de 74 para 126 é mudança de régua, não crescimento do parser.

**O número que mais ensina não é nenhum defeito: é que cada rodada achou um defeito criado pela
anterior — três vezes seguidas.** A 1ª consertou a âncora com uma classe negada de travessão, e a
2ª mostrou que sob mawk isso nega *bytes*. A 2ª partiu a regra de cerca em duas, e a 3ª mostrou
que isso criou um latch de mão única. A 3ª acrescentou a regra de sub-item marcado, e a 4ª mostrou
que ela acusava amostras de código — contradizendo o comentário três linhas acima, no mesmo commit.

**A 4ª rodada achou a causa comum das três** — o parser não tinha estado para "dentro do bloco de
código de um item" — e acrescentou esse estado. Fechou quatro defeitos e a 5ª rodada achou mais
quatro **dentro do estado novo**: uma `- [x]` em coluna 0 entre a abertura e o fechamento do bloco
sumia com o run verde, um span inline abria bloco fantasma, e as formas `+ [x]` / `1. [x]` /
indentada seguiam invisíveis.

**O que finalmente quebrou o ciclo foi apagar a feature, não consertá-la.** O estado saiu inteiro:
nenhum dos 46 achados carrega bloco de código e o teto de ~6 linhas não deixa caber, então item
simplesmente **não pode** carregar cerca — uma linha no lugar de uma máquina de estado, falhando
fechado e nomeando a causa raiz. Junto, caixa marcada virou regra **por linha** em vez de por
item, que é o que finalmente cobriu todas as formas que o GitHub renderiza marcadas. O parser
`awk` encolheu para 107 linhas e a família de defeitos foi embora com o estado que a hospedava.

**A 6ª rodada mostrou que nem isso bastava**, e o diagnóstico final é mais amplo: **este arquivo
tinha virado um parser CommonMark escrito em awk.** Cerca de 4 espaços que o CommonMark chama de
bloco de código, fechador com info string, delimitador `1)`, tab no lugar do espaço, blockquote —
uma enumeração exaustiva de 117.649 documentos de 6 linhas achou 24 fail-opens, **100% deles na
lógica de cerca**. Markdown é genuinamente difícil, e cada rodada acertava um caso de borda
criando outro.

Então o rastreamento de cerca saiu inteiro. A seção de achados não tem cerca nenhuma — a única do
arquivo é o exemplo de formato, no cabeçalho —, então o parser **pula o cabeçalho** e **proíbe
cerca depois dele**. Não sobrou estado para dessincronizar. Parser de **107 → 75 linhas**, e a
regra da caixa marcada, agora independente de cerca, cobre as dez formas que o GitHub renderiza
marcadas em vez das cinco de que eu tinha partido.

**As duas lições, e nenhuma é sobre bash.** A primeira: YAGNI não é só sobre o que custa escrever,
é sobre o que custa *manter correto* — cinco rodadas foram gastas defendendo bloco de código
dentro de item, que nenhum dos achados usa e que o teto de ~6 linhas já proíbe. A segunda, mais
geral: **um sensor deve RECUSAR o que não sabe interpretar com segurança, não adivinhar.** Ser
mais estrito que o formato de entrada é uma decisão de projeto legítima e barata; tentar
interpretar tudo é o que custou seis gerações de defeito.

**A linha da tabela que mais ensina é "estado de cerca no parser".** Ele saiu na 6ª rodada e a 7ª
e a 8ª não acharam nada nessa família. Aí eu o reintroduzi na 8ª — limitado ao cabeçalho, "seguro
por construção" — e a 9ª achou nele exatamente o mesmo fail-open de sempre: uma cerca solta fazia
o arquivo inteiro renderizar como código com o run reportando "ok". A guarda que eu tinha escrito
para pegar isso era código morto inalcançável. **Terceira vez aprendendo a mesma coisa.** O
substituto não tem estado: uma contagem de paridade calculada fora do awk, que não pode
dessincronizar porque não lembra de nada.

**E a curva de convergência é o número que mais mudou de sinal:** achados herdados de rodadas
anteriores foram 17 → 2 → 3 → 5 → 4 → 5 → 5 → 3 → 0 → 1 → 6 → **3**. O zero da 9ª parecia fechar o
argumento — enquanto o conserto era remendo o herdado não caía, e ele só foi a zero depois que a
estrutura virou lista-branca sem estado. O laço não converge por esforço, converge por
simplificação; isso continua verdade. **Mas o zero não se sustentou**, e é essa a parte nova: ele
media a ausência dos defeitos que aquela rodada sabia procurar, não a ausência de defeitos.

As três rodadas seguintes mostraram o quê. A **10ª** derrubou a contagem de paridade que a 9ª
tinha escrito — quarta e última tentativa de modelar cerca, e a quarta a falhar dos dois lados
(silêncio com marcadores mistos, vermelho em três formas legítimas). A **11ª** achou a regressão
que a 10ª criou — um predicado alargado de "abre com placeholder" para "contém `<`", que escondia
288 das 18.720 formas de item no cabeçalho — mais seis regras que a varredura de mutação mostrou
sem probe, uma delas falhando aberta. E a **12ª** não achou **nada** criado pela 11ª, e ainda
assim achou três defeitos, todos herdados. Um deles é uma classe nova de fail-open que atravessou
as onze rodadas anteriores intacta: uma caixa marcada que cai na linha **seguinte** ao marcador
ainda é renderizada marcada pelo GFM, e a regra 2, que é por linha, não a vê.

Duas consequências para o processo viraram três. **Revisão adversarial é laço, não etapa**: o
critério de parada não pode ser "consertei os achados". E **quando três rodadas seguidas acham
defeitos na mesma vizinhança, o defeito não é nenhum deles — é a estrutura que os hospeda**; a
saída é parar de remendar e perguntar que estado está faltando. A terceira é da 12ª: **"uma rodada
que não acha nada" também não é critério de parada** — é só evidência sobre o que aquela rodada
sabia atacar. A 12ª usou um oráculo que nenhuma anterior tinha usado (um parser CommonMark de
verdade, para comparar o veredito do sensor com o que o GitHub renderiza) e por isso viu o que
onze leituras não viram. O que faz uma rodada valer não é o esforço nem o número dela — é ela
trazer um instrumento que as anteriores não tinham.

**A segunda rodada achou um defeito que a primeira rodada CRIOU, e essa é a parte que ensina.** O
conserto da âncora usava `sub(/ — [^—]*$/, ...)`, e o `awk` desta máquina é o **mawk 1.3.4**, que é
orientado a byte em qualquer locale: `[^—]` não nega o caractere, nega os bytes `{0xE2,0x80,0x94}`.
Como toda a faixa U+2000..U+2FFF começa com `0xE2`, bastava uma aspa curva na cauda do item —
`the team’s mission` — para o `sub()` falhar, o `head` continuar o item inteiro e a regra degradar
de volta para "crase em qualquer lugar", que a própria atribuição satisfaz. **Falhando aberto em
pontuação corriqueira**, com todos os 30 probes verdes, porque todo probe era ASCII puro. Vale como
regra geral e está no `CLAUDE.md`: classe negada só com ASCII; separador literal se procura com
`index()`/`substr()`.

O padrão por trás dos 17: toda regra que **nenhum probe distinguia** podia ser degradada sem que
nada notasse — a régua da data virava "qualquer parêntese", a do título virava "`**` em qualquer
lugar", a da âncora virava "crase em qualquer lugar" (satisfeita pela própria atribuição). O
selftest ficava verde nas três. Sabotagem adversarial é o que encontra a regra sem probe; o
selftest é o que impede que ela volte. **São instrumentos diferentes e um não substitui o outro** —
que é a mesma relação entre a suíte e o `check-mutation.sh` que o I13.2 já tinha registrado, um
nível abaixo. Duas regras, aliás, eram decoração pura e foram **removidas** em vez de ganharem
probe: o `/^#/` virou redundante quando a regra de coluna 0 entrou, e o piso de 20 itens punia
exatamente o encolhimento que o sensor existe para causar.

---

## 2026-08-16 — O ledger e o Jidoka param de mentir (missão `20260815-ledger-sem-ponto-cego`)

**Problema medido:** a primeira missão **planejada pelo próprio kit** (Marco 2) atacou o
instrumento que o laço kaizen lê, enquanto a série ainda estava vazia (`latest: null`) — o único
momento em que consertar não obriga a reinterpretar histórico. Três pontos cegos verificados no
`bin/sdd` de `fdf8708`: (1) o Jidoka do incremento `blocked` decidia por `printf | grep -qx` sob
`pipefail`, então **silenciava** em checkpoint grande e o runner queimava o `phase_budget` inteiro
contra a parede que já conhecia; (2) a auto-degradação `PUBLISH_ON_REVIEW_BLOCKED=draft` — o evento
de autonomia mais interessante que uma missão produz — dava `continue` antes do diário e do ledger
e **não escrevia linha nenhuma**; (3) `sdd autonomy` (humano) e `sdd kaizen --series` (juiz)
contavam escalada em eixos diferentes e podiam reportar números diferentes para o mesmo período.

| | Antes (`fdf8708`) | Depois (`fba1afa`) |
|---|---|---|
| Jidoka do `blocked` com checkpoint de 20000 linhas | **não dispara** (silencia sempre a partir de ~5000 linhas de `ckstatus`; 10/10 medido) | dispara, `rc 3` pelo ramo certo |
| Linhas no ledger quando o runner se auto-degrada | **0** | **1 por `run_id`** (medido no re-walk: ramo entrado 3×, registro 1×) |
| Leitores que agrupam escalada por `kit_sha` | 1 de 2 (só a série) | **2 de 2**, com asserção que compara dado com dado |
| Consumidores do enum de escalada que enxergam o mesmo conjunto | 2 de 3 (`phase_label` ficou cego) | **3 de 3**, por um `is_escalation` único por programa |
| Mutações no catálogo | 25 (score 100%) | **30** (score 100%, `KNOWN_GAPS` vazio) |
| Chamadas de asserção em `tests/*.sh` | 219 | **260** |
| Suíte no default (`SDD_MUTATION_JOBS=4`) | 47,9 s | **66,3 s** |

Todas as linhas medidas na fase DOCS, mesma máquina e mesma sessão: `fdf8708` num worktree
descartável contra o `HEAD` da missão, `./tests/run-all.sh` verde nos dois lados.

**O achado que vale mais que os três consertos: cinco asserções vácuas numa missão só.** Cada uma
passava por causa do **regime do fixture**, não da propriedade que o nome prometia — o `rc 3` do I1
era compartilhado com o esgotamento de orçamento; o ramo `draft` do I2 nunca era alcançado; a
cardinalidade do `F1` era garantida pelo stub que movia o disco uma vez só. A quinta, achada na
revisão, é de outra espécie: `"nothing had to be taught to phase_label"` **afirmava a decisão
errada** — e por causa dela a única missão em que o runner baixou a própria régua lia `ok` para o
juiz assim que um `sdd run` posterior passasse no gate de REVIEW.

| | Antes | Depois |
|---|---|---|
| Asserções vácuas conhecidas nesta missão | 5 (4 achadas em execução, 1 na revisão) | 0 |
| Técnica contra vacuidade registrada como convenção | nenhuma | 3 perguntas no `CLAUDE.md` § "TDD aqui dentro" |
| Asserção **diferencial** (dois fixtures comparados entre si) | 0 | 1 (`degraded` vs `blocked`, `tests/check-kaizen.sh`) |
| Testemunha de **regime** (conta quantas vezes o ramo foi entrado) | 0 | 1 (`tests/check-autonomy.sh`, exige ≥2) |

**Sensor durável:** as 5 mutações novas (`RUN_jidoka_pipefail`, `RUN_degraded_row_dropped`,
`RUN_escalations_no_axis`, `RUN_degraded_repeats`, `RUN_degraded_label_blind`) — cada conserto tem
um mutante que o mata, e `sdd health` reprova gate sem mutação. Red observado antes de cada Green.

**Custo dito como custo:** o critério (4) da D7 ("suíte < 30 s no default") continua não atingido e
esta missão **piora** o número de propósito — 5 mutantes a mais, cada um rodando a suíte inteira
numa cópia, e o fixture mais caro abrindo mais sessões de stub desde o `F1`. Cortar mutação para
ganhar tempo violaria o princípio que motivou o I13.2. As três saídas (subir o alvo, subir
`SDD_MUTATION_JOBS`, aceitar) estão no `TODO.md` com a medição, como decisão do humano.

---

## 2026-08-15 — I13.3: o laço fecha — o kit julga a própria mudança e planeja a próxima

**Problema medido:** o kit detectava 5× mais do que fechava (20 achados / 4 fechados na missão
medida do I13.1) porque ninguém julgava a mudança anterior nem planejava a próxima — detecção
sem fechamento é inventário. O I13.3 constrói o juiz híbrido (ADR 0001) e o planejador headless
com Jidoka (ADR 0002): `sdd kaizen --series` (série determinística), `gate_KAIZEN` (veredito
achado por conteúdo, plano nascido com `aprovacao:` vazio), `piorou` ⇒ exit 3, o 7º agente
`sdd-kaizen`, e o lembrete pós-pipeline (D6/D8).

| | Antes (I13.3.0, `302b9b8`) | Depois (fecho + review, mesma máquina e sessão) |
|---|---|---|
| Mutações no catálogo | 20 (score 100%) | **25** (score 100%, `KNOWN_GAPS` vazio) |
| Gates com mutação cobrada pelo `sdd health` | 7 | **8** (`gate_KAIZEN` incluso) |
| Asserções de sensor do laço kaizen | 0 | **67** (`tests/check-kaizen.sh`) |
| Piso da superfície do `check-lang` | 26 caminhos | **31** (ADRs + sensor + 2× agente) |
| Suíte no default (`SDD_MUTATION_JOBS=4`) | 26,0 s (1 rodada) | 38,0 s no fecho (mediana de 3); **52,1 s** pós-review (mediana de 3, 25 mutantes) |
| Suíte com `SDD_MUTATION_JOBS=10` | — | 27,3 s (23 mutantes, no fecho) |
| Missões do kit planejadas pelo próprio kit | 0 | **1** (`20260815-ledger-sem-ponto-cego`) |

**A primeira volta real** (Check de fecho, D7): sessão `a0e24b4e`, opus, **618 s**,
**US$ 3,36**, rc 0. Com o ledger real vazio (medido: `~/.sdd/` sem o arquivo), o veredito saiu
`indeterminado` com `kit_sha_judged: none`, citando a série verbatim e respeitando a guarda;
a triagem real do `TODO.md` achou 1 item já resolvido sem marca (`4ec9752`) e recalibrou outro
pela metade; a missão nascida tem 3 incrementos com Check executável e passou o `gate_KAIZEN`
com `aprovacao:` vazio — **o plano espera o humano** (Marco 2: o gate funcionando). O ledger
real ganhou 1 linha KAIZEN (`kit_dirty: false`, `gate: pass`), que a própria série exclui como
`meta`. Idempotência provada: o segundo `sdd kaizen` respondeu "already judged" sem gastar
sessão. O frontmatter do veredito real virou o fixture do gate no sensor (proveniência
`c2dd298`), fechando o risco "gate e fixture do mesmo autor".

**Critério D7 não atingido, dito como não atingido:** a meta "(4) suíte < 30 s no default"
falhou — 38,0 s. O custo cresce com o catálogo (13,98 s/16 mutantes → 22,34/19 → 38,0/23), que
é exatamente o que deve crescer; a triagem do agente registrou o estouro no `TODO.md` com as
três saídas conhecidas (subir o alvo, subir o default, aceitar o custo) — decisão do humano.

**Review pré-merge (2026-08-16), medido dos dois lados:** o `/codereview` sobre o diff da
branch achou **9 achados (2 HIGH, 2 MEDIUM, 5 LOW)** que 51 asserções e 23 mutações não viam —
os dois HIGH da mesma família de sempre, rótulo confiado sem verificação: (1) `gate_KAIZEN`
aceitava `melhorou`/`piorou` sem cruzar com `guard.sufficient` da própria série e sem validar o
enum; (2) o retry genérico ("fix exactly that") podia instruir uma sessão a **apagar uma
`aprovacao:` preenchida pelo humano**. A rodada de verificação (r2) confirmou os 9 fixes e achou
o **10º**: faltava o mesmo bailout depois da retentativa — aprovação escrita pelo retry virava
escalada `no-progress` espúria. Correções: o gate cruza guarda e enum, aprovação preenchida faz
bailout **antes** de qualquer sessão nos três pontos (`auto` para a linha com rc 3; valor humano
⇒ "done, sdd run", rc 0), e as mutações 24 e 25 (`KAIZEN_guard_ignored`,
`KAIZEN_approved_bailout_dead`) provam por sabotagem que as 16 asserções novas medem. Custo do
review na suíte: 38,0 s → **52,1 s** (mediana de 3) — 2 mutantes a mais e um sensor mais pesado
rodando dentro de cada um dos 26 sandboxes; entra na mesma conta do estouro já registrado no
`TODO.md`.

**Problema medido:** o `/codereview` sobre o merge `6f2b59e` achou dois defeitos que a suíte de 19
mutações e 63 asserções não via, e os dois são da mesma família — **guarda que lê como medida e
não é**.

1. `AUTONOMY_SHA_WARNED` prometia, no próprio comentário, "one-shot per process so it does not
   repeat on every row". Não repetia por linha: repetia **sempre**. `autonomy_kit_stamp` só era
   lida como `stamp="$(autonomy_kit_stamp)"`, então o corpo inteiro — inclusive
   `AUTONOMY_SHA_WARNED=1` — rodava num **subshell** que morria com a substituição de comando. O
   flag voltava a `0` a cada chamada e o ramo `[ "$AUTONOMY_SHA_WARNED" = "1" ]` era inalcançável.
   Reproduzido isolado: **5 avisos em 5 chamadas, flag final `0`**. O gêmeo `AUTONOMY_WARNED`
   (jq ausente) funciona — `autonomy_have_jq` é chamada direto —, e foi a assimetria que entregou
   o defeito.
2. `tests/check-autonomy.sh` apontava `SDD_STATE_DIR` para **dentro da árvore git do fixture**,
   exatamente a configuração que o design do ledger declara proibida e que `check-gates.sh` e
   `check-dry-run.sh` evitam de propósito, cada uma com o comentário explicando por quê. O stub que
   commita roda `git add -A`: o ledger entrava **rastreado e commitado no repo sob teste**.

**Antes → depois**

| | antes | depois |
|---|---|---|
| avisos "kit sem `.git`" por `sdd run` de 3 linhas | 3 (um por linha) | 1 |
| mutação | 19/19 | 20/20 |
| asserções em `check-autonomy.sh` | 63 | 68 |
| instrumentos rastreados pelo repo sob teste | 2 (`state/autonomy-log.jsonl`, `.stub/claude`) | 0 |
| caminhos sujos na árvore do fixture ao fim | 6 | 0 |
| suíte | 24,54s (mediana de 3, `HEAD` em worktree) | 23,26s (mediana de 3) |

**Sobre o tempo:** neutro, e de propósito. O 20º mutante cabe na 5ª leva de 4 que já existia
(`SDD_MUTATION_JOBS=4`), então não há leva nova para pagar. A linha da suíte foi **remedida dos dois
lados hoje**, na mesma sessão, em vez de comparar com os 22,34s que o log registra para o I13.1: a
máquina não está no mesmo estado, e comparar contra número guardado teria transformado ruído de
ambiente em regressão inventada.

**O conserto ataca a causa, não o sintoma:** `autonomy_kit_stamp` publica `AUTONOMY_KIT_STAMP` como
global em vez de imprimir — o mesmo padrão que `run_phase` já usa para `LAST_PHASE_*`, e pelo mesmo
motivo. Some o subshell, e a guarda que o comentário descreve passa a existir de fato.

**O sensor que faltava, e o que ele achou sozinho:** a asserção nova precisa de um kit **sem
`.git`** para alcançar o ramo (o kit real é um checkout), então `check-autonomy.sh` copia
`bin/ templates/ config/` — o mesmo conjunto do `sandbox()` da mutação — para fora do repo sob
teste e conta os avisos de um `sdd run` que escreve 3 linhas. A mutação `RUN_autonomy_sha_warn_repeats`
prova que a asserção mede: sabotar o flag para `0` mata a suíte. E a asserção genérica de higiene
("a árvore do repo sob teste termina limpa") pegou, na primeira execução, um instrumento que
ninguém tinha listado: o próprio stub `claude`, que morava em `$FIX/.stub` e vinha sendo commitado
junto. Foi para fora também.

**Onde a linha ficou:** o marcador `.moved-once` **continua dentro** do repo sob teste. Ele é o
produto de trabalho simulado da sessão — é o que faz `state_fingerprint` andar —, não instrumento.
Instrumento (ledger, stub, fixtures do leitor, cópia do kit) fica fora; trabalho fica dentro.

---

## 2026-08-15 — O runner passou a observar a si mesmo (I13.1)

**Problema medido:** o kit tinha 6 fases por missão e **zero** observabilidade sobre a própria
autonomia. A pergunta "a última mudança melhorou ou piorou?" só tinha resposta por memória
humana, e o piloto SQ-97 já mostrara que memória humana perde o dado: as 6 sessões foram
reconstruídas à mão, depois, a partir de logs.

**Antes → depois**

| | antes | depois |
|---|---|---|
| linhas de série histórica | 0 | 1 por sessão + 1 por escalada |
| sessões de retry medidas | 0 (rodavam sem `state_fingerprint`) | todas |
| mutação | 16/16 | 19/19 |
| suíte | 13,98s (mediana de 3, merge-base pré-I13.1) | 22,34s (mediana de 3) |
| pontos de escrita com guarda própria | 3 (diário) | 6, todos por uma função só |

**O que mudou de verdade:** o gate passou a ser avaliado **uma vez** por sessão em vez de até
quatro vezes nos ramos do `cmd_run` — menos `TEST_CMD` rodando por fase, e a linha do ledger
nasce depois do gate porque carrega o resultado dele.

**O ramo `moved="true"` não tinha sensor nenhum, e o revisor da Task 2 mediu isso:** até esta
task, todo stub `claude` do repositório era morto (`rc 1`) ou nunca chegava a rodar (dry-run) —
nenhuma sessão de teste jamais mudou o disco de verdade, então a atribuição
`[ "$before" != "$after" ] && moved="true"` podia virar um `true` (no-op) sem que a suíte
notasse. Isso importa porque `moved` é o numerador do desperdício que `sdd autonomy` relata: uma
regressão ali tanto escala BLOCKED em fases que estavam progredindo de verdade quanto registra
toda sessão como desperdício, com a suíte verde. `tests/check-autonomy.sh` ganhou um stub com
marcador em ARQUIVO — o stub é um processo novo a cada invocação, então uma variável de shell não
sobrevive entre chamadas — que commita de verdade na primeira invocação e nada faz depois. A
mutação `RUN_moved_never_true` prova que o sensor pega o mesmo no-op que o revisor tinha usado à
mão: catálogo 16 → 19, as duas do brief (`RUN_autonomy_ignores_dry_run`,
`RUN_autonomy_null_moved_as_zero`) mais esta.

**Custo da suíte, sem disfarce:** de ~14,0s (merge-base `c8bb535`, pré-I13.1, medido nesta
mesma máquina) para ~22,3s — acima do alvo de ≤15s do plano. A maior parte do aumento é o
catálogo de mutação: 19 mutantes contra 16, cada um rodando a suíte inteira num sandbox isolado
(`SDD_MUTATION_JOBS=4` por padrão, e a máquina tem 20 núcleos — paralelismo é uma alavanca não
usada). Decisão sobre subir o alvo do plano ou o `SDD_MUTATION_JOBS` default é humana; registrada
em `TODO.md` com o número medido, como o próprio plano manda.

**O que não mudou de propósito:** nenhum score. O runner grava fato; quem julga é o `sdd-kaizen`
do I13.3, que nasce com série histórica em vez de opinião.

---

## 2026-08-15 — Idioma era convenção, virou configuração (I13.5)

**Problema (Gemba):** o kit era utilizável só por quem lê português, embora nada no mecanismo
dependesse disso — **1.517 linhas acentuadas em 24 arquivos** da superfície (runner, agentes,
docs, README, config, testes), medidas por comando antes de começar. E não havia alavanca nenhuma
para um repo-alvo pedir artefatos noutro idioma.

### 5 Porquês

- **Sintoma:** o kit fala um idioma só, e não é escolha de ninguém — é herança.
1. Por quê? Toda a prosa foi escrita em PT-BR.
2. Por quê? O `CLAUDE.md` mandava: "PT-BR em tudo que é lido por humano".
3. Por quê? A regra nasceu quando o único leitor humano era o autor e o único repo-alvo era
   brasileiro — na época, uma simplificação correta.
4. Por quê? A regra não separou **duas audiências**: quem usa o kit (superfície) e quem lê os
   artefatos de uma missão (o time do repo-alvo). Uma regra só para as duas obriga a escolher um
   idioma para ambas.
5. Por quê (**causa raiz de processo**)? **Idioma foi tratado como convenção, não como
   configuração.** Convenção não tem chave, não tem default e não tem sensor — então não havia
   onde declarar o idioma, nem o que percebesse a regra sendo violada.

**Contramedida (as duas metades, uma não fecha a causa sem a outra):** `OUTPUT_LANG` dá à
audiência 2 uma chave, injetada pelo `boot_prompt()` em toda fase; `tests/check-lang.sh` dá à
audiência 1 um sensor. Traduzir sem a chave só trocaria a prisão de idioma; a chave sem o sensor
apodreceria no primeiro commit em português.

| | Antes (medido) | Depois (medido) |
|---|---|---|
| Linhas acentuadas na superfície | **1.517** em 24 arquivos | **0** |
| Arquivos da superfície com prosa PT-BR | 24 de 24 | 0 de 24 (2 exceções documentadas: contrato e dicionário) |
| Sensor que reprova PT-BR novo | **nenhum** | `check-lang.sh` na suíte, com catraca bidirecional e auto-teste |
| Chave para o idioma dos artefatos | **nenhuma** | `OUTPUT_LANG`, default vazio = comportamento idêntico |
| Mutações no catálogo | 15 | **16** (`RUN_ignores_output_lang`) |
| Catraca de tradução | — | 24 → **0** entradas |
| Tempo da suíte | 12,81s | ~14,0s (mediana de 3; o `check-lang` custa ~1,2s) |
| `sdd health` | rc 0, 6 dívidas | rc 0, **as mesmas 6** — nenhuma dívida nova |

**O sensor pegou três coisas que eu não teria pego**, e as três valem mais do que a tradução:

1. **Ele reprovou a si mesmo.** O dicionário de stopwords e os probes do auto-teste *são*
   português — escaneá-lo é acusar o detector de conter aquilo que detecta. Virou exclusão
   documentada, com o `selftest()` (rc 90/91/92) e um piso de caminhos (rc 93) como guarda no
   lugar do grep.
2. **Ele reprovou o `check-templates.sh`**, cujas regexes são os headings de `templates/` — ou
   seja, contrato de conteúdo em `OUTPUT_LANG`. Segunda exclusão, mesma categoria: português como
   **dado**, não como prosa. O custo (prosa PT-BR poderia entrar nesses dois arquivos sem ninguém
   ver) está escrito no arquivo e virou entrada de `TODO.md` com a direção que devolve a cobertura.
3. **Ele achou um bug nele mesmo:** `[\x{00C0}-\x{00FF}]` inclui `×` (00D7) e `÷` (00F7), que não
   são letras, e reprovou `QA_MAX_ITER × 3` no `schema.md` como se fosse português. A tentação era
   reescrever o doc até o detector calar — **enfraquecer o conteúdo para agradar um instrumento
   quebrado**. O conserto foi a classe, e o probe de inglês do auto-teste passou a carregar `×` e
   `÷`: sabotar a classe de volta agora reprova com rc 92.

**Correção de fato:** a entrada do `TODO.md` que originou esta missão afirmava que "o contrato já
é inglês". Medido: **não é** — sobraram 3 chaves de frontmatter (`aprovacao`, `versao`, `titulo`,
45 referências) e 2 nomes de artefato (`00-missao.md`, `01-plano.md`, 72 referências). Ficaram
fora de propósito, porque renomeá-las quebra missão em voo e toda instalação existente. Entrada
nova aberta.

**Não reivindicado:** "o kit agora é usável por quem não fala português". É métrica retardatária —
só o primeiro usuário estrangeiro mede. Revisar em missões futuras.

**Padronizado em:** `CLAUDE.md`, seção "Idioma" (três audiências: superfície inglesa com sensor,
artefato em `OUTPUT_LANG`, contrato inglês) e seção "TDD aqui dentro" (sensor que se auto-exclui
carrega auto-teste). Confirmado abrindo o arquivo depois de escrever.

**Custo:** 6 commits, 27 arquivos, +2.584/−2.196 linhas. Fecha 3 entradas do `TODO.md`, abre 3.

---

## 2026-08-14 — O sensor do sensor: a suíte verde não provava nada (I13.2)

**Problema (Gemba):** três bugs de gate da **mesma família** atravessaram a suíte verde e só
apareceram em uso real, cada um custando sessão paga — âncora de `**Status:**` no início da
linha (~US$ 15/volta), a mesma âncora duplicada em dois lugares divergindo ao ser corrigida num
só (~US$ 15/volta), e o parser da grade parando em `###` quando a seção seguinte é `##`
(~US$ 10). Somou-se a isso uma asserção que virou decoração ao mudar de caminho num refactor e
seguiu imprimindo `ok` por **vacuidade**.

### 5 Porquês

- **Sintoma:** o gate reprovava relatório correto (ou aceitava errado) e a suíte não acusava.
1. Por quê? A âncora do gate não casava com o texto que a skill realmente emite.
2. Por quê? O fixture usava um formato **escrito de memória**, não o emitido.
3. Por quê? Nada obrigava a copiar da fonte — gate e fixture têm o mesmo autor e nasceram da
   mesma suposição.
4. Por quê? Fixture e gate concordarem entre si é indistinguível de estarem certos: a suíte
   verde **confirma** a suposição em vez de medi-la.
5. Por quê (**causa raiz de processo**)? **Não existia sensor do sensor** — nada exigia que a
   suíte ficasse vermelha quando o runner é sabotado, então asserção vazia passa verde sempre.

**Contramedida (as duas metades, uma não fecha a causa sem a outra):** `tests/check-mutation.sh`
com 15 sabotagens catalogadas — mede se a asserção é viva; e fixtures **copiados da fonte** com
comentário de proveniência — mede se a suposição é a certa. Só mutação provaria que o gate mede
o formato imaginado com rigor.

| | Antes | Depois (medido) |
|---|---|---|
| Sabotagens do runner que a suíte pega | **0 de 0** (não havia catálogo) | **15 de 15 (100%)** |
| Lacunas reveladas pelo catálogo | — | 2 encontradas, 2 fechadas |
| Gates com mutação | 0 de 7 | **7 de 7**, cobrado pelo `sdd health` |
| Sensor do kit em 1 comando | nenhum | `sdd health` → exit 0 |
| Dívida de drift medida e congelada | não medida | 6 itens, cada um com dono no `TODO.md` |
| Tempo da suíte | 3,7s | 12,2s (mutantes em levas de 4) |
| Entradas do `TODO.md` | 25 abertas | 23 fechadas + 3 novas = 26 |

**As duas lacunas que o catálogo revelou** (nenhuma delas visível antes de existir mutação):
o fixture roda `TEST_CMD="true"`, que não pode falhar — então um gate que descartasse o rc da
suíte passava despercebido; e o fixture de bug do registry não tinha a legenda do enum
(`<!-- open | fixed | verified | wont-fix | invalid -->`), então afrouxar o grep para
`Status.*open` sobrevivia verde, bloqueando um `wont-fix` que é decisão humana.

**Padronizado em:** `CLAUDE.md` (§ TDD aqui dentro) — fixture copiado da fonte, gate novo entra
com mutação, e o aviso do `pipefail`. Conferido no arquivo, não só afirmado aqui.
Também em `docs/pipeline.md` (§ Quem mede os gates) e `README.md` (§ Uso).

### Desperdícios evitados (cortes conscientes)

- **Superprocessamento:** nada de motor de mutação genérico (mutmut/stryker) — mutante gerado
  produz centenas de equivalentes e um score que ninguém sabe agir. O catálogo é escrito à mão:
  uma entrada por bug que aconteceu ou por gate que existe.
- **Superprodução:** sem `--json`, sem histórico de score em disco (violaria "sem arquivo de
  estado"), sem mutar `agents/*.md`. Cortada também a checagem `bash -n` do health — a suíte
  já a roda.
- **Espera:** mutantes em levas de 4. Seriais seriam ~55s; medido: 12,2s a suíte inteira.

### O que aprendemos

- **`printf | grep -q` com `pipefail` inverte a lógica.** O `grep -q` sai no primeiro match e
  fecha o pipe; o `printf` morre de SIGPIPE (141) e o `pipefail` propaga — **achou vira erro**.
  Pior: depende do TAMANHO da entrada (o buffer de 64 KB absorve as pequenas), então passa nos
  testes e falha no repo-alvo grande. Duas ocorrências pré-existentes ficaram registradas no
  `TODO.md`, uma delas no Jidoka do `blocked`. Use herestring.
- **Regex de detector também apodrece.** A primeira medição contou 5 variáveis nunca lidas
  porque a classe `[A-Z_]+` não casa o dígito de `E2E_DIR`; e contou `QA_MAX_ITER` como morta
  porque procurava `$K`, e ela vive em contexto aritmético (`$(( QA_MAX_ITER * 3 ))`). Sensor
  que erra para os dois lados treina a ignorar o sensor.
- **O harness precisa da própria rede.** Três filtros: corrida de **controle** (a cópia sem
  sabotagem tem que ficar verde, senão o placar dá 100% por vacuidade), `cmp` (mutação que não
  aplicou é âncora perdida — erro do catálogo, nunca ponto) e `bash -n`.
- **Check negativo em trabalho não commitado apaga trabalho.** O Check do `sdd health` usa
  `git checkout bin/sdd` para desfazer a sabotagem; rodado antes do commit, levou junto a
  implementação inteira. Commite primeiro, sabote depois.

---

## 2026-08-14 — Nascimento do kit

**Problema (Gemba):** o fluxo de desenvolvimento documentado em
`obsidian/01 Projects/Sales Quote JRC/Fluxo-Desenvolvimento-Template-Prompt-QA.md` funciona, mas
exige **~6 intervenções manuais** depois do planejamento (`/clear` 2x, troca manual de modelo,
invocar QA, invocar review, push/PR) e sessões longas estouram a janela de contexto no meio da
execução — obrigando a recomeçar com estado só na cabeça do humano.

**Métrica-alvo:** 1 missão pequena atravessa do plano aprovado até **PR aberto** com
**0 intervenções humanas** e **0 estouros de contexto**.

| | Antes | Depois (alvo, medido no piloto SQ-94) |
|---|---|---|
| Intervenções humanas pós-plano | ~6 | 0 |
| Estouros de contexto por missão | frequente em missões médias | 0 (sessão por fase/incremento) |
| Gate de qualidade | rótulo ("está pronto") | artefato (teste, spec, grade, PR) |
| Achado fora de escopo | perdido ou vira desvio | entrada no `TODO.md` |

**Contramedida:** 6 agentes especializados + runner `bin/sdd` que encadeia sessões headless por
fase e por incremento, com gates por artefato e handoffs em disco.

**Desperdícios cortados no planejamento (K3):** claude-mem (injeção não curada gasta janela),
daemon/UI/banco de estado (estado derivado dos artefatos basta), Opus no publisher (tarefa
mecânica → Sonnet).

**Status:** implementação em curso (incrementos I0–I12 do plano). Resultado medido entra aqui
quando o piloto I11 fechar.

---

## 2026-08-14 — Shim quebrado do `agent-browser` (I0)

**Problema:** `~/.nvm/versions/node/v22.22.3/bin/agent-browser` era symlink para
`~/.hermes/hermes-agent/node_modules/...`, caminho inexistente — o binário `agent-browser`
simplesmente não existia no PATH (`command not found`), o que derrubaria a fase QA em silêncio.

**Contramedida:** re-link para o pacote são em `lib/node_modules/agent-browser/bin/agent-browser.js`.

**Sensor:** `agent-browser --version` entrou no `sdd preflight` — o ambiente passa a ser
verificado antes de cada missão, não descoberto no meio da fase QA.

| | Antes | Depois |
|---|---|---|
| `agent-browser --version` | `command not found` | `agent-browser 0.27.0` |
| Descoberta da quebra | no meio da fase QA | no preflight, antes de gastar sessão |

---

## 2026-08-14 — A fase headless não conseguia executar comando nenhum

> Missão `20260814-dry-run-completo`. O achado de maior valor da missão **não foi o que ela ia
> entregar** — foi o defeito estrutural que ela expôs no kit ao ser a primeira a rodar headless
> de verdade. Por isso a missão-fixture existe.

**Problema (Gemba):** `run_phase()` montava `claude -p … --permission-mode acceptEdits` **sem**
`--allowedTools`. `acceptEdits` auto-aprova **edição de arquivo**, não `Bash`. Na prática a sessão
de fase só conseguia ler: `tests/run-all.sh`, `bash -n bin/sdd` e até `bash -c 'echo hello'`
voltavam "This command requires approval". **`git add` também era negado.** O `sdd-executor` não
rodava a suíte na abertura, não via o Red, não verificava o Green e não conseguia commitar — e
`gate_EXEC` exige hash real no `git log`. **A fase EXEC era insatisfazível por construção**, e o
mesmo valia para QA/REVIEW (que rodam `TEST_CMD`) e PR (que precisa de `git push`/`gh`).

O modo de falha era do tipo mais caro: silencioso. Nada no runner acusava; a sessão simplesmente
não produzia artefato, e o gate reprovava com "1 de N incrementos ainda por executar" para sempre.

**Contramedida:** `ALLOWED_TOOLS` (default `Bash`) no `.sdd/config.sh`, passado como
`--allowedTools` em `run_phase()` — commit `2083680`.

| | Antes | Depois |
|---|---|---|
| Comandos que a sessão de fase consegue executar | 0 (só leitura) | os de `ALLOWED_TOOLS` |
| Fase EXEC | insatisfazível por construção | `357b401` rodou a suíte, viu Red, viu Green, commitou |
| Sessões gastas contra a parede por incremento `blocked` | 4 (até estourar `phase_budget`) | 0 — escala na hora, `exit 3` |
| Detecção | no meio da 1ª missão headless | — (sensor de preflight ainda pendente, no `TODO.md`) |

**Jidoka na prática:** a primeira sessão EXEC **não** contornou o impedimento. Marcou o incremento
`blocked`, escreveu a causa raiz no checkpoint e escalou sem escrever uma linha de código. Seguir
teria significado commitar bash não executado e marcar `done` — o "rótulo, não artefato" que o kit
existe para proibir. A linha parou, o defeito apareceu, o kit ficou mais forte.

**O que ainda falta (registrado no `TODO.md`, não fechado aqui):** o sensor durável. Hoje nada
impede a regressão silenciosa — o `sdd preflight` valida que o `claude -p` responde, o que **não**
cobre este modo de falha. O preflight precisa disparar uma sessão headless real com as mesmas
flags e exigir que ela **execute** um comando.

---

## 2026-08-14 — `--dry-run` mostrava o pipeline pela metade (I1)

**Problema (Gemba):** `sdd run <missão> --dry-run` existe para responder *"o que vai acontecer se
eu rodar isto?"* antes de gastar token. Respondia pela metade: imprimia a **primeira** fase e dava
`return 0`. Numa missão recém-planejada, o usuário via `EXEC` e não ficava sabendo que depois
viriam QA, REVIEW, DOCS e PR — nem com que agente e modelo cada uma rodaria.

**Contramedida:** cursor próprio sobre a lista `$PHASES` (`next_pending_phase()`), nunca
re-chamando `current_phase()` — que travaria na mesma fase para sempre, já que o dry-run não muda
o disco. Commit `357b401`.

| | Antes | Depois |
|---|---|---|
| Fases nomeadas pelo dry-run (missão recém-planejada) | 1 (`EXEC`) | 5 (`EXEC`, `QA`, `REVIEW`, `DOCS`, `PR`) |
| Agente/modelo por fase visíveis antes de gastar token | só da 1ª | de todas |
| Sensores na suíte | 2 | 3 (`check-dry-run.sh`) |
| Asserções na suíte | 90 | 120 |

**Sensor durável:** `tests/check-dry-run.sh`, permanente em `tests/run-all.sh`. Observado vermelho
antes do verde: projetava só `EXEC=sdd-executor`, faltando QA/REVIEW/DOCS/PR.

**Efeito colateral honesto, não escondido:** projetar exige avaliar os gates, e três deles rodam
`TEST_CMD`. O dry-run escreve `.sdd/logs/<missão>/gate-*-test-<ts>.log` (gitignored, memoizado por
processo). O `--help` e o [`docs/pipeline.md`](docs/pipeline.md) dizem isso com todas as letras —
a frase fácil "o dry-run não mexe em nada" seria mentira.

---

## 2026-08-14 — Asserção que virou decoração (dívida de sensor)

**Problema:** quando `53cf63a` moveu o `pipeline.log` para `.sdd/logs/`, a asserção
`projeção blocked não cria pipeline.log` continuou apontando para o caminho velho — onde o runner
não escreve mais em circunstância nenhuma. Ela seguia imprimindo `ok` **por vacuidade**: com o bug
que ela guardava reintroduzido à mão, continuava verde. Uma asserção que não pode falhar não se
distingue, na saída da suíte, de uma que passa.

**Como apareceu:** teste de mutação **à mão** — sabotar o código e exigir que a suíte fique
vermelha. Três rodadas seguidas (QA volta 2 e REVIEW r1) usaram a técnica e acharam frestas.

| | Antes | Depois |
|---|---|---|
| Asserções vácuas conhecidas | 4 (1 na QA, 3 no review r1) | 0 |
| Frestas provadas por mutação, não por leitura | — | 6 |
| Asserções na suíte | 118 (fim da QA) | 120 (fim do review) |
| Teste de mutação | manual, por sorte | ainda manual — `tests/check-mutation.sh` está no `TODO.md` |

**Contramedida parcial, dita como parcial:** as frestas foram fechadas, mas a **classe** do
problema continua. Enquanto a mutação for manual, a próxima asserção decorativa só aparece por
sorte. `tests/check-mutation.sh` — o sensor do sensor — é o item de maior alavancagem no
`TODO.md`. Registrar como "resolvido" seria exatamente o rótulo-sem-artefato que o kit proíbe.


## 2026-12-16 · 20261216-l6k-low-sem-efeito-na-nota · Achado LOW com motivo no relatório

A ordem antiga mandava todo MEDIUM/LOW barato ao lote de consertos.
O chapéu agora registra observações dispensáveis no relatório e agrupa
os consertos MEDIUM/LOW baratos que a rodada exige.

A prova encontrou a regra antiga em sete instruções. Com os textos
alinhados, passou no controle e detectou cada restauração independente
da ordem anterior. Também recusou um espelho defasado. A prova está
no commit `b8861986bc0b8f9d3e18bf7c032d55bca14088a1`. A missão mede o contrato e a execução do sensor.


## 2026-12-16 · 20261216-l7a-prova-worker-codex · Prova da entrega do worker Codex

O piloto registrado no PR #511 comprovou retomada do planner,
execução das fases nativas e parada no handoff de publicação.
A regressão Claude permaneceu coberta pelos sensores do runner
e do worker. O Check confrontou o histórico e os três registros
com o merge `57bba7d3`.

I1 imprimiu 1 com o item aberto e 0 depois de registrar a prova.
O resultado permite a baixa da #466 sem repetir o piloto real.
