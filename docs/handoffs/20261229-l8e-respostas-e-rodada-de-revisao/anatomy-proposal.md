# Proposta para a seção 3 da anatomia do agente

Substituir o trecho entre a referência à ADR 0037 e a frase que antecede “O boot delta exibe os SHAs”
em `.claude/rules/anatomia-do-agente.md` pelo texto abaixo.

Pela [ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), o delta exige o HEAD revisado
na cadeia de primeiro pai e que cada merge nela tenha dois pais, com o pai integrado no histórico
da base oficial configurada. Origem alheia ou incerta exige rodada inteira. O briefing fornece
`git show --remerge-diff <sha>` e uma linha `review-junction <sha-completo> <result>` por junção
elegível. A rodada lê cada junção e publica a linha com o resultado, inclusive `empty diff` quando
o diff estiver vazio. O argumento da skill impõe o delta (r7 do #414).
O mesmo juízo responde por `sdd review-base <missão>`, que o ato `review` do worker passa ao
subagente. A seleção roda sem a trava do checkout, com `GIT_OPTIONAL_LOCKS=0` no `git status` que
confere se a rodada está commitada. Para a prontidão, o worker consulta o mesmo juízo no intervalo
que termina no `reviewed_head:` da rodada publicada, usando a rodada anterior presente naquele
commit. A falta de resultado para uma junção ou a impossibilidade de ler a prova impede `ready`.
