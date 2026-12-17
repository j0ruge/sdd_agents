---
missao: 20261130-sdd-delta-checks
fase: EXEC
status: done
sessao: 01a25bac-ae17-7a81-9df2-5da1b37cf7d8
data: 2026-12-09 14:26
gate: `tests/run-all.sh` retornou 0 nas 21 etapas na base `1681c46a536ab833ba74dbffad5db3922b4903c4` em 1253 s e na árvore da entrega `b4d542c9c04db3dacb8c48d4c34b3ca916bf82a1` em 1283 s, antes do commit. O adaptador Codex registrou três casos `skipped` em cada execução. O Check R19 passou de `1 0 0 1 1` para `0 1 1 1 1`. Logs em `/tmp/sdd-r19-exec.IjDQN0/base.log` e `/tmp/sdd-r19-exec.IjDQN0/entrega.log`.
---

# Handoff — EXEC — Replay seletivo dos Checks e reúso da suíte na REVIEW

## Retomada defensiva após R19

A sonda de saúde passou a medir o mesmo comando de R3 em arquivos de teste. O Check de R3 mede o TODO e o baseline em replay normal. Consulte o R20 no [checkpoint](checkpoint.md) e a trilha dos Checks retirados da tabela ativa em [checkpoint-notas.md](checkpoint-notas.md#replay-atual-e-provas-históricas). Os resultados e comandos abaixo registram as rodadas anteriores.

## TL;DR

I1–I3 concluídos. Na L5c, o replay seletivo executou 9 de 10 Checks, incluindo R1 e R2, com os mesmos vereditos.
Com a seleção fixa, a REVIEW reaproveitou uma suíte verde e reduziu as chamadas integrais de duas para uma no mesmo SHA.
R9 mantém a leitura de R3 na tabela completa do item. R10 ignora a cópia em um parágrafo de lista e preserva R3 antes de uma linha de hífens.
R12 preserva o parágrafo citado nos controles com recuo adicional. R14 distingue os exemplos em que `2.` permanece como texto e em que o sublinhado fica aquém da margem do item.
R19 distingue definições de referência de texto após separadores citados e preserva a tabela externa após delimitadores de citação aninhada com recuo próprio. O Check mediu `0 1 1 1 1`.

## Estado do repo

- **Branch** — `feat/sdd-delta-checks` no checkout da execução, sem upstream configurado neste ambiente.
- **Último commit antes do fecho** — `b4d542c9c04db3dacb8c48d4c34b3ca916bf82a1` (`fix(health): preservar a seleção de R3 após referências e citações aninhadas`).
- **Working tree antes do fecho** — árvore rastreada limpa após o commit da entrega.
- **Suíte** — `tests/run-all.sh` retornou 0 nas 21 etapas na base `1681c46a536ab833ba74dbffad5db3922b4903c4` em 1253 s e na árvore da entrega `b4d542c9c04db3dacb8c48d4c34b3ca916bf82a1` em 1283 s, antes do commit. O adaptador Codex registrou três casos `skipped` em cada execução. O Check R19 passou de `1 0 0 1 1` para `0 1 1 1 1`. Logs em `/tmp/sdd-r19-exec.IjDQN0/base.log` e `/tmp/sdd-r19-exec.IjDQN0/entrega.log`.
- **Validação da entrega** — Check R19 `0 1 1 1 1`. As 78 âncoras do `TODO.md` passaram.
- **E2E** — `E2E_CMD` está vazio. A suíte do kit percorreu o runner, a REVIEW e a integração com transporte GitHub simulado.

## O que foi feito

- `e0f69ebc` — I1 executa todos os Checks na primeira REVIEW e no replay integral explícito. No par reconstruído da L5c, o modo seletivo reaproveitou o I2 histórico. As duas suítes do piloto passaram.
- `411541b2` — I2 integrou a seleção à REVIEW e validou a origem do resultado em cada passagem. O relatório preserva a divergência de um Check e o resultado da suíte. O worker mede a integração separadamente.
- `da5c58bb` — I3 permite à REVIEW consumir a prova integral e verde do produtor na mesma invocação e no mesmo SHA e contexto. Quando a prova falha, a REVIEW executa a suíte integral.
- `a6160196` — O Check de I3 aponta para o commit que isolou a contagem da fixture e registrou o piloto de reúso.
- `290861ae` — O registro do piloto confirmou uma chamada integral evitada, com o mesmo Check e veredito em ambos os modos.
- `f2a40b84` — A fixture de reúso passou a usar um `HOME` vazio próprio para reproduzir o contexto de execução no pré-voo.

### Correções da primeira REVIEW

- `0da06123` — R1 recusa a prova da suíte quando mudam bytes ou permissões efetivos no mesmo SHA.
  A regressão observou o fallback com rc 126, 127 e 1.
- `6b659157` — R2 resolve o diretório antes de identificar a missão. A fixture exige uma execução
  e uma oferta de prova no mesmo SHA para o caminho nominal, com barra final e com `/.`.

### Correção da segunda REVIEW

- `50ca7725` — R3 registrou no baseline os 70 achados medidos no `TODO.md`. O Check passou de `0 0` para `0 1`. A função da catraca detectou duas falhas quando o total voltou a 69 e uma falha quando as duas linhas coexistiram.

### Correção da terceira REVIEW

- `bffdad64` — R4 fez o Check de R3 aceitar o total atual com comentário final e exigir uma única entrada `todo-findings` correspondente ao contador. A regressão extrai a célula do checkpoint e a executa com `--green` em um checkout descartável. Com a célula antiga, `bash tests/check-health.sh` retornou `1` e reprovou as duas propriedades. Com a célula corrigida, o Check retornou `0 1 1`.

### Correção da quarta REVIEW

- `6bc66ad2` — R5 lê a célula única de R3 como texto e confere o comando e a saída esperada. Os casos de R4 continuam executando o validador versionado. O catálogo copia apenas o checkpoint que essa sonda lê.
- Com a célula histórica de `6ef290c9` restaurada na cópia descartável, `bash tests/check-health.sh` retornou 1 e a marca de R5 desapareceu. As duas marcas de R4 continuaram presentes. O controle retornou 0 com as três marcas. As saídas do ensaio limitado estão em `/tmp/sdd-r5.iNDXaMoe/legacy-cell.log` e `/tmp/sdd-r5.iNDXaMoe/control-after.log`.

### Correção da quinta REVIEW

- `12b1a93e` — R6 reconhece espaços e tabulações ao redor de `ID` no cabeçalho. A regressão passa `|ID|` pelo mesmo leitor que confere a célula de R3 do checkpoint.
- Com a asserção nova e a busca antiga, `bash tests/check-health.sh` mediu `1 0 1`. Com a busca corrigida, mediu `0 1 1`, também confirmado pelo replay isolado de R6. Saídas em `/tmp/sdd-r6.zTnDfAOm/health-red.log`, `/tmp/sdd-r6.zTnDfAOm/health-green.log` e `/tmp/sdd-r6.zTnDfAOm/replay-r6.log`.
- Em cópia do checkpoint com `|ID|`, o validador aceitou as nove linhas, o replay isolado de R3 observou `0 1` e o teste de saúde passou de rc 90 para rc 0. O catálogo executou `bash tests/check-mutation.sh --only HEALTH_todo_count_blind check-health.sh` com o mesmo cabeçalho, aprovou o controle e detectou o mutante. Saídas em `/tmp/sdd-r6.zTnDfAOm/replay-compact.log`, `/tmp/sdd-r6.zTnDfAOm/health-compact-base.log`, `/tmp/sdd-r6.zTnDfAOm/health-compact-final.log` e `/tmp/sdd-r6.zTnDfAOm/catalogue-compact.log`.
- Os ensaios isolados confirmaram rc 90 com célula duplicada ou ausente e rc 1 com a célula histórica, que perdeu apenas a marca de R5. As sabotagens do trecho tiveram controles verdes antes e depois, grupo de processos próprio, limite de 20 s e 512 MiB de memória virtual por processo. A restauração do bloco `END` duplicado preservou o veredito porque o primeiro `exit` encerra o AWK. A sonda com duplicata acusou a remoção da guarda ativa. Roteiro e sumário em `/tmp/sdd-r6.zTnDfAOm/probe-r6.py` e `/tmp/sdd-r6.zTnDfAOm/sabotage.log`.

### Correção da sexta REVIEW

- `e20d2bb2` — R7 usa `rows_of` para a leitura do Check de R3 no teste de saúde. A sonda exige a célula exata com exemplos cercados e indentados, e exige recusa quando só há exemplos ou quando há duas linhas reais.
- O Check R7 mediu `1 0 1 1` com o leitor anterior e `0 1 1 1` no replay isolado da entrega. Em duas cópias com exemplos, o teste de saúde passou de rc 90 para rc 0. O replay observou R3 uma vez em cada cópia, com saída `0 1` e rc 0 em `/tmp/sdd-r7.EvWSENVZ/replay-r3-final.log`.
- A sabotagem de cada trecho usou grupo de processos próprio, prazo de 20 s e 512 MiB de memória virtual por processo. Os controles e os ensaios pareados estão em `/tmp/sdd-r7.EvWSENVZ/sabotage-final.log`. O catálogo detectou `HEALTH_todo_count_blind` com o exemplo cercado, conforme `/tmp/sdd-r7.EvWSENVZ/catalogue.log`.

### Correção da sétima REVIEW

- `ed43fda6` — R8 faz a opção interna `--rows` emitir as linhas sob cabeçalho e separador da tabela de incrementos. A sonda exige uma única célula ativa de R3 e ignora linhas avulsas e tabelas citadas.
- Com `SDD_MUTANT=1 bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R8`, a regressão mediu `1 0 1 1 1` com o leitor anterior. O replay de uma linha com `bash tests/check-checkpoint.sh --green <cópia-do-checkpoint>` mediu `0 1 1 1 1` na entrega. [Vermelho de R8](/tmp/sdd-r8-base.7vas0H/red-r8.log) · [Replay de R8](/tmp/sdd-r8-base.7vas0H/replay-r8.log)
- Com a célula real e uma cópia avulsa marcada `pending`, a parte da sonda que lê R3 retornou 0. Ao retirar a linha real, retornou 90. [Caso com R3 real](/tmp/sdd-r8-base.7vas0H/r3-real-e-avulsa.log) · [Caso só com a linha avulsa](/tmp/sdd-r8-base.7vas0H/r3-somente-avulsa.log)
- As sabotagens usaram uma cópia isolada, grupo de processos próprio, prazo de 15 s e 512 MiB de memória virtual por processo. Os controles antes e depois mediram `0 1 1 1 1`. As sondas complementares verificaram o separador, o fim da tabela, o cabeçalho, o caminho legado da validação e as asserções da regressão. [Resumo das sabotagens](/tmp/sdd-r8-base.7vas0H/sabotagem-final.log)

### Correção da oitava REVIEW

- `f2c3d225` — A opção interna `--rows` encerra a tabela ao mudar a margem do item de lista e usa essa margem para reconhecer o fim da tabela. A sonda exige zero linhas nos três exemplos isolados e uma única célula exata quando a tabela real acompanha cada exemplo. O controle positivo lê R3 após outra linha de uma tabela completa dentro do mesmo item. [Achado da oitava REVIEW](40-review-r8.md#achados-da-rodada)
- O Check registrou `1 0` com a regressão e o leitor anterior, e `0 1` no replay da entrega. A matriz independente mediu `1 1 1 1` antes e `0 0 0 1` depois, na ordem separador externo, linha externa, título interno e tabela completa. [Vermelho](/tmp/sdd-r9.Yy5nGr/red-r9.log) · [Replay](/tmp/sdd-r9.Yy5nGr/replay-r9.log) · [Matriz da base](/tmp/sdd-r9.Yy5nGr/base-boundaries.log) · [Matriz da entrega](/tmp/sdd-r9.Yy5nGr/final-boundaries.log)
- Em uma cópia do checkpoint da missão, a sonda retornou 0 com R3 real e a linha que cruza o limite da lista. Ao retirar R3 real, retornou 90 e acusou a ausência de uma célula única. [Contraste na sonda de leitura](/tmp/sdd-r9.Yy5nGr/smoke-prefix-summary.log)
- As sabotagens rodaram em cópia descartável, com grupo de processos próprio, prazo de 20 s e limite de 512 MiB de memória virtual por processo. Os controles da sonda mediram `0 1` antes e depois. Os pares confirmaram que a perda de cada exemplo, do controle de tabela completa, da conservação da linha real ou do diagnóstico fica visível. [Roteiro](/tmp/sdd-r9.Yy5nGr/sabotage.py) · [Resultados por caso](/tmp/sdd-r9.Yy5nGr/sabotage-final.log)
- A suíte integral retornou 0 nas 21 etapas na base `bebb76df4654e94c66bc22dec598dc2a2bcff4dc` e na árvore `5270e736c6166fcf089fed24da00dd664ac72f90` do commit `f2c3d22512863570bbad36fdb3b80c40ba82c590`. Os dois ensaios registraram três casos `skipped` na etapa Codex campaign and planner. [Base](/tmp/sdd-r9.Yy5nGr/base.log) · [rc e tempo da base](/tmp/sdd-r9.Yy5nGr/base.rc) · [Entrega](/tmp/sdd-r9.Yy5nGr/final.log) · [rc e tempo da entrega](/tmp/sdd-r9.Yy5nGr/final.rc) · [Identidade da árvore medida](/tmp/sdd-r9.Yy5nGr/final-tree)

### Correção da nona REVIEW

- `f1c35db7` — A leitura de R3 em `--rows` conserva o parágrafo do item quando o texto perde o recuo. Na tabela ativa, uma linha de dados pode vir antes de outra composta de hífens. A regressão preserva a célula real junto da cópia em prosa e reconhece as tabelas externas após uma linha em branco, um título ou o fim da tabela interna. [Nona REVIEW](40-review-r9.md#achados-da-rodada)
- O Check observou `1 0 0` com as regressões e o leitor antigo. O replay isolado observou `0 1 1` na entrega. A leitura da sonda retornou 0 com R3 real e a cópia no parágrafo, e 90 com a cópia isolada. A tabela externa após linha em branco e a tabela com hífens após R3 retornaram 0. [Vermelho](/tmp/sdd-r10.guLejw/red-r10.log) · [Replay](/tmp/sdd-r10.guLejw/replay-r10.log) · [Contrastes](/tmp/sdd-r10.guLejw/smoke.log)
- As 23 sabotagens em cópia descartável usaram grupo de processos próprio, prazo de 20 s e 512 MiB de memória virtual por processo. Cada degradação reprovou a sonda ou tirou a marca que o Check exige. Os controles antes e depois mediram `0 1 1 1`, na ordem rc, parágrafo, hífens e R9. [Roteiro](/tmp/sdd-r10.guLejw/mutants.py) · [Resultados](/tmp/sdd-r10.guLejw/sabotage.log)
- `tests/run-all.sh` passou nas 21 etapas na base e na entrega. A etapa Codex campaign and planner registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r10.guLejw/base.log) · [Entrega](/tmp/sdd-r10.guLejw/final.log) · [rc e duração](/tmp/sdd-r10.guLejw/final.rc) · [Árvore medida](/tmp/sdd-r10.guLejw/final-tree)

### Correção da décima REVIEW

- `7f2a79eb` — O leitor de `--rows` reconhece que título citado, citação vazia, linha temática citada e bloco `<hr>` encerram a possibilidade de continuação sem recuo. A sonda exige a célula exata e única da tabela externa em cada caso. A citação com parágrafo aberto conserva a tabela como texto no controle com a linha `10. > Exemplo`, tanto isolada quanto ao lado da tabela real. [Décima REVIEW](40-review-r10.md#achados-da-rodada)
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R11` retornou 0 e confirmou `1 0 1 1` com a regressão e o leitor antigo. A medição de `bash tests/check-health.sh` na entrega retornou `0 1 1 1`. As duas marcas de R10 permaneceram presentes. [Vermelho](/tmp/sdd-r11.6ZlgbNE3/red.log) · [Sonda na entrega](/tmp/sdd-r11.6ZlgbNE3/green-health.log)
- As 25 degradações foram medidas no trecho da sonda que chama o leitor. Os controles íntegros, antes e depois, retornaram `0 1 1 1`. Cada execução usou grupo de processos próprio, prazo de 20 s e teto de 512 MiB de memória virtual por processo. O controle com o leitor antigo também conferiu a reprovação e o diagnóstico. [Roteiro](/tmp/sdd-r11.6ZlgbNE3/sabotage.py) · [Resultados](/tmp/sdd-r11.6ZlgbNE3/sabotage.tsv)
- A suíte integral passou nas 21 etapas na base e na entrega. A etapa Codex campaign and planner registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r11.6ZlgbNE3/base.log) · [Entrega](/tmp/sdd-r11.6ZlgbNE3/final.log) · [rc e duração](/tmp/sdd-r11.6ZlgbNE3/final.rc)

### Correção da décima primeira REVIEW

- `18bf7a72` — O leitor de `--rows` mede o recuo após cada marcador de citação em colunas. A continuação recuada preserva o parágrafo aberto, inclusive com tabulações e citações aninhadas. A sonda rejeita a tabela aparente isolada e seleciona a célula exata quando a tabela real está presente. Os controles incluem recuo insuficiente, citação nova sem parágrafo aberto e uma linha em branco antes da tabela. [Décima primeira REVIEW](40-review-r11.md#achados-da-rodada) · [Matriz com renderização e leitor](/tmp/sdd-r12.Rq428xky/matriz.tsv)
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R12` retornou 0 e confirmou `1 0 1 1 1` com a regressão e o leitor antigo. O replay isolado observou `0 1 1 1 1` na entrega, e a célula do checkpoint retornou o mesmo resultado. [Vermelho](/tmp/sdd-r12.Rq428xky/vermelho-final.log) · [Replay](/tmp/sdd-r12.Rq428xky/verde-replay.log) · [Check na entrega](/tmp/sdd-r12.Rq428xky/entrega-check.log)
- Em cópia descartável do checkpoint, `bash tests/check-health.sh` retornou 0 com a tabela real e o exemplo citado. Com o exemplo isolado, retornou 90 e informou que não havia uma célula R3 única. [Contraste na sonda de leitura](/tmp/sdd-r12.Rq428xky/sonda-resumo.log)
- As 59 degradações atingiram o leitor, os casos da matriz, as asserções e os diagnósticos. Os controles íntegros antes e depois mediram `0 1 1 1 1`. Cada execução usou grupo de processos próprio, prazo de 20 s e 512 MiB de memória virtual por processo. [Roteiro](/tmp/sdd-r12.Rq428xky/sabotagem-final.py) · [Resultados](/tmp/sdd-r12.Rq428xky/sabotagem-final.tsv)
- A suíte passou nas 21 etapas na base e na entrega. A etapa Codex campaign and planner registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r12.Rq428xky/base.log) · [Entrega](/tmp/sdd-r12.Rq428xky/entrega.log) · [rc e duração](/tmp/sdd-r12.Rq428xky/entrega.time)

### Correção da décima segunda REVIEW

- `7b6b61a5ce7646b3bd7e3a4ab646c29946fdc4e9` — O leitor encerra o estado de parágrafo ao reconhecer a abertura de cerca citada. A margem do item de lista citado permite reconhecer o sublinhado Setext e ler a tabela externa. A sonda confere a célula exata de R3 em sete casos externos e a ausência de R3 em quatro continuações de parágrafo. [Décima segunda REVIEW](40-review-r12.md#achados-da-rodada)
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R13` confirmou `1 0 1` com a regressão e o leitor anterior. O Check mediu `0 1 1` com a correção. [Vermelho](/tmp/sdd-r13-exec/vermelho.log) · [Check na entrega](/tmp/sdd-r13-exec/entrega-check.log)
- 40 degradações de código alteraram o veredito, uma marca exigida ou o diagnóstico esperado. A remoção do comentário manteve o veredito. Os controles íntegros mediram `0 1 1` antes e depois. Cada ensaio usou grupo de processos próprio, prazo de 20 s e teto de 512 MiB de memória virtual por processo. [Roteiro](/tmp/sdd-r13-exec/sabotar-final.py) · [Resultados](/tmp/sdd-r13-exec/sabotagem-final.tsv)
- A suíte passou nas 21 etapas da base e nas 21 etapas na árvore da entrega. [Base](/tmp/sdd-r13-exec/base.log) · [Entrega](/tmp/sdd-r13-exec/entrega.log) · [Duração](/tmp/sdd-r13-exec/entrega.time)

### Correção da décima terceira REVIEW

- `6aab63719efe267fe013263e6aee2f573566d9d5` — O leitor preserva o parágrafo citado quando `2.` seria apenas texto e exige que o sublinhado Setext caia na margem do item. A abertura com cinco espaços após o marcador inicia código recuado. A sonda exige zero R3 na cópia isolada e uma célula exata quando a tabela real está presente. [Décima terceira REVIEW](40-review-r13.md#achados-da-rodada) · [Comparação com o renderizador](/tmp/sdd-r14-exec.BA7rpG/matriz-verde.tsv)
- `SDD_MUTANT=1 bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R14` confirmou `1 0 1` com a sonda nova e o leitor antigo. A célula do checkpoint mediu `0 1 1` após a correção. [Vermelho](/tmp/sdd-r14-exec.BA7rpG/vermelho.log) · [Verde](/tmp/sdd-r14-exec.BA7rpG/verde.log)
- 59 degradações ou reposições por linha. 52 mudaram o veredito da sonda e 2 foram detectadas com o leitor anterior. 4 alterações atingiram apenas comentários ou linha vazia. 1 reposição repetiu uma atribuição. Os controles íntegros mediram `0 1 1`. Cada ensaio do trecho de saúde que contém os Checks de R3 usou grupo de processos próprio, prazo de 20 s e 512 MiB de memória virtual por processo. [Roteiro](/tmp/sdd-r14-exec.BA7rpG/sabotagem.py) · [Resultados](/tmp/sdd-r14-exec.BA7rpG/sabotagem.tsv) · [Controle com leitor anterior](/tmp/sdd-r14-exec.BA7rpG/sabotagem-sonda.tsv)
- A suíte passou nas 21 etapas na base e na entrega. A etapa Codex campaign and planner registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r14-exec.BA7rpG/base.log) · [Entrega](/tmp/sdd-r14-exec.BA7rpG/entrega.log) · [Duração](/tmp/sdd-r14-exec.BA7rpG/entrega.time)

### Correção da décima quinta REVIEW

- `70b6010cddf374969b4a8159ec8ba226cb163ee8` — R15 distingue três hífens antes da margem do item, onde o recuo abre código na citação, de dois hífens após código recuado, que iniciam texto no item. A saúde seleciona a célula exata da tabela externa e ignora a cópia quando ela fica no texto. [Décima quinta REVIEW](40-review-r15.md#achados-da-rodada)
- `bash tests/check-health.sh` com a sonda nova e o leitor anterior, sob `SDD_MUTANT=1`, mediu `1 0 1`. Com a correção, mediu `0 1 1`. A comparação com `markdown-it-py` 3.0.0 confirmou os casos de espaços e tabulação, a cópia isolada, a cópia seguida da tabela real e os controles de hífens e sinais de igual. [Vermelho](/tmp/sdd-r15.n9KtWb/vermelho.log) · [Verde](/tmp/sdd-r15.n9KtWb/verde.log) · [Matriz](/tmp/sdd-r15.n9KtWb/renderizador-entrega.tsv)
- Das 45 verificações por linha, 36 alteraram o Check, 4 alteraram o diagnóstico com o leitor anterior e 5 corresponderam a comentários, delimitadores ou formatação sem decisão própria. A sonda de R3 rodou em grupo de processos próprio, com prazo de 20 s e 512 MiB de memória virtual por processo. O controle íntegro mediu `0 1 1` antes e depois. [Roteiro](/tmp/sdd-r15.n9KtWb/mutacoes.py) · [Resultados](/tmp/sdd-r15.n9KtWb/sabotagem.tsv)
- A suíte passou nas 21 etapas da base e nas 21 etapas na árvore da entrega. O adaptador Codex registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r15.n9KtWb/base.log) · [Entrega](/tmp/sdd-r15.n9KtWb/entrega.log) · [Duração](/tmp/sdd-r15.n9KtWb/entrega.time)

### Décima sétima REVIEW

- `1a15a25f0b5619c284ac26915a1cf5013f878d0a` — R17 reabre o parágrafo quando há texto na margem do item imediatamente após o separador. O leitor conserva a tabela externa e a sonda de saúde exige uma leitura bem-sucedida com zero linhas no exemplo negativo. [Décima sétima REVIEW](40-review-r17.md#achados-da-rodada)
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R17` confirmou `1 0 0 1 1` com os testes novos e o leitor da base. A célula do checkpoint mediu `0 1 1 1 1` com a entrega. [Vermelho](/tmp/sdd-r17-exec.Vny2FM/vermelho.log) · [Verde](/tmp/sdd-r17-exec.Vny2FM/verde.log)
- O Markdown-it-py 3.0.0 e o leitor concordaram nas 11 fixtures da entrega. O recorte da saúde rejeitou uma leitura com duas linhas R3 e uma leitura com rc 7 para o exemplo da R16. Das 49 verificações por linha, 41 alteraram o Check, seis alteraram o diagnóstico ou o veredito sob uma entrada já vermelha e duas removeram linhas em branco. As sabotagens rodaram em grupo próprio sob `timeout -k 3 20` e `ulimit -v 524288`. [Renderizador na base](/tmp/sdd-r17-exec.Vny2FM/render-base.tsv) · [Renderizador na entrega](/tmp/sdd-r17-exec.Vny2FM/render-entrega.tsv) · [Sabotagens por linha](/tmp/sdd-r17-exec.Vny2FM/mutacoes.tsv) · [Controles por linha](/tmp/sdd-r17-exec.Vny2FM/mutacoes-complementares.tsv) · [Controles do leitor](/tmp/sdd-r17-exec.Vny2FM/mut-leitor.log)

### Correção da décima sexta REVIEW

- `edf53e8852a6b302b1ea0fbe7411ff72912dffef` — R16 encerra a margem do item quando o separador abre código recuado antes dela. A linha seguinte com `--` ou `===` permanece no bloco, e a sonda seleciona a célula exata da tabela externa. O mesmo leitor aceita a tabela após `- - -`, `___` e `***`. O controle dentro da margem mantém a tabela de exemplo no parágrafo iniciado após o separador. [Décima sexta REVIEW](40-review-r16.md#achados-da-rodada)
- `SDD_MUTANT=1 bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R16` confirmou `1 0 0 1` com a sonda nova e o leitor da base. A célula do checkpoint mediu `0 1 1 1` após a correção ao executar `bash tests/check-health.sh` e contar as três marcas esperadas. [Vermelho](/tmp/sdd-r16-exec.vzrPIG/vermelho.log) · [Diagnóstico dos dois grupos](/tmp/sdd-r16-exec.vzrPIG/regressoes-vermelhas.log) · [Verde](/tmp/sdd-r16-exec.vzrPIG/verde.log) · [Comparação com o renderizador](/tmp/sdd-r16-exec.vzrPIG/renderizador.tsv)
- Em 46 degradações ou reposições por linha, 36 alteraram o Check e 6 alteraram o diagnóstico com o leitor anterior. As 4 restantes estão justificadas nas notas de execução. Cada sonda rodou em grupo de processos próprio, com prazo de 20 s e 512 MiB de memória virtual por processo. Os controles íntegros mediram `0 1 1 1` antes e depois. [Roteiro](/tmp/sdd-r16-exec.vzrPIG/sabotagem.py) · [Resultados](/tmp/sdd-r16-exec.vzrPIG/sabotagem.tsv)
- `tests/run-all.sh` passou nas 21 etapas nas duas árvores. A suíte registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r16-exec.vzrPIG/base.log) · [Entrega](/tmp/sdd-r16-exec.vzrPIG/entrega.log) · [Duração](/tmp/sdd-r16-exec.vzrPIG/entrega.time)

### Décima oitava REVIEW

- `0248d54ccf9ec07a93f739e6ac1988b25cadb75c` — R18 identifica definições de referência, marcadores numerados vazios, títulos dentro de citações aninhadas e tabelas internas após o separador. Autolinks e HTML inline mantêm o parágrafo aberto para que a cópia de R3 seja ignorada. [Achados da r18](40-review-r18.md#achados-da-rodada)
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R18` confirmou `1 0 0 1 1` com as sondas novas e o leitor da base. A célula de R18 mediu `0 1 1 1 1` com `bash tests/check-health.sh` na entrega. [Vermelho](/tmp/sdd-r18-exec.e8nDkx8M/vermelho.log) · [Verde](/tmp/sdd-r18-exec.e8nDkx8M/verde.log)
- O leitor e o Markdown-it-py 3.0.0 concordaram em 39 cenários. O Check também exige leitura bem-sucedida dos exemplos e seleção exata de uma célula quando a tabela legítima está presente. [Matriz](/tmp/sdd-r18-exec.e8nDkx8M/renderizador.tsv)
- Nas 108 verificações por linha, 75 alteraram o Check ou atingiram seu prazo, 31 mudaram um diagnóstico com a sonda vermelha ou foram detectadas com erro injetado no leitor e 2 estão justificadas nas notas de execução. Cada ensaio da sonda de R3 usou grupo próprio, prazo de 25 s e teto de 512 MiB de memória virtual por processo. A reposição isolada de cada âncora antiga do TODO também foi recusada. [Roteiro](/tmp/sdd-r18-exec.e8nDkx8M/mutacoes.py) · [Resultados](/tmp/sdd-r18-exec.e8nDkx8M/mutantes.4oh_lkzj/resultados.tsv) · [Âncora da citação](/tmp/sdd-r18-exec.e8nDkx8M/ancoras-1469.log) · [Âncora da continuação](/tmp/sdd-r18-exec.e8nDkx8M/ancoras-1389.log)
- `tests/run-all.sh` na base `4c90cf43ec07d1e884c78b53b1cbfa3110999c8f` retornou 0 em 1429 s e percorreu 21 etapas. Na árvore da entrega `0248d54ccf9ec07a93f739e6ac1988b25cadb75c`, antes do commit, retornou 0 em 1386 s e percorreu 21 etapas. A etapa do adaptador Codex registrou 3 casos `skipped` na base e 3 na entrega. [Base](/tmp/sdd-r18-exec.e8nDkx8M/base.log) · [Entrega](/tmp/sdd-r18-exec.e8nDkx8M/entrega.log)

### Décima nona REVIEW

- `b4d542c9c04db3dacb8c48d4c34b3ca916bf82a1` — R19 trata escapes no rótulo, no destino e no título e exige parênteses balanceados em destinos sem ângulos. Cada delimitador de tabela mede o próprio espaço após os marcadores de citação aninhada. [Achados da r19](40-review-r19.md#achados-da-rodada)
- `bash tests/check-health.sh` mediu `1 0 0 1 1` com o leitor da base e as novas sondas, diante de `0 1 1 1 1` na entrega. O Markdown-it-py 3.0.0 e `bash tests/check-checkpoint.sh --rows -` concordaram em 24 cenários. [Vermelho](/tmp/sdd-r19-exec.IjDQN0/vermelho.log) · [Verde](/tmp/sdd-r19-exec.IjDQN0/verde.log) · [Comparação](/tmp/sdd-r19-exec.IjDQN0/renderizador.tsv)
- 93 verificações por linha em cópia descartável. 90 alteraram o resultado ou o diagnóstico. Nos 3 casos restantes, duas linhas em branco e uma guarda redundante deixaram a execução idêntica. Cada sonda usou grupo próprio, prazo de 25 s e teto de 512 MiB de memória virtual por processo. Os controles íntegros mediram `0 1 1 1 1` antes e depois. [Sondas](/tmp/sdd-r19-exec.IjDQN0/sabotagem.py) · [Controles das entradas](/tmp/sdd-r19-exec.IjDQN0/sabotagem-controles.py) · [Resultados](/tmp/sdd-r19-exec.IjDQN0/sabotagem.tsv)
- `tests/run-all.sh` completou as 21 etapas nas duas árvores. [Base](/tmp/sdd-r19-exec.IjDQN0/base.log) · [Entrega](/tmp/sdd-r19-exec.IjDQN0/entrega.log)

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Checks ativos, incluindo R3 e R20, e referência às provas históricas. |
| [record-I1.md](record-I1.md) | Comparação no par reconstruído da L5c, com decisão por Check e tempos. |
| [record-I2.md](record-I2.md) | Continuidade em três rodadas, divergência de Check e integração no PR simulado. |
| [record-I3.md](record-I3.md) | Piloto com a suíte real, tempos, contagens e correção da fixture de pré-voo. |

## Boot da próxima fase

Leia o [checkpoint](checkpoint.md) para identificar as células ativas. Rode `bash tests/check-todo.sh --findings-baseline TODO.md tests/health-baseline.txt` para conferir o dado de R3. Rode `bash tests/check-health.sh` e confirme a marca `review Check validates findings baseline from fixture files` de R20. O replay integral usa `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md`. As receitas abaixo registram as rodadas anteriores.

### Verificação histórica de R19

Leia os achados 1 e 2 da r19 e a linha R19 do checkpoint. Na raiz do kit, rode `bash tests/check-health.sh` e confira as quatro marcas do Check. As sondas cobrem referências válidas com escape, texto com destino inválido, tabelas em citações aninhadas e exemplos com recuo excessivo. O percurso usa fixtures locais e dispensa uma aplicação em execução. Na REVIEW, consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R19 deve medir `0 1 1 1 1`. Rode `tests/run-all.sh` quando faltar uma prova integral válida do mesmo SHA e contexto. [Décima nona REVIEW](40-review-r19.md) · [Checkpoint](checkpoint.md)

### Verificação após R18

Leia os achados 1 e 2 da décima oitava REVIEW e a linha R18 do checkpoint. Na raiz do kit, rode `bash tests/check-health.sh` e confira as quatro marcas do Check. As fixtures locais percorrem a leitura de tabelas externas após blocos citados e a omissão de cópias após autolinks ou HTML inline, tanto isoladas quanto seguidas de tabela legítima. Para a próxima REVIEW, consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R18 deve medir `0 1 1 1 1`. Rode `tests/run-all.sh` quando faltar uma prova integral válida do mesmo SHA e contexto. [Décima oitava REVIEW](40-review-r18.md) · [Checkpoint](checkpoint.md)

### Verificação após R17

Leia os achados 1 e 2 da décima sétima REVIEW e a linha R17 do checkpoint. Na raiz do kit, rode `bash tests/check-health.sh` e confira as quatro marcas. As fixtures locais exercitam os três separadores, a tabela externa, a leitura com zero linhas, a duplicidade e o erro do leitor. Para a REVIEW, consulte `bin/sdd review-base 20261130-sdd-delta-checks` e use `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R17 deve medir `0 1 1 1 1`. Use `tests/run-all.sh` quando faltar prova integral válida do mesmo SHA e contexto. [Décima sétima REVIEW](40-review-r17.md) · [Checkpoint](checkpoint.md)

### Décima sétima REVIEW

Leia os achados 1 e 2 da décima sexta REVIEW e a linha R16 do checkpoint. Na raiz do kit, rode `bash tests/check-health.sh` e confira as três marcas do Check. A sonda deve ler a célula exata após duas linhas recuadas e após os três separadores. O controle com separador dentro do item deve manter a tabela de exemplo no parágrafo citado. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R16 deve medir `0 1 1 1`. Use `tests/run-all.sh` quando faltar prova integral válida do mesmo SHA e contexto. As fixtures são locais. [Décima sexta REVIEW](40-review-r16.md) · [Checkpoint](checkpoint.md)

### Décima sexta REVIEW

Leia os achados 1 e 2 da décima quinta REVIEW e a linha R15 do checkpoint. Na raiz do kit, rode `bash tests/check-health.sh` e confira as marcas de R15 e R14. Após três hífens antes da margem, com espaços ou tabulação, a sonda deve selecionar a célula exata da tabela externa. Após dois hífens no item que começou com código recuado, a cópia isolada deve produzir zero células de R3. Com a tabela real depois da cópia, a sonda deve selecionar exatamente a célula real. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R15 deve medir `0 1 1`. Use `tests/run-all.sh` quando faltar prova integral válida do mesmo SHA e contexto. A regressão usa fixtures locais e dispensa serviços externos. [Décima quinta REVIEW](40-review-r15.md) · [Checkpoint](checkpoint.md)

### Décima quarta REVIEW

Leia o achado 1 da décima terceira REVIEW e a linha R14 do checkpoint. Rode `bash tests/check-health.sh` e confira as marcas de R14 e R13. Na reprodução, a cópia solta após `2.`, o sublinhado antes da margem e o marcador com cinco espaços retornam zero R3. Com a tabela real em seguida, a sonda seleciona a célula exata. `1.` e o sublinhado dentro da margem mantêm a tabela externa. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R14 deve medir `0 1 1`. Use `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Décima terceira REVIEW](40-review-r13.md) · [Checkpoint](checkpoint.md)

### Décima terceira REVIEW

Leia o achado 1 da décima segunda REVIEW e a linha R13 do checkpoint. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R13 deve medir `0 1 1`. Em ambos os exemplos da r12, posicione a tabela na coluna 1 imediatamente após a linha de hífens citada e confirme a célula exata pela sonda `bash tests/check-health.sh`. Os controles mantêm o parágrafo aberto quando o recuo excede o limite de Setext no item, quando os níveis de citação divergem ou quando as crases fazem parte do parágrafo. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Décima segunda REVIEW](40-review-r12.md) · [Checkpoint](checkpoint.md)

### Décima segunda REVIEW

Leia o achado 1 da décima primeira REVIEW e a linha R12 do checkpoint. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R12 deve medir `0 1 1 1 1`. Para repetir a reprodução, use `10. > Exemplo`, seguido por quatro espaços, `>`, cinco espaços e `## Título` na linha abaixo. Posicione o cabeçalho, o separador e R3 na coluna 1 em seguida. Confira zero ocorrências com o exemplo isolado e a célula exata com a tabela real presente. Repita com um espaço após `>` e com uma linha em branco antes da tabela para conferir os casos em que R3 é externa. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Décima primeira REVIEW](40-review-r11.md) · [Checkpoint](checkpoint.md)

### Décima primeira REVIEW

Leia o achado 1 da décima REVIEW e a linha R11 no checkpoint. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R11 deve medir `0 1 1 1`. Para repetir o contraste na saúde, posicione o cabeçalho, o separador e R3 na coluna 1 logo após cada um dos quatro blocos da matriz da r10. Confira a célula única e repita com `10. > Exemplo` como controle de parágrafo aberto. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Décima REVIEW](40-review-r10.md) · [Checkpoint](checkpoint.md)

### Décima REVIEW

Leia os achados 1 e 2 da nona REVIEW e a linha R10 no checkpoint. Consulte `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R10 deve medir `0 1 1`. Para reproduzir o contraste, acrescente uma cópia de R3 no parágrafo de um item numerado e confira a leitura com e sem a linha real. Separe a tabela externa por uma linha em branco para o controle positivo. Na tabela válida dentro do item, insira a linha de hífens após R3 e confira que a célula permanece legível. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Nona REVIEW](40-review-r9.md) · [Checkpoint](checkpoint.md)

### Nona REVIEW

Leia o achado #1 da oitava REVIEW e a linha R9 do checkpoint. Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R9 deve medir `0 1`. Para conferir a jornada de saúde em cópia descartável, acrescente um item numerado com o cabeçalho recuado e o separador no nível externo. A sonda deve continuar verde com R3 real e acusar rc 90 com o exemplo sozinho. Repita com a linha após um título recuado e confira o controle de tabela completa no item. A reprodução usa Bash, AWK e Git do ambiente do kit. Execute `tests/run-all.sh` quando faltar prova válida da mesma árvore e do mesmo contexto conforme o contrato da REVIEW. [Oitava REVIEW](40-review-r8.md) · [Checkpoint](checkpoint.md)

### Oitava REVIEW

Leia o achado #1 da sétima REVIEW e a linha R8 no checkpoint. Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. R8 deve medir `0 1 1 1 1`. Em cópia descartável, acrescente fora da tabela uma linha avulsa com a célula de R3 e confirme que `bash tests/check-health.sh` continua verde. Remova a linha real e confirme rc 90 na leitura da sonda. Obtenha a prova da suíte pelo contrato da REVIEW e rode `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Sétima REVIEW](40-review-r7.md) · [Checkpoint](checkpoint.md)

### Sétima REVIEW

Leia o achado R7 da sexta REVIEW e a linha no checkpoint. Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks` e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks`. O Check R7 deve medir `0 1 1 1`. Para reproduzir o achado, acrescente uma cópia da tabela de R3 em bloco cercado ou indentado num checkout descartável e confira o `--check`, o replay isolado e `bash tests/check-health.sh`. Obtenha a prova da suíte conforme o contrato da REVIEW e execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Sexta REVIEW](40-review-r6.md) · [Checkpoint](checkpoint.md)

### Sexta REVIEW

Leia o relatório da quinta REVIEW e o checkpoint. Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks`. Rode `bash tests/check-health.sh` e confira as duas marcas de R4 e as marcas de R5 e R6. Para repetir o contraste em cópia descartável, troque `| ID |` por `|ID|` no checkpoint da missão e confira o teste de saúde, a validação de forma e o replay isolado de R3. Os casos de célula duplicada, ausente e histórica devem continuar reprovando. Obtenha a prova da suíte pelo contrato da REVIEW e execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. [Quinta REVIEW](40-review-r5.md) · [Checkpoint](checkpoint.md)

### Quinta REVIEW

Leia a [quarta REVIEW](40-review-r4.md) e o [checkpoint](checkpoint.md). Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks` e revalide os Checks. `bash tests/check-health.sh` deve emitir as duas marcas de R4 e a marca de R5. Para repetir o contraste, restaure a célula de R3 de `6ef290c9` em uma cópia descartável e confira o diagnóstico de R5. Obtenha a prova da suíte pelo contrato da REVIEW. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto.

### Quarta REVIEW

Leia a [terceira REVIEW](40-review-r3.md) e o [checkpoint](checkpoint.md). Consulte a base com `bin/sdd review-base 20261130-sdd-delta-checks`. Revalide R3 e execute `bash tests/check-health.sh` para R4. A fixture deve aceitar o total correto com comentário e rejeitar o total obsoleto tanto sozinho quanto ao lado do correto. Obtenha a prova da suíte pelo contrato da REVIEW. Execute `tests/run-all.sh` quando faltar prova válida do mesmo SHA e contexto. A verificação usa Bash e Git em checkout local.

### Terceira REVIEW

Leia a [segunda REVIEW](40-review-r2.md) e o [checkpoint](checkpoint.md). Consulte a base
com `bin/sdd review-base 20261130-sdd-delta-checks` e execute o Check de R3. Na raiz do kit,
`bash tests/check-todo.sh --count TODO.md` deve concordar com a única linha `todo-findings`
de `tests/health-baseline.txt`. A mudança afeta a catraca de `sdd health`.

### Segunda REVIEW

Leia a [primeira REVIEW](40-review-r1.md) e o [checkpoint](checkpoint.md). Consulte a base
com `bin/sdd review-base 20261130-sdd-delta-checks` e revalide R1 e R2 com
`bash tests/check-worker.sh`. A fixture usa GitHub simulado. No cenário de reúso, a REVIEW
mediu `fc441204d1f3fde514976d880a8f4b7ae899d662` e a integração mediu
`6495f1f56142312cb03428a6dd99017b3e277a30`. Confira `local/ci` e o recibo no SHA
da integração. O runner volta a executar `TEST_CMD` no gate.

### Jornadas da QA inicial

Leia o [plano](01-plano.md), o [checkpoint](checkpoint.md) e os três registros acima. Rode os comandos na raiz Git do kit, em um checkout gravável fora de `/tmp`, com Bash, Git, Python 3 e ShellCheck. As fixtures criam o ambiente de teste e simulam o provedor e o GitHub.

1. Rode `bash tests/check-checkpoint.sh --selftest`. Compare o caminho integral `--green <checkpoint>` com `--green <checkpoint> --review <missão>`. Confira a execução na primeira rodada, a justificativa por ID e a reexecução de Check novo, afetado ou com prova insuficiente.
2. Rode `bash tests/check-codex-runner.sh`. Examine a prova original ao longo de três rodadas, a reexecução após lacuna na cadeia e a divergência visível no relatório. Compare o reúso da suíte com o fallback integral quando SHA, árvore, comando ou contexto divergem.
3. Rode `bash tests/check-worker.sh`. No PR simulado, confirme que `review-ci` executa a suíte integral independentemente, publica `local/ci` e emite recibo no SHA exato. Confira que `pr-ready` recusa outro SHA e que a divergência de Check impede a integração mesmo com suíte verde.

## Pendências / Decisions for a Human

A r19 registrou um platô em Error Handling e Test Coverage. A retomada entregou R20 e a r20 publicou nova disposição. [Pendências históricas da r19](40-review-r19.md#pendências--decisions-for-a-human) · [r20](40-review-r20.md#pendências--decisions-for-a-human)

## Riscos e não-feitos

- O Check de R3 usa o contrato de dados do baseline entregue em R20. A sonda anterior que dependia da grafia literal da célula permanece nos registros históricos. [R20](40-review-r20.md#o-que-virou-incremento)
- No piloto I1, as execuções se sobrepuseram. A janela observada do seletivo foi de 1.007,025 s e a do integral foi de 1.005,841 s. O ganho confirmado foi um Check a menos. A medição de I3 usou ensaios sequenciais.
- A comprovação de `local/ci` e do recibo nesta fase usou PR simulado. A verificação no HEAD publicado será feita na integração.
- A cópia ignorada `.sdd-tmpguard-i2-qjLBQa/` identificada em I2 continua no checkout.

## Achados fora de escopo

- A falha intermitente na confirmação do worker consta em «Sensores que faltam». [Achado da r18](40-review-r18.md#achados-fora-de-escopo) · [TODO.md](../../../TODO.md#sensores-que-faltam)

- A seleção da cópia de R3 após citação aninhada e a referência da varredura da r15 constam do backlog da r16. [Achados da r16](40-review-r16.md#achados-fora-de-escopo) · [TODO.md](../../../TODO.md)

- Uma linha de continuação citada entre a abertura do item e o sublinhado Setext ainda faz o leitor omitir a tabela externa. A recorrência foi registrada no item aberto de Contrato e configuração. [Fixture](/tmp/sdd-r13-exec/limite.md) · [Medição](/tmp/sdd-r13-exec/limite.tsv) · [TODO.md](../../../TODO.md#contrato-e-configuração)
- A descrição do controle de R11 e os casos de cerca citada e `<div></div>` constam no [TODO.md](../../../TODO.md).
- A descoberta de rodadas em checkout com colchetes já consta no [TODO.md](../../../TODO.md), com a recorrência desta missão registrada em Contrato e configuração.
- A interferência de `SDD_MUTANT` na oferta da prova e os dois ajustes de texto da primeira REVIEW constam no [TODO.md](../../../TODO.md).
- A cópia do catálogo sem os três guias do `check-hat.sh` voltou a falhar na sonda isolada. A recorrência foi registrada no item existente do [TODO.md](../../../TODO.md).
