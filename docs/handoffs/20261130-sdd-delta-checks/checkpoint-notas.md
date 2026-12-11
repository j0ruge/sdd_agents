# Notas de execução — Replay seletivo dos Checks e reúso da suíte na REVIEW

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

- 2026-12-06 17:50 · `I1` · Check `0 1` e suíte da entrega verdes. No segundo HEAD da L5c, o seletivo executou nove Checks, reaproveitou o I2 histórico e preservou os dez vereditos, com as duas suítes integrais verdes. Evidência em `record-I1.md`.

- 2026-12-06 18:10 · I1 · Após timeout da sessão Codex, a entrega e os recibos foram conferidos e o commit e0f69ebc5ef6a4942c6a9e8f39d05bc3ae0509f3 foi gravado no checkout oficial. O SHA provisório da sessão privada foi substituído no checkpoint.
- 2026-12-06 20:06 · `I2` · Check `0 1 0 1` e suíte integral verdes em 21 etapas. Controle e seletivo no mesmo HEAD, cadeia validada e integração independente no PR simulado em `record-I2.md`. A cópia ignorada `.sdd-tmpguard-i2-qjLBQa` ficou no checkout porque o ambiente recusou sua remoção.
- 2026-12-06 21:01 · `I3` · Check `0 1 0 1`. O ensaio integral anterior à correção da fixture retornou 1 por herdar o marcador do processo pai. Reproduzido e corrigido na fixture. Piloto pareado pendente, com SHAs e comandos em `record-I3.md`.

- 2026-12-07 00:11 · I3 · Piloto real comparou duas chamadas no controle e uma no reúso, com o mesmo SHA e veredito verde. Check `0 1 0 1`. Resultado em `record-I3.md`.
- 2026-12-07 03:23 · `QA` · Três jornadas de CLI verdes no SHA `331b09c09e9a1c73e487228ab96d9a8fa1b24c11`. `tests/run-all.sh` retornou 0 em 21 etapas. Nenhum achado confirmado. Evidências em `30-handoff-qa.md`.
- 2026-12-07 04:18 · `REVIEW r1` · Checks I1–I3 e suíte integral verdes. Nota B. Achado 1 gerou R1 (prova aceita com bytes ou modo alterados). Achado 2 gerou R2 (caminho com barra final). Os achados 3 e 4 de documentação foram para `TODO.md`.
- 2026-12-07 05:16 · R1 sabotage: falha da leitura descartada → recusa de prova diante de link rastreado
- 2026-12-07 05:16 · R1 sabotage: hashlib omitido → oferta válida no checkout de controle
- 2026-12-07 05:16 · R1 sabotage: os omitido → oferta válida no checkout de controle
- 2026-12-07 05:16 · R1 sabotage: stat omitido → oferta válida no checkout de controle
- 2026-12-07 05:16 · R1 sabotage: subprocess omitido → oferta válida no checkout de controle
- 2026-12-07 05:16 · R1 sabotage: lista sem caminhos → fallback de modo, bytes do script e bytes do insumo
- 2026-12-07 05:16 · R1 sabotage: laço limitado ao entrypoint → fallback com rc 1 após mudar o insumo rastreado
- 2026-12-07 05:16 · R1 sabotage: abertura segue link simbólico → recusa de prova diante de link rastreado
- 2026-12-07 05:16 · R1 sabotage: modo constante → fallback com rc 126 após retirar a permissão de execução
- 2026-12-07 05:16 · R1 sabotage: tipo regular presumido → recusa de entrada FIFO na leitura da árvore
- 2026-12-07 05:16 · R1 sabotage: tipo especial aceito → recusa de entrada FIFO na leitura da árvore
- 2026-12-07 05:16 · R1 sabotage: digest omitido → oferta válida no checkout de controle
- 2026-12-07 05:16 · R1 sabotage: leitura truncada → fallback com rc 127 e rc 1 após mudanças de bytes
- 2026-12-07 05:16 · R1 sabotage: bytes descartados → fallback com rc 127 e rc 1 após mudanças de bytes
- 2026-12-07 05:16 · R1 sabotage: modo não chega à prova → fallback com rc 126 após retirar a permissão de execução
- 2026-12-07 05:16 · R1 sabotage: digest não chega à prova → fallback com rc 127 e rc 1 após mudanças de bytes
- 2026-12-07 05:16 · R1 sabotage: delimitador do heredoc quebrado → `bash -n bin/sdd`
- 2026-12-07 05:16 · `R1` · Sabotagens em cópia isolada, com processo próprio, teto de 30 s e memória virtual de 512 MiB. Controles verdes antes e depois. O comentário e o parágrafo do manual foram conferidos com o contrato da REVIEW.
- 2026-12-07 05:16 · `R1` · Fora do incremento, `SDD_MUTANT=1` suprimiu a oferta da prova em um ensaio do worker no HEAD inicial, embora a suíte retornasse 0. O controle sem o marcador consumiu a prova. Achado registrado no `TODO.md`.
- 2026-12-07 05:16 · `R1` · Check `0 1 1` e `tests/run-all.sh` verde em 21 etapas. O fallback mediu rc 126 para modo, 127 para bytes do script e 1 para bytes de um insumo rastreado no mesmo SHA. A integração mediu a suíte no SHA publicado pela fixture. Entrega `0da06123`.
- 2026-12-07 05:58 · R2 sabotage: variável do diretório tornada somente leitura → a fixture nominal ficou sem execução e retornou 1
- 2026-12-07 05:58 · R2 sabotage: resolução trocada pelo caminho bruto → a barra final chegou ao produtor como nome vazio, rc 1
- 2026-12-07 05:58 · R2 sabotage: busca da raiz apontada para fora do checkout → a fixture nominal retornou 1 sem testemunha da suíte
- 2026-12-07 05:58 · R2 sabotage: extração restaurada para o argumento original → a barra final deixou o nome vazio, rc 1
- 2026-12-07 05:58 · `R2` · Sabotagens em cópia isolada, com grupo próprio, teto de 30 s e 512 MiB. Controles verdes antes e depois. Restaurar apenas a declaração local ou o argumento de repo_root manteve o probe verde: a CLI só usa a variável nessa chamada e o Git resolve as grafias da fixture. Conferi o parágrafo do manual e a orientação do worker.
- 2026-12-07 05:58 · `R2` · Red com barra final, rc 1 e nenhuma execução. Check `0 1 1`, 141 sondas do worker e suíte integral de base verde em 21 etapas. Entrega `6b659157`.
- 2026-12-07 07:00 · REVIEW r2 · Achado 1 virou R3. O contador mediu 70 achados e a catraca leu 69 no baseline. Check R3 retornou 0 0. R1 e R2 foram confirmados e os cinco Checks concluídos e a suíte ficaram verdes.
- 2026-12-07 07:32 · R3 sabotage: total de 70 trocado por 69 em cópia isolada → Check `0 0` e duas falhas da catraca.
- 2026-12-07 07:32 · R3 sabotage: linha 69 recolocada ao lado de 70 → a catraca rejeitou a entrada obsoleta com rc 1. O Check isolado retornou `0 1`.
- 2026-12-07 07:32 · `R3` · Suíte de base verde em 21 etapas. Check `0 0` no HEAD inicial e `0 1` na entrega `50ca7725`. Controles da catraca verdes antes e depois, com grupo próprio, teto de 30 s e memória virtual de 512 MiB.
2026-12-07 08:40 · REVIEW r3 · Achados 1 e 2 viraram R4. O baseline com 70 e 69 passou no Check de R3 e falhou na catraca. A linha válida com comentário obteve o resultado inverso. O baseline vigente com 70 passou, assim como os seis Checks e a suíte de 21 etapas.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 158 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 159 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 160 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 161 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 162 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 163 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 164 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 165 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 166 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 167 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 168 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 169 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 170 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 172 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 173 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 174 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 90).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 175 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 176 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 177 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 178 de `tests/check-health.sh` → a sonda perdeu o diagnóstico do baseline no caso comentado.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 179 de `tests/check-health.sh` → a sonda que deveria reprovar o caso comentado retornou 0.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 180 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 182 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 183 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 184 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 185 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 186 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 187 de `tests/check-health.sh` → a remoção da comparação com o contador deixou de reprovar o total obsoleto.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 188 de `tests/check-health.sh` → a remoção do limite de unicidade deixou de reprovar a duplicata idêntica.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 189 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 190 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 191 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 192 de `tests/check-health.sh` → a sonda perdeu o diagnóstico de entradas conflitantes.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 193 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 194 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 195 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 196 de `tests/check-health.sh` → a remoção da normalização de comentários deixou de reprovar o caso comentado.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 197 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 198 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 199 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 1).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 200 de `tests/check-health.sh` → a sonda perdeu o diagnóstico do caso comentado.
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 201 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: retirada da linha 202 de `tests/check-health.sh` → o controle das duas marcas de R4 reprovou (rc 2).
- 2026-12-07 10:03 · R4 sabotage: caminho do checkpoint desviado na cópia do catálogo → o cp apontou o caminho ausente e a sonda deixou de encontrar o Check, rc 90.
- 2026-12-07 10:03 · R4 sabotage: criação do diretório do checkpoint retirada da cópia do catálogo → o cp apontou o caminho ausente e a sonda deixou de encontrar o Check, rc 90.
- 2026-12-07 10:03 · R4 sabotage: cópia do checkpoint retirada do catálogo → a sonda não encontrou a linha de R3, rc 90.
- 2026-12-07 10:03 · R4 sabotage: normalização de comentário retirada da célula de R3 → a sonda de linha comentada reprovou, rc 1.
- 2026-12-07 10:03 · R4 sabotage: remoção de espaços finais retirada da célula de R3 → a sonda de linha válida com espaço final reprovou, rc 1.
- 2026-12-07 10:03 · R4 sabotage: seleção da chave `todo-findings` desabilitada → a sonda com comentário em linha própria reprovou, rc 1.
- 2026-12-07 10:03 · R4 sabotage: unicidade afrouxada na célula de R3 → a sonda rejeitou o falso verde da duplicata idêntica, rc 1.
- 2026-12-07 10:03 · R4 sabotage: igualdade com o contador removida da célula de R3 → a sonda rejeitou o falso verde do total obsoleto, rc 1.
- 2026-12-07 10:03 · `R4` · Sabotagens em cópias isoladas, com grupo próprio, teto de 30 s e memória virtual de 512 MiB. Controles verdes antes e depois. Conferi a prosa de replay e a descrição da cópia do catálogo.
- 2026-12-07 10:03 · `R4` · A cópia mínima do catálogo reproduziu o achado aberto dos três guias do `check-hat.sh`. Registrei a recorrência no `TODO.md` e incluí os guias somente na cópia descartável para isolar o vermelho de R4.
- 2026-12-07 10:03 · `R4` · Check `1 0 0` com a célula antiga na cópia isolada e `0 1 1` na entrega `bffdad64`. As duas suítes integrais passaram em 21 etapas. O baseline nominal segue com 70 achados.

