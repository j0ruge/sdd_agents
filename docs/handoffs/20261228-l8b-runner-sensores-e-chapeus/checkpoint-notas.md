# Notas de execução — Runner, sensores e chapéus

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


- 2026-12-28 12:48 · `I1` · Suíte de base em `bf339530` com rc 0. O Check deu `91 0` antes do conserto e `0 1` depois, com 12 provas. Deslocamento, exclusão e remoção de símbolo contam como violação nova. Um blob ilegível retorna 93. A base histórica consulta arquivos regulares pelo OID do commit. `--anchors TODO.md` mediu 35 âncoras, zero fora do alvo.
- 2026-12-28 12:48 · `I1` · A primeira suíte completa em `1b9be41a` retornou rc 1 no teste de paridade das saídas serial e paralela de `tests/check-health.sh`. O `find` reportou uma captura temporária ausente durante o teste de concorrência. A repetição no mesmo commit retornou rc 0 e `suite green`.
- 2026-12-28 12:48 · `I1` · **O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora** — conserto `1ad2a1ff`, recibo `1b9be41a` e Check `0 1`.
- 2026-12-28 12:48 · `I1` · **O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo** — conserto `1ad2a1ff`, recibo `1b9be41a` e Check `0 1`.
- 2026-12-28 12:48 · `I1` · A receita de fechamento retornou `resolved` para os dois títulos na árvore atual e após remoção simulada. Recusou os dois casos de cada controle em cópia descartável. Os controles cobriram remoção sem recibo, marcador no item vizinho, SHA inexistente, conserto fora da história e título reaberto sem resolução.
- 2026-12-28 13:11 · `I2` · A suíte de base em `3ab6491b` e a suíte na árvore do conserto `8f0dc94e` retornaram rc 0 e `suite green`. O Check foi de `90 0` a `0 1` com 13 provas. A ordem inversa, o descarte só de stderr seguido de duplicação, a mescla adicional e a leitura mesclada sem âncora continuaram reprovando. Na amostra da marca de aprovação, seis linhas com IDs repetidos deram dois casos, IDs apenas no grupo deram zero e o ANSI antes da marca impediu a leitura. `--anchors TODO.md` mediu 35 âncoras, zero fora do alvo. O recibo `ee494534` cobre **O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca** e **Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê**. A receita retornou `resolved` para ambos antes e depois da remoção simulada e recusou, para cada título, remoção sem recibo, marcador no vizinho, SHA inexistente, conserto fora da história e reabertura sem resolução.
- 2026-12-28 13:52 · `I3` · A suíte de base em `4ff1a4ab` e a suíte final do conserto `e675830a` retornaram rc 0 e `suite green`. O Check foi de `1 0 1 0` a `0 1 0 1`. Na primeira suíte após o conserto, os sensores funcionais passaram e a regra de pipefail recusou uma asserção do teste do worker. A asserção passou a descartar a saída do grep por redirecionamento. A fixture retomou F1 `pending` e R2 `doing`, preservou os 36 arquivos gerados e confirmou que a revisão recusa a árvore suja e que o EXEC barra a segunda falha depois do conserto do F1. O Codex avisou sobre a cópia defasada. O worker recusou aviso alheio ou incompleto, scaffold e preflight com rc diferente de zero. Foram medidas 35 âncoras de TODO e 1.080 de mutação, todas válidas. O recibo `c146cd99` cobre **O `sdd preflight` trava o relançamento de uma missão que já rodou fases** e **Campanha em Codex acumula cópias de agente defasadas sem aviso**. A receita retornou `resolved` para ambos antes e após remoção simulada e recusou remoção sem recibo, marcador no vizinho, SHA inexistente, conserto fora da história e reabertura sem resolução.
- 2026-12-28 14:25 · `I4` · A suíte de base em  e a suíte final da árvore do conserto  retornaram rc 0 e . O Check foi de  a . A primeira suíte pós-conserto acusou uma colisão de nome no ShellCheck, corrigida com a renomeação da variável, e a falta do aviso do preflight no caso , que passou na base e na repetição. O aceite alocou dois ADRs, recusou reutilizar , aceitou ambos em um commit e protegeu os dois inventários e a âncora do segundo status. O EXEC recusou a exclusão do segundo ADR e os probes rejeitaram vínculos, entradas e links inválidos. Foram medidas 35 âncoras de TODO e 1.080 de mutação, todas válidas. O recibo  cobre **O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão**. A receita retornou  antes e depois da remoção simulada. Recusou remoção sem recibo, marcador no vizinho, SHA inexistente, referência a conserto fora da história e reabertura sem resolução.
- 2026-12-28 14:25 · `I4` · Correção da nota anterior, cujos trechos em código foram truncados na gravação. A suíte de base em `e29aaf81` e a suíte final da árvore do conserto `1320e41c` retornaram rc 0 e `suite green`. O Check foi de `1 0` a `0 1`. A primeira suíte pós-conserto acusou uma colisão de nome no ShellCheck, corrigida com a renomeação da variável, e a falta do aviso do preflight no caso `build:prod`, que passou na base e na repetição. A prova alocou dois ADRs, recusou reutilizar `--spec`, aceitou ambos em um commit e protegeu os dois inventários e a âncora do segundo status. O EXEC detectou a exclusão do segundo ADR e os probes recusaram vínculos, entradas e links inválidos. As 35 âncoras de TODO e as 1.080 de mutação passaram. O recibo `66b1ba4a` cobre **O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão**. A receita retornou `resolved` antes e depois da remoção simulada. Recusou remoção sem recibo, marcador no vizinho, SHA inexistente, referência a conserto fora da história e reabertura sem resolução.
- 2026-12-28 14:53 · `I5` · A suíte de base em `246bbdf5` e a suíte final da árvore do conserto `341938bf` retornaram rc 0 e `suite green`. O Check foi de `1 0` a `0 1`. O fechamento listou as duas provas da base recém-obtida, preservou HEAD, branch, índice e arquivos dos dois worktrees e encontrou a missão exata no checkout atrasado. Os controles com fetch recusado descartaram a referência em cache tanto para a lista quanto para a busca da missão. Passaram as 35 âncoras de TODO e as 1.080 de mutação. O recibo `d263afe6` cobre **O `sdd close` não lista as resoluções quando a base mora noutro worktree**. A receita retornou `resolved` antes e depois da remoção simulada e recusou remoção sem recibo, marcador no vizinho, SHA inexistente, conserto fora da história e reabertura sem resolução.
- 2026-12-28 15:26 · `I6` · A suíte de base em `808193f1` retornou rc 0 e `suite green`. O Check passou de `1 0 1 0` a `0 1 0 1` no conserto `6e18dadf`. Os três boots receberam F1 e R1 no mesmo lugar. ID repetido, correção pendente, local distinto, teste, documento e handoff ficaram fora da lista. Nenhum boot com incremento pendente executou a suíte. O health distinguiu 29, 30 e 31 dias, ausência de histórico de conferência, falha de leitura, data futura ou inválida e renovação, com o rc preservado e sem rede observada na fixture. A data de commit prevaleceu sobre a de autoria, e citação no corpo não contou. O lint passou a reconhecer somente o assunto exato como dado. A primeira repetição de health confirmou o aviso, mas a catraca recusou a contagem antiga de capturas; as duas leituras elevam a contagem de 44 a 46. A leitura independente recebeu o contrato e os três artefatos em modo somente leitura. O leitor de Check reprovou os controles de regressão e jornada do exemplo de QA com resultados 17 e 19. O ensaio de segredo mediu a fonte e a nota com marcador sintético. As 35 âncoras de TODO, as 1.080 de mutação e a sincronização dos quatro chapéus passaram. O recibo `ee8df1e0` retornou `resolved` para os cinco títulos antes e depois da remoção simulada e recusou os cinco controles por título.
- 2026-12-28 15:58 · `I6` · A sessão terminou por prazo (3601 s) depois da suíte verde, e os commits dela ficaram na área Git temporária do adaptador, que foi apagada. A sessão orquestradora refez os commits com o mesmo conteúdo, após comparar os arquivos com a árvore testada: `98fa166f` virou `6e18dadf` e `f7b2a81c` virou `ee8df1e0`. O commit `051059d0`, citado no handoff como árvore avaliada, não existe mais. O preflight do relançamento mede a suíte de novo no HEAD atual.
- 2026-12-28 16:43 · `I3` · O preflight do relançamento recusou a suíte: o repositório de teste da retomada não tinha autor Git, e o sandbox dos gates roda com HOME vazia. Reproduzido com HOME vazia (rc 1) e consertado em `6467caee` pela sessão orquestradora, com o sim do dono. Com o conserto e a HOME vazia, `tests/check-preflight.sh` deu rc 0 e 270 verificações.
- 2026-12-28 17:30 · `F1` · O checkout atrasado consultou o PR da missão vizinha e recusou o fechamento da missão exata. Reprodução e controle em `30-handoff-qa.md`, seção F1.
- 2026-12-28 17:53 · `F1` · Suíte de base em `f35e2094` e suíte da árvore do conserto `dd5c0593` retornaram rc 0 e `suite green` em 23 etapas. O Check passou de `1 0 1` a `0 1 1`. Na reprodução, o checkout atrasado consultou apenas o PR 8 e avançou a base por fast-forward. A abreviação única selecionou seu PR e a ambígua foi recusada antes da consulta. Os dois controles de fetch recusado, as 35 âncoras de TODO e as 1.080 de mutação passaram.
- 2026-12-28 18:06 · `F1` · QA repetiu o Check em `c64edfa3` e obteve `0 1 1`. Na reprodução da seção F1 de `30-handoff-qa.md`, `stale` e `control` retornaram rc 0, consultaram somente o PR 8 e avançaram ao tip remoto por fast-forward. O reteste confirmou o conserto `dd5c0593`.
- 2026-12-28 18:29 · REVIEW r1 · Achado 1 abriu R1 para simplificar a seleção de missão. Achado 2 abriu R2 para vincular o OID ao fetch da base. Achados 3 e 4 abriram R3 para âncoras internas e aceite com barra. Os sete Checks e a suíte de 23 etapas passaram no SHA revisado. Nota geral C.
- 2026-12-28 19:00 · `R1` · R1 sabotage: restaurar a declaração anterior de variáveis → `close lists exactly the two proofs when the base is checked out elsewhere` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: usar a grafia literal no ID da consulta remota → `close resolves the exact fetched mission before local abbreviations` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: trocar o caminho exato pelo caminho da vizinha → `close refuses an exact fetched mission without a usable PR handoff` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: consultar o upstream para slug curto → `close keeps a unique local slug available when the upstream is unreachable` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: consultar o upstream apesar do ID exato local → `close refuses to list cached findings after a failed fetch` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir o fetch da consulta exata → `close cannot look up a missing mission from a cached ref` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: simular árvore sem a entrada consultada → `close finds the exact remote mission and fast-forwards the stale primary checkout` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: tratar erro de leitura da árvore como ausência → `close refuses to use an abbreviation when the fetched tree cannot be inspected` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: tratar ausência comprovada como presença → `close allows a unique dated abbreviation after confirming exact absence on the base` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: tratar erro de fetch como ausência → `close rejects the neighboring mission after a failed exact fetch` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: tratar falta de upstream remoto como falha de fetch → `close allows a unique dated abbreviation when no upstream is configured` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a recusa e o diagnóstico de fetch inconclusivo → `close rejects the neighboring mission after a failed exact fetch` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: ignorar a missão exata da base obtida → `close finds the exact remote mission and fast-forwards the stale primary checkout` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a atribuição do ID selecionado → `close finds the exact remote mission and fast-forwards the stale primary checkout` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a leitura do handoff de PR → `close finds the exact remote mission and fast-forwards the stale primary checkout` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a validação da URL do PR → `close refuses an exact fetched mission without a usable PR handoff` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a recusa do handoff de PR inválido → `close refuses an exact fetched mission without a usable PR handoff` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: suprimir a seleção local → `close lists exactly the two proofs when the base is checked out elsewhere` reprovou.
- 2026-12-28 19:00 · `R1` · R1 sabotage: repor o parâmetro e o ramo do callback no resolvedor genérico → controle verde porque nenhum chamador fornece o segundo argumento.
- 2026-12-28 19:00 · `R1` · R1 sabotage: repor a definição de `close_find_fetched_mission` → controle verde porque a definição reposta continua sem chamada.
- 2026-12-28 19:00 · `R1` · R1 sabotage: repor o ponto de chamada e religar a rota anterior → `close rejects the neighboring mission after a failed exact fetch` reprovou.
- 2026-12-28 19:00 · `R1` · A suíte de base em `b116081b` e a suíte da árvore do conserto `6efc78ae` terminaram com rc 0 e `suite green` em 23 etapas. O Check passou de `1 0 1 1` a `0 1 1 1`. No vermelho, o fetch recusado acionou o PR 7 e uma consulta ao Jira da vizinha. No verde, o fechamento recusou a seleção inconclusiva com zero consultas e o tip preservado. Os controles cobriram a leitura da árvore, a URL inválida, os IDs exatos local e remoto, a grafia com barras, a abreviação e a ambiguidade local. A listagem com base ocupada conservou as duas provas e os checkouts. ShellCheck, 36 âncoras de TODO e 1.080 âncoras de mutação passaram. O controle íntegro passou com grupo próprio, 35 s e 384 MiB por processo. As duas passadas reprovaram as mesmas 19 variantes executáveis. Os dois blocos repostos sem chamada permaneceram inacessíveis. Os logs estão em `/tmp/sdd-r1.7OIu8Z`.
- 2026-12-28 19:30 · `R2` · R2 sabotage: remover o subshell do fetch → `close removes its temporary fetch ref and reservation` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: retirar os nomes novos da declaração de variáveis locais → controle verde porque o subshell já isola as atribuições.
- 2026-12-28 19:30 · `R2` · R2 sabotage: suprimir a reserva do nome temporário → `close lists exactly the two proofs when the base is checked out elsewhere` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: usar a referência de acompanhamento como destino → `close lists exactly the two proofs when the base is checked out elsewhere` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: suprimir a remoção da referência temporária → `close removes its temporary fetch ref and reservation` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: suprimir a remoção do arquivo de reserva → `close removes its temporary fetch ref and reservation` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: omitir o destino explícito do refspec → `close lists exactly the two proofs when the base is checked out elsewhere` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: voltar a ler o OID de FETCH_HEAD → `close uses the base fetched by this invocation with competing fetches` reprovou.
- 2026-12-28 19:30 · `R2` · R2 sabotage: ignorar o retorno de falha do fetch → `close refuses to list cached findings after a failed fetch` reprovou.
- 2026-12-28 19:30 · `R2` · A suíte de base em `37527847` e a suíte da árvore do conserto `438d8adc` terminaram com rc 0 e `suite green` em 23 etapas. Na regressão focada em vermelho, o segundo fetch sobrescreveu `FETCH_HEAD` e a referência de acompanhamento. O fechamento consultou o PR 9 e avançou para o commit concorrente. No verde, consultou só o PR 8, avançou para o OID do próprio fetch e removeu a referência temporária e a reserva. O Check retornou `0 1 1 1`, incluindo a precedência da missão exata e as duas provas quando a base está em outro worktree. ShellCheck, 36 âncoras do TODO e 1.080 âncoras de mutação passaram. O controle íntegro da sabotagem passou com grupo próprio, 45 s e 384 MiB por processo. Uma execução intermediária teve o ShellCheck encerrado por sinal e timeout no teste de instalação do planner. Ambos passaram na suíte final. Logs em `/tmp/sdd-r2.2tjFma`.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura da função de leitura de entradas → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o comando que lê a entrada histórica → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento da função de leitura de entradas → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a leitura da entrada do TODO histórico → o controle de violação herdada do TODO histórico reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: repor a abertura da consulta antiga do TODO com sua continuação → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: repor a continuação da consulta antiga do TODO → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento reposicionado de `historical_blob` → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura do resolvedor de âncoras → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a inicialização do estado do resolvedor → o controle de violação herdada do TODO histórico reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura do laço de componentes → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a extração do componente corrente → o controle de violação herdada do TODO histórico reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura do ramo para caminhos com barra → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: não consumir o componente antes da barra → limite de 45 s atingido.
- 2026-12-28 19:52 · `R3` · R3 sabotage: ignorar a exigência de diretório após a barra final → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a separação do ramo para o último componente → limite de 45 s atingido.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a atribuição no ramo do último componente → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento dos ramos de consumo dos componentes → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura da escolha por componente → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar de pular componentes vazios e pontos → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura do ramo de diretório pai → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: permitir a subida a partir da raiz → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar de retirar o nome do último diretório → a remoção do link foi classificada como herdada.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar o diretório pai cair na consulta Git → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento da escolha por componente → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a leitura da entrada do componente → o controle de violação herdada do TODO histórico reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura da escolha por modo Git → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar de acumular o diretório visitado → o controle de âncora histórica fora do alvo reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura do ramo de link → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: retirar o limite de 40 links → limite de 45 s atingido.
- 2026-12-28 19:52 · `R3` · R3 sabotage: não contar os links seguidos → limite de 45 s atingido.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar de ler o blob do link → o controle de link histórico externo reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar o marcador final no texto do link → a remoção do link foi classificada como herdada.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a abertura da escolha pelo destino do link → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar de reconhecer um link para a raiz do repositório → o controle do link para a raiz reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento da escolha pelo destino do link → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a montagem do caminho após o link → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a seleção dos modos de arquivo regular → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: não publicar o OID do arquivo regular → o controle de âncora histórica fora do alvo reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a finalização do ramo de arquivo regular → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: ignorar uma entrada ausente ou de modo incompatível → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento da escolha por modo Git → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o fechamento do laço de componentes → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a única instrução do ramo histórico de `anchor_scan` → `bash -n` reprovou a estrutura.
- 2026-12-28 19:52 · `R3` · R3 sabotage: substituir a leitura nova pela consulta antiga sem links → a remoção do link foi classificada como herdada.
- 2026-12-28 19:52 · `R3` · R3 sabotage: permitir um link absoluto para fora do repositório → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: preservar a barra após subir um diretório → o controle de destinos inválidos passou a contar uma violação nova.
- 2026-12-28 19:52 · `R3` · R3 sabotage: repor a consulta antiga antes da nova, mantendo a atribuição que a sobrescreve → controle verde, pois a atribuição seguinte substitui o OID anterior nesta fixture.
- 2026-12-28 19:52 · `R3` · R3 sabotage: devolver uma leitura Git vazia sem erro → o controle de violação herdada do TODO histórico reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: pular o laço de componentes → o controle de âncora histórica fora do alvo reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: desconsiderar o destino lido do link → a remoção do link foi classificada como herdada.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover a inicialização do caminho relativo da missão → `approval covers the declared ADR set` reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: deixar o último componente pendente → o controle de âncora histórica fora do alvo reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: remover o caminho canônico para o arquivo da missão → `approval covers the declared ADR set` reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: voltar a usar `MISSION_DIR` literal no arquivo do aceite → `approval accepts slash-prefixed mission names with declared ADRs` reprovou.
- 2026-12-28 19:52 · `R3` · R3 sabotage: repor o caminho antigo antes da nova atribuição canônica → controle verde, pois a atribuição seguinte substitui o caminho anterior.
- 2026-12-28 19:52 · `R3` · R3 sabotage: retirar a declaração local das variáveis de ADR do comando isolado → controle verde, pois o processo do comando termina sem outro consumidor das variáveis.
- 2026-12-28 19:52 · `R3` · R3 sabotage: repor a declaração e atribuição antigas após o caminho já calculado → controle verde, pois a atribuição repete o mesmo caminho canônico.
- 2026-12-28 19:52 · `R3` · Em `14f3959a`, `bash tests/run-all.sh` retornou rc 0 em 23 etapas. No vermelho, a remoção do link gerou zero violações novas e o aceite com barra recusou o vínculo canônico. Na árvore de `4a00847a`, o Check deu `0 1 0 1`, ShellCheck passou, 36 âncoras do TODO ficaram no alvo e as 1.080 âncoras de mutação se aplicaram. A suíte final `nice -n 10 bash tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas. Os controles íntegros da sabotagem passaram com grupo próprio, 45 s e 384 MiB por processo. Um ensaio da suíte foi interrompido para ajustar SC2155 e outro para ampliar os controles de destino externo. Logs em `/tmp/sdd-r3.HO7w3n`.
- 2026-12-28 20:09 · `QA` · Revalidação em `35156121c6011a1d7d646de3bc98adac6f2147ec`: suíte do runner verde em 23 etapas. F1 e R1–R3 retestados em três jornadas. O sensor de gates atingiu 300 s após o aceite, e o bloco de fechamento passou nos 17 controles em fixture isolada. O sensor de TODO passou 300 probes. Foram conferidas 36 âncoras e 13 resoluções. Sem novos achados. Saídas em `/tmp/sdd-l8b-qa-close.8imxq9`.
- 2026-12-28 20:32 · `R4` · REVIEW r2, achado 1. Leitura de configuração Git com rc 128 consultou o PR e o ticket da vizinha. A seleção precisa distinguir erro de upstream ausente.
- 2026-12-28 20:32 · `R5` · REVIEW r2, achado 2. Remover o link ancorado de uma cadeia interna válida de 41 links retornou rc 0 e uma violação herdada. O controle de 40 links retornou uma nova.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o valor padrão na leitura de remote → close allows a unique dated abbreviation when no upstream is configured reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: tratar falha em remote como upstream ausente → close rejects an unreadable upstream remote reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o valor padrão na leitura de merge → close allows a unique dated abbreviation when no upstream is configured reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: tratar falha em merge como upstream ausente → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a leitura do PR na resolução local → close uses a local exact match when the upstream is unreachable reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: repor a leitura do PR após a seleção → controle verde. A leitura repete a mesma seleção local da fixture.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o comentário da classificação do Git → controle verde. O comentário descreve a distinção já medida no código.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a condição que seleciona a chave ilegível no stub → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a chamada ao Git com a configuração ilegível → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o fechamento da condição de leitura do Git → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a condição que registra o fetch no stub → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o registro de fetch do stub → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o fechamento da condição de registro de fetch → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o caminho da configuração ilegível → rc 1, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o caminho do registro de fetch → rc 1, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a configuração malformada da fixture → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a ativação do Jira nos cenários de erro → controle verde. A recusa termina antes do Jira com a opção ligada ou desligada. O runner original consultou o Jira com a opção ligada nos dois vermelhos.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a contagem inicial de falhas do grupo → rc 1, controle ausente: close rejects an inconclusive upstream configuration lookup.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a iteração das duas chaves → rc 1, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a limpeza do registro de Jira entre os casos → controle verde. O fechamento corrigido deixa o registro de Jira vazio nos dois casos. A limpeza isola as contagens caso uma regressão produza chamadas.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a inicialização do registro de fetch → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o locale e o PATH do stub → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a seleção da chave e o arquivo de configuração → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a chamada de fechamento na missão aguardada → close rejects an unreadable upstream merge reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a chamada de asserção de cada chave → controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a expectativa de retorno e efeitos → rc 1, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a medição de retorno e efeitos → rc 2, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o fechamento da iteração de chaves → rc 2, controle ausente: close rejects an unreadable upstream merge.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar o veredito agregado dos dois cenários → controle ausente: close rejects an inconclusive upstream configuration lookup.
- 2026-12-28 21:11 · `R4` · R4 sabotage: retirar a restauração da configuração de Jira para os casos seguintes → close resolves the exact fetched mission before local abbreviations reprovou.
- 2026-12-28 21:11 · `R4` · R4 sabotage: repor a âncora anterior de CLOSE_no_jira_skips_merge_check → o catálogo recusou o mutante com rc 90.
- 2026-12-28 21:11 · `R4` · R4 sabotage: aplicar a saída antecipada pela âncora atualizada de CLOSE_no_jira_skips_merge_check → close: with JIRA off an unmerged PR is still refused reprovou.
- 2026-12-28 21:11 · `R4` · A cópia reduzida da fixture precisou herdar o Jira desativado antes do bloco de fechamento. O controle íntegro passou após recompor essa preparação. O primeiro ensaio da suíte final foi interrompido ao apertar o controle de fetch para exigir um registro presente e zero chamadas.
- 2026-12-28 21:11 · `R4` · Em a59c2751, `nice -n 10 bash tests/run-all.sh` passou em 23 etapas. O Check de R4 ficou em `1 0 1 1 1 1` no vermelho. Ambas as falhas de configuração consultaram `pull/7` e uma vez o Jira da missão vizinha. A saída do sensor da suíte na árvore de `82301cd7` confirmou o Check em `0 1 1 1 1 1`, Bash e ShellCheck passaram, 36 âncoras do TODO ficaram no alvo e as 1.080 âncoras de mutação se aplicaram. A suíte final `nice -n 10 bash tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas. A reprodução com a contagem explícita de fetch e os controles de sabotagem usaram grupo próprio, 75 s e 384 MiB por processo. Saídas em `/tmp/sdd-r4.LnRAv7`.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2547 do sensor → rc 1.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2548 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2549 do sensor → rc 92 no controle the working tree accepts the 41-link chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2550 do sensor → rc 91 no controle removing the deep chain makes its anchor violation new.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2551 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2552 do sensor → rc 91 no controle the base accepts the deep chain and repeated directory alias and stops the growing cycle.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2553 do sensor → rc 92 no controle the base accepts the deep chain and repeated directory alias and stops the growing cycle.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2554 do sensor → rc 92.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2555 do sensor → rc 91 no controle the working tree accepts the 41-link chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2556 do sensor → rc 91 no controle the base accepts the deep chain and repeated directory alias and stops the growing cycle.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2557 do sensor → rc 91 no controle the base accepts the deep chain and repeated directory alias and stops the growing cycle.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2558 do sensor → limite de 25 s.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2559 do sensor → controle ausente ok    anchors detect the removal of a valid deep internal symlink chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2560 do sensor → rc 91 no controle baseline_says.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2561 do sensor → controle ausente ok    anchors detect the removal of a valid deep internal symlink chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2562 do sensor → rc 91 no controle mv.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2563 do sensor → rc 91 no controle removing the deep chain makes its anchor violation new.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2564 do sensor → controle ausente ok    anchors detect the removal of a valid deep internal symlink chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2565 do sensor → rc 91 no controle mv.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2566 do sensor → rc 91 no controle removing the reused directory alias also makes its anchor violation new.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2567 do sensor → controle ausente ok    anchors detect the removal of a valid deep internal symlink chain.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2568 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2569 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2570 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 2571 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3291 do sensor → rc 91 no controle a violation the ref had, moved down by an item above it, is inherited.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3292 do sensor → Check verde, pois as atribuições por índice já criam arrays indexados no Bash e a declaração explicita o tipo.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a linha 3265 da versão anterior do sensor → rc 91 no controle a violation the ref had, moved down by an item above it, is inherited.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3296 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3297 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3298 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3314 do sensor → rc 91 no controle a violation the ref had, moved down by an item above it, is inherited.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3315 do sensor → rc 91 no controle a violation the ref had, moved down by an item above it, is inherited.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a linha 3282 da versão anterior do sensor → Check verde, pois a consulta reposta calcula o mesmo caminho que a consulta atual e não muda seu resultado.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3319 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3320 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3321 do sensor → rc 2.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3322 do sensor → rc 91 no controle only links that cannot reach a regular file are invalid in both trees.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3323 do sensor → rc 91 no controle only links that cannot reach a regular file are invalid in both trees.
- 2026-12-28 21:36 · `R5` · R5 sabotage: retirar a linha 3324 do sensor → limite de 25 s.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a linha 3286 da versão anterior do sensor → rc 91 no controle removing the deep chain makes its anchor violation new.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a linha 3287 da versão anterior do sensor → rc 91 no controle a historical symlink outside the repository is an absent target.
- 2026-12-28 21:36 · `R5` · R5 sabotage: exigir sufixo menor que o salvo antes de liberar o link → rc 91 no controle removing the reused directory alias also makes its anchor violation new.
- 2026-12-28 21:36 · `R5` · R5 sabotage: ignorar a repetição de um link ainda em expansão → limite de 25 s.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a consulta anterior no lugar da consulta atual → Check verde, pois a substituição mantém a mesma expressão do caminho consultado.
- 2026-12-28 21:36 · `R5` · R5 sabotage: repor a linha anterior da âncora de historical_file_oid no TODO → 1 fora do alvo.
- 2026-12-28 21:36 · `R5` · Releitura da documentação confirmou a resolução confinada ao commit, o ciclo durante a expansão e o reuso depois de resolver o destino.
- 2026-12-28 21:36 · `R5` · O primeiro ensaio vermelho foi interrompido ao isolar o ciclo expansivo no histórico. Em fixture separada, realpath -e excedeu 3 s sob limite de 384 MiB.
- 2026-12-28 21:36 · `R5` · O mutante que exige sufixo estritamente menor mostrou que a medição intacta não detectava falso positivo apenas na base. O teste agora retira também o alias consecutivo e exige uma segunda violação nova. A suíte final foi reiniciada após ajustar a fixture.
- 2026-12-28 21:36 · `R5` · A primeira cópia focada da sabotagem omitiu a pasta do link externo. O controle íntegro passou após repor a preparação já usada pelo sensor.
- 2026-12-28 21:36 · `R5` · Em 022860c0, nice -n 10 bash tests/run-all.sh retornou rc 0 e suite green em 23 etapas. O Check de R5 foi 91 0 1 no vermelho, com zero violações novas e duas herdadas após a remoção. Na árvore de d00c17e2, ficou 0 1 1, com uma nova e uma herdada. Bash, ShellCheck e 36 âncoras do TODO passaram. A suíte final retornou rc 0, suite green em 23 etapas e validou 1.080 âncoras de mutação. Saídas em /tmp/sdd-r5.JRCVX6.
- 2026-12-28 21:48 · `F2` · Reprodução em `30-handoff-qa.md`, seção F2. Com duas entradas de `branch.main.merge`, `sdd close` consultou o PR 9 e avançou a base até a ref auxiliar, embora o upstream indicado pelo Git fosse `origin/main`.
- 2026-12-28 22:13 · `F2` · Check de `1 0 1 1` para `0 1 1 1` em `22aa9320`. Com duas refs de mescla, os dois clones passaram a consultar apenas o PR 8 e a avançar para `main`. A suíte passou nas 23 etapas. Saídas em /tmp/sdd-f2.BAcx0q.
- 2026-12-28 22:29 · `F2` · QA retestou a jornada em `b9c761b711eb3a450e77a19f037bc5a3c58b09ac`. Check `0 1 1 1`. Os dois clones consultaram só o PR 8 e avançaram à ponta de `main`. Controles de F1 verdes. Saídas em `/tmp/sdd-l8b-qa-final.8UwQEq/`.
- 2026-12-28 22:52 · `R6` · REVIEW r3, achado 1. Fetch restrito deixou o fechamento consultar o PR 7 e FIX-7 e omitir a prova com base ocupada. O controle de R4 passou nos dois casos. Simplificar a descoberta da base e conservar as provas de F1, R1, R2, R4 e F2. Saídas em /tmp/sdd-l8b-review-r3.RkLEgm.
- 2026-12-28 22:58 · `R6` · Desenho decidido pelo worker, quinto conserto da mesma seleção (F1, R1, R4, F2, R6): em `close_fetch_base`, só a configuração decide. Trocar o `for-each-ref` por `git config --get branch.<base>.remote` e `git config --get-all branch.<base>.merge`, usando a primeira entrada de merge; rc 1 é chave ausente (retorno 2), outro rc é leitura inconclusiva (retorno 1). Não consultar a ref de acompanhamento nem a ref local, e não somar outro estado. Ensaio em cópia: seis de seis em `r6-check-reproduction.sh` e os cenários de F1, R4 e F2 verdes; `2196fdb9` reprova quatro dos seis. O stub `lookup-failure` de `tests/check-gates.sh` injeta a falha em `for-each-ref` e precisa passar a `config`; `docs/pipeline.md` descreve a consulta antiga. Patch em /home/joruge/repos/sdd_agents/.git/sdd-worker-headless/20261117-zerar-as-issues/l8b/ensaios-r3/r6-desenho.patch.
- 2026-12-28 23:27 · `R6` · A abertura encontrou o stream EXEC-20261228-225315-df31b042 sem linha de fechamento no diário. Git status e git diff confirmaram árvore e índice limpos.
- 2026-12-28 23:27 · `R6` · Em acb7bf51, nice -n 10 bash tests/run-all.sh retornou rc 0 e suite green em 23 etapas. Saída em /tmp/sdd-r6.KMPvU2/baseline.log.
- 2026-12-28 23:27 · `R6` · Na base acb7bf51, a reprodução local consultou PR 7 e FIX-7 com fetch restrito e omitiu a lista na base ocupada. O teste focado reprovou antes da edição do runner. A célula completa deu 1 0 0 1 0 em cópia com o código anterior, com as seis falhas esperadas. Saídas em /tmp/sdd-r6.KMPvU2/focus-red-final.log e /tmp/sdd-r6.KMPvU2/check-red-sensor.log.
- 2026-12-28 23:27 · `R6` · R6 sabotage: retirar a inicialização de rc → a jornada de base ocupada perde as duas provas.
- 2026-12-28 23:27 · `R6` · R6 sabotage: aceitar erro de leitura de remote como ausência → a recusa antes de fetch, PR e Jira reprova.
- 2026-12-28 23:27 · `R6` · R6 sabotage: tratar ausência de remote como falha → reprova a abreviação sem a chave remote.
- 2026-12-28 23:27 · `R6` · R6 sabotage: aceitar erro de leitura de merge como ausência → a recusa antes de fetch, PR e Jira reprova.
- 2026-12-28 23:27 · `R6` · R6 sabotage: tratar ausência de merge como falha → reprova a abreviação sem a chave merge.
- 2026-12-28 23:27 · `R6` · R6 sabotage: escolher a última ref de mescla → o Check de F2 reprova.
- 2026-12-28 23:27 · `R6` · R6 sabotage: recolocar a chamada a for-each-ref → reprova a seleção exata quando a enumeração da ref local falha.
- 2026-12-28 23:27 · `R6` · R6 sabotage: recolocar o read da saída de for-each-ref → a prova de ancestralidade da base não aparece.
- 2026-12-28 23:27 · `R6` · R6 sabotage: recolocar a comparação com a ref local → a prova de ancestralidade da base não aparece.
- 2026-12-28 23:27 · `R6` · R6 sabotage: recolocar as declarações locais upstream e branch → controle verde. São nomes sem uso e sem efeito verificável na CLI. As instruções antigas que os usavam foram degradadas separadamente. O parágrafo de fechamento e a decisão da ADR 0042 foram relidos.
- 2026-12-28 23:27 · `R6` · Em 124847e3, nice -n 10 bash tests/run-all.sh retornou rc 0, suite green em 23 etapas e Check de R6 0 1 1 1 1. Saída em /tmp/sdd-r6.KMPvU2/suite-final.log.
- 2026-12-28 23:42 ·  · A reprodução da seção F3 de  retornou rc 1 em . Os três casos de valor configurado vazio consultaram o PR 7 e o FIX-7 sem fetch. Os retestes de R6, F1 e F2 passaram.
- 2026-12-28 23:42 · `F3` · Corrige os identificadores da nota anterior. A reprodução da seção F3 de `30-handoff-qa.md` retornou rc 1 em `f33d70a277b9f65679f65c6346f6b39cf554301c`. Os três casos de valor configurado vazio consultaram o PR 7 e o FIX-7 sem fetch. Os retestes de R6, F1 e F2 passaram.
- 2026-12-29 00:03 · `F3` · A reprodução e o teste novo ficaram vermelhos antes de 02948f9c. Depois, a reprodução passou nos cinco casos, o Check retornou 0 1 1 1 e a suíte passou nas 23 etapas. Saídas em /tmp/sdd-f3.NOPSdG/.
- 2026-12-29 00:18 · `F3` · Reteste de QA em `0222e3b0943c64b5db10ab993eb02c93430a6cbb`. Check `0 1 1 1`, reprodução de F3 verde nos cinco casos e duas jornadas de R6 verdes. Evidência em `30-handoff-qa.md` e nas saídas de `/tmp/sdd-l8b-qa-close.TGwT76/`.
2026-12-29 00:40 · `R7` · A REVIEW r4 reproduziu seleção da missão vizinha por valores truncados e por troca de upstream entre leituras. R7 reúne a descoberta fiel do par, a seleção exata e a listagem com a base ocupada. Os 15 Checks e a suíte completa passaram em 500c17b57800f4e9f48b380c63d6d6ca2a40108b.
- 2026-12-29 08:37 · `R7` · Decisão do dono em 2026-12-29, transcrita pelo worker: nome datado em `sdd close` só aceita a missão exata, no checkout ou na base buscada. Substitui o Check escrito pela r4. É o sétimo conserto da mesma busca (F1, R1, R4, F2, R6, F3, R7); os anteriores tentavam decidir quando a abreviação era segura, e este tira a abreviação do nome datado. Em `cmd_close`, qualquer falha ou ausência de upstream em `close_fetch_base` e a ausência na árvore buscada encerram com erro que pede o nome completo, antes de PR e Jira. O slug sem data continua em `resolve_mission`. Não mudar `close_fetch_base` nem somar estado. Limite aceito pelo dono: valor de configuração com quebra de linha e troca de upstream no meio do comando não recebem outro tratamento. Na seleção, o pior caso passa a ser a recusa ou a missão exata; na listagem com base ocupada, a leitura pode vir da base errada, e o comando só lista, nunca edita. Declarar esse limite em `docs/pipeline.md`, no parágrafo da base buscada. Em `tests/check-gates.sh`, cinco asserções esperam a abreviação datada e passam a esperar a recusa sem PR nem Jira: `close allows a unique dated abbreviation when no upstream is configured`, `close selects by upstream configuration` em no-remote, no-merge e local, e `close allows a unique dated abbreviation after confirming exact absence on the base`. Trocar os nomes que dizem allows e conservar os rótulos usados pelos Checks de R4, R6 e F3. A asserção nova `close requires the full mission name for a dated name` reúne essas recusas. Atualizar o parágrafo de `docs/pipeline.md` que permite abreviação única. Ensaio em cópia: nenhum cenário de seleção consultou a missão vizinha, e só essas cinco asserções reprovaram em `check-gates.sh`; suíte inteira e listagem com base ocupada não foram medidas. Patch em /home/joruge/repos/sdd_agents/.git/sdd-worker-headless/20261117-zerar-as-issues/l8b/ensaios-r4/r7-nome-completo.patch.
- 2026-12-29 09:07 · `R7` · R7 sabotage: retirar a chamada de close_fetch_base → reprova a proteção contra consulta à vizinha após fetch falho.
- 2026-12-29 09:07 · `R7` · R7 sabotage: tirar o pedido do nome completo do erro de busca → reprova o diagnóstico de fetch falho.
- 2026-12-29 09:07 · `R7` · R7 sabotage: repor o tratamento do rc 2 como permissão de fallback → reprova a recusa da abreviação sem upstream.
- 2026-12-29 09:07 · `R7` · R7 sabotage: retirar a consulta ls-tree ao OID buscado → reprova a seleção exata e o avanço ao OID remoto.
- 2026-12-29 09:07 · `R7` · R7 sabotage: retirar o diagnóstico da inspeção do OID → reprova a recusa explícita quando a árvore buscada é ilegível.
- 2026-12-29 09:07 · `R7` · R7 sabotage: voltar a limpar fetched_base quando falta a entrada → reprova a recusa da abreviação após ausência na base.
- 2026-12-29 09:07 · `R7` · R7 sabotage: tirar o pedido do nome completo do erro de ausência na árvore → reprova o diagnóstico de ausência na base.
- 2026-12-29 09:07 · `R7` · As linhas estruturais removidas do if/elif foram exercitadas com os braços que reabrem a resolução local. Controle e sete mutantes rodaram em cópia descartável com timeout de 100 s, grupo próprio e ulimit -v de 2 GiB. O parágrafo da base e a decisão da ADR 0042 foram relidos.
- 2026-12-29 09:07 · `R7` · O checkout abriu limpo. O stream EXEC-20261229-004147-f3fcc927.stream.jsonl que o runner informou sem fechamento existia como caminho ignorado. Nenhum .bak ou mutante aplicado apareceu no diff.
- 2026-12-29 09:07 · `R7` · Em 81563a66, as cinco abreviações consultaram PR 7 e Jira da vizinha. O recorte de fechamento retornou rc 1 com sete falhas esperadas, incluindo os dois diagnósticos. A execução ampliada em cópia simples também reprovou o sensor de riscos pela ausência da fixture histórica de 01-plano.md. O recorte preservou os controles de seleção exata e listagem.
- 2026-12-29 09:07 · `R7` · Nos retestes da r4 sob o contrato decidido pelo dono, as quatro variantes que antes consultavam a vizinha passaram a retornar rc 1 e zero consultas. Com a base ocupada, a listagem confirmou as duas provas de controle e omitiu a prova nos dois casos anômalos, com os dois HEADs preservados.
- 2026-12-29 09:07 · `R7` · Em 7780ce59, nice -n 10 bash tests/run-all.sh retornou rc 0 e suite green em 23 etapas. A célula de R7 retornou 0 1 1 1 1. Saídas em /tmp/sdd-r7.hxu0tK/.
- 2026-12-29 09:22 · `F4` · Reproduzido na seção F4 de `30-handoff-qa.md`, em `edb385cb7d770f2370132d04a9ed4be6656c530b`. A data sozinha e a data seguida de hífen consultaram o PR 7 e o FIX-7 da missão vizinha. R7 retornou `0 1 1 1 1` e as jornadas de seleção exata e listagem com base ocupada passaram.
- 2026-12-29 09:31 · `F4` · Desenho do worker, dentro da decisão do dono registrada em R7. Todo ID de missão começa pela data, então toda entrada que começa com número pode ser parte dela. Em `cmd_close`, trocar a condição `MISSION_ID_RE` por `[[ "$id" == [0123456789]* ]]` e, dentro do bloco, recusar antes do fetch a entrada que não casa com `MISSION_ID_RE`, com o texto `use the full mission name`. Não somar outra forma nem mexer em `resolve_mission`. O teste novo cobre `20261228`, `20261228-`, um pedaço da data (`1228`) e `2`, todos sem PR nem Jira. Consequência aceita: slug que começa com número também pede o nome completo; dizer isso em `docs/pipeline.md`. Ensaio em cópia de 18fe2312: a reprodução de F4 passou, outras nove formas foram recusadas sem consulta e `check-gates.sh` deu rc 0 com 726 asserções. Suíte inteira não medida. Patch em /home/joruge/repos/sdd_agents/.git/sdd-worker-headless/20261117-zerar-as-issues/l8b/ensaios-r4/f4-comeca-com-numero.patch.
- 2026-12-29 10:19 · `F4` · Em `c056deb8`, F4 passou de `1 0 1 1 1` a `0 1 1 1 1`. Quatro entradas numéricas deixaram de consultar a vizinha e a reprodução de QA passou. Suíte verde em 23 etapas. O checkout abriu limpo e o stream sem fechamento estava ignorado. Saídas em `/tmp/sdd-f4.08v54U/`.

