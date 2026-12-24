---
missao: 20261221-l8a-os-reincidentes
fase: EXEC
status: done
sessao: 01a2a8fb-870d-7de0-9ee1-294eea1d7491
data: 2026-12-24 14:17
gate: "No conteúdo de `cc10ef9553c65f1ae36b14b3f77ddb004b0b4ed8`, `bash tests/run-all.sh` deu rc 0 em 23 etapas e as duas asserções da célula F6 deram `1 1` na saída dessas etapas. `bash tests/check-todo.sh --anchors TODO.md` conferiu 79 âncoras sem desvios."
---

# Handoff — EXEC — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O F6 detecta marcas duplicadas em cercas após `-`, `+` e `*` isolados. O runner mantém
a fase em `DOCS` e o worker recusa o PR simulado #412 com o SHA publicado.
A suíte passou em 23 etapas. QA começa pelo F6 e pelos controles registrados.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Commit do conserto** `cc10ef95` — detecta marca duplicada após marcador de lista não ordenada.
- **Árvore durante a suíte** alterações do F6 sobre `1691caaa096b33c5d01bf538be25d34d5fa4c1b4`, commitadas em `cc10ef95`.
- **Suíte** `bash tests/run-all.sh` → rc 0 em 23 etapas, 175 sondas do worker e 1075 âncoras do catálogo.
  Os três casos nativos do Codex exigem opt-in.
- **E2E** `E2E_CMD` vazio. As jornadas usaram Git local e o PR simulado #412.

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

### Retorno da REVIEW r5 — R9

- `064ecafd` — A busca legada e a contagem de marcas usam o mesmo leitor de cercas em listas.
  A tabela do exemplo fica fora da busca legada. A marca em cerca aninhada conta pela
  margem do item, e duas ocorrências recusam o relatório nos dois verbos.
- Em `04678a15da131db7c07b4210ff49e883c6b6be0c`, a suíte de base passou. Os recortes F4 com
  as novas asserções deram rc 3 cada antes da alteração do leitor. Ambos liberaram os
  dois relatórios do achado e recusaram, no controle inverso, a checklist legada completa
  precedida de exemplo pendente. Com o conserto os dois recortes deram rc 0.
- O leitor produziu a mesma saída nos dois modos para os 45 relatórios versionados
  antes e depois do R9. O roteiro F4 repetiu as fases `PR DOCS DOCS`.
- As degradações da função compartilhada e da guarda legada usaram cópias protegidas por
  grupo de processos próprio, prazo de 8 s e teto de 256 MiB por chamada. Os 11 casos
  passaram no controle íntegro e após a restauração por cópia. O mutante correspondente
  do catálogo também fez a sonda legada ler a tabela de exemplo.
- As duas âncoras do TODO deslocadas pela nova matriz em `tests/check-worker.sh` foram
  reposicionadas. O verificador conferiu as 79 âncoras.

### Revalidação do gate de QA após o R9

- Em `1a02b340b9c04c40970abdb7655a1e131a22372c`, `bash tests/check-todo.sh --anchors TODO.md`
  encontrou dois desvios. O reteste de QA deslocou a consulta ao cadastro de bugs do F1
  e a condição da variante marcada do F3 no [handoff de QA](30-handoff-qa.md).
- `00a33946` — As referências do TODO agora apontam para a linha 197 do F1
  e a linha 480 do F3. `bash tests/check-todo.sh --anchors TODO.md` conferiu 79 âncoras,
  sem desvios. `tests/run-all.sh` deu rc 0, com 23 etapas.
- Os 21 incrementos já estavam em `done`. A avaliação do gate de QA pode retomar
  com o [reteste registrado](30-handoff-qa.md) e repetir `tests/run-all.sh` na raiz.

### Retorno da QA — F5

- `4bdd6a0a` — O leitor compartilhado registra a margem do item quando a linha contém só
  o marcador ordenado. A cerca que inicia o item entra na contagem de marcas da checklist.
- Antes da correção, os testes rodaram até a matriz do F5 em `5e82d3f0feda181f35745c774ab6a6bc149780b0`.
  A fase avançou para `PR`, `why DOCS` informou checklist concluída e
  `pr-ready` devolveu rc 0 com o SHA simulado. Os recortes retornaram rc 1.
- Na suíte verde, a fase ficou em `DOCS`. `why DOCS` e `pr-ready` citaram
  `has multiple sdd:docs-checklist markers`. No PR simulado, o worker retornou rc 1
  com `not-ready docs` e o SHA publicado. As três asserções da célula F5 deram `1 1 1`.
