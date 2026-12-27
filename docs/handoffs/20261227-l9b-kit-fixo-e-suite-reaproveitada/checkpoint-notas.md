# Notas de execução — Kit fixo por corrida e suíte reaproveitada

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

- 2026-12-27 02:32 · `I1` · Base `5edb7e3b`: `tests/run-all.sh` rc 0 em 456 s. Na mesma base, a sonda nova isolada devolveu rc 1 em 10 s. A jornada EXEC → QA → REVIEW devolveu rc 0 em 1 s, com três gates verdes, três execuções reais nos SHAs `2a47987e`, `48c5f846` e `c0433d3c` e zero reaproveitamentos. Com E2E de texto idêntico, a base devolveu rc 0 sem chamada própria de E2E.
- 2026-12-27 02:32 · `I1` · No conteúdo de `cab0ca90`, a mesma jornada devolveu rc 0 em 2 s e os três gates verdes. Houve uma execução real em `bef0b0919fb8c3a5362784fe3274cd1b26180b8e`, no log de `gate-exec-test`. QA e REVIEW citaram esse log e SHA ao atender `a8953335` e `8b4f82da`. A sessão simulada de REVIEW fez uma medição própria em `a8953335`. Cada nova chamada, real e `--dry-run`, mediu uma suíte em `8b4f82da`.
- 2026-12-27 02:32 · `I1` · Outro clone devolveu rc 0 em 1 s com três execuções e zero reaproveitamentos. O E2E idêntico fez uma chamada em `91a6a8c2`, registrou a falha em `gate-qa-e2e` e acionou `app-down` com rc 3 em 1 s, com a conexão recusada simulada. Os controles de escopo, renomeação, divergência, Git, árvore suja, configuração e log exigiram nova execução. Na sequência verde → vermelho → commit documental, o vermelho devolveu rc 1 e a medição seguinte chamou a suíte novamente.
- 2026-12-27 02:32 · `I1` · `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 462 s sobre o conteúdo de `cab0ca90`, com uma aprovação da sonda de reúso e 1.080 âncoras de mutação válidas. O publisher simulado mediu `69fad826`, aceitou o registro da missão e recusou conteúdo externo posterior. A fixture do worker fez a suíte final em `744ddf83`, HEAD publicado simulado distinto de `6ab8b976`, HEAD da REVIEW. O risco aceito é adiar a checagem de forma do checkpoint até a próxima suíte integral. A proposta para DOCS está em `anatomy-proposal.md`.
