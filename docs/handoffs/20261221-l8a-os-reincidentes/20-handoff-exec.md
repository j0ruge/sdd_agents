---
missao: 20261221-l8a-os-reincidentes
fase: EXEC
status: done
sessao: 01a2a81c-ef05-7ab1-9c09-17fea5a89bb2
data: 2026-12-24 10:25
gate: No conteúdo de `7f52e8a583987bcb677d06709920bffd97ed01ef`, `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` retornou rc 0 (`suite green`) em 23 etapas, com 159 sondas do worker, 1075 âncoras do catálogo e 3 casos nativos do Codex que exigem opt-in. As células R8, F4 e R7 deram `1 1 1` na saída das etapas da suíte. O roteiro Bash do F4 deu rc 0. `bash tests/check-todo.sh --anchors TODO.md` conferiu 79 âncoras.
---

# Handoff — EXEC — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O R8 faz a DOCS e o `pr-ready` lerem a checklist marcada como uma só tabela.
Formas ilegíveis mantêm a missão em DOCS e bloqueiam o PR. Um traço na célula de status é pendência.
A suíte passou, as células R8, F4 e R7 deram `1 1 1` e os 24 mutantes direcionados foram detectados.
A QA retoma pelo roteiro do F4 e pelas variantes do R8.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Commit do conserto** `7f52e8a5` — valida a tabela marcada da DOCS.
- **Árvore durante a suíte** alteração do R8 sobre `38256810e611c3e2c14520a15ba5932093bd8c6f`. O conteúdo testado foi commitado em `7f52e8a5`.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` → rc 0 em 23 etapas, 159 sondas do worker, 1075 âncoras do catálogo e 3 casos nativos do Codex pulados por opt-in.
- **E2E** `E2E_CMD` vazio. Os retestes usaram Git local e o PR simulado #412.
- **Sessão anterior interrompida** o boot apontou `.sdd/logs/20261221-l8a-os-reincidentes/QA-20261224-084408-73d1360c.stream.jsonl`. O arquivo existia e o Git abriu limpo.

## O que foi feito

- I1 (#545) · `47ae0d69` — O runner escolhe a última rodada no checkout literal, inclusive com colchetes.
- I2 (#533) · `24f1523f` — O handoff da R8 aponta para os 50 casos e 12 registros de controle. A issue segue aberta.
- I3 (#534) · `01d30f06` — O manual aponta para o guia do worker e conserva os destinos de navegação.
- I4 (#553) · `2b2d1743` — Merges da base oficial preservam o delta com as junções no briefing. Origem alheia ou incerta exige rodada integral.
- I5 (#554) · `c97aeab9` — O aviso de cota do Copilot dispensa disposição nas duas leituras do worker.
- I6 (#555) · `dec93431` — O worker confere todos os trechos propostos pela DOCS no HEAD publicado.
- I7 (#567 e L7e) · `b2b7cafb` — Duas provas independentes para os argumentos de PR e awk e para o lançamento de `sdd run`. A L7e usa o mesmo conserto.
- I8 (#618) · `bb7fceb1` — O Check do planner confere o fechamento antes e depois da retirada do TODO.

### Retorno da QA — F1

- `6e3cdbf9` — O `pr-ready` segue até a comparação dos trechos dos documentos ⛔ quando o relatório conserva blocos de documentos ✅. No reteste do EXEC, o cenário aplicado deu `ready <sha>` e o cenário pendente identificou o trecho de `operations.md` que divergia no local publicado. A suíte também recusou a proposta com caminho fora da checklist.
- `dbac33da` — Restaura a base da fixture entre o F1 e as provas de integração e de CI. A interferência apareceu na primeira reexecução dos Checks e deixou de ocorrer no recorte com as sondas subsequentes.

### Retorno da REVIEW r1 — R1 e R2

- R1 · `89f5f7a5` — No PR simulado #412, o worker devolve `not-ready docs` com o caminho
  do relatório para o arquivo vazio e para o que contém só o cabeçalho. A jornada com todos
  os trechos aplicados, o controle só com `n/a` e o histórico legado continuam verdes.
- R2 · `d5761ae1` — O verificador passou a exigir o título exato da #533 uma vez na seção
  aberta do TODO e procurava `RESOLVED by` no corpo por busca textual. Em cópia isolada, a retirada e a marca
  de resolução saíram de rc 0 para rc 1. Também foram recusados caixa marcada, título duplicado,
  título fora da seção aberta e seção sem marcador. O controle com resolução só no vizinho
  retornou rc 0, assim como o inventário real de 50 casos e 12 controles.

### Retorno da REVIEW r2 — R3 e R4

- R3 · `4c9f4089` — O `pr-ready` devolve `not-ready docs` quando a checklist publicada contém
  `✗` ou `pend`, inclusive ao lado de propostas aplicadas. Com todos os trechos aplicados e a
  checklist regular, retorna o SHA publicado exato. O Check imprimiu `1 1`.
- R4 · `877409a1` — O verificador usa `tests/check-todo.sh --resolved` para identificar uma
  resolução válida em prosa no corpo do item com o título exato da #533. A citação em código
  no item real saiu de rc 1 para rc 0. Em cópia isolada, a retirada do item e a marca em prosa
  deram rc 1, inclusive com uma citação em código no mesmo item. O Check imprimiu `1` e as
  13 sabotagens do diff foram detectadas.

### Retorno da QA — F2

- `ed8b6cf8` — O leitor compartilhado da checklist reaproveita a detecção de cercas do runner
  ao buscar o cabeçalho. O recorte de `tests/check-worker.sh` retornou rc 1 sobre `55d746a9`
  com a nova sonda e rc 0 com a correção. A sonda exige o SHA publicado com a aplicação
  completa e confirma a recusa de um trecho divergente, de um status pendente real e de um
  relatório que só contém o exemplo cercado. O Check do F2 imprimiu `1 1`.
- No bloco de reprodução do F2, `q-applied` e `q-applied-example` retornaram `ready <sha>`
  com rc 0. `q-empty`, `q-header`, `q-pend` e `q-cross` retornaram rc 1 com
  `not-ready docs`. `bash tests/check-todo.sh --anchors TODO.md` conferiu as 69 âncoras.

### Retorno da REVIEW r3 — R5

- `f2eefe97` — O leitor compartilhado aceita até três espaços antes de um delimitador de
  cerca. Com a sonda nova sobre `9bca4f44`, o recorte de `tests/check-worker.sh` retornou rc 1.
  A abertura com quatro espaços encobriu a checklist e o fechamento interno com quatro espaços
  expôs o `pend` ilustrativo. Com a correção, as duas variantes e o controle com cerca de três
  espaços passaram e devolveram o SHA publicado. A suíte manteve as recusas de pendência real
  e de aplicação incompleta. As 18 sabotagens do código e da sonda foram detectadas em cópia isolada.

### Retorno da REVIEW r4 — R6

- `429a8a1e` — O modelo de `45-docs.md` escreve `<!-- sdd:docs-checklist -->` na coluna zero.
  O leitor compartilhado seleciona a tabela logo abaixo, com espaço para linhas em branco.
  Relatórios legados continuam pela busca da primeira tabela elegível, com até três espaços
  de recuo no cabeçalho. Duas marcas geram motivo próprio em DOCS, PR e `pr-ready`.
- Sobre `efd8afbe`, o PR simulado #412 recusou com rc 1 e status `pend` tanto o exemplo
  indentado no relatório legado quanto a tabela anterior à marca no relatório novo. Os recortes
  do worker e dos gates retornaram rc 1 antes do conserto e rc 0 depois. Os dois cenários válidos
  retornaram o SHA publicado. Os controles recusaram marca duplicada, tabela separada por prosa
  ou sem `Status`, pendência real e trecho divergente no destino publicado.
- Os 12 mutantes do R6 foram detectados com `bash tests/check-mutation.sh --only <slug> <sensor>`
  nos respectivos recortes em cópia isolada. O comando da célula R6 imprimiu `1 1` com a sonda
  completa do worker.

### Retorno da QA — F3

- `46973e63` — O leitor compartilhado usa o estado da cerca ao escolher a tabela da DOCS.
  Uma marca cercada aciona a busca legada quando é a única no relatório. Todas as ocorrências
  continuam contando para o diagnóstico de duplicidade.
- Em `c3a32450`, o bloco do F3 no `30-handoff-qa.md` e o recorte da nova sonda retornaram rc 1.
  Com a marca cercada, o worker devolveu `ready` para o HEAD publicado, apesar do status
  `pend` na checklist real.
- No reteste do bloco do F3, as duas variantes retornaram rc 1 com `not-ready docs`, o status
  `pend` e o SHA publicado de cada versão. O bloco retornou rc 0. O Check do F3 imprimiu
  `1 1` e os gates DOCS e PR mantiveram o diagnóstico de marca duplicada.

### Retorno da REVIEW r4 — R7

- `1767f1b6` — O leitor compartilhado verifica a linha imediatamente após o cabeçalho da
  checklist marcada e exige uma célula separadora por coluna. A missão permanece em DOCS com
  diagnóstico de tabela ilegível se o separador faltar, tiver texto ou tiver largura diferente.
- Em `7920c90793d6ec37e989226503dac3bffd5e397b`, os recortes de `bash tests/check-gates.sh` e
  `bash tests/check-worker.sh` retornaram rc 5 e rc 1 com as novas sondas. DOCS informou `drift checklist complete`
  e `pr-ready` devolveu `ready` para a variante sem separador. Com o conserto, o reteste no
  PR simulado #412 retornou `ready <sha>` para o relatório válido, rc 1 com `pend` para a
  pendência real e rc 1 com `not-ready docs`, checklist ilegível e SHA para o relatório sem separador.
- Dez alterações no leitor produziram onze execuções vermelhas. As três reaplicações pelo
  catálogo também foram detectadas. Os controles íntegros passaram antes e depois de restaurar
  o leitor. Os resultados por caso
  estão nas entradas R7 de [checkpoint-notas.md](checkpoint-notas.md).

### Retorno da QA — F4

- `550a44e7` — O leitor compartilhado emite `N|` quando a checklist marcada tem cabeçalho
  e separador, mas nenhuma linha de dados. A regressão mede o diagnóstico e a fase, além
  dos controles de tabela preenchida, status em branco e relatório legado sem marca.
- Na base `f884736905a3e15d40c880ba3185f5a69778b371`, o bloco Bash do F4 do handoff de QA
  retornou rc 1 e a variante `sem-linhas` avançou para `PR`. Em um recorte da seção DOCS de
  `bash tests/check-gates.sh` com a fixture Git do F4, as duas novas asserções falharam
  e o controle preenchido passou.
- Em `550a44e791c850c4bb3ca0eb8dd8e2f51bf96fb5`, o mesmo bloco retornou rc 0. As variantes
  `sem-linhas` e `sem-separador` permaneceram em `DOCS` com diagnóstico de checklist ilegível.
  A variante `completa` avançou para `PR`. O recorte passou e a célula F4 deu `1 1 1`
  na suíte completa.
- No PR simulado #412, o reteste de `bin/sdd-worker pr-ready <diretório-da-missão> 412`
  devolveu `ready <sha>` com rc 0 para a tabela preenchida. As outras duas variantes
  devolveram rc 1, `not-ready docs`, diagnóstico de checklist ilegível e o SHA publicado.

### Retorno da REVIEW — R8

- `7f52e8a5` — A marca aceita recuo de zero a três espaços e espaços ou tabs no fim.
  A tabela exige uma única coluna `Status`, um separador logo após o cabeçalho e linhas
  de dados contíguas com a largura do cabeçalho. A barra escapada fica na célula.
  Cercas em listas preservam o escopo até o fechamento ou a saída do item.
- Em `38256810e611c3e2c14520a15ba5932093bd8c6f`, a suíte de base passou. Com as novas sondas, o recorte de DOCS deu rc 15
  e o recorte do worker deu rc 1. No PR simulado #412, o leitor anterior liberou o traço
  no status, a tabela partida e as marcas com recuo ou espaço final. O leitor corrigido
  recusou as quatro variantes no SHA publicado. O controle com barra na célula deu `ready`
  no SHA publicado, com os trechos propostos aplicados. As sondas adicionais também
  ficaram vermelhas quando a marca dentro da cerca em lista liberava a checklist do
  exemplo, ou quando a cerca sem fechamento escondia a marca real depois da lista.
- A matriz adicional mediu 51 relatórios nos dois modos do leitor. Houve 76 divergências
  na base e zero com o R8. Os 45 relatórios versionados conservaram exatamente a saída
  nos dois modos. O roteiro F4 repetiu `PR`, `DOCS` e `DOCS`.
- `tests/check-mutation.sh --only` detectou os 24 mutantes selecionados nos recortes
  das sondas de DOCS e `pr-ready`, com controle íntegro em cada chamada, grupo próprio,
  teto de 90 s e 256 MiB de memória virtual. As degradações por linha usaram recortes
  de até 45 s com o mesmo teto de memória e restauração por cópia. Os casos estão nas
  notas de execução do R8.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Comando e saída esperada de cada prova funcional. |
| [record-I2.md](record-I2.md) | Inventário da R8 e lacunas discriminadas por caso e controle. |
| [check-r8-record.py](check-r8-record.py) | Prova do inventário e do estado aberto da #533 no TODO. |
| [Guia do worker](../../worker.md) | Operação da campanha e do worker. |
| [Receita do planner](../../../agents/sdd-planner.md#check-for-closing-a-todo-item) | Verificação do título, do histórico e da prova funcional. |

Os registros abaixo preservam o vínculo entre o título, o conserto e o Check. Na receita do
planner, use o commit do registro como `record` e o comando da célula indicada do checkpoint,
com asserção sobre a saída esperada, como `functional_check`. O I7 tem duas asserções na mesma célula.
A conferência do vínculo histórico aceitou os oito títulos com os itens presentes e após sua
retirada simulada em cópia do TODO. Os Checks do checkpoint mediram as provas funcionais.

| Check | Título exato no TODO | Conserto | Commit do registro |
|---|---|---|---|
| I1 | A busca da rodada falha com colchetes no caminho do checkout | `47ae0d69` | `ff92799d` |
| I3 | O manual do pipeline acumula o guia completo do worker | `01d30f06` | `fa4cbbd1` |
| I4 | O `sdd review-base` pede rodada inteira depois de um merge da base, e o dono quer só o delta | `2b2d1743` | `96f0402e` |
| I5 | O `review-findings` lê o "sem cota" do Copilot como achado, e o `pr-ready` espera uma disposição | `c97aeab9` | `d113a85d` |
| I6 | O `pr-ready` responde `ready` com linhas `⛔` do `45-docs.md` ainda sem aplicar | `dec93431` | `d6041edd` |
| I7 | O `/sdd-worker` chamado com argumento entrega o trecho do `sdd run` com o `$1` trocado | `b2b7cafb` | `62a3669c` |
| I7 | O argumento do `/sdd-worker` reescreve os `$N` dos blocos bash | `b2b7cafb` | `62a3669c` |
| I8 | Um Check que lê um item do `TODO.md` fica vermelho depois do pós-merge | `bb7fceb1` | `50c27ae3` |

## Boot da próxima fase

Leia [00-missao.md](00-missao.md), [01-plano.md](01-plano.md) e
[checkpoint.md](checkpoint.md) nesta ordem. Na raiz do kit, com Bash, Git, Python 3 e jq,
rode `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` e
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`.

