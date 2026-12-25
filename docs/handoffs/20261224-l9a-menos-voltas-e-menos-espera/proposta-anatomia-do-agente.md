# Proposta para a regra `anatomia-do-agente.md`

## I1 — Aviso da suíte verde na REVIEW

No § 3, substituir o parágrafo que começa com “O boot da REVIEW pode carregar” pelo texto abaixo.

A REVIEW lê o mesmo aviso de suíte verde que a EXEC e a QA. O aviso vem do boot do runner ou
da saída de `sdd-worker review-suite`, que o imprime quando o Git ignora o diretório de logs.
O revisor cita o commit e o log do aviso quando o `HEAD` continua nesse commit e
`git status --porcelain --untracked-files=all --ignore-submodules=none` retorna vazio.
Sem aviso válido, executa o `TEST_CMD` integral. Cada gate continua executando a suíte.
O Git não inclui arquivos ignorados nessa verificação.
