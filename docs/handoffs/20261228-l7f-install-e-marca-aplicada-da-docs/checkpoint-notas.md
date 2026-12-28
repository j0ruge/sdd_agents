# Notas de execução — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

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


- 2026-12-28 02:15 · `I1` · Baseline `tests/run-all.sh` em `25b9b9ca`, rc 0. Vermelho em `nice -n 10 bash tests/check-preflight.sh` antes do conserto, rc 1. A fixture Bun recebeu `npm run lint && npm run build && npm test` e `READ_EXTRA=""`.
- 2026-12-28 02:15 · `I1` · Check em `f85c02d3` retornou `0 1`, com `bun run lint && bun run build` e leitura da cópia registrada. As verificações de reinstalação confirmaram os mesmos bytes, inclusive com `--force`. `PRE_node_manifest_unread_blind` caiu em `check-preflight.sh` com controle verde.
- 2026-12-28 02:15 · `I1` · `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` deu rc 0. A variável evitou a consulta externa do npm que abreviou o diagnóstico da fixture antiga em três comparações; o limite está no cabeçalho de `tests/check-preflight.sh`.
- 2026-12-28 02:15 · `I1` · A primeira suíte pós-conserto apontou a âncora `RUN_install_no_guard`. A forma original da guarda do starter foi preservada e a segunda suíte validou o catálogo.
- 2026-12-28 02:15 · `I1` · Recibo `77248348` para os dois achados de instalação. A receita do planner retornou `resolved` para ambos com o Check `0 1` e a ancestralidade conferida. `anatomy-proposal.md` contém os trechos para aplicação humana via DOCS e PR.
- 2026-12-28 02:37 · `I2` · Baseline em `624ad618` com rc 0. Check vermelho `0 0 0` antes da edição e verde `0 5 0` em `3a58d5ec`. O instalador sincronizou só o publisher.
- 2026-12-28 02:37 · `I2` · A primeira fixture herdou `GIT_DIR` e `GIT_WORK_TREE`. O commit acidental `c259a951` saiu da branch com o diff de I2 preservado. A fixture isolada confirmou uma pendência com `⛔ → aplicado em <SHA>` e `drift checklist complete` com `✅` em `Status` e o SHA em `Evidence`.
- 2026-12-28 02:37 · `I2` · Suíte completa com rc 0 em `3a58d5ec`; `--green` confirmou I1 e I2. Recibo de I2 `3a58d5ec` conferido com a receita do planner, saída `resolved`.