## Retomada após a interrupção da quarta REVIEW

O Check de R3 e as sondas do `check-health.sh` usam o mesmo validador AWK versionado. A suíte
automática fornece apenas os dados do baseline ao validador. O catálogo voltou a montar a
cópia sem o checkpoint da missão.

Com o checkpoint ausente em uma cópia, `check-health.sh` saía com rc 90 antes da correção.
Na cópia corrigida, a suíte do sensor passou e confirmou as duas marcas de R4. O Check de
R3 continua esperando `0 1` para o baseline corrente. A calibração do sensor passou a usar dois
achados próprios da fixture. No sandbox Codex, o controle passou e o mutante
`HEALTH_todo_count_blind` foi detectado com rc 1. Os recibos estão em
`/home/joruge/.local/state/sdd-worker/20261117-zerar-as-issues/l5e-r5-defensive.0Pxd1viq`.
- 2026-12-07 17:01 · `R5` · REVIEW r4, achado 1. A troca isolada pela célula antiga de R3 restaurou os dois defeitos com R4 ainda em `0 1 1`. O Check de R5 exige acusar a perda do vínculo.
- 2026-12-07 17:57 · R5 sabotage: troca da célula pela de `6ef290c9` → Check `1 0` e ausência da marca de R5, com as duas marcas de R4.
- 2026-12-07 17:57 · R5 sabotage: seleção de R4 em vez de R3 → a comparação da célula reprovou, rc 1.
- 2026-12-07 17:57 · R5 sabotage: remoção da normalização nas bordas da célula → a comparação da célula reprovou, rc 1.
- 2026-12-07 17:57 · R5 sabotage: cabeçalho da tabela e caminho do checkpoint alterados em ensaios distintos → cada leitura reprovou, rc 90.
- 2026-12-07 17:57 · R5 sabotage: diagnóstico estrutural suprimido → a sonda da duplicata acusou o falso verde em vez da recusa com rc 90.
- 2026-12-07 17:57 · R5 sabotage: unicidade afrouxada → a sonda da duplicata acusou o falso verde `0 1` em vez da recusa com rc 90.
- 2026-12-07 17:57 · R5 sabotage: leitura do esperado omitida e saída esperada alterada em ensaios distintos → cada comparação reprovou, rc 1.
- 2026-12-07 17:57 · R5 sabotage: comparação forçada a aceitar → a sonda histórica acusou `0 1` em vez de `1 0`.
- 2026-12-07 17:57 · R5 sabotage: marca verde retirada → a sonda do controle acusou `0 0` em vez de `0 1`.
- 2026-12-07 17:57 · R5 sabotage: falha suprimida → a sonda histórica acusou `0 0` em vez de `1 0`.
- 2026-12-07 17:57 · R5 sabotage: ramo alternativo retirado → a sonda do trecho acusou rc 0 diante de uma célula divergente, esperado rc 1.
- 2026-12-07 17:57 · R5 sabotage: fechamento do bloco AWK retirado → o analisador reprovou, rc 2.
- 2026-12-07 17:57 · R5 sabotage: fechamento do heredoc retirado → a sonda de sintaxe acusou delimitador ausente.
- 2026-12-07 17:57 · R5 sabotage: fechamento da condicional retirado → a sonda de sintaxe reprovou, rc 2.
- 2026-12-07 17:57 · R5 sabotage: cópia do checkpoint omitida no catálogo → o controle reprovou com `HARNESS-BROKEN` por falta da célula única.
- 2026-12-07 17:57 · R5 · Célula com comando extra para criar um arquivo sentinela reprovou com rc 1. O arquivo permaneceu ausente.
- 2026-12-07 17:57 · R5 · Grupos próprios para os ensaios isolados, teto de 120 s por sensor e 512 MiB de memória virtual. Controles verdes antes e depois. Conferi a descrição da cópia. A sintaxe Bash cobre a estrutura da asserção.
- 2026-12-07 17:57 · `R5` · Check `0 0` na base e `0 1` na entrega `6bc66ad2`. As duas suítes integrais passaram em 21 etapas. Evidência e boot no `20-handoff-exec.md`.
- 2026-12-07 18:58 · REVIEW r5 · R5 detectou a célula histórica de R3. Achado 1 gerou R6 `pending` porque o replay aceitou o cabeçalho compacto e o teste de saúde retornou 90.
- 2026-12-07 19:49 · `R6` · A nova asserção mediu `1 0 1` com a leitura antiga e `0 1 1` após aceitar o cabeçalho compacto. Saídas em `/tmp/sdd-r6.zTnDfAOm/health-red.log` e `/tmp/sdd-r6.zTnDfAOm/health-green.log`.
- 2026-12-07 19:49 · R6 sabotage: abertura da função leitora retirada → caso leitor-1 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: separador de campos alterado → caso leitor-2 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: grafia antiga do cabeçalho restaurada → caso leitor-3 observou rc/marcas R6/R5 1 0 1.
- 2026-12-07 19:49 · R6 sabotage: coluna lida trocada pelo título → caso leitor-4 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: fechamento do intervalo AWK retirado → caso leitor-5 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: guarda de unicidade suprimida → caso leitor-6 observou rc/marcas R6/R5 1 1 0.
- 2026-12-07 19:49 · R6 sabotage: entrada do leitor trocada por arquivo vazio → caso leitor-7 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: fechamento da função leitora retirado → caso leitor-8 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: leitura do checkpoint real apontada para arquivo vazio → caso leitor-9 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: cabeçalho da fixture trocado por outro identificador → caso fixture-1 observou rc/marcas R6/R5 1 0 1.
- 2026-12-07 19:49 · R6 sabotage: linha da fixture trocada para outro ID → caso fixture-2 observou rc/marcas R6/R5 1 0 1.
- 2026-12-07 19:49 · R6 sabotage: comparação com a célula esperada suprimida → caso fixture-3 observou rc/marcas R6/R5 0 1 1.
- 2026-12-07 19:49 · R6 sabotage: marca de sucesso suprimida → caso fixture-4 observou rc/marcas R6/R5 0 0 1.
- 2026-12-07 19:49 · R6 sabotage: ramo alternativo retirado → caso fixture-5 observou rc/marcas R6/R5 1 1 1.
- 2026-12-07 19:49 · R6 sabotage: falha da asserção suprimida → caso fixture-6 observou rc/marcas R6/R5 0 0 1.
- 2026-12-07 19:49 · R6 sabotage: descrição do diagnóstico retirada → caso fixture-7 observou rc/marcas R6/R5 1 0 1.
- 2026-12-07 19:49 · R6 sabotage: fechamento da asserção retirado → caso fixture-8 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: linha 1 da antiga leitura recolocada → caso linha-antiga-1 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: linha 2 da antiga leitura recolocada → caso linha-antiga-2 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: linha 3 da antiga leitura recolocada → caso linha-antiga-3 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: linha 4 da antiga leitura recolocada → caso linha-antiga-4 observou rc/marcas R6/R5 90 0 0.
- 2026-12-07 19:49 · R6 sabotage: bloco END antigo duplicado → o primeiro exit termina o AWK e o segundo bloco é inalcançável. A remoção da guarda ativa foi detectada por leitor-6.
- 2026-12-07 19:49 · R6 sabotage: linha 6 da antiga leitura recolocada → caso linha-antiga-6 observou rc/marcas R6/R5 2 0 0.
- 2026-12-07 19:49 · R6 sabotage: linha em branco após a asserção retirada → a sonda manteve 0 1 1 porque a separação é visual.
- 2026-12-07 19:49 · `R6` · Entrega `12b1a93e`. A suíte integral passou nas 21 etapas da base e da entrega. O replay isolado confirmou `0 1 1`, e o catálogo detectou o mutante com o cabeçalho compacto. Evidência e boot no `20-handoff-exec.md`.
- 2026-12-07 20:52 · R7 · A REVIEW r6 reproduziu rc 90 no teste de saúde com uma tabela citada que o replay ignora. O Check de R7 mediu `0 0 1 1` para o esperado `0 1 1 1`.
- 2026-12-07 21:44 · R7 sabotage: chamada ao leitor compartilhado retirada → a sonda saude-degradada-193 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: abertura do filtro AWK retirada → a sonda saude-degradada-194 observou rc e marcas 2 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: seleção do ID de R3 retirada → a sonda saude-degradada-195 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: remoção do prefixo tabulado retirada → a sonda saude-degradada-196 observou rc e marcas 1 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: emissão da célula retirada → a sonda saude-degradada-197 observou rc e marcas 1 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: contagem de linhas retirada → a sonda saude-degradada-198 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: fechamento do filtro retirado → a sonda saude-degradada-199 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: unicidade da célula retirada → a sonda saude-degradada-200 observou rc e marcas 1 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: fechamento do programa AWK retirado → a sonda saude-degradada-201 observou rc e marcas 2 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: abertura antiga do AWK reposta → a sonda saude-reposta-193 observou rc e marcas 2 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: faixa antiga de cabeçalho reposta → a sonda saude-reposta-194 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: extração antiga da célula reposta → a sonda saude-reposta-195 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: fechamento da faixa antiga reposto → a sonda saude-reposta-196 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: bloco END antigo reposto → a sonda saude-reposta-197 observou rc e marcas 0 1 1 1. O primeiro exit termina o AWK. A retirada da guarda ativa foi detectada em saude-degradada-200.
- 2026-12-07 21:44 · R7 sabotage: encerramento antigo com argumentos reposto → a sonda saude-reposta-198 observou rc e marcas 2 0 0 0.
- 2026-12-07 21:44 · R7 sabotage: abertura da tabela da fixture retirada → a sonda saude-degradada-215 observou rc e marcas 2 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: separador da tabela da fixture retirado → a sonda saude-degradada-216 observou rc e marcas 0 1 1 1. O separador mantém o exemplo como tabela no Markdown. O leitor admite linhas em tabelas sem separador.
- 2026-12-07 21:44 · R7 sabotage: linha R3 da fixture retirada → a sonda saude-degradada-217 observou rc e marcas 1 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: leitura da fixture compacta retirada → a sonda saude-degradada-218 observou rc e marcas 2 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: abertura antiga da fixture compacta reposta → a sonda saude-reposta-212 observou rc e marcas 2 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: fechamento antigo da fixture compacta reposto → a sonda saude-reposta-213 observou rc e marcas 2 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: fechamento da asserção de R6 retirado → a sonda saude-degradada-224 observou rc e marcas 2 0 0 1.
- 2026-12-07 21:44 · R7 sabotage: linha em branco antes da fixture retirada → a sonda saude-degradada-225 observou rc e marcas 0 1 1 1. A linha separa as asserções visualmente.
- 2026-12-07 21:44 · R7 sabotage: abertura do bloco cercado retirada → a sonda saude-degradada-226 observou rc e marcas 127 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: tabela interna ao bloco cercado retirada → a sonda saude-degradada-227 observou rc e marcas 0 1 1 1. Com a tabela restaurada, cercado-contado deu 1 0 1 1. Sem ela, a sonda deixou o defeito passar.
- 2026-12-07 21:44 · R7 sabotage: fechamento do bloco cercado retirado → a sonda saude-degradada-228 observou rc e marcas 1 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: linha em branco entre os exemplos retirada → a sonda saude-degradada-229 observou rc e marcas 0 1 1 1. A cerca fechada já delimita o bloco.
- 2026-12-07 21:44 · R7 sabotage: construção do bloco indentado retirada → a sonda saude-degradada-230 observou rc e marcas 2 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: leitura da fixture com exemplos retirada → a sonda saude-degradada-231 observou rc e marcas 2 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: comparação com a célula esperada retirada → a sonda saude-degradada-232 observou rc e marcas 0 1 1 1. A sonda celula-errada deu 1 0 1 1. A retirada da comparação deixou o defeito passar.
- 2026-12-07 21:44 · R7 sabotage: controle de ausência de linha real retirado → a sonda saude-degradada-233 observou rc e marcas 0 1 1 1. A sonda zero-aceito deu 1 0 1 1. A retirada do controle deixou o defeito passar.
- 2026-12-07 21:44 · R7 sabotage: controle de duas linhas reais retirado → a sonda saude-degradada-234 observou rc e marcas 2 0 1 1. O par com duplicata também detectou a neutralização da guarda.
- 2026-12-07 21:44 · R7 sabotage: emissão da marca verde de R7 retirada → a sonda saude-degradada-235 observou rc e marcas 2 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: separação da ramificação vermelha retirada → a sonda saude-degradada-236 observou rc e marcas 1 1 1 1.
- 2026-12-07 21:44 · R7 sabotage: chamada de falha de R7 retirada → a sonda saude-degradada-237 observou rc e marcas 0 1 1 1. Com o leitor anterior, a retirada da chamada mudou 1 0 1 1 para 0 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: diagnóstico de falha retirado → a sonda saude-degradada-238 observou rc e marcas 2 0 1 1.
- 2026-12-07 21:44 · R7 sabotage: comentário de uso da opção interna retirado → a sonda leitor-degradada-4476 observou rc e marcas 0 1 1 1. O comentário descreve o argumento e serve de referência para quem lê o código.
- 2026-12-07 21:44 · R7 sabotage: rota interna para o leitor retirada → a sonda leitor-degradada-4477 observou rc e marcas 90 0 0 0.
- 2026-12-07 21:44 · R7 · A primeira execução da entrega apontou duas âncoras deslocadas. A explicação foi movida para junto da opção interna e as 70 âncoras passaram.
- 2026-12-07 21:44 · `R7` · Entrega `e20d2bb2`. Check vermelho `1 0 1 1`, replay da entrega `0 1 1 1` e suíte integral verde nas 21 etapas da base e da entrega. A sonda com exemplos e o catálogo estão no `20-handoff-exec.md`.
- 2026-12-07 22:52 · REVIEW r7 · Achado #1 gerou `R8` `pending`. A saúde retornou 90 com um R3 real e uma linha avulsa, e retornou 0 quando só restou a linha avulsa. O vermelho de R8 mediu `0 0 1 1 1`.
- 2026-12-07 23:46 · R8 sabotage: parâmetro que ativa a leitura da tabela omitido → sonda linha-avulsa observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: cabeçalho preservado depois de um bloco de código → sonda separador-fora-do-bloco observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: ramo da validação legada retirado → sonda legado observou ok    avulsa.md: 0 row(s), 0 under the anchor rule, none blind.
- 2026-12-07 23:46 · R8 sabotage: chamada incondicional antiga restaurada → sonda linha-avulsa observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: abertura da leitura do cabeçalho retirada → sonda alinhamento observou rc 2 e 2 linha(s).
- 2026-12-07 23:46 · R8 sabotage: fecho da leitura do cabeçalho retirado → sonda alinhamento observou rc 2 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: fronteira do título Markdown ignorada → sonda titulo-junto observou rc 0 e 2 linha(s).
- 2026-12-07 23:46 · R8 sabotage: emissão das linhas da tabela retirada → sonda alinhamento observou rc 0 e 0 linha(s).
- 2026-12-07 23:46 · R8 sabotage: separador dispensado → sonda sem-separador observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: estado que preserva o diagnóstico de linha curta removido → sonda linha-curta observou rc 0 e 0 linha(s).
- 2026-12-07 23:46 · R8 sabotage: última coluna do cabeçalho tornou-se livre → sonda coluna-final-diferente observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: opção interna voltou a solicitar todas as linhas → sonda linha-avulsa observou rc 0 e 1 linha(s).
- 2026-12-07 23:46 · R8 sabotage: comentário da opção retirado → controle manteve as marcas, pois a linha documenta a interface.
- 2026-12-07 23:46 · R8 sabotage: linha avulsa retirada da fixture → controle de saúde observou 1 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: fixture sem delimitador retirada → controle de saúde observou 1 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: consulta do cenário positivo retirada → controle de saúde observou 2 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: marca verde removida → controle de saúde observou 0 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: ramificação vermelha retirada → controle de saúde observou 1 1 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: fecho da asserção retirado → controle de saúde observou 2 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: comparação da célula exata retirada → sonda pareada celula mudou de 1 0 1 1 1 para 0 1 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: recusa do caso só com linha avulsa retirada → sonda pareada avulsa mudou de 1 0 1 1 1 para 0 1 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: recusa do caso sem delimitador retirada → sonda pareada delimitador mudou de 1 0 1 1 1 para 0 1 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: chamada de falha neutralizada → sonda pareada avulsa mudou de 1 0 1 1 1 para 0 0 1 1 1.
- 2026-12-07 23:46 · R8 sabotage: diagnóstico esvaziado → sonda pareada avulsa mudou de 1 0 1 1 1 para 1 0 1 1 1 e perdeu o diagnóstico.
- 2026-12-07 23:46 · R8 sabotage: linha incondicional antiga reposta literalmente → a sonda de saúde rejeitou a leitura.
- 2026-12-07 23:46 · R8 sabotage: comentário anterior reposto → as marcas se mantiveram, pois a linha só descreve a entrada.
- 2026-12-07 23:46 · R8 sabotage: linha em branco após a asserção retirada → o controle se manteve verde, pois a linha separa os blocos.
- 2026-12-07 23:46 · `R8` · Entrega `ed43fda6`. Check vermelho `1 0 1 1 1` e replay verde `0 1 1 1 1`. A suíte integral passou nas 21 etapas da base e da entrega. A reprodução e as sondas estão no `20-handoff-exec.md`.
2026-12-08 15:46 · R9 · A REVIEW r8 reproduziu a leitura de R3 fora da tabela ao cruzar o limite de uma lista. Platô em Error Handling.
- 2026-12-08 16:39 · R9 sabotage: linha reposta em `check-checkpoint.sh:1482` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 1 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1483` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 1 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1484` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 1 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1485` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 1 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1486` → sonda de saúde mediu rc 90, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1487` → sonda de saúde mediu rc 90, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1488` → sonda de saúde mediu rc 90, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-checkpoint.sh:1489` → sonda de saúde mediu rc 90, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:253` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:254` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:255` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:256` → sonda de saúde mediu rc 1, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:257` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:258` → controle verde, com efeito medido no par de sabotagem correspondente.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:259` → controle verde, com efeito medido no par de sabotagem correspondente.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:260` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:261` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:262` → controle verde, com efeito medido no par de sabotagem correspondente.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:263` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:264` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:265` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:266` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:267` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:268` → controle verde, com efeito medido no par de sabotagem correspondente.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:269` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:270` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:271` → sonda de saúde mediu rc 1, 1 marcas de aprovação e 1 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:272` → controle verde, com efeito medido no par de sabotagem correspondente.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:273` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:274` → sonda de saúde mediu rc 2, 0 marcas de aprovação e 0 de falha.
- 2026-12-08 16:39 · R9 sabotage: linha retirada em `check-health.sh:275` → controle manteve a marca, pois a linha separa os blocos.
- 2026-12-08 16:39 · R9 sabotage: caso de separador fora do item, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: caso de separador fora do item, asserção neutralizada ante o mesmo defeito → sonda mediu `0 1 0 0`.
- 2026-12-08 16:39 · R9 sabotage: caso de linha fora do item, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: caso de linha fora do item, asserção neutralizada ante o mesmo defeito → sonda mediu `0 1 0 0`.
- 2026-12-08 16:39 · R9 sabotage: caso de título dentro do item, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: caso de título dentro do item, asserção neutralizada ante o mesmo defeito → sonda mediu `0 1 0 0`.
- 2026-12-08 16:39 · R9 sabotage: controle de tabela completa no item, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: controle de tabela completa no item, asserção neutralizada ante o mesmo defeito → sonda mediu `0 1 0 0`.
- 2026-12-08 16:39 · R9 sabotage: comparação que conserva R3 real ao lado do exemplo, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: comparação que conserva R3 real ao lado do exemplo, asserção neutralizada ante o mesmo defeito → sonda mediu `0 1 0 0`.
- 2026-12-08 16:39 · R9 sabotage: chamada de falha e diagnóstico, sonda íntegra ante o defeito → sonda mediu `1 0 1 1`.
- 2026-12-08 16:39 · R9 sabotage: chamada de falha e diagnóstico, asserção neutralizada ante o mesmo defeito → sonda mediu `0 0 0 0`.
- 2026-12-08 16:39 · `R9` · Entrega `f2c3d225`. Check vermelho `1 0` e replay verde `0 1`. A suíte passou nas 21 etapas na base e na entrega. Evidências no `20-handoff-exec.md`.
2026-12-08 17:49 · REVIEW r9 · R10 `pending` pelos achados 1 e 2, com caso de parágrafo de lista e linha de dados parecida com separador. Platô em Error Handling (B).
- 2026-12-08 18:46 · R10 sabotage: retirada do estado da tabela da assinatura → regressão de hífens reprovou, com `1 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: dados voltam a poder encerrar a tabela como separador → regressão de hífens reprovou, com `1 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: retirada do estado da tabela na chamada → regressão de hífens reprovou, com `1 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: retirada do estado de lista da assinatura → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: aceitação de continuação sem parágrafo aberto → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão do reconhecimento da continuação → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: retirada da leitura de continuações da sonda → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: tratamento da tabela ativa como parágrafo → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: linha em branco acrescentada ao exemplo de continuação → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: linha em branco inserida antes do dado sem barra inicial → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão da recusa do exemplo isolado → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: uso de uma segunda tabela real como exemplo → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão da comparação da célula real → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão do controle da tabela após linha em branco → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão do controle da tabela após título externo → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão do controle da tabela após título no item → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão do controle da tabela após dado sem barra inicial → regressão de parágrafo reprovou, com `1 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: substituição da linha de hífens por R3 duplicada → regressão de hífens reprovou, com `1 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: inversão da comparação da célula antes dos hífens → regressão de hífens reprovou, com `1 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: supressão da marca verde de parágrafo → marca exigida pelo Check ausente, com `0 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: supressão da marca verde dos hífens → marca exigida pelo Check ausente, com `0 1 0 1`.
- 2026-12-08 18:46 · R10 sabotage: supressão do diagnóstico com defeito de parágrafo → marca exigida pelo Check ausente, com `0 0 1 1`.
- 2026-12-08 18:46 · R10 sabotage: supressão do diagnóstico com defeito de hífens → marca exigida pelo Check ausente, com `0 1 0 1`.
- 2026-12-08 18:46 · `R10` · Comentários e delimitadores sintáticos foram conferidos na revisão do diff. As mutações mediram as condições, marcas e diagnósticos do trecho.
- 2026-12-08 18:46 · `R10` · Entrega `f1c35db7`. Check vermelho `1 0 0` e replay verde `0 1 1`. A suíte passou nas 21 etapas na base e na entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-08 20:03 · `R11` · Achado 1 da r10: a sonda perdeu uma R3 válida após item encerrado em bloco sem parágrafo aberto. Reproduzido com rc 90 na saúde. Check vermelho: 0 0 1 1, esperado 0 1 1 1.
- 2026-12-08 21:03 · R11 sabotage: reinserção da classificação que ignora o conteúdo da citação → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inicialização do texto da classificação com vazio → regressão de leitura reprovou (1 0 0 1).
- 2026-12-08 21:03 · R11 sabotage: inversão da guarda da lista → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão da remoção dos marcadores da citação → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão do reconhecimento de hr → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: aceitação de citação vazia como parágrafo → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: classificação de título antes de remover o marcador → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: classificação de linha temática antes de remover o marcador → regressão de leitura reprovou (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inicialização do resultado com erro → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca do bloco 10. > ## Example por citação com parágrafo → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca do bloco 10. > por citação com parágrafo → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca do bloco 10. > --- por citação com parágrafo → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca do bloco 10. <hr> por citação com parágrafo → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inversão do status da leitura após bloco → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inversão da comparação da célula após bloco → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão do registro de falha do bloco → controle detectou aprovação indevida com o leitor antigo (0 1 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca do parágrafo citado por título → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inversão da guarda do resultado dos blocos → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inversão da asserção de citação isolada → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão da tabela real no par de controle → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: inversão da comparação do par de controle → Check perdeu a marca de aprovação exigida (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão da marca de aprovação → Check perdeu a marca de aprovação exigida (0 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: troca da reprovação por aprovação com leitor antigo → controle detectou aprovação indevida com o leitor antigo (0 1 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão da explicação do diagnóstico → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1).
- 2026-12-08 21:03 · R11 sabotage: supressão da fixture no diagnóstico → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1).
- 2026-12-08 21:03 · `R11` · Na revisão do diff, conferi os comentários e os delimitadores sintáticos. As mutações mediram as condições, os resultados e os diagnósticos.
- 2026-12-08 21:03 · `R11` · Entrega 7f2a79eb. Check vermelho `1 0 1 1` e verde `0 1 1 1`. A suíte passou nas 21 etapas na base e na entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-08 22:15 · `R12` · Achado 1 da r11. A sonda aceitou R3 em texto de citação e retornou rc 90 com a célula real presente. Check vermelho `0 0 1 1 1`. Platô em Error Handling. Evidências em `40-review-r11.md`.
- 2026-12-08 23:03 · R12 sabotage: escopo local da profundidade → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: escopo local do indicador de recuo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: descida por apenas uma marca de citação → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: contagem invertida da profundidade → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: expansão de tabulações substituída por contagem de caracteres → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: remoção imprecisa do prefixo citado → Check perdeu uma marca de aprovação exigida (2 0 0 1 1).
- 2026-12-08 23:03 · R12 sabotage: limiar de recuo deslocado para baixo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limiar de recuo deslocado para cima → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão do indicador de recuo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: continuação após achar código recuado → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: coluna da citação interna não atualizada → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: restauração do reconhecimento incondicional de hr → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão do ramo de continuação recuada → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: recuo vazio mantém o parágrafo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: código recuado abre novo parágrafo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: recuo cria parágrafo em citação nova mais profunda → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: profundidade exige igualdade na continuação → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: profundidade perdida na continuação indireta → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: profundidade nunca aumenta enquanto há parágrafo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: restauração da remoção indistinta de todos os prefixos → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: reavaliação do parágrafo recuado pelo marcador → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 1 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 2 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 3 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 4 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 5 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 6 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 7 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 8 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 9 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 10 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: citação a ignorar da fixture 11 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 1 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 2 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 3 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 4 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 5 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 6 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 7 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 8 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 9 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 10 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 11 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 12 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: limite que libera R3 da fixture 13 → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: indicador da matriz inicializado com erro → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: tabela sem o prefixo do exemplo → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: inversão da rejeição da tabela aparente → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: remoção da tabela real do controle combinado → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: inversão da comparação no controle combinado → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: inversão da presença de R3 externa → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: inversão da comparação de R3 externa → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: inversão do veredito da matriz → Check perdeu uma marca de aprovação exigida (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão da marca do Check → Check perdeu uma marca de aprovação exigida (0 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão da falha da citação aberta → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão da falha da tabela externa → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão do resultado esperado no diagnóstico → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão da fixture no diagnóstico → controle com leitor antigo perdeu o diagnóstico esperado (1 0 1 1 1).
- 2026-12-08 23:03 · R12 sabotage: supressão do veredito de falha → controle detectou aprovação indevida com o leitor antigo (0 1 1 1 1).
- 2026-12-08 23:03 · `R12` · Entrega 18bf7a72. Check vermelho `1 0 1 1 1` e verde `0 1 1 1 1`. A suíte passou nas 21 etapas na base e na entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-09 00:12 · `R13` · REVIEW r12, achado 1. O leitor descarta R3 externa após cerca ou item citado e a sonda retorna rc 90.
- 2026-12-09 01:02 · R13 sabotage: desativação do reconhecimento de Setext → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: remoção do limite da profundidade da citação → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: remoção do limite do recuo do sublinhado → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: sublinhado de Setext sem efeito → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: classificação anterior das cercas citadas → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: crases internas aceitas como abertura de cerca → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: reúso indevido da margem do item anterior → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: desativação da detecção do marcador de lista citado → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: margem deslocada um caractere dentro do item → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: profundidade do item citado anterior → Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: remoção do fechamento do bloco do item citado → Check 90 0 0.
- 2026-12-09 01:02 · R13 sabotage: remoção do comentário sobre a margem → sem efeito executável, controle 0 1 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 1 → controle-integro, Check 1 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 2 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 3 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 4 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 5 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 6 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 7 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 8 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 9 → controle-leitor-anterior, Check 1 0 1, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 10 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 11 → controle-celula-divergente, Check 0 1 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 12 → controle-leitor-anterior, Check 0 1 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 13 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 14 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 15 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 16 → controle-leitor-permissivo, Check 1 0 0, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 17 → controle-leitor-permissivo, Check 1 0 0, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 18 → controle-leitor-permissivo, Check 1 0 0, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 19 → controle-leitor-permissivo, Check 1 0 0, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 20 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 21 → controle-leitor-permissivo, Check 1 1 0, diagnóstico diferente.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 22 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 23 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 24 → controle-integro, Check 2 1 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 25 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 26 → controle-integro, Check 1 1 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 27 → controle-leitor-anterior, Check 0 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 28 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · R13 sabotage: degradação da sonda, linha 29 → controle-integro, Check 2 0 1.
- 2026-12-09 01:02 · `R13` · Entrega 7b6b61a5. Check de `1 0 1` para `0 1 1`. Suíte verde nas 21 etapas na base e nas 21 na entrega. Evidências no `20-handoff-exec.md`.
2026-12-09 02:15 · `R14` · Achado 1 da r13. A sonda admite a R3 de parágrafo citado quando o leitor atribui margem indevida ao marcador ou ao sublinhado. Reprodução e Check vermelho em `40-review-r13.md`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1366` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1366` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1440` → sonda íntegra, alteração de comentário ou linha vazia sem efeito na execução.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1441` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1442` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1443` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1444` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1445` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1440` → sonda íntegra, alteração de comentário ou linha vazia sem efeito na execução.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1441` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1442` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1455` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1461` → sonda de saúde vermelha, Check `1 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1462` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1463` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1464` → sonda de saúde vermelha, Check `1 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1465` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1466` → sonda íntegra, alteração de comentário ou linha vazia sem efeito na execução.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1467` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1468` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1469` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1470` → sonda de saúde vermelha, Check `1 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1471` → sonda de saúde vermelha, Check `1 1 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-checkpoint.sh:1472` → sonda de saúde vermelha, Check `90 0 0`.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1457` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: reposição em `tests/check-checkpoint.sh:1458` → sonda íntegra, a atribuição antiga repete a nova ou grava a profundidade que já era igual.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:392` → sonda de saúde vermelha, Check `2 0 0`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:393` → sonda íntegra, alteração de comentário ou linha vazia sem efeito na execução.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:394` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:395` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:396` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:397` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:398` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:399` → controle com leitor anterior de `1 0 1` para `0 1 1`, a sonda perdeu o diagnóstico.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:400` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:401` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:402` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:403` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:404` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:405` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:406` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:407` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:408` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:409` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:410` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:411` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:412` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:413` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:414` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:415` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:416` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:417` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:418` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:419` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:420` → sonda de saúde vermelha, Check `1 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:421` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:422` → sonda de saúde vermelha, Check `1 1 1`.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:423` → controle com leitor anterior de `1 0 1` para `0 0 1`, a sonda perdeu o diagnóstico.
- 2026-12-09 03:11 · R14 sabotage: degradação em `tests/check-health.sh:424` → sonda de saúde vermelha, Check `2 0 1`.
- 2026-12-09 03:11 · `R14` · Entrega 6aab6371. Check de `1 0 1` para `0 1 1`. Suíte verde nas 21 etapas na base e nas 21 na entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-09 04:33 · R15 · REVIEW r15: os achados 1 e 2 registram a omissão da tabela externa e a seleção da cópia de R3 em listas citadas. Check vermelho com 0 0 1, esperado 0 1 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1440` → comentário ou formatação sem efeito no leitor.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1441` → Check de 0 1 1 para 1 1 1.
- 2026-12-09 05:33 · R15 sabotage: ampliação do limite de recuo em `tests/check-checkpoint.sh:1441` → Check de 0 1 1 para 1 1 0.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1442` → Check de 0 1 1 para 1 0 0.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1443` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1444` → Check de 0 1 1 para 1 1 0.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1445` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1446` → Check de 0 1 1 para 1 0 0.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-checkpoint.sh:1447` → Check de 0 1 1 para 90 0 0.
- 2026-12-09 05:33 · R15 sabotage: reposição na linha da base em `tests/check-checkpoint.sh:1440` → comentário revisado no contexto, sem efeito no leitor.
- 2026-12-09 05:33 · R15 sabotage: reposição da linha 1441 da base em `tests/check-checkpoint.sh:1441` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: reposição na linha da base em `tests/check-checkpoint.sh:1442` → limite superior preservado na nova condição e medido por degradação dessa condição.
- 2026-12-09 05:33 · R15 sabotage: reposição da linha 1443 da base em `tests/check-checkpoint.sh:1445` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: reposição na linha da base em `tests/check-checkpoint.sh:1444` → atribuição preservada no bloco interno e medida por degradação da nova linha.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:427` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:428` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:429` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:430` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:431` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:432` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:433` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:434` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:435` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:436` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:437` → diagnóstico esperado mudou com o leitor anterior.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:438` → Check de 0 1 1 para 2 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:439` → Check de 0 1 1 para 2 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:440` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:441` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:442` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:443` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:444` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:445` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:446` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:447` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:448` → diagnóstico esperado mudou com o leitor anterior.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:449` → Check de 0 1 1 para 2 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:450` → Check de 0 1 1 para 2 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:451` → Check de 0 1 1 para 1 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:452` → Check de 0 1 1 para 0 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:453` → Check de 0 1 1 para 1 1 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:454` → diagnóstico esperado mudou com o leitor anterior.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:455` → diagnóstico esperado mudou com o leitor anterior.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:456` → Check de 0 1 1 para 2 0 1.
- 2026-12-09 05:33 · R15 sabotage: degradação em `tests/check-health.sh:457` → linha vazia sem efeito na sonda.
- 2026-12-09 05:33 · `R15` · Entrega 70b6010c. Check de `1 0 1` para `0 1 1`. Suíte verde nas 21 etapas da base e nas 21 da entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-09 06:55 · REVIEW r16 · R16 reúne os achados 1 e 2. O leitor omite a tabela externa após a continuação de código recuado e após separadores adicionais. Check vermelho 1 0 0 1 para 0 1 1 1. Error Handling ficou em B.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1440` → Check de 0 1 1 1 para 1 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1441` → Check de 0 1 1 1 para 1 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1442` → Check de 0 1 1 1 para 1 0 0 0.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1443` → comentário sem efeito na sonda.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1444` → Check de 0 1 1 1 para 1 0 1 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-checkpoint.sh:1445` → Check de 0 1 1 1 para 1 0 1 1.
- 2026-12-09 07:53 · R16 sabotage: reposição da base em `tests/check-checkpoint.sh:1440` → comentário sem efeito na sonda.
- 2026-12-09 07:53 · R16 sabotage: reposição da base em `tests/check-checkpoint.sh:1441` → Check de 0 1 1 1 para 90 0 0 0.
- 2026-12-09 07:53 · R16 sabotage: reposição da base em `tests/check-checkpoint.sh:1442` → Check de 0 1 1 1 para 90 0 0 0.
- 2026-12-09 07:53 · R16 sabotage: reposição da base em `tests/check-checkpoint.sh:1443` → Check de 0 1 1 1 para 1 0 1 1.
- 2026-12-09 07:53 · R16 sabotage: reposição da base em `tests/check-checkpoint.sh:1444` → Check de 0 1 1 1 para 90 0 0 0.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:458` → Check de 0 1 1 1 para 1 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:459` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:460` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:461` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:462` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:463` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:464` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:465` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:466` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:467` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:468` → Check de 0 1 1 1 para 1 0 1 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:469` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:470` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:471` → Check de 0 1 1 1 para 1 1 1 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:472` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:473` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:474` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:475` → Check de 0 1 1 1 para 2 0 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:476` → linha vazia sem efeito na sonda.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:477` → Check de 0 1 1 1 para 1 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:478` → Check de 0 1 1 1 para 1 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:479` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:480` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:481` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:482` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:483` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:484` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:485` → Check de 0 1 1 1 para 2 1 1 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:486` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:487` → Check de 0 1 1 1 para 1 1 1 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:488` → diagnóstico da regressão mudou com o leitor anterior.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:489` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:490` → Check de 0 1 1 1 para 2 1 0 1.
- 2026-12-09 07:53 · R16 sabotage: degradação em `tests/check-health.sh:491` → linha vazia sem efeito na sonda.
- 2026-12-09 07:53 · R16 sabotage: degradação sem encerrar a margem em `tests/check-checkpoint.sh:1444` → Check de 0 1 1 1 para 1 0 1 1.
- 2026-12-09 07:53 · `R16` · Entrega edf53e88. Check de `1 0 0 1` para `0 1 1 1`. Suíte verde nas 21 etapas da base e nas 21 da entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-09 09:10 · `R17` · Achados 1 e 2 da r17 reunidos em uma entrega. O parágrafo depois do separador conserva a cópia fora da tabela de incrementos e a leitura precisa distinguir resultado vazio, erro do leitor e linhas duplicadas. Check de `1 0 0 1 1` para `0 1 1 1 1`. Evidências em `40-review-r17.md`.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-checkpoint.sh:1445` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-checkpoint.sh:1449` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-checkpoint.sh:1450` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-checkpoint.sh:1451` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-checkpoint.sh:1452` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: reposição em `tests/check-health.sh:194` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 0 0 0.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:194` → Check de 0 1 1 1 1 para 1 0 0 0 1.
- 2026-12-09 10:07 · R17 sabotage: reposição em `tests/check-health.sh:200` → Check de 0 1 1 1 1 para 1 0 0 0 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:200` → Check de 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: reposição em `tests/check-health.sh:469` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 0 0 0.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:469` → Check de 0 1 1 1 1 para 1 1 1 0 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:492` → Check de 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:493` → Check de 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:494` → Check de 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:495` → Check de 0 1 1 1 1 para 0 1 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:496` → Check de 0 1 1 1 1 para 1 1 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:497` → o diagnóstico ou a asserção mudou com a fixture vermelha (1 1 0 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:498` → o diagnóstico ou a asserção mudou com a fixture vermelha (1 1 0 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:499` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:500` → linha em branco sem efeito no leitor ou nas asserções.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:501` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:502` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:503` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:504` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:505` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:506` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:507` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:508` → o diagnóstico ou a asserção mudou com a fixture vermelha (0 1 1 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:509` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:510` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:511` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:512` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:513` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:514` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:515` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:516` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:517` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:518` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:519` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:520` → o diagnóstico ou a asserção mudou com a fixture vermelha (0 1 1 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:521` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:522` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:523` → Check de 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:524` → Check de 0 1 1 1 1 para 0 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:525` → Check de 0 1 1 1 1 para 1 1 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:526` → o diagnóstico ou a asserção mudou com a fixture vermelha (1 0 1 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:527` → o diagnóstico ou a asserção mudou com a fixture vermelha (1 0 1 1 1).
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:528` → a sintaxe da sonda falhou e o Check mudou de 0 1 1 1 1 para 2 0 1 1 1.
- 2026-12-09 10:07 · R17 sabotage: degradação em `tests/check-health.sh:529` → linha em branco sem efeito no leitor ou nas asserções.
- 2026-12-09 10:07 · R17 sabotage: leitor devolveu duas linhas R3 para o exemplo de R16 → Check de 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 10:07 · R17 sabotage: leitor devolveu rc 7 para o exemplo de R16 → Check de 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 10:07 · `R17` · Entrega 1a15a25f. Check de `1 0 0 1 1` para `0 1 1 1 1`. Suíte verde nas 21 etapas da base e nas 21 da entrega. Evidências no `20-handoff-exec.md`.
2026-12-09 11:26 · `R18` da r18 · Os achados 1 e 2 exigem seleção única após blocos e leitura vazia bem-sucedida após autolink ou HTML inline. O Check mediu `2 0 0 1 1` no recorte da sonda diante de `0 1 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1366` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1367` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1368` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1369` → Check de `0 1 1 1 1` para `2 0 1 0 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1370` → Check de `0 1 1 1 1` para `2 0 1 0 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1371` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1372` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1373` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1374` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1375` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1376` → Check de `0 1 1 1 1` para `1 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1377` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1378` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1379` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1380` → Check de `0 1 1 1 1` para `1 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1381` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1382` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1383` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1384` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1385` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1386` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1387` → Check de `0 1 1 1 1` para `1 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1388` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1389` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1390` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1391` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1392` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1393` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1394` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1395` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1396` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1397` → timeout 25 s.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1398` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1399` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1400` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1401` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1402` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1403` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1404` → Check de `0 1 1 1 1` para `2 1 0 0 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1405` → comentário explicativo sem efeito no leitor.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1406` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1407` → Check de `0 1 1 1 1` para `1 0 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1408` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1483` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1484` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: reposição em `tests/check-checkpoint.sh:1440` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-checkpoint.sh:1495` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: reposição em `tests/check-checkpoint.sh:1451` → Check de `0 1 1 1 1` para `90 0 0 0 0`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:530` → Check de `0 1 1 1 1` para `1 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:531` → Check de `0 1 1 1 1` para `1 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:532` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:533` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:534` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:535` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:536` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:537` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:538` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:539` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:540` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:541` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:542` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:543` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:544` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:545` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:546` → fixture isolada fica vermelha com rc 7 (1 0 1 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:547` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:548` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:549` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:550` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:551` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:552` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:553` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:554` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:555` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:556` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:557` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:558` → Check de `0 1 1 1 1` para `1 1 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:559` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:560` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:561` → Check de `0 1 1 1 1` para `2 0 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:562` → linha em branco sem efeito na sonda.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:563` → Check de `0 1 1 1 1` para `1 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:564` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:565` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:566` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:567` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:568` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:569` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:570` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:571` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:572` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:573` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:574` → fixture isolada fica vermelha com rc 7 (1 1 0 1 1).
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:575` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:576` → Check de `0 1 1 1 1` para `1 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:577` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:578` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:579` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:580` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:581` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:582` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:583` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:584` → Check de `0 1 1 1 1` para `2 1 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:585` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:586` → Check de `0 1 1 1 1` para `1 1 1 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:587` → o diagnóstico mudou com a fixture vermelha da base.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:588` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: degradação em `tests/check-health.sh:589` → Check de `0 1 1 1 1` para `2 1 0 1 1`.
- 2026-12-09 12:17 · R18 sabotage: reposição da âncora anterior em `TODO.md:175` → `bash tests/check-todo.sh --anchors` retornou 1 e apontou o alvo antigo `:1469`.
- 2026-12-09 12:17 · R18 sabotage: reposição da âncora anterior em `TODO.md:182` → `bash tests/check-todo.sh --anchors` retornou 1 e apontou o alvo antigo `:1389`.
- 2026-12-09 12:17 · `R18` · Entrega 0248d54c. Check de `1 0 0 1 1` para `0 1 1 1 1`. Suíte verde na base e verde na entrega. Evidências no `20-handoff-exec.md`.
- 2026-12-09 13:39 · `R19` · Achados 1 e 2 da r19. Corrigir a fronteira de referência e o recuo de delimitador em citação. O Check mediu `1 0 0 1 1` diante de `0 1 1 1 1` na sonda descartável.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1375` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1376` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1377` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1378` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1379` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1380` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1381` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1382` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1383` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1384` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1385` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1386` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1387` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1388` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1389` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1390` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1375` (antiga linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1397` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1382` (antiga linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1399` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1401` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1387` (antiga linha do diff) → a guarda reposta repete a condição já aplicada ao último marcador dentro do laço.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1407` (linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1391` (antiga linha do diff) → Check 0 1 1 1 1 para 90 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1395` (antiga linha do diff) → Check 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1413` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1398` (antiga linha do diff) → Check 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1417` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 0 1.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1402` (antiga linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-checkpoint.sh:1419` (linha do diff) → Check 0 1 1 1 1 para 1 0 0 0 0.
- 2026-12-09 14:26 · R19 sabotage: reposição em `tests/check-checkpoint.sh:1404` (antiga linha do diff) → Check 0 1 1 1 1 para 1 1 0 0 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:589` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 0.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:590` (linha do diff) → a separação visual é inerte para o leitor e para o sensor.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:591` (linha do diff) → Check 0 1 1 1 1 para 1 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:592` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:593` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:594` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:595` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:596` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:597` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:598` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:599` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:600` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:601` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:602` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:603` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:604` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:605` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:606` (linha do diff) → Check 0 1 1 1 1 para 1 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:607` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:608` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:609` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:610` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:611` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:612` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:613` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:614` (linha do diff) → o resultado ou diagnóstico mudou com o leitor anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:615` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:616` (linha do diff) → Check 0 1 1 1 1 para 1 0 1 1 1 ao trocar a entrada da sonda.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:617` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:618` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:619` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:620` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:621` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:622` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:623` (linha do diff) → Check 0 1 1 1 1 para 1 1 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:624` (linha do diff) → o resultado ou diagnóstico mudou com o leitor anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:625` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:626` (linha do diff) → Check 0 1 1 1 1 para 2 0 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:627` (linha do diff) → a separação visual é inerte para o leitor e para o sensor.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:628` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:629` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:630` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:631` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:632` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:633` (linha do diff) → o resultado ou diagnóstico mudou com o leitor anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:634` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:635` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:636` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:637` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:638` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:639` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:640` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:641` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1 ao trocar a entrada da sonda.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:642` (linha do diff) → Check 0 1 1 1 1 para 1 1 0 1 1 ao trocar a entrada da sonda.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:643` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:644` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:645` (linha do diff) → Check 0 1 1 1 1 para 1 1 1 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:646` (linha do diff) → o resultado ou diagnóstico mudou com o leitor anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:647` (linha do diff) → o resultado ou diagnóstico mudou com o leitor anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `tests/check-health.sh:648` (linha do diff) → Check 0 1 1 1 1 para 2 1 0 1 1.
- 2026-12-09 14:26 · R19 sabotage: degradação em `TODO.md:176` (linha do diff) → check-todo.sh --anchors retornou 1 com a âncora anterior.
- 2026-12-09 14:26 · R19 sabotage: degradação em `TODO.md:183` (linha do diff) → check-todo.sh --anchors retornou 1 com a âncora anterior.
- 2026-12-09 14:26 · `R19` · Entrega b4d542c9. Check de `1 0 0 1 1` para `0 1 1 1 1`. Suíte verde nas 21 etapas na base e na entrega. Evidências no `20-handoff-exec.md`.

## Replay atual e provas históricas

R3 chama o modo `--findings-baseline` de `tests/check-todo.sh` no TODO e no baseline da árvore em revisão. O modo reutiliza o contador de achados e o validador AWK. R4 continua cobrindo entradas ausentes, duplicadas e divergentes, e comentários após um valor válido. R20 usa o mesmo comando em arquivos de teste com dois achados abertos e um histórico. A suíte de saúde pode rodar a partir da cópia do catálogo sem o checkpoint da L5e. A leitura normal e o replay dos checkpoints conservam o código que antecede o modo interno `--rows`.

Os Checks abaixo constavam da tabela ativa em `34ed8db8389dfc78e67074d1725fb8c77569afca`. Eles mediam a extração de R3 pelo teste de saúde. A troca para o contrato de dados tornou esse leitor e suas provas específicos obsoletos. Os SHAs e os relatórios das rodadas conservam o percurso de cada entrega.

```text
| R5 | Fazer a regressão de saúde acusar a perda do validador na célula de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a"` → `0 1` | done | 6bc66ad2 |
| R6 | Aceitar no teste de saúde o cabeçalho de checkpoint que o replay aceita | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); b=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 12b1a93e |
| R7 | Fazer o teste de saúde ignorar tabelas de exemplo em blocos de código do checkpoint | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); b=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); c=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | e20d2bb2 |
| R8 | Exigir que a sonda de saúde leia R3 na tabela de incrementos | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check requires an active increment table row$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); c=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); e=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c $e"` → `0 1 1 1 1` | done | ed43fda6 |
| R9 | Respeitar os limites de lista e de tabela na leitura de R3 pela saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    R3 health check keeps Markdown list and table boundaries$' <<< "$o"); echo "$r $n"` → `0 1` | done | f2c3d225 |
| R10 | Distinguir a continuação de um parágrafo de lista e preservar R3 antes de uma linha de hífens da tabela | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | f1c35db7 |
| R11 | Preservar a tabela externa de R3 quando o item anterior termina em bloco sem parágrafo aberto | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | 7f2a79eb |
| R12 | Preservar a continuação de parágrafos citados com recuo adicional e manter a seleção única de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); d=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | done | 18bf7a72 |
| R13 | Preservar a tabela externa de R3 após cerca e item de lista citados com conteúdo recuado | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves indented quote paragraph continuations$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 7b6b61a5 |
| R14 | Preservar o parágrafo citado quando o marcador de lista é texto ou o sublinhado está fora da margem do item | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after indented quoted blocks$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 6aab6371 |
| R15 | Distinguir código recuado de parágrafo em linhas de hífens de listas citadas | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 70b6010c |
| R16 | Preservar a tabela externa depois de linhas sucessivas de código recuado e de separadores Markdown em citações | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | edf53e88 |
| R17 | Distinguir o parágrafo após o separador citado e exigir leitura vazia bem-sucedida para o exemplo | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); d=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | done | 1a15a25f |
| R18 | Distinguir blocos e parágrafos após separadores em itens citados, preservando a tabela externa de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); c=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); d=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | done | 0248d54c |
| R19 | Distinguir referências válidas de texto e reconhecer delimitadores de tabelas em citações aninhadas após separadores | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes reference definitions after quoted breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after unpadded nested quote delimiters$' <<< "$o"); c=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); d=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | done | b4d542c9 |
```

2026-12-09 16:07 · R20 entregue em fd03d2d50689b344316945f84e35bc41899ac510. Check em 34ed8db8 imprime 0 0. Na entrega, check-health.sh saiu 0 com uma marca nominal, totalizando 0 1. No sandbox Codex, o controle sem o checkpoint de missão ficou verde e HEALTH_todo_count_blind foi capturado com rc 1.
2026-12-09 22:30 · DOCS · Documentação sincronizada em ddfb910a. tests/run-all.sh verde nas 21 etapas em 89fb1463 e 80 âncoras do TODO validadas em dbf82448. Checklist e texto proposto em 45-docs.md.
- 2026-12-09 16:07 · R20. A entrega em fd03d2d5 passou no Check de baseline e no controle de mutação. Registro completo no parágrafo histórico acima.
- 2026-12-09 22:30 · DOCS. Checklist documentado em 45-docs.md após a suíte e a validação das âncoras do backlog.
- 2026-12-10 13:01 · R21–R25. O dono autorizou corrigir os achados da r21 e retomar o fluxo antes dos consertos. Fonte no diário local da campanha, entrada das 13h01 posterior à parada das 12h58.
- 2026-12-10 13:30 · R21–R25 fechados pelas provas de admissão da suíte, replay e controles do catálogo. Commits e recibos na execução 90c42ca3-586a-4c80-89bb-1d636446e91c do worker.
