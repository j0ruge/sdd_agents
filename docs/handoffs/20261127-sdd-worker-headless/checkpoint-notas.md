# Notas de execução — Operar a campanha SDD sem terminal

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

- 2026-12-03 16:22 · `I1` · O Check ficou vermelho com rc 2 pela ausência do verbo. Em `dcd826c2`, `python3 -B tests/check-worker-headless.py lifecycle` confirmou posse exclusiva, retomada e aviso local. `tests/run-all.sh` passou na base `facaf28c` e na cópia isolada com a mesma árvore do incremento. O controle de ledger usou o diretório de fixture fora de `/tmp`.
- 2026-12-03 17:11 · `I2` · O cenário `full` falhou com rc 1 pela ausência dos verbos no PATH. Na árvore de `3f2b1a8e`, `tests/run-all.sh` terminou com `suite green` em 21 etapas. O cenário confirmou a sobreposição, dois PRs de missão e um de acompanhamento, além de dois avisos com zero mutações posteriores. Os controles ficaram vermelhos sem sobreposição e com uma mutação injetada após o bloqueio.
- 2026-12-03 18:48 · `R1` · A r1 reproduziu a perda da identificação do dono após a queda do supervisor. O Check exige posse verificável, parada e retomada seguras.
- 2026-12-03 18:48 · `R2` · A r1 agrupou os achados 2–4 sobre a recusa tardia, a reconciliação inconclusiva e o relatório de custos. Os Checks atuais de I1 e I2 passaram e os dois novos ficaram vermelhos.