- 2026-12-29 10:36 · `QA:close` · Em `c02745bd26beb1c372ae9646e42fd5a778db2382`, a célula F4 deu `0 1 1 1 1` e a reprodução em `30-handoff-qa.md` passou. A data parcial e a abreviação datada pediram o nome completo sem consultar a vizinha. A seleção exata e a listagem com base ocupada passaram. A suíte do runner já estava verde em 23 etapas. Saídas em `/tmp/sdd-l8b-qa-f4.yHiO2A/`.
- 2026-12-29 11:00 · `REVIEW:r5` · R7 e F4 passaram. A prova indevida de I5 existe antes do delta, e a divergência do manual é de prosa. Ambos foram para o TODO, sem abrir R. Test Coverage, Documentation e Overall B; 17 Checks e suíte de 23 etapas verdes.
- 2026-12-29 11:02 · `REVIEW:r5` · Nota do worker. O achado 1 da r5 está dentro do limite que o dono aceitou em 2026-12-29, transcrito na nota `R7` das 08:37: com quebra de linha no valor de configuração ou troca de upstream no meio do comando, a listagem com base ocupada pode ler a base errada, e o comando só lista, nunca edita. Isso inclui a frase `in main` sobre um commit de outra ref. O escopo de I5 fica sem esse caso e não haverá outro conserto nem teste dele nesta missão. O item saiu dos abertos do `TODO.md` e virou uma linha na seção decidida. O achado 2 foi corrigido em `docs/pipeline.md`, que agora separa formato inválido (sem fetch) de prefixo com formato válido (recusado depois do fetch) e manda confirmar o conserto na base antes de remover um item. Catraca de volta a 36. A próxima rodada avalia Test Coverage contra o escopo decidido e segue livre para reprovar por qualquer outro motivo.
- 2026-12-29 11:32 · `REVIEW:r6` · 17 Checks passaram e a suíte verde de 23 etapas foi reutilizada no SHA revisado. I5 passou no escopo decidido. Test Coverage A, Documentation B e Overall B pela busca de referências sem recibo na r5, registrada na fila. Nenhum incremento novo.

