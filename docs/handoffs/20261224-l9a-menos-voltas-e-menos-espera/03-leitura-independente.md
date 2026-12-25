# Leitura independente

plan_sha256: db471f3c8096666a0e411ee728c1b802ae4a6e6c3bbe6574bb2d46bf563888ed
verdict: APTO

Leitura de 2026-12-25, por sessão nova e só de leitura, sobre `61bb3dd2`. É a quarta: o dono tirou o I3 (decisão 11) e o plano foi emendado.

**Ponto de partida.** I1, I2, I4 e I5 feitos, e o `R8` com a retirada do I3 e dos 11 consertos dele. Faltam QA, REVIEW, DOCS e PR.

**Mudança.** Nenhuma sobra do I3 no código, nos chapéus, nos templates, na ADR 0038 nem na proposta da rule. Toda linha acrescentada por `c67c3b67` (I4) e `4eff86fd` (I5) continua no HEAD.

**Check.** Os 11 rótulos das células I1, I2, I4 e I5 existem nos sensores, e as contagens do `R8` dão `0 0 0 1`.

**Conferido.** Nenhuma contradição faz reconstruir o I3 nem cobrar o que ele entregava. Suíte e sensores não foram rodados por esta leitura.

As imprecisões que ela listou estão no `checkpoint-notas.md`.
