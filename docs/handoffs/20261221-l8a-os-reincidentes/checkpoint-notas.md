# Notas de execução — Os reincidentes

> **Append-only.** Uma linha por evento; nunca reescreva o arquivo, nunca o releia inteiro.
>
> Este arquivo nasceu em `20260904-a-dieta-de-contexto`, separado do `checkpoint.md` por medição:
> as notas eram **69% daquele arquivo** (67 166 B de 97 865 B em `20260901-o-revisor-so-acha`), e
> aquele arquivo era **44,7% de tudo que a missão releu** — 160 leituras, 1 114 571 B. Enquanto
> tabela e notas dividiam o arquivo havia um piso mecânico: em sessão headless o `Edit` exige um
> `Read` prévio, então toda sessão que atualizasse a tabela pagava o arquivo inteiro. Separadas,
> escrever nota é `>>` e custa **zero leitura**.
>
> O prompt de boot **inlina as últimas 10 notas** (`BOOT_NOTES_TAIL` no `bin/sdd`) e manda
> explicitamente **não abrir este arquivo**. Se você precisa de uma nota mais antiga, ela é
> história — e história se lê no `git log`, não no boot de toda sessão.

## Notas de execução

> Uma linha por evento relevante: bloqueio, decisão tomada, desvio do plano com justificativa.
> É o que a próxima sessão lê para não repetir um erro que já custou caro.


> **Toda vez que um humano precisou entrar na linha** — um `sdd retry`, um conserto à mão, um
> `BLOCKED` assumido — sai uma linha com o marcador `intervention:`. É a **narrativa** do que o
> humano fez. O **número** de intervenções o `sdd autonomy --by-mission` lê do ledger, em
> `launch(es)` (`run_id` distintos — cada `sdd run`/`sdd retry`), e imprime estas notas ao lado
> como `intervention note(s)`. Medido em 2026-08-28: a missão de três lançamentos tinha zero
> notas — o contador não pode depender de alguém lembrar de escrever; a narrativa, sim, e é a
> única fonte que diz o que o humano *fez*.
>
> ⚠️ O marcador é **inglês e minúsculo**, como `pending`/`done`/`blocked`: é contrato, não prosa.
> O texto depois dos dois-pontos vai no idioma do `OUTPUT_LANG`, como o resto deste arquivo.
> Só conta quando abre a linha — `intervention` no meio de uma frase é prosa e não é contado.
>
> Desde 2026-09-03 o **runner escreve a linha sozinho** quando é ele quem recebe a mão do humano —
> `sdd run --phase X`, `sdd retry`, `--budget-override` — **e só na volta que abre sessão** (uma
> volta parada antes dela, por PLAN, carimbo, teto ou no-work, não grava nota), e a commita sozinha,
> na hora, para a árvore chegar limpa ao gate da fase seguinte. A linha escrita à mão continua valendo para o que
> o runner não vê: conserto manual, `BLOCKED` assumido. Fase feita à mão tem comando:
> `sdd note-manual <missão> <FASE>` escreve a nota e a linha `manual` do ledger, que não gradua
> nada — escrita só aqui, a fase não existe para o ledger. `sdd approve` não
> escreve nenhuma: aprovar o plano é o gate humano desenhado, não uma entrada na linha. A nota
> diz o que o runner **sabe** ("forçada pela CLI"), nunca quem estava na CLI: outro agente com
> shell entra pela mesma porta, e o runner não distingue — medido em 2026-09-03.
>
> O exemplo abaixo mora **dentro** desta citação de propósito: o `>` quebra o casamento com
> `^[[:space:]]*-`, e sem ele o exemplo era contado verbatim — todo checkpoint recém-instanciado
> nascia devendo uma intervenção fantasma ao instrumento que mede autonomia. Copie a forma para
> fora da citação ao registrar uma intervenção de verdade.
>
> - intervention: <o que o humano teve de fazer> — <fase> — <custo, se houver>


