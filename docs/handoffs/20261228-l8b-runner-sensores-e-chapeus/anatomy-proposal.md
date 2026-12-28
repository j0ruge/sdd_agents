# Proposta para a anatomia do agente

## I2 — Mecanismos de verificação

Em `.claude/rules/anatomia-do-agente.md`, inserir após o parágrafo sobre
`tests/check-checkpoint.sh --red` na seção 4. O Check de I2 mede o descarte e preserva
a exigência de âncora nos controles com mescla.

> Na regra 2 do `tests/check-checkpoint.sh`, `>/dev/null 2>&1` em posição de
> operador e nessa ordem descarta os dois fluxos. Uma mescla efetiva na mesma
> célula continua exigindo âncora. A marca `✓` reconhece linhas de aprovação.
> Para contar casos distintos, usar `NO_COLOR=1`, extrair os IDs do nome final
> de cada caso e deduplicá-los antes da contagem.