- 2026-12-29 12:16 · `EXEC:TEST_CMD` · Em `2c643c93`, a fixture passou a ler os descritores herdados pelo próprio find. O ensaio reproduziu o ENOENT no processo pai e passou em 100 leituras no processo leitor. A primeira suíte retornou rc 1 por três asserções do worker. O reteste isolado do plano antecipado passou e a repetição da suíte retornou rc 0 em 23 etapas. Saídas em /tmp/sdd-l8b-exec-suite.ortw2C/. Os 17 incrementos estavam concluídos.
- 2026-12-29 12:33 · `QA:close` · Em `d64fa745a48fbe34c93452579ea540b509f56c71`, a suíte do runner passou em 23 etapas. `tests/check-gates.sh` passou com 731 asserções, e R7 e F4 deram `0 1 1 1 1`. As reproduções da seleção exata, das recusas sem consulta à vizinha e da listagem com a base ocupada passaram. Zero achados novos. Saídas em `/tmp/sdd-l8b-qa-close-final.uLZg0m/`.
- 2026-12-29 12:57 · `REVIEW:r7` · Em `a529dd7c`, 17 Checks e suíte de 23 etapas verdes. O achado 1 virou R8. Com slot herdado, a fixture reprovou na leitura válida e aprovou quando o leitor falhou. O achado de prosa segue no item aberto. Saídas em `/tmp/sdd-l8b-review-r7.tYO1Qk/`.
- 2026-12-29 12:58 · `REVIEW:r7` · Nota do worker. `R8` saiu do checkpoint sem conserto. A falha do achado 1 da r7 só apareceu com rc 1 injetado na leitura de `/proc/self/fd` dentro da fixture do pool. Pela regra do dono de 2026-12-26 (L9c), caso que só existe provocado à mão vira limite registrado e a missão segue para o PR. Limite aceito: em `tests/check-health.sh`, se `find /proc/self/fd` falhar, a fixture conta zero slots e a asserção passa sem ter medido. Na leitura normal ela detecta o slot herdado e reprova, como a própria r7 mediu. Não haverá conserto nem teste disso nesta missão. A próxima rodada segue livre para reprovar por qualquer outro motivo.
- 2026-12-29 13:23 · `DOCS` · Em `bde12112`, manuais, remissões dos ADRs e KAIZEN_LOG alinhados. Forma do TODO, 38 âncoras, catraca e idioma passaram. A proposta da rule protegida está em `45-docs.md`.
- 2026-12-29 13:38 · `QA:close` · Em `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277`, o runner registrou a suíte verde em 23 etapas. `tests/check-gates.sh` passou com 731 asserções, e R7 e F4 deram `0 1 1 1 1`. As reproduções confirmaram a seleção exata, as recusas sem consulta à vizinha e a listagem com a base ocupada. Zero achados novos. Saídas em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/`.
- 2026-12-29 14:34 · `REVIEW:r8` · Rodada delta do PR #674 em `a47a2b8a`, com A em todos os critérios. Oito textos e cinco apontamentos do CodeRabbit corrigidos, um recusado com medição. Suíte e 17 Checks verdes no mesmo SHA.