- 2026-12-28 02:51 · `F1` · Reprodução em `30-handoff-qa.md`, seção F1. A primeira instalação sem `HOME` retorna rc 1 e não grava `.sdd/config.sh` em `21e33c590c0f8d028a3caa488aff3976131af47a`. O sensor e a nova passagem pela jornada ficam para EXEC e QA.
- 2026-12-28 03:14 · `F1` · Baseline em `1589da06` e suíte em `72b8c0b5` com rc 0. Check de `1 0` com `HOME: unbound variable` para `0 1`. A instalação em Git descartável saiu com rc 0, exibiu o aviso e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`.
- 2026-12-28 03:30 · `F1` · QA retestou em `6da21a6fc1de913fa3004d652eed89cbeb4789bf`. Check `0 1` e instalação sem `HOME` nem `SDD_SKILLS_ROOT` com rc 0, aviso de descoberta pendente, `TEST_CMD="npm test"` e `READ_EXTRA=""`. Evidência na entrada F1 de `30-handoff-qa.md`.
- 2026-12-28 03:42 · `R1` · Achado 1 da r1. Uma entrada do plugin tomou o HOME fictício como destino e ampliou a regra.
- 2026-12-28 03:42 · `R2` · Achado 2 da r1. Manifesto aceito pelo jq gerou npm test e o npm retornou EJSONPARSE.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Suprimir a resolução do diretório → a recusa do HOME e o controle do link dedicado falharam.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Pular o ramo do caminho redirecionado → a recusa do HOME e o controle do link dedicado falharam.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Perder o sufixo da skill → o controle do link dedicado falhou.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Remover a recusa de destino ancestral → o controle do HOME falhou.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Permitir um redirecionamento adicional abaixo do plugin → o controle do segundo link falhou.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Ocultar o motivo do aviso → os controles do HOME e do segundo link falharam.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Deixar a instalação prosseguir após a recusa → os controles do HOME e do segundo link falharam.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Gravar a entrada do pai em vez da entrada da skill → o controle do link dedicado falhou.
- 2026-12-28 04:13 · `R1` · R1 sabotage: Validar o diretório pai em vez da entrada gravada → o controle da gramática do caminho da skill falhou.
- 2026-12-28 04:13 · `R1` · Baseline verde em `53a05eb6`. Check de `1 0 0` para `0 1 1` em `41f526e8`, com 3.291 aprovações na suíte após corrigir o SC2034 da fixture. Nove sabotagens com rc 1, grupo próprio, teto de 30 s e 512 MiB. Controle íntegro com rc 0 antes e depois. Declarações locais, delimitadores e prosa conferidos por sintaxe, lint e leitura, sem asserção funcional independente.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Aceitar qualquer forma devolvida pelo jq → falhou `install says it could not read a manifest with multiple documents`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Ocultar a falha do jq → falhou `install diagnoses truncated JSON`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Ignorar o diagnóstico de forma → falhou `install says it could not read a manifest with multiple documents`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Pular a validação estrita → falhou `install rejects invalid Node JSON silently accepted by jq`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Perder o import do leitor JSON → falhou `install accepts a UTF-8 BOM, JSON numbers and quoted leading zeros`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Perder o argumento de caminho do manifesto → falhou `install accepts a UTF-8 BOM, JSON numbers and quoted leading zeros`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Remover o suporte ao BOM → falhou `install accepts a UTF-8 BOM, JSON numbers and quoted leading zeros`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Converter inteiro arbitrário em número do Python → falhou `install accepts a UTF-8 BOM, JSON numbers and quoted leading zeros`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Aceitar constantes numéricas fora da gramática JSON → falhou `install rejects non-JSON numeric constants`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Ocultar a falha da validação estrita → falhou `install rejects invalid Node JSON silently accepted by jq`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Usar o leitor de scripts no preflight mesmo com manifesto inválido → falhou `preflight does not infer missing scripts from invalid JSON`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Suprimir o aviso de leitura no preflight → falhou `preflight diagnoses an unreadable manifest alongside a manual gate`.
- 2026-12-28 04:40 · `R2` · R2 sabotage: Deixar de verificar os scripts de manifesto válido → falhou `preflight still names scripts in a valid manifest outside a manual gate`.
- 2026-12-28 04:40 · `R2` · Baseline verde em `1b98c379` com 3.291 aprovações. Check de `1 0 0` para `0 1 1` em `750dc213`, com 3.298 aprovações na suíte. 13 sabotagens deram rc 1 com grupo próprio, 45 s e 512 MiB por processo. O controle íntegro passou antes e depois. No teste de catálogo, a cópia íntegra passou e a cópia sabotada saiu com rc 1. Prosa, declarações locais e delimitadores foram conferidos por leitura, sintaxe e lint.
- 2026-12-28 04:57 · `QA` · Cinco jornadas de terminal revalidadas em `6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3`. I1/F1 `0 1`, R1/R2 `0 1 1` e I2 `0 5 0`. Sensor de preflight com 269 aprovações e suíte de entrada com 3.298. Nenhum novo defeito confirmado.
- 2026-12-28 08:10 · `DOCS` · README e ADR 0019 alinhados à instalação, medidas no KAIZEN_LOG e proposta de anatomia em 45-docs.md. Suíte verde em 1b738cd9 com 3.298 aprovações. 40 âncoras e três recibos da fila conferidos.
- 2026-12-28 08:24 · `QA` · Cinco jornadas de terminal revalidadas em `a254a027524ae8df36fc7cf3ae1ca7765c0b9997`. I1/F1 `0 1`, R1/R2 `0 1 1` e I2 `0 5 0`. Sensor de preflight com 269 aprovações e suíte de entrada com 3.298. A DOCS nomeou a proposta de anatomia para o PR. Nenhum novo defeito confirmado.