- 2026-12-22 02:42 · `I1` (#545) · Na base `d6235043`, `tests/run-all.sh` retornou 0. Antes do conserto, a prova focal mostrou que `sdd review-base` devolvia `full — no earlier round` com a r10 commitada em `kit [a]`. Com `47ae0d69`, o Check retornou `1` e a suíte completa terminou verde. Três casos nativos do Codex foram pulados pelo opt-in da suíte. As 67 âncoras do TODO conferiram.
- 2026-12-22 03:47 · `I2` (#533) · Na base `ff92799d`, `tests/run-all.sh` retornou 0. O Check retornou 1 com o inventário e sem vínculo no handoff da R8. Com o vínculo em `24f1523f`, retornou 0 e conferiu 50 sabotagens, 12 registros de controle e sete controles negativos. A suíte completa passou em 23 etapas, com 142 sondas do worker e três casos Codex skipped pelo opt-in. As 67 âncoras do TODO conferiram. A #533 segue aberta pelas lacunas da execução original registradas em `record-I2.md`.
- 2026-12-22 04:57 · `I3` (#534) · Na base `278a9e1b`, `tests/run-all.sh` retornou 0. As asserções de documentação do worker retornaram 1 antes da extração, com os 15 vínculos ausentes, e 0 com o guia em `01d30f06`. Em cópia, retirar o heading de prontidão foi detectado nas duas referências que mantiveram seus links. O Check retornou `1` e a suíte completa passou em 23 etapas, com 143 sondas do worker e três casos Codex skipped pelo opt-in. As 67 âncoras do TODO conferiram.
- 2026-12-22 06:26 · `I4` (#553) · Na base `fa4cbbd1`, `tests/run-all.sh` retornou 0. As duas provas focais ficaram vermelhas antes do conserto, quando o runner devolvia `full` para merges oficiais e o worker não recebia as junções. Com `2b2d1743`, o Check retornou `1 1` e a suíte completa passou em 23 etapas, com 144 sondas do worker e três casos nativos do Codex skipped pelo opt-in. A primeira execução após o conserto detectou duas âncoras deslocadas no catálogo. Após o ajuste, as 1.040 entradas do catálogo e as 67 âncoras do TODO conferiram. A adequação de `.claude/rules/anatomia-do-agente.md` fica para proposta em DOCS, conforme a fronteira do plano.
- 2026-12-22 07:47 · `I5` (#554) · Na base `96f0402e`, `tests/run-all.sh` retornou 0. Antes do conserto, `bash tests/check-worker.sh` retornou 1 porque o inventário classificava o aviso como achado e o `pr-ready` exigia disposição da revisão `6450909798`. Com `c97aeab9`, o Check retornou `1` e a suíte passou em 23 etapas, com 145 sondas do worker e três casos nativos do Codex skipped pelo opt-in. As 1.040 âncoras do catálogo e as 67 do TODO conferiram.
- 2026-12-22 09:02 · `I6` (#555) · Na base `d113a85d`, `tests/run-all.sh` retornou 0. A regressão focal retornou rc 1 antes do conserto, quando o worker liberava o PR com trechos pendentes, aplicação parcial ou o relatório retirado. Em `dec93431`, o Check imprimiu `1` e a suíte passou em 23 etapas, com 146 sondas do worker e três casos nativos do Codex skipped pelo opt-in. Propostas ambíguas exigem uma âncora explícita. As 1.040 âncoras do catálogo e as 67 do TODO conferiram.
- 2026-12-22 10:16 · `I7` (#567 e L7e) · Na base `d6041edd`, `tests/run-all.sh` retornou 0. Com a grafia antiga, `bash tests/check-worker.sh` retornou 1 e detectou a troca dos argumentos do PR, a perda da causa no awk e o lançamento de `request-word` em vez de `launch-mission`. Em `b2b7cafb`, o Check retornou `1 1`. A suíte completa passou em 23 etapas, com 149 sondas do worker e três casos nativos do Codex pulados pelo opt-in. As 1.040 âncoras do catálogo e as 67 do TODO conferiram. Os dois títulos do TODO receberam o mesmo SHA.
- 2026-12-22 11:39 · `I8` (#618) · Na base `62a3669c`, `tests/run-all.sh` retornou 0. Com a regressão adicionada, a prova focal retornou 1 pela ausência da receita. Em `bb7fceb1`, retornou 0 com dois estados aceitos e oito controles recusados. Em `50c27ae3`, a suíte passou em 23 etapas com 149 sondas do worker e três casos nativos do Codex pulados pelo opt-in. Os oito Checks do checkpoint passaram. A conferência histórica aceitou os oito títulos do lote antes e depois da retirada simulada em cópia. As 67 âncoras do TODO e as 1.040 do catálogo conferiram.
- 2026-12-22 13:02 · `F1` · Reprodução em `30-handoff-qa.md` (§ F1). No HEAD `3fbaf2c1`, o `pr-ready` liberou o controle e recusou indevidamente o PR com o trecho aplicado ao conservar a proposta de um documento ✅ no relatório. O cenário com o trecho pendente recebeu o mesmo diagnóstico genérico. `tests/run-all.sh` e os oito Checks da entrega passaram.
- 2026-12-22 18:05 · `F1` · Na base `04c535e1`, `tests/run-all.sh` retornou 0. A reprodução da QA e o recorte de `tests/check-worker.sh` retornaram 1 antes do conserto, com as duas asserções novas vermelhas. Em `6e3cdbf9`, as duas asserções passaram. A primeira reexecução detectou que a fixture do F1 interferia nas sondas seguintes. Com a restauração da base da fixture em `dbac33da`, a reprodução retornou 0, o trecho aplicado liberou o SHA publicado e o trecho pendente recebeu a recusa específica de divergência. A célula F1 retornou `1 1` e os nove Checks passaram. A suíte completa passou em 23 etapas, com 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in. As 67 âncoras do TODO e as 1.040 do catálogo conferiram.
- 2026-12-22 19:35 · `F1` · No SHA `1e3ff426868ac52071950b96d84bca9e45041c57`, o reteste do PR simulado #412 pelo bloco de `30-handoff-qa.md` retornou rc 0. O trecho aplicado liberou o SHA publicado e o pendente foi recusado com a divergência em `operations.md`. `tests/run-all.sh` retornou rc 0 em 23 etapas, com 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in. Os nove Checks passaram e a célula F1 imprimiu `1 1`.
- 2026-12-22 21:06 · `R1` · REVIEW r1, achado 1 (I6). No PR simulado 412, o relatório publicado vazio liberou o SHA com dois destinos pendentes. A prova exige a recusa do relatório sem checklist e a jornada da aplicação.
- 2026-12-22 21:06 · `R2` · REVIEW r1, achado 2 (I2). Em cópia, a retirada da #533 e a marcação de resolução sem evidência original conservaram rc 0. A prova exige o item aberto e sem resolução enquanto houver lacunas.
- 2026-12-22 22:04 · `R1` · R1 sabotage: contador → rc 1, FAIL  pr-ready checks every proposed excerpt at the PR head.
- 2026-12-22 22:04 · `R1` · R1 sabotage: sentinela → rc 1, docs-header-only: rc 0.
- 2026-12-22 22:04 · `R1` · R1 sabotage: leitura de N → rc 1, docs-empty-report: rc 0.
- 2026-12-22 22:04 · `R1` · R1 sabotage: retorno da recusa → rc 1, docs-empty-report: rc 0.
- 2026-12-22 22:04 · `R1` · R1 sabotage: relatório vazio → rc 1, docs-empty-report: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: publicação do vazio → rc 1, docs-empty-report: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: asserção do vazio → rc 1, docs-empty-report: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: relatório só com cabeçalho → rc 1, docs-header-only: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: publicação do cabeçalho → rc 1, docs-header-only: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: asserção do cabeçalho → rc 1, docs-header-only: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: decisão da sonda → rc 1, FAIL  pr-ready refuses a published DOCS report without a checklist.
- 2026-12-22 22:04 · `R1` · R1 sabotage: marca verde da sonda → contagem da célula R1 ficou 0 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: geração do controle n/a → rc 1, docs-not-applicable: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: publicação do controle n/a → rc 1, docs-not-applicable: rc 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: asserção do controle n/a → rc 1, docs-not-applicable: rc 0.
- 2026-12-22 22:04 · `R1` · R1 sabotage: base da reprodução → rc 1, docs-before-truncation: expected.
- 2026-12-22 22:04 · `R1` · R1 sabotage: conferência dos destinos pendentes → rc 1, docs-before-truncation: expected.
- 2026-12-22 22:04 · `R1` · R1 sabotage: limpeza do acumulador → rc 1, diagnostic from the previous probe.
- 2026-12-22 22:04 · `R1` · R1 sabotage: ramo vermelho da sonda → a repetição contra a recusa desativada perdeu o vermelho e a célula passou a contar 0 1.
- 2026-12-22 22:04 · `R1` · R1 sabotage: restauração da âncora anterior do mutante `DOCS_no_status_column_complete` → o controle focal retornou 1 com o alvo intacto. A âncora nova altera a decisão do gate DOCS e a prova de merge conserva a recusa.
- 2026-12-22 22:04 · `R1` · Na base `3e7e09df`, `tests/run-all.sh` retornou 0. O recorte da fixture do PR 412 retornou 1 antes do conserto porque o relatório vazio e o relatório só com cabeçalho liberaram seus SHAs. Em `89f5f7a5`, ambos receberam `not-ready docs` com o caminho e o SHA publicado. A jornada com os trechos aplicados, o controle somente com `n/a` e o histórico legado passaram. A célula R1 imprimiu `1 1`. A suíte completa retornou 0 em 23 etapas, com 152 sondas do worker e 3 casos nativos do Codex pulados pelo opt-in. As 67 âncoras do TODO e as 1.040 do catálogo conferiram. Sabotagens em cópia isolada com grupo próprio, prazo e limite de memória.
- 2026-12-22 23:44 · `R2` · R2 sabotage: título exato → aberto, rc 1 (I2: a #533 deve constar uma única vez como item aberto do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: declaração da verificação do TODO → aberto, rc 1 (NameError: name 'verify_open_issue' is not defined).
- 2026-12-22 23:44 · `R2` · R2 sabotage: limite da seção aberta → fora da seção aberta, rc 0 (I2: item aberto sem resolução enquanto faltar prova original).
- 2026-12-22 23:44 · `R2` · R2 sabotage: diagnóstico de seção ausente → sem marcador aberto, rc 1 (TypeError: 'NoneType' object is not subscriptable).
- 2026-12-22 23:44 · `R2` · R2 sabotage: separação dos corpos dos itens → aberto, rc 1 (I2: a #533 deve constar uma única vez como item aberto do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: filtro do título e da caixa → aberto, rc 1 (I2: a #533 deve constar uma única vez como item aberto do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: unicidade do título → duplicado, rc 0 (I2: item aberto sem resolução enquanto faltar prova original).
- 2026-12-22 23:44 · `R2` · R2 sabotage: recusa de resolução → aberto, rc 1 (I2: o autoteste aceitou o item resolvido).
- 2026-12-22 23:44 · `R2` · R2 sabotage: declaração dos controles → aberto, rc 1 (NameError: name 'selftest_open_issue' is not defined).
- 2026-12-22 23:44 · `R2` · R2 sabotage: seção da fixture → aberto, rc 1 (I2: falta a seção aberta do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: título da fixture → aberto, rc 1 (I2: a #533 deve constar uma única vez como item aberto do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: marcador da fixture → aberto, rc 1 (I2: o autoteste aceitou o item resolvido).
- 2026-12-22 23:44 · `R2` · R2 sabotage: controle de resolução no vizinho → aberto, rc 1 (I2: a #533 tem marca de resolução no TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: casos negativos → aberto, rc 1 (I2: o autoteste aceitou o item retirado).
- 2026-12-22 23:44 · `R2` · R2 sabotage: entrada mutável da sonda → aberto, rc 1 (I2: o autoteste aceitou o item retirado).
- 2026-12-22 23:44 · `R2` · R2 sabotage: continuação após a recusa esperada → aberto, rc 1 (I2: o autoteste aceitou o item retirado).
- 2026-12-22 23:44 · `R2` · R2 sabotage: captura de recusa no controle → aberto, rc 1 (I2: a #533 deve constar uma única vez como item aberto do TODO).
- 2026-12-22 23:44 · `R2` · R2 sabotage: leitura do TODO real → retirado, rc 0 (I2: item aberto sem resolução enquanto faltar prova original).
- 2026-12-22 23:44 · `R2` · R2 sabotage: marca verde da célula → aberto, rc 0 (I2: 50 casos e 12 controles conferidos. Sete controles negativos passaram.).
- 2026-12-22 23:44 · `R2` · R2 sabotage: invocação do autoteste → o controle perdeu o vermelho com a recusa desativada.
- 2026-12-22 23:44 · `R2` · R2 sabotage: falha explícita do caso aceito → o controle perdeu o vermelho com a recusa desativada.
- 2026-12-22 23:44 · `R2` · R2 sabotage: as linhas em branco e o delimitador `try` não têm efeito isolado. As sondas degradaram a entrada do bloco, a captura, a continuação e o erro explícito.
- 2026-12-22 23:44 · `R2` · Na base `f7638fdb`, `bash tests/run-all.sh` retornou 0 e a reprodução em cópia isolada aceitou a retirada e a resolução da #533 com rc 0. Em `d5761ae1`, ambas passaram a retornar rc 1. O item aberto e a resolução só no vizinho retornaram rc 0. O inventário conferiu 50 casos e 12 controles. As sabotagens rodaram em grupo próprio, com 10 s e 256 MiB por processo. A suíte retornou 0 em 23 etapas, com 152 sondas do worker, 3 casos nativos do Codex pulados pelo opt-in e 1.040 âncoras do catálogo válidas. As 67 âncoras do TODO e os 11 Checks do checkpoint passaram. R2 imprimiu 1 e a #533 segue aberta.
- 2026-12-23 01:24 · `QA` · Reteste em c8805333 deu rc 0 na suíte (23 etapas, 152 sondas do worker, 3 casos nativos pulados) e nos 11 Checks. O F1 voltou a distinguir trecho aplicado de pendente, o R1 recusou o relatório vazio e só com cabeçalho, e o R2 recusou retirar ou resolver a #533. A #533 segue aberta. Ver `30-handoff-qa.md`.
- 2026-12-23 03:48 · `REVIEW` · r2 confirmou os casos originais de R1 e R2. Achado 1 virou R3 pela prontidão com status pendente e achado 2 virou R4 pela recusa de uma menção em código no item aberto. Nota geral B.
- 2026-12-23 04:58 · `R3` · R3 sabotage: varredura limitada à primeira linha → o cenário misto liberou o PR, rc 0, e a sonda falhou, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: classificação P ignorada → a checklist com ✗ liberou o PR, rc 0, e a sonda falhou, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: retorno após status pendente trocado por prontidão → a checklist com pend liberou o PR, rc 0, e a sonda falhou, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: resultado acumulado iniciado com erro → a sonda recusou o resultado, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: entrada da iteração trocada de ✗ para ✅ → a resposta ready do controle divergiu da recusa esperada, rc 1 na sonda.
- 2026-12-23 04:58 · `R3` · R3 sabotage: coluna Status renomeada → o diagnóstico de checklist ilegível divergiu do diagnóstico de pendência, rc 1 na sonda.
- 2026-12-23 04:58 · `R3` · R3 sabotage: linha isolada publicada com n/a → a resposta ready divergiu da recusa esperada, rc 1 na sonda.
- 2026-12-23 04:58 · `R3` · R3 sabotage: publicação da variante isolada trocada pelo relatório com propostas → o diagnóstico de trecho divergente falhou na sonda, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: checagem do retorno da variante isolada trocada para rc 0 → a recusa correta ficou vermelha na sonda, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: conclusão do laço retirada → a sonda em Bash recusou a sintaxe, rc 2.
- 2026-12-23 04:58 · `R3` · R3 sabotage: linha pendente do cenário misto trocada por n/a → a resposta ready ficou vermelha na sonda, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: publicação do cenário misto trocada pelo relatório original → a resposta ready ficou vermelha na sonda, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: checagem de retorno do cenário misto trocada para rc 0 → a recusa correta ficou vermelha na sonda, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: condição que publica o verde invertida → a sonda caiu no relato de falha, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: marca verde omitida → a sonda saiu com rc 0, mas o Check perdeu a marca de recusa.
- 2026-12-23 04:58 · `R3` · R3 sabotage: ramo else retirado → a sonda emitiu falha mesmo com o caso verde, rc 1.
- 2026-12-23 04:58 · `R3` · R3 sabotage: marca vermelha omitida com o worker da base → a sonda saiu com rc 0, mas o Check ficou sem a marca de recusa.
- 2026-12-23 04:58 · `R3` · R3 sabotage: delimitador fi retirado → a sonda em Bash recusou a sintaxe, rc 2.
- 2026-12-23 04:58 · `R3` · As sondas de sabotagem executaram em cópia isolada, com grupo próprio, teto de 35 s e 256 MiB de memória virtual por processo. Os controles sem alteração passaram antes e depois. As linhas em branco separam blocos e não têm efeito funcional. As instruções do guia e do ato de merge foram conferidas com a mensagem emitida.
- 2026-12-23 04:58 · `R3` · Na base `0578986d`, `bash tests/run-all.sh` retornou 0 e a reprodução isolada devolveu `ready` com rc 0 para ✗, pend e pend ao lado de propostas aplicadas. Em `4c9f4089`, os três cenários passaram a devolver rc 1 com `not-ready docs`, o status e o SHA. O controle de trechos aplicados devolveu o SHA exato com rc 0. O Check imprimiu `1 1` na etapa do worker. A suíte retornou 0 em 23 etapas, com 153 sondas do worker, três casos nativos do Codex pulados e 1.040 âncoras do catálogo válidas. As 69 âncoras do TODO passaram, incluindo quatro realocadas. R4 segue pendente.
- 2026-12-23 06:55 · `R4` · R4 sabotage: importação de `NamedTemporaryFile` retirada → a sonda falhou com `NameError`, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: diretório temporário trocado por caminho inexistente → a sonda recusou a abertura do arquivo, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: gravação da cópia do TODO omitida → o leitor recusou a falta do marcador da seção aberta com rc 99, e a sonda saiu com rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: captura da saída trocada por objeto de processo → a sonda falhou ao separar as linhas, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: modo `--resolved` trocado por `--count` → o autoteste detectou que a sonda aceitou o item resolvido, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: fechamento da chamada do leitor retirado → a sonda recusou a sintaxe, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: chamada à asserção trocada por conversão booleana → a sonda recusou a assinatura da chamada, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: comparação por título trocada por teste sobre a saída inteira → a resolução no vizinho voltou a acusar a #533, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: argumento do diagnóstico retirado → a sonda encontrou a chamada incompleta, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: fechamento da asserção retirado → a sonda recusou a sintaxe, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: busca textual anterior recolocada → a citação em código voltou a acusar resolução, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: citação do caso positivo trocada por resolução em prosa → a sonda acusou a resolução, rc 1.
- 2026-12-23 06:55 · `R4` · R4 sabotage: impressão da marca verde retirada → a sonda saiu com rc 0, mas o Check perdeu a marca.
- 2026-12-23 06:55 · `R4` · As sabotagens rodaram em cópia isolada, com grupo de processos próprio, teto de 12 s e 256 MiB de memória virtual. O controle passou antes e depois. A linha em branco separa funções.
- 2026-12-23 06:55 · `R4` · Na base `7098d379`, `bash tests/run-all.sh` saiu com rc 0 e o novo caso positivo reproduziu a recusa da citação em código com rc 1. Em `877409a1`, a citação passou com rc 0. A marca em prosa, a marca em prosa junto à citação e a retirada do item deram rc 1. A suíte final saiu com rc 0 em 23 etapas, com 153 sondas do worker, três casos nativos do Codex pulados e 1.040 âncoras do catálogo válidas. O checkpoint teve 13 Checks verdes. O TODO teve 69 âncoras válidas. A #533 segue aberta pelas lacunas da prova original.
- 2026-12-23 08:53 · `F2` · Reprodução em `30-handoff-qa.md`, entrada F2. No PR simulado #412, exemplo cercado com `pend` antes da checklist regular fez `pr-ready` retornar rc 1 mesmo com todos os trechos aplicados.
- 2026-12-23 10:23 · `F2` · Em `55d746a9` com a sonda nova, o recorte do worker retornou rc 1 por ler o exemplo cercado. Em `ed8b6cf8`, o Check imprimiu `1 1`, a reprodução da QA retornou rc 0 e os controles conservaram os bloqueios. A suíte completa retornou rc 0 em 23 etapas, com 154 sondas do worker, três casos nativos do Codex pulados e 1.040 âncoras do catálogo válidas. O TODO teve 69 âncoras válidas.
- 2026-12-23 12:23 · `F2` · QA repetiu a reprodução de `30-handoff-qa.md` em `466dc1ee`. O exemplo cercado devolveu `ready` com o SHA publicado no PR simulado #412, as quatro recusas de controle foram preservadas, o Check imprimiu `1 1` e a suíte e os 14 Checks passaram.
- 2026-12-23 14:15 · `R5` · Achado 1 da REVIEW r3. Delimitadores precedidos por quatro espaços escondem a checklist real ou expõem a tabela ilustrativa. No PR simulado #412, as duas variantes retornaram rc 1 com a checklist válida. O Check exige o SHA publicado e repete a aplicação dos trechos.
- 2026-12-23 14:57 · `R5` · R5 sabotage: recuo ilimitado recolocado no leitor → a abertura encobriu a checklist e o fechamento expôs a pendência ilustrativa, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: limite reduzido a dois espaços no leitor → a cerca válida de três espaços encobriu a checklist, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: acumulador inicial preenchido → a sonda publicou a contaminação da fixture e retornou rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: abertura do código recuada a três espaços → a sonda recusou o relatório sem checklist legível, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: fechamento interno recuado a três espaços → a sonda encontrou o pend ilustrativo e retornou rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: cerca válida deslocada para quatro espaços → a sonda perdeu a checklist legível, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: do retirado do laço → Bash recusou a sintaxe, rc 2.
- 2026-12-23 14:57 · `R5` · R5 sabotage: relatório real omitido da composição → a sonda recusou as três variantes, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: trecho de operações substituído pela versão anterior → a sonda identificou o trecho divergente nos três HEADs, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: número do PR retirado da chamada → o worker retornou rc 2 e a sonda retornou rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: rc esperado trocado de 0 para 1 → a sonda recusou as três respostas válidas, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: operador de acúmulo de falha invertido → a sonda registrou as respostas válidas como divergências, rc 1.
- 2026-12-23 14:57 · `R5` · R5 sabotage: done retirado do laço → Bash recusou a sintaxe, rc 2.
- 2026-12-23 14:57 · `R5` · R5 sabotage: condição do veredito invertida → a sonda retornou rc 1 com o acumulador vazio.
- 2026-12-23 14:57 · `R5` · R5 sabotage: impressão da marca verde retirada → a sonda saiu com rc 0 e a marca exigida pelo Check faltou.
- 2026-12-23 14:57 · `R5` · R5 sabotage: else retirado do veredito → a sonda imprimiu a marca, mas voltou com rc 1 e o Check recusou a execução.
- 2026-12-23 14:57 · `R5` · R5 sabotage: fechamento das aspas do diagnóstico retirado → Bash recusou a sintaxe, rc 2.
- 2026-12-23 14:57 · `R5` · R5 sabotage: fi retirado do veredito → Bash recusou a sintaxe, rc 2.
- 2026-12-23 14:57 · `R5` · O controle verde rodou antes e depois das 18 sabotagens em cópia isolada. Cada execução teve grupo de processos próprio, teto de 12 s e 256 MiB de memória virtual. A linha em branco separa as sondas. Os comentários, o guia e as âncoras do TODO foram conferidos pela leitura do parágrafo e dos símbolos citados.
- 2026-12-23 14:57 · `R5` · Em `9bca4f44`, a suíte de base saiu com rc 0 e a nova regressão confirmou as duas recusas com rc 1 no PR simulado #412. Em `f2eefe97`, a reprodução da REVIEW e o controle com três espaços passaram, e o comando exato da célula imprimiu `1 1` no checkout. A suíte com o mesmo diff saiu com rc 0 em 23 etapas, com 155 sondas do worker, 3 casos nativos do Codex pulados por exigirem opt-in e 1040 âncoras válidas no catálogo. Duas sondas de uma execução auxiliar falharam ao criar fixtures em `/var/tmp`, que é somente leitura. As duas passaram com `SDD_MUTATION_FIXTURE_ROOT` apontando para o checkout da missão. O TODO teve 69 âncoras válidas.
- 2026-12-23 16:55 · `QA` · Reteste após R5 em `facf4e05ef0522d99e1d4ed75643aadb7ba4f931`. A suíte retornou rc 0 e os 15 Checks passaram. No PR simulado #412, as variantes de recuo retornaram o SHA publicado e os controles recusaram pendência real e trecho divergente. F1 e F2 passaram nas reproduções originais. O inventário da R8 conferiu 50 casos e 12 controles, com a #533 aberta.
- intervention: a sessão da REVIEW r4 passou do limite de 2 h do turno antes de gravar a rodada. O achado dela virou o R6, aberto à mão com o desenho que o dono aprovou em 2026-12-23 14:35 (marca própria para a checklist da DOCS), e o limite do turno subiu para 3 h no kit que roda a missão — REVIEW — 2 h de sessão perdidas
- 2026-12-23 19:29 · `R6` · Achado da REVIEW r4 em `0babc284`. Com um exemplo de tabela inteiro em código indentado (quatro espaços antes de `~~~md`, do cabeçalho com `Status`, da linha `pend` e do fecho) antes da checklist real e já aplicada, `pr-ready` recusou o PR simulado #412 com `has a pending drift checklist status (pend)`. No mesmo SHA publicado, o leitor de `5586b5bf` devolveu `ready`. Depois do R5 as cercas recuadas não abrem mais, e a busca do cabeçalho em `docs_checklist_rows` aceita qualquer recuo.
- 2026-12-23 19:29 · `R6` · Contrato da marca. O `sdd-docs` escreve `<!-- sdd:docs-checklist -->` sozinha numa linha, na coluna 0, logo acima da tabela. Com uma marca, `docs_checklist_rows` ignora tudo antes dela e lê só a tabela que vem a seguir, com no máximo linhas em branco entre as duas. Outra coisa no lugar da tabela é checklist ilegível (`N|`). Mais de uma marca na coluna 0, mesmo dentro de exemplo, é recusa com motivo próprio em `gate_DOCS` e em `pr-ready`, nunca escolha de uma delas. A marca citada no meio de uma frase ou célula não conta.
- 2026-12-23 19:29 · `R6` · Sem marca, o relatório é antigo e segue lido como antes, com uma correção: o cabeçalho procurado aceita até três espaços de recuo, a regra que o R5 deu às cercas. Os 134 relatórios `45-docs.md` distintos desta máquina têm todos os cabeçalhos na coluna 0. A marca não é exigida, para não reprovar relatório publicado.
- 2026-12-23 19:29 · `R6` · Alcance no mesmo commit: `agents/sdd-docs.md` (modelo da § 5 e regra), `docs_checklist_rows` e os leitores dela em `bin/sdd`, `docs_issue` em `bin/sdd-worker`, `docs/pipeline.md` e `docs/worker.md`. Sondas em `tests/check-worker.sh` (com marca, sem marca com a tabela indentada, duas marcas, marca sem tabela, pendência real sob a marca, trecho divergente) e em `tests/check-gates.sh` para `gate_DOCS`. Cada condição nova do leitor ganha mutante no catálogo, provado com `tests/check-mutation.sh --only`. Reancorar o `TODO.md` no commit que deslocar linhas.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2531` com linha removida ou degradada → controle focal verde. A substituição de comando isola marker_lines do escopo de cada chamador.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2532` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2533` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2534` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2535` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2536` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2537` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2538` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2540` com linha removida ou degradada → `pr-ready ignores fenced checklist examples` falhou, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2542` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2527` com linha da base reposta → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2529` com linha da base reposta → `pr-ready ignores fenced checklist examples` falhou, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2531` com linha da base reposta → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2551` com linha removida ou degradada → `DOCS reports an unreadable checklist after its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2592` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2593` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2580` com linha da base reposta → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2617` com linha da base reposta → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2618` com linha da base reposta → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2619` com linha da base reposta → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2646` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2647` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2648` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2649` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2650` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2651` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2652` com linha removida ou degradada → controle focal verde. A sonda direta do gate abaixo exercita o caso específico.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:2653` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:2636` com linha da base reposta → controle focal verde. A atribuição reposta repetiu a mesma leitura do mesmo relatório na fixture.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3174` com linha removida ou degradada → `gate_PR also refuses duplicate DOCS checklist markers` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:3157` com linha da base reposta → controle focal verde. A atribuição reposta repetiu a mesma leitura do mesmo relatório na fixture.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3176` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3177` com linha removida ou degradada → controle focal verde. A sonda direta do gate abaixo exercita o caso específico.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3178` com linha removida ou degradada → `gate_PR also refuses duplicate DOCS checklist markers` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3179` com linha removida ou degradada → controle focal verde. A sonda direta do gate abaixo exercita o caso específico.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:3180` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd:base:3159` com linha da base reposta → `gate_PR also refuses duplicate DOCS checklist markers` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd-worker:2572` com linha removida ou degradada → `pr-ready ignores fenced checklist examples` falhou, rc 3.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `bin/sdd-worker:2573` com linha removida ou degradada → `pr-ready ignores fenced checklist examples` falhou, rc 3.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2220` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2223` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2224` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2225` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2226` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2227` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2228` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2229` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2230` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2231` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2232` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2233` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2234` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2235` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2236` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2237` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2238` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2239` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2240` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2241` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2242` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2244` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2245` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2246` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2247` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2248` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2249` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2250` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2252` com linha removida ou degradada → o sensor recusou a execução, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2253` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2254` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2255` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2256` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2257` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2258` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2260` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2261` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2262` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2263` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2264` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2265` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2266` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2267` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2269` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2270` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2271` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2272` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2274` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2275` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2277` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2278` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2279` com linha removida ou degradada → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2280` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3783` com linha removida ou degradada → o recorte perdeu a preparação da fixture, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3784` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3785` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3786` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3787` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3788` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3789` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3790` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3791` com linha removida ou degradada → `DOCS reads the checklist directly under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3793` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3794` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3795` com linha removida ou degradada → `DOCS reports duplicate checklist markers even inside examples` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3797` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3798` com linha removida ou degradada → `DOCS reports an unreadable checklist after its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3799` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3800` com linha removida ou degradada → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3801` com linha removida ou degradada → `DOCS reports an unreadable checklist after its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3802` com linha removida ou degradada → `DOCS reports an unreadable checklist after its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3804` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3805` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4494` com linha removida ou degradada → o recorte perdeu a preparação da fixture, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4495` com linha removida ou degradada → `gate_PR also refuses duplicate DOCS checklist markers` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4496` com linha removida ou degradada → `gate_PR also refuses duplicate DOCS checklist markers` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4497` com linha removida ou degradada → controle focal verde. O recorte ainda tinha outra entrada capaz de dar o mesmo veredito, e a variante complementar abaixo mede a linha.
- 2026-12-23 21:25 · `R6` · R6 sabotage: motivo do relatório legado degradado em sonda direta do gate → `legacy DOCS retains its drift heading guard` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: leitura do documento ⛔ no PR degradado em sonda direta do gate → `PR still reads blocked documents from the shared reader` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: descarte de registros sem documento no PR degradado em sonda direta do gate → `PR can ignore reader records with no blocked document` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: recusa da falha de leitura no DOCS degradado em sonda direta do gate → `DOCS refuses a failed marker scan` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: recusa da falha de leitura no PR degradado em sonda direta do gate → `PR refuses a failed marker scan` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2226` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2227` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2228` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2231` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2232` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2245` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2263` degradada no recorte complementar → `pr-ready reads the checklist under its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2280` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-worker.sh:2281` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3799` degradada no recorte complementar → `DOCS reports an unreadable checklist after its marker` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3804` degradada no recorte complementar → `DOCS fixture restores the initial report` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:3805` degradada no recorte complementar → `DOCS fixture commits the restored report` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4494` degradada no recorte complementar → `PR fixture restores the initial report` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-gates.sh:4497` degradada no recorte complementar → `PR fixture restores the initial report` falhou, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:736` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:737` degradada no recorte complementar → `--only DOCS_checklist_marker_ignores_column` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:738` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8221` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_ignores_column`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:739` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:740` degradada no recorte complementar → `--only DOCS_checklist_marker_ignores_suffix` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:741` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8222` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_ignores_suffix`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:742` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:743` degradada no recorte complementar → `--only DOCS_checklist_marker_requires_lf` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:744` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8223` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_requires_lf`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:745` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:746` degradada no recorte complementar → `--only DOCS_checklist_marker_uses_first` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:747` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8224` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_uses_first`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:748` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:749` degradada no recorte complementar → `--only DOCS_checklist_marker_keeps_prefix` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:750` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8225` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_keeps_prefix`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:751` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:752` degradada no recorte complementar → `--only DOCS_checklist_marker_blank_breaks` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:753` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8226` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_blank_breaks`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:754` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:755` degradada no recorte complementar → `--only DOCS_checklist_marker_searches_later` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:756` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8227` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_marker_searches_later`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:757` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:758` degradada no recorte complementar → `--only DOCS_checklist_legacy_fence_ignored` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:759` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8228` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_legacy_fence_ignored`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:760` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:761` degradada no recorte complementar → `--only DOCS_checklist_header_indent_unbounded` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:762` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8229` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_header_indent_unbounded`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:763` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:764` degradada no recorte complementar → `--only DOCS_checklist_duplicate_reason_lost` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:765` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8230` degradada no recorte complementar → o censo do catálogo recusou a ausência de `DOCS_checklist_duplicate_reason_lost`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:766` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:767` degradada no recorte complementar → `--only PR_checklist_duplicates_pass` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:768` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8231` degradada no recorte complementar → o censo do catálogo recusou a ausência de `PR_checklist_duplicates_pass`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:769` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:770` degradada no recorte complementar → `--only WORKER_checklist_duplicates_pass` recusou a âncora que deixou de aplicar, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:771` degradada no recorte complementar → Bash recusou a sintaxe, rc 2.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `tests/check-mutation.sh:8232` degradada no recorte complementar → o censo do catálogo recusou a ausência de `WORKER_checklist_duplicates_pass`, rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_ignores_column` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_ignores_suffix` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_requires_lf` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_uses_first` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_keeps_prefix` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_blank_breaks` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_marker_searches_later` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_legacy_fence_ignored` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_header_indent_unbounded` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `DOCS_checklist_duplicate_reason_lost` aplicado pelo catálogo → `check-gates.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `PR_checklist_duplicates_pass` aplicado pelo catálogo → `check-gates.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · R6 sabotage: `WORKER_checklist_duplicates_pass` aplicado pelo catálogo → `check-worker.sh` focal recusou com rc 1.
- 2026-12-23 21:25 · `R6` · Os recortes rodaram em cópias isoladas com controle verde antes das sabotagens e após a restauração manual. Cada execução degradada teve grupo próprio, teto de 45 s e 256 MiB de memória virtual. A prosa foi relida com os parágrafos adjacentes no modelo da DOCS, no manual e no guia do worker. As referências deslocadas do TODO foram reancoradas e as 70 âncoras passaram.
- 2026-12-23 21:25 · `R6` · Em `efd8afbe`, a suíte de base saiu com rc 0. Sobre a mesma base, as novas sondas saíram com rc 1 antes do conserto. No PR simulado #412, a tabela recuada e a tabela anterior à marca causaram falso `pend`. Com a correção, os dois cenários válidos retornaram o SHA publicado e os controles recusaram duplicidade, checklist ilegível, pendência real e trecho divergente. O Check imprimiu `1 1`. A suíte com o diff de `429a8a1e` saiu com rc 0 em 23 etapas, com 156 sondas do worker, 3 casos nativos do Codex pulados por opt-in e 1052 âncoras válidas no catálogo.
- 2026-12-23 22:34 · `F3` · QA em `818e6473`: suíte rc 0 em 23 etapas e 16 Checks concluídos verdes. A reprodução F3 de `30-handoff-qa.md` retornou rc 1: no PR simulado #412, a marca dentro do exemplo encobriu o `pend` real e o worker devolveu `ready`. Incremento encaminhado a EXEC.
- 2026-12-24 00:05 · `F3` · Em `c3a32450`, a suíte de base retornou rc 0. A reprodução da QA e a nova sonda retornaram rc 1 com o falso `ready` para o relatório com marca cercada. Com `46973e63`, a reprodução saiu com rc 0 e os dois relatórios do PR simulado #412 foram recusados com rc 1 por `pend` no HEAD publicado. O Check imprimiu `1 1`, DOCS e PR mantiveram o motivo de duplicidade, a suíte retornou rc 0 em 23 etapas, 157 sondas do worker, 3 casos nativos do Codex pulados por exigirem opt-in e 1052 âncoras válidas no catálogo. O TODO passou com 70 âncoras.
- 2026-12-24 01:10 · `F3` · QA em `7822073840d8aceecf4387cc43e2dd5bdfaa7b30`: o bloco original retornou rc 0. As duas variantes do PR simulado #412 deram rc 1 com `not-ready docs`, `pend` e o SHA publicado. O Check F3 deu `1 1` nas saídas da suíte e do recorte focal. A execução avulsa excedeu o prazo do cenário de campanha, que passou em `tests/run-all.sh`. A suíte retornou rc 0 em 23 etapas, com 157 sondas do worker, 1052 âncoras válidas no catálogo e três casos nativos do Codex pulados por opt-in. Os 17 Checks foram conferidos e o cadastro de QA não tem bug aberto.
- 2026-12-24 03:42 · `R7` · Achado 1 da r4 em `c42861aa`. No PR simulado #412, retirar somente a linha separadora da checklist marcada preservou `ready` com o SHA publicado. DOCS respondeu `drift checklist complete` com rc 0. R7 exige a recusa nos dois leitores e o reteste da jornada marcada válida.
- 2026-12-24 05:23 · `R7` · R7 sabotage: ignorar a coluna `Status` encontrada → recorte de `check-gates.sh` rc 7 em `DOCS reads the checklist directly under its marker` e seis controles.
- 2026-12-24 05:23 · `R7` · R7 sabotage: dispensar o separador após a marca → recorte de `check-gates.sh` rc 5 em `DOCS refuses a marked checklist without a separator` e quatro controles.
- 2026-12-24 05:23 · `R7` · R7 sabotage: dispensar o separador após a marca → recorte de `check-worker.sh` rc 1 em `pr-ready refuses a marked checklist without a separator`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: exigir separador também no legado → recorte de `check-gates.sh` rc 1 em `DOCS keeps the legacy reading without a marker`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: fixar em zero a largura do cabeçalho → recorte de `check-gates.sh` rc 1 em `DOCS reads the checklist directly under its marker`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: deixar de ler a linha separadora → recorte de `check-gates.sh` rc 1 em `DOCS reads the checklist directly under its marker`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: aceitar texto como célula separadora → recorte de `check-gates.sh` rc 2 nos casos sem separador e com `| text | --- | --- | --- |`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: ignorar a largura da linha separadora → recorte de `check-gates.sh` rc 1 no caso `|---|---|---|` sob quatro colunas.
- 2026-12-24 05:23 · `R7` · R7 sabotage: manter a coluna do cabeçalho após separador inválido → recorte de `check-gates.sh` rc 5 em `DOCS refuses a marked checklist without a separator` e quatro controles.
- 2026-12-24 05:23 · `R7` · R7 sabotage: continuar lendo após separador inválido → recorte de `check-gates.sh` rc 1 em `DOCS never searches for a replacement after an invalid marked separator`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: processar o cabeçalho como linha de dados → recorte de `check-gates.sh` rc 1 em `DOCS keeps the legacy reading without a marker`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: `DOCS_marked_checklist_separator_optional` aplicado pelo catálogo → recorte de `check-gates.sh` rc 5, incluindo `DOCS refuses a marked checklist without a separator`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: `DOCS_marked_checklist_separator_accepts_text` aplicado pelo catálogo → recorte de `check-gates.sh` rc 2, incluindo a recusa do separador com `text`.
- 2026-12-24 05:23 · `R7` · R7 sabotage: `DOCS_marked_checklist_separator_width_ignored` aplicado pelo catálogo → recorte de `check-gates.sh` rc 1 na recusa de três células sob quatro colunas.
- 2026-12-24 05:23 · `R7` · Os recortes íntegros retornaram rc 0 antes da sabotagem e após restaurar por cópia. Cada execução degradada usou grupo próprio, teto de 45 s e 256 MiB de memória virtual. Repor isoladamente a atribuição `next_is_sep = 1` devolveu rc 0 em DOCS, pois o leitor não consulta essa variável. O manual, o guia e a instrução da DOCS foram relidos com seus parágrafos adjacentes.
- 2026-12-24 05:23 · `R7` · Em `7920c90793d6ec37e989226503dac3bffd5e397b`, a suíte de base retornou rc 0. As novas sondas em recorte retornaram rc 5 em DOCS e rc 1 no worker antes do conserto. No reteste do PR simulado #412, a versão válida deu `ready` com o SHA publicado e a versão sem separador retornou rc 1 com `not-ready docs` e o SHA `7efb034301239a2918ab09d2bdac9c3860814b3f`. A célula R7 retornou rc 0 e imprimiu `1 1 1` com os scripts completos e no recorte focal.
- 2026-12-24 05:23 · `R7` · A primeira suíte sobre o conserto retornou rc 1 pela sonda de autonomia `the fixture walked QA, back to EXEC, then on through REVIEW to DOCS`, que registrou `QA EXEC REVIEW`. O recorte retornou rc 0 três vezes na base e três com o conserto. A ocorrência ficou no TODO. A repetição de `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` em `1767f1b66c8db1b3c36cc7e3ba1f9f9f81b66b4b` retornou rc 0 em 23 etapas, com 158 sondas do worker, três casos nativos do Codex pulados por opt-in e 1055 âncoras válidas no catálogo. O TODO passou com 73 âncoras.
- 2026-12-24 06:26 · `F4` · Reprodução no F4 de `30-handoff-qa.md` em `0465bb5fd7364eddfd9a0371fb5c8042f1591e78`: com separador e zero linhas de dados, o runner avançou para PR e o worker recusou. R7 deu `1 1 1` e a suíte passou em 23 etapas.
- 2026-12-24 08:10 · `F4` · Em `f884736905a3e15d40c880ba3185f5a69778b371`, o recorte de DOCS retornou rc 2 nas asserções de diagnóstico e de fase. Em `550a44e791c850c4bb3ca0eb8dd8e2f51bf96fb5`, a jornada da QA retornou rc 0, as células F4 e R7 deram `1 1 1` e `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` passou nas 23 etapas. No PR simulado #412, a tabela preenchida deu `ready` com o SHA publicado. As variantes sem dados e sem separador deram rc 1 com `not-ready docs` e o SHA publicado.
- intervention: a corrida foi parada à mão às 08:58 de 2026-12-24, no meio da QA do F4, com o sim do dono. R5, R6, F3, R7 e F4 saíram todos de `docs_checklist_rows`, um por volta de umas 5 h. O R8 fecha de uma vez as formas que ainda passam — QA — a QA do F4 roda de novo depois do R8
- 2026-12-24 09:04 · `R8` · Medido em `e5ee308e` com o leitor extraído: de 15 relatórios marcados com pendência real ou forma errada, 11 ainda saem como completos, igual à `main`. As formas: (1) Status `-` ou `---` numa linha de dados é lido como separador; (2) linha de dados sem a barra inicial encerra a tabela, e o `pend` dela some; (3) tabela partida por linha em branco, por comentário ou por outra tabela logo depois, com `pend` na segunda parte; (4) `\|` dentro de uma célula desloca a coluna do Status; (5) duas colunas `Status`, e só a última é lida; (6) marca com espaço no fim, ou com até três espaços antes, cai na busca antiga e lê o exemplo verde que vem antes.
- 2026-12-24 09:04 · `R8` · Contrato. Vale só com a marca fora de cerca; sem marca, a leitura antiga não muda. A marca é a linha com até três espaços antes e qualquer espaço ou tab depois. Com quatro espaços ou tab antes é código indentado e não conta. Do cabeçalho até a primeira linha em branco ou o fim do arquivo, toda linha é da tabela: começa com até três espaços e `|`, e tem o número de células do cabeçalho, contando `\|` como texto da célula. O cabeçalho tem uma coluna `Status` só. O separador é a linha logo abaixo do cabeçalho e nenhuma outra: `-` ou `---` no Status de uma linha de dados é pendência (`P|`), com o valor citado. Depois da linha em branco, se a próxima linha com texto começar com `|`, a tabela está partida. O que foge disso é checklist ilegível (`N|`), nunca completa. Tabela separada por título ou parágrafo é outra tabela e segue ignorada, como o R6 decidiu.
- 2026-12-24 09:04 · `R8` · A forma fechada não recusa relatório bom: os 134 `45-docs.md` distintos desta máquina já a cumprem, sem exceção. O `agents/sdd-docs.md` diz ao `sdd-docs` que toda área vai numa tabela só, sem linha em branco no meio, e que `|` dentro de célula se escreve `\|`. `docs/pipeline.md` e `docs/worker.md` dizem o mesmo no mesmo commit.
- 2026-12-24 09:04 · `R8` · Sondas: uma tabela de casos em `tests/check-gates.sh`, com cada uma das seis formas e um controle válido que tem `\|` numa célula, e em `tests/check-worker.sh` ao menos (1), (3) e (6) no PR simulado. Cada condição nova do leitor ganha mutante no catálogo, provado com `tests/check-mutation.sh --only`, e a escolha `fence ? 0 : NR` do F3 ganha o seu. Antes de fechar, procure outras formas que ainda saiam como completas e feche-as aqui, não num R9. Limite declarado no comentário do leitor: marca com outra grafia não é a marca.
- 2026-12-24 10:25 · `R8` · A base `38256810e611c3e2c14520a15ba5932093bd8c6f` passou na suíte. Com as sondas novas, os recortes deram rc 15 em DOCS e rc 1 no worker. A árvore abriu limpa, sem cópia de respaldo ou mutante aplicado. O stream `QA-20261224-084408-73d1360c.stream.jsonl` apontado no boot já existia.
- 2026-12-24 10:25 · `R8` · Os dois recortes deram rc 1 para a marca dentro de uma cerca em lista e, em nova reprodução, rc 1 para a marca real após uma cerca da lista sem fechamento. Após a correção, as duas variantes apontaram a pendência real no gate e no SHA do PR simulado.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_marker_ignores_column` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_marker_ignores_suffix` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_marker_requires_lf` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_separator_width_ignored` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_marker_column_zero_only` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_marker_suffix_exact` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_fenced_marker_activates` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_blank_not_recorded` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_split_accepted` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_row_prefix_optional` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_row_width_ignored` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_duplicate_status_accepted` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_dash_status_skipped` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_escaped_pipe_split` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_backslash_parity_ignored` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_trailing_pipe_required` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_header_fields_raw` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_status_field_raw` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_marked_checklist_document_field_raw` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_list_fence_ignored` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_list_fence_survives_dedent` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_list_fence_tab_dedents` → recorte de `check-worker.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_list_thematic_break_counts` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: `DOCS_checklist_ordered_list_interrupts_paragraph` → recorte de `check-gates.sh` rc 1, controle íntegro rc 0.
- 2026-12-24 10:25 · `R8` · R8 sabotage: recuo de tabulação em item de lista → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: encerramento de cerca na saída da lista → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: reconhecimento do item da lista → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: separador temático antes de cerca → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: lista numerada dentro de parágrafo → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: registro do parágrafo da lista → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: leitura de cerca dentro da margem da lista → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: recuo e sufixo na marca → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: paridade de contrabarras do escape → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: espaço ou CR após a barra final → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: divisão da linha em campos → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: inclusão do primeiro campo vazio → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: junção da barra escapada → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: remoção da contrabarra na célula → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: avanço para a próxima célula → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: campo vazio depois da barra final → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: registro da linha em branco → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: linha com barra após a quebra → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: ativação do leitor marcado → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: exigência de barra e recuo na linha → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: largura da linha de dados → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: seleção da tabela pelo cabeçalho → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: limite inferior e superior da busca de Status → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: seleção da largura por variante → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: célula do cabeçalho reagrupada → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: normalização do cabeçalho → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: escopo da guarda de Status duplicado → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: memória da largura do cabeçalho → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: largura exigida do separador → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: status da linha reagrupada → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: tratamento do traço como pendente → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: documento da linha reagrupada → matriz literal, rc 1.
- 2026-12-24 10:25 · `R8` · R8 sabotage: retirada da limpeza da lista de células → recorte íntegro. Cada chamada sobrescreve as posições lidas e a largura fixa impede acesso a uma célula antiga. A limpeza mantém o leitor isolado entre linhas.
- 2026-12-24 10:25 · `R8` · Os 24 mutantes de catálogo rodaram em cópias. Cada sensor teve grupo próprio, prazo de 90 s e 256 MiB de memória virtual. As degradações por linha tiveram prazo de 45 s e o mesmo teto. O controle literal passou antes e depois da restauração por cópia.
- 2026-12-24 10:25 · `R8` · A matriz adicional de 51 relatórios em dois modos passou em 102 verificações. A base divergiu em 76. Os 45 relatórios versionados emitiram a mesma saída nos dois modos antes e depois da mudança. O guia, o manual e a instrução da DOCS foram relidos no contexto das seções atualizadas.
- 2026-12-24 10:25 · `R8` · Reteste F4 no PR simulado #412 · completa: rc 0, ready fbff1b370aa14c250b0af2d1bbf742c81a8e6a62
- 2026-12-24 10:25 · `R8` · Reteste F4 no PR simulado #412 · sem-linhas: rc 1, not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on bbc2a214b2a5869ab1980a3bdf3a718bde9fd4a5
- 2026-12-24 10:25 · `R8` · Reteste F4 no PR simulado #412 · sem-separador: rc 1, not-ready docs: docs/handoffs/20990300-ready/45-docs.md has no readable drift checklist on e0d0f99607948012b974e77b866e9daeddd43cc6
- 2026-12-24 10:25 · `R8` · No conteúdo de `7f52e8a583987bcb677d06709920bffd97ed01ef`, a suíte completa deu rc 0 em 23 etapas. As células R8, F4 e R7 deram `1 1 1`. O roteiro F4 de terminal deu rc 0 e registrou as fases `PR DOCS DOCS`. O TODO passou com 79 âncoras.
- 2026-12-24 10:55 · `F4` · QA repetiu o roteiro após R8 em `450271b9a510ab686fa3c85b3bbebc74c0120c1c`. O runner devolveu PR, DOCS e DOCS. O worker conferiu essas três variantes no SHA publicado do PR simulado #412. A suíte passou em 23 etapas e os 20 Checks passaram, com F4, R7 e R8 em `1 1 1`.
- 2026-12-24 11:24 · `R9` · REVIEW r5, achados #1 e #2. O runner avançou a PR e o worker devolveu ready no PR simulado #412 com exemplo legado em cerca de lista ou segunda marca em cerca aninhada. Os controles deram pend ou marca duplicada conforme o caso. Quatro asserções no checkpoint.
- 2026-12-24 11:35 · `R9` · Base `04678a15da131db7c07b4210ff49e883c6b6be0c`: `tests/run-all.sh` rc 0 em 23 etapas. Antes da correção, os recortes F4 com as novas asserções deram rc 3 cada. O runner avançou a PR e o worker no PR simulado #412 deu ready nos dois casos da revisão. No controle inverso, o exemplo pend encobriu a checklist concluída em ambos. Sem exemplo, com duplicata de primeiro nível e com marca em código recuado fora de lista, os resultados esperados se mantiveram.
- 2026-12-24 11:43 · `R9` · R9 sabotage: renomeia a declaração da função compartilhada → checklist legada pendente após cerca em lista, rc 1.
- 2026-12-24 11:43 · `R9` · R9 sabotage: troca a linha de entrada por texto vazio → checklist legada pendente após cerca em lista, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: usa a margem absoluta também dentro da cerca → marca duplicada na cerca aninhada, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: usa a margem relativa também fora da cerca → menção inline em item fora da cerca, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a função compartilhada da leitura dos marcadores → checklist legada pendente após cerca em lista, rc 1.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a chamada que normaliza os marcadores → marca duplicada na cerca aninhada, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a função compartilhada da leitura da tabela → checklist legada pendente após cerca em lista, rc 1.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a proteção contra cercas na busca legada → checklist legada pendente após cerca em lista, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: repõe a proteção legada que lê a linha bruta → checklist legada pendente após cerca em lista, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a saída da cerca no dedent → dedent encerra a cerca da lista, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira a expansão de tabs → tab alcança a margem da cerca aninhada, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: retira o controle de lista ordenada dentro de parágrafo → item 2 não interrompe o parágrafo, saída divergente.
- 2026-12-24 11:43 · `R9` · R9 sabotage: mutante do catálogo retira a guarda compartilhada na busca legada → a sonda de pendência lê o exemplo e emite C|README.md.
- 2026-12-24 11:43 · `R9` · Controles íntegros antes e depois. As cópias foram restauradas por cp. Cada chamada usou grupo próprio, prazo de 8 s e teto de 256 MiB. Aspas e declarações estruturam o programa awk. O sensor de sintaxe e as chamadas do leitor conferiram a montagem.
- 2026-12-24 11:43 · `R9` · No conteúdo de `064ecafd19a4c1ee636d66a7bef2a7677fe40140`, a suíte deu rc 0 em 23 etapas e 165 sondas do worker. R9 deu 1 1 1 1 na saída das etapas. O F4 repetiu PR DOCS DOCS. A comparação deu zero divergências em 45 relatórios nos dois modos, e o TODO passou com 79 âncoras.
- 2026-12-24 12:21 ·  · QA revalidou . A suíte passou em 23 etapas, os 21 Checks ficaram verdes e R9 deu . No runner e no PR simulado #412, a pendência real e a marca duplicada em lista aninhada foram recusadas. As reproduções F1 a F4 passaram.
- 2026-12-24 12:22 · `R9` · Corrige a identificação da nota anterior. QA revalidou `d42fefafa4e910e72813003a0b9cd8f912caa299`. A suíte passou em 23 etapas, os 21 Checks ficaram verdes e R9 deu `1 1 1 1`. No runner e no PR simulado #412, a pendência real e a marca duplicada em lista aninhada foram recusadas. As reproduções F1 a F4 passaram.
- 2026-12-24 12:42 · `R9` · O gate de QA ficou vermelho após o reteste deslocar duas referências do TODO. O commit `00a33946` reaponta o F1 e o F3. O verificador conferiu 79 âncoras sem desvios e `tests/run-all.sh` deu rc 0 em 23 etapas.
- 2026-12-24 13:00 · `F5` · QA revalidou `b00fe8f05ee769690b57c94e481e06f09ab58068`: suíte verde em 23 etapas, 21 Checks concluídos e R9 em `1 1 1 1`. O F5 do `30-handoff-qa.md` reproduz a marca duplicada ignorada após `10.` em `sdd why` e `pr-ready`.
- 2026-12-24 13:20 · `F5` · Vermelho em `5e82d3f0feda181f35745c774ab6a6bc149780b0` com o leitor original e os recortes da suíte até as novas asserções. Ambos deram rc 1. A fase avançou para `PR`, `why DOCS` informou checklist concluída e `pr-ready` devolveu rc 0 com o SHA publicado simulado. Os controles da QA passaram.
- 2026-12-24 13:28 · `F5` · Em `4bdd6a0adb1e791b6ff79282873127fdc6455a9e`, `bash tests/run-all.sh` passou em 23 etapas e a célula F5 deu `1 1 1`. A fase permaneceu em DOCS e o PR simulado #412 recebeu rc 1 com diagnóstico de duplicidade e SHA publicado. Os controles da QA passaram e as 79 âncoras do TODO conferiram.
- 2026-12-24 13:47 · `F6` · QA revalidou `87f097cc8e686338165f7cf3a98627dcce218dac`: suíte rc 0 em 23 etapas, 22 Checks verdes e F5 em `1 1 1` com recusa nos dois verbos. O F6 do `30-handoff-qa.md` reproduz avanço para PR e `ready` com marca duplicada após `-`, `+` e `*` isolados.
- 2026-12-24 14:17 · `F6` · Nos recortes das suítes sobre `1691caaa096b33c5d01bf538be25d34d5fa4c1b4`, os três marcadores produziram fase PR, checklist concluída e ready com rc 0. Ambos os recortes deram rc 1. No conteúdo de `cc10ef9553c65f1ae36b14b3f77ddb004b0b4ed8`, `bash tests/run-all.sh` deu rc 0 em 23 etapas e F6 deu `1 1`. Os três casos mantiveram DOCS e receberam recusa no PR simulado #412 com o SHA publicado. Os controles passaram e as 79 âncoras do TODO conferiram.
- 2026-12-24 14:37 · `F6` · Decisão do dono em 2026-12-24: a marca da checklist em mais de uma linha do `45-docs.md`, em qualquer lugar (exemplo, citação, frase ou célula), recusa o relatório. Substitui a contagem por cercas e listas de R9, F5 e F6, e muda três controles que aceitavam a repetição: `marked-indented-code`, `bare-ordered-in-paragraph` e `bare-bullet-in-paragraph`. A marca única em exemplo continua sem ativar a tabela. Commit do worker, com a corrida parada entre a EXEC e a QA.
- 2026-12-24 15:21 · `F6` · QA revalidou `c2eb0ac6c61f139e317f42626e82a1ca4337a667`: suíte verde em 23 etapas, 23 Checks verdes e F6 em `1 1`. O runner manteve DOCS com `-`, `+` e `*` isolados e o PR simulado #412 recusou as três variantes com o SHA publicado. Os 16 casos da regra de duplicidade por linha passaram nos dois verbos. As reproduções anteriores passaram.
- 2026-12-24 15:47 · `R10` · REVIEW r6 reproduziu no HEAD `ef335a895a088a04f91f547086eec81257711d53` a seleção da tabela de exemplo e a perda da checklist legada após linha temática, título Setext ou comentário HTML. Os dois roteiros deram rc 1 pelas divergências. A rodada revalidou os Checks de R9, F5 e F6.
- 2026-12-24 16:25 · `R10` · Decisão do dono em 2026-12-24: toda tabela com coluna `Status` conta, esteja onde estiver, e uma linha pendente num exemplo segura a fase. Vale com e sem a marca, porque a marca única dentro de um exemplo tinha a mesma falha. O leitor deixou de interpretar listas e cercas. Muda o controle invertido do R10: exemplo com `pend` e checklist concluída agora fica em DOCS. Limite declarado no código: um exemplo completo esconde uma tabela real sem coluna `Status`. Gerador contra o markdown-it, 16 mil relatórios: 27 pendências escapavam antes e zero depois. Commit do worker, com a corrida parada antes da EXEC.
- 2026-12-24 17:10 · `R10` · Em `f12c243d`: `check-gates.sh` rc 0 com as provas novas. A suíte `tests/run-all.sh` deu rc 0 em 23 etapas em `dcd2433c`; depois dele só mudou `tests/check-gates.sh`. O Check imprime `1 1` e os 36 mutantes do leitor morrem.
- 2026-12-24 17:48 · `F7` · QA revalidou `cca25948b78fcc5b3a0a4877dd9641bbc9dcfb25`: a suíte sob o coordenador passou em 23 etapas, os 24 Checks concluídos ficaram verdes e R10 deu `1 1`. O F7 do `30-handoff-qa.md` reproduz o bloqueio por `Status` espúrio nos dois verbos com tabelas completas em itens consecutivos. A primeira suíte falhou na sonda de HUP, registrada no TODO.md.
- 2026-12-24 17:50 · `F7` · Decisão do dono em 2026-12-24, limite para o leitor da checklist de DOCS (`docs_checklist_rows`): defeito que não ocorre nos 132 relatórios reais medidos e que não deixa passar pendência num relatório escrito como `agents/sdd-docs.md` manda é limite aceito, vai ao `TODO.md` e não abre incremento nem baixa nota. Defeito grave em outra parte continua segurando. O F7 (recusa a mais, nada escapa) cai nesse limite e saiu da tabela. O texto dele está no `30-handoff-qa.md`.
- 2026-12-24 17:50 · `F7` · O F7 e a sonda de HUP entram no `TODO.md` pelo worker, na limpeza depois do merge. `TODO.md` e a catraca voltaram ao conteúdo de `cca25948`, a árvore que a QA testou, porque registro fora da pasta da missão reabre a QA. REVIEW: escreva achado fora de escopo só no relatório da rodada, e o worker o leva ao `TODO.md`.
- 2026-12-24 18:25 · `REVIEW r7` · No HEAD `7c0dec214de11fa8f6b27bb50827e515438e6b31`, os 24 Checks e a suíte de 23 etapas passaram. R10 deu `1 1`, as duas jornadas reproduziram o limite aceito do F7 e não houve incremento novo. Documentation e Overall ficaram em B pelo boot de QA desatualizado.
- 2026-12-24 19:01 · `QA:close` · No HEAD `4b6d699b441dd0c6d69097ab73b64c860ea5e89f`, a suíte passou em 23 etapas, os 24 Checks passaram e R10 deu `1 1`. As duas jornadas com 13 variantes confirmaram as recusas, os controles com o SHA publicado e o limite aceito do F7. A QA foi revalidada após DOCS, sem incremento novo. A #533 segue aberta.
- 2026-12-24 20:00 — worker, revisão do #646. O Codex achou os espelhos do planner e do publisher atrasados, consertados em `26e2dd32`. O CodeRabbit trouxe cinco apontamentos menores. O do roteiro de F2 e R5 foi resolvido com a nota no `30-handoff-qa.md`. Quatro foram conferidos no código e vão ao `TODO.md` na limpeza pós-merge, pela régua do dono de que só HIGH, ou MEDIUM com confiança, abre rodada: (a) `destination_issue` em `bin/sdd-worker` não tem forma para um trecho que muda a primeira linha do documento, e recusa a mais; (b) o modo `headings` de `docs_proof_input` em `bin/sdd` não vê título Setext, então a forma antiga `section …, append` pode aceitar um trecho de outra seção, e nenhum documento do repo fora dos handoffs usa Setext; (c) a receita de fechamento do `agents/sdd-planner.md` aceita o item reaberto sem resolução e depois apagado, porque lê só o recibo antigo; (d) o `pr-ready` aceita uma rodada delta sem a prova da leitura das junções que a ADR 0037 pede.
- 2026-12-24 20:27 — worker, limpeza pós-merge. A #533 saiu da lista aberta pela triagem do dono, e o `check-r8-record.py` passou a aceitar o registro decidido que nomeia a issue e o inventário. Sem o item e sem o registro, ele continua reprovando.
- 2026-12-24 20:53 — worker, bots do #647. (a) O CodeRabbit notou que o chapéu do executor (`agents/sdd-executor.md` §4) e o da QA (`agents/sdd-qa.md` §7) ainda mandam registrar todo achado fora de escopo no `TODO.md`, sem a regra de entrada do princípio 5. Procede. Vai para a missão L9a, a próxima da fila, que já mexe nos chapéus. (b) O `check-r8-record.py` aceitava uma citação no lugar do registro decidido. Consertado neste commit, com o autoteste que reprovava antes.
