# Proposta de atualização da anatomia do agente

Destino: `.claude/rules/anatomia-do-agente.md`. A DOCS registra os trechos na checklist
para aplicação pelo mantenedor autorizado antes do aceite do merge delegado.

## Seção 4 — Mecanismos de verificação

Inserir após a frase «A rodada mais nova exige A em todos os critérios.»:

> O runner aceita o piso configurado para critérios de prosa. Quando `sdd run` e `sdd status`
> chegam a `pipeline complete`, confirmam o PR aberto e orientam consultar `pr-ready` no HEAD
> publicado. Se a rodada mais nova estiver abaixo de A, a sessão retoma o ato `review`.

## Seção 7 — Hooks

Substituir a frase «O merge do PR é humano.» pelo trecho:

> O dono conduz o merge ou o delega nas condições da campanha. No merge delegado, a sessão
> exige `ready <sha>` de `sdd-worker pr-ready` no HEAD publicado e retoma `review` se a rodada
> mais nova estiver abaixo de A. Durante o run, a sessão preserva os arquivos da campanha
> tanto no checkout do kit no PATH quanto no checkout da missão. Se o diário estiver em uma
> dessas árvores, guarda as linhas fora das duas e as anexa depois que o processo termina,
> com os instantes, a ordem e os resultados originais.