- Os controles passaram com a marca duplicada após um item com texto, com a cerca sem
  marca após `10.` e com a grafia repetida em código recuado fora de lista.
  O runner também conferiu que um marcador vazio preserva o parágrafo anterior.
- A atualização das 14 referências deslocadas do TODO deixou as 79 âncoras válidas.

### Retorno da QA — F6

- `cc10ef95` — O leitor compartilhado passa a registrar a margem de um item que começa
  com `-`, `+` ou `*` isolado. O manual do pipeline e o guia do worker documentam que
  a checagem de duplicidade inclui cercas nesses itens.
- No HEAD de partida `1691caaa096b33c5d01bf538be25d34d5fa4c1b4`, os recortes das duas suítes até as asserções do
  F6 deram rc 1. Os três marcadores produziram fase `PR`, `DOCS: drift checklist complete`
  e `ready <sha>` com rc 0.
- Na suíte verde, `phase` devolveu `DOCS` e `why DOCS` informou
  `has multiple sdd:docs-checklist markers` nas três variantes. O `pr-ready` devolveu
  rc 1 e `not-ready docs` com o mesmo motivo e o SHA publicado no PR simulado #412.
  As duas asserções da célula F6 deram `1 1`.
- Os controles passaram antes e depois do conserto. Um item `- Example` com marca
  duplicada foi recusado. Um item `-` com cerca sem marca e um `+` isolado após
  um parágrafo permitiram avançar. Os casos anteriores do F5 também passaram.
- Duas referências do TODO acompanharam o deslocamento de linhas no teste do worker.
  O verificador conferiu as 79 âncoras.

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
rode `bash tests/run-all.sh` e
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`.

Comece pela célula F6 do checkpoint e pelo roteiro da QA. Confira `DOCS` e o motivo
de duplicidade em cada variante com `-`, `+` e `*` isolados. Repita a recusa com
rc 1 e o SHA publicado no PR simulado #412, além dos controles de item com texto,
cerca sem marca e parágrafo.
[Roteiro do F6](30-handoff-qa.md#f6--marca-duplicada-em-cerca-após-marcador-de-lista-não-ordenada)

Repita a célula F5 do checkpoint e o roteiro da QA. O relatório que começa com
`10.` e contém duas marcas deve manter a fase em `DOCS`. Confira o diagnóstico em `sdd why` e
a recusa de `pr-ready` com rc 1 e o SHA do PR simulado #412. Repita também os três
controles do F5. As fixtures das duas suítes montam os repositórios e o PR localmente.
[Roteiro do F5](30-handoff-qa.md#f5--marca-duplicada-em-cerca-após-marcador-de-lista-ordenada)

Repita a célula R9 para conferir os [dois achados da REVIEW r5](40-review-r5.md#achados-da-rodada).
Em `bash tests/check-gates.sh`, confirme a fase `DOCS` e o status `pend` quando a checklist
legada segue uma tabela de exemplo cercada em lista. Para a dupla marca em cerca aninhada,
confirme `DOCS` com `multiple sdd:docs-checklist markers`. Um exemplo com `pend` segura a fase,
mesmo com a checklist concluída. Com o exemplo em `✅`, a checklist concluída chega a PR.

Em `bash tests/check-worker.sh`, os mundos `docs-list-fence-*` exercitam o PR simulado #412.
Confira as mesmas duas recusas, com rc 1, diagnóstico e SHA publicado. Os controles de
checklist legada concluída e marca única válida devem retornar exatamente `ready <sha>`.
Confirme também a recusa da marca duplicada em cerca de primeiro nível e em código recuado
fora de lista. A célula R9 deve imprimir `1 1 1 1`.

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

F5, R8 e R9 encerraram sem novos achados fora de escopo.

A primeira execução da suíte com o conserto do R7 registrou `QA EXEC REVIEW` no teste que exige
`QA EXEC REVIEW DOCS` para verificar o fechamento de QA sem sessão. O recorte repetido três
vezes com a base e três com o conserto registrou as quatro fases em todas as execuções. A suíte
completa passou na repetição. O registro está no [TODO.md](../../../TODO.md), em **Sensores que
faltam**. O ajuste da catraca pertence à etapa da campanha indicada no plano.

O R5 encerrou sem novos achados fora do escopo.

Os achados 3 e 4 da REVIEW r2 seguem na seção aberta do [TODO.md](../../../TODO.md).