Repita a jornada abaixo do F4 depois do R8. Em seguida, confira a célula R8 e os casos
`closed DOCS checklist` em `tests/check-gates.sh`. Traços e linhas com `pend` citam
o status e mantêm a fase em DOCS. Confira também as marcas dentro e depois de cercas
em listas. Linhas sem barra inicial, tabelas partidas, larguras
incorretas ou duas colunas `Status` produzem diagnóstico de checklist ilegível. O controle
com barra escapada e o relatório legado válido chegam a PR.

No `tests/check-worker.sh`, os casos `docs-closed-*` usam o PR simulado #412. Confira rc 1 com
`not-ready docs` e o SHA publicado, tanto nas pendências quanto na tabela partida e nos casos de cerca em lista. O controle
`docs-closed-escaped-verified` deve devolver exatamente `ready <sha>`, com rc 0.

Comece pelo [F4 do handoff de QA](30-handoff-qa.md#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada).
Execute o bloco Bash na raiz. Confira `PR` para `completa` e `DOCS` com diagnóstico de
checklist ilegível tanto para `sem-linhas` quanto para `sem-separador`. A célula F4 deve
imprimir `1 1 1`. No PR simulado #412, confira os mesmos três relatórios em `pr-ready`,
com o SHA publicado em cada resposta.

Para revalidar o R7, consulte o [achado 1 da REVIEW r4](40-review-r4.md#achados-da-rodada). Em
`bash tests/check-gates.sh`, confirme a recusa da tabela marcada sem separador e a permanência
em DOCS. Em `bash tests/check-worker.sh`, o mundo `docs-marked-no-separator` deve retornar rc 1
com `not-ready docs`, `has no readable drift checklist` e o SHA publicado no PR simulado #412.
A sonda `pr-ready reads the checklist under its marker` repete a jornada válida e os controles
anteriores. As três asserções da célula R7 devem imprimir `1 1 1`.

Em seguida, percorra o [F3 do handoff de QA](30-handoff-qa.md#f3--pr-ready-aceita-a-checklist-de-um-exemplo-cercado)
no PR simulado #412. Execute o bloco a partir da raiz. Confira `not-ready docs` com `pend` e
o SHA publicado tanto em `qa-exemplo-legado` quanto em `qa-exemplo-marcado`. Execute também
a célula F3, que reúne a regressão e os controles de leitura da marca.

Para o R6 no PR simulado #412, em `bash tests/check-worker.sh`, a asserção
`pr-ready reads the checklist under its marker` verifica o SHA publicado nos mundos
`docs-marked` e `docs-legacy-indented-table`. Confira as recusas de duas marcas, de uma marca
separada da tabela, de status realmente pendente e do segundo trecho divergente de
`contract.md`. Em `bash tests/check-gates.sh`, confirme a leitura da tabela marcada e o
motivo de duplicidade em DOCS e em PR, inclusive quando a segunda marca está num exemplo.
Os dublês de GitHub e os repositórios temporários são montados pelos próprios testes.

No PR simulado #412, repita as duas variantes do achado 1 de
[40-review-r3.md](40-review-r3.md#achados-da-rodada). Busque em `bash tests/check-worker.sh`
as duas marcas da célula R5. Os mundos `docs-indented-open`, `docs-indented-close` e
`docs-valid-indented-fence` exigem `ready <sha>` com o SHA publicado. As fixtures usam
`gh` simulado e criam o repositório temporário na própria sonda.

No mesmo PR simulado, repita o bloco do
[F2 do handoff de QA](30-handoff-qa.md#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs).
O cenário `q-applied-example` deve retornar `ready <sha>` com o SHA publicado. Em
`tests/check-worker.sh`, confira também os diagnósticos quando a checklist real tem pendência,
quando falta um trecho e quando o relatório contém apenas o exemplo.

Repita o [F1 do handoff de QA](30-handoff-qa.md#f1--pr-ready-com-propostas-de-documentos-com-status-mistos)
e as sondas R1 e R3 em `tests/check-worker.sh`. Confira `ready <sha>` com todos os trechos
aplicados e `not-ready docs` com trecho pendente, relatório vazio, checklist só com cabeçalho
ou status pendente na checklist. Para R2 e R4, rode
`python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py`.
O rc 0 exige o inventário fiel e o título aberto sem resolução. Em cópia isolada, cite
`` `RESOLVED by 24f1523f` `` em código no corpo do item e confira rc 0. Repita com a marca
em prosa ou com o item retirado e confira rc 1 em cada caso.

Use os cenários em `tests/check-gates.sh` e `tests/check-worker.sh` para percorrer `review-base`,
`review-briefing`, `review-findings`, `pr-ready` e a renderização de `/sdd-worker` em checkout e PR
simulados. Confira a seleção da rodada no diretório literal, a junção de merges oficiais, a recusa
para merge alheio, o aviso de cota e a aplicação parcial da DOCS. Para I7, confira as duas provas
e leve à L7e o SHA compartilhado. Para I8, rode
`python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup`.
O teste usa um repositório Git temporário.

## Pendências / Decisions for a Human

- O operador da rodada final de mutação recebe as lacunas da #533 em
  [record-I2.md](record-I2.md#pendências-para-a-rodada-final-de-mutação). M01–M50 e C01–C05/C07–C11
  ainda carecem de comando completo, SHA executado, rc e saída. C06 e C12 têm o comando relatado
  e ainda carecem de SHA executado, rc e saída. Toda nova execução precisa de procedência própria.
- Depois da integração, o operador decide a retirada dos itens com prova, ajusta a catraca e
  sincroniza o espelho conforme a campanha.

## Riscos e não-feitos

- A marca tem grafia literal. Outras grafias continuam como texto comum e a leitura legada continua disponível.
- A receita de I8 exige o conserto e o registro como ancestrais de HEAD. Fluxos com squash
  precisam de prova de integração adequada ao seu histórico.
- A DOCS recebe a proposta de adequação de `.claude/rules/anatomia-do-agente.md` para as mudanças
  de revisão e fechamento, assim como o registro no `KAIZEN_LOG.md`.

## Achados fora de escopo

O R8 encerrou sem novos achados fora de escopo.

A primeira execução da suíte com o conserto do R7 registrou `QA EXEC REVIEW` no teste que exige
`QA EXEC REVIEW DOCS` para verificar o fechamento de QA sem sessão. O recorte repetido três
vezes com a base e três com o conserto registrou as quatro fases em todas as execuções. A suíte
completa passou na repetição. O registro está no [TODO.md](../../../TODO.md), em **Sensores que
faltam**. O ajuste da catraca pertence à etapa da campanha indicada no plano.

O R5 encerrou sem novos achados fora do escopo.

Os achados 3 e 4 da REVIEW r2 seguem na seção aberta do [TODO.md](../../../TODO.md).
