# Proposta para a regra `anatomia-do-agente.md`

## I1 — Aviso da suíte verde na REVIEW

No § 3, substituir o parágrafo que começa com “O boot da REVIEW pode carregar” pelo texto abaixo.

A REVIEW lê o mesmo aviso de suíte verde que a EXEC e a QA. O aviso vem do boot do runner ou
da saída de `sdd-worker review-suite`, que o imprime quando o Git ignora o diretório de logs.
O revisor cita o commit e o log do aviso quando o `HEAD` continua nesse commit e
`git status --porcelain --untracked-files=all --ignore-submodules=none` retorna vazio.
Sem aviso válido, executa o `TEST_CMD` integral. Cada gate continua executando a suíte.
O Git não inclui arquivos ignorados nessa verificação.

## I2 — Teto do turno do Codex

No § 6, no trecho “O caminho Codex da campanha”, registrar que os turnos lançados pelo runner
têm teto de 3 600 segundos por padrão. O projeto pode configurá-lo de 1 a 14 400 segundos
pela chave `CODEX_MAX_TURN_SECONDS` em `.sdd/config.sh`. O runner desconsidera a variável
homônima herdada do ambiente e passa o valor ao adaptador por `--max-turn-seconds`.
`SDD_CODEX_MAX_TURN_SECONDS` permite ao operador reduzir o teto em vigor. PLAN, preflight
e a sonda do sandbox conservam o comportamento anterior.

## I4 — Aviso de consertos repetidos

No § 3, depois do parágrafo do aviso de suíte verde, acrescentar o texto abaixo.

A QA e a REVIEW recebem no boot até cinco lugares tocados por dois ou mais consertos concluídos.
O aviso lista os IDs por arquivo e pelo nome aproximado do cabeçalho de hunk do Git. A pasta da
missão, os arquivos Markdown e os caminhos reconhecidos como testes ficam fora. Antes de abrir
outro conserto no mesmo lugar, o relatório identifica o que os anteriores têm em comum e qual
estado ainda falta cobrir. O aviso é consultivo e independe do resultado dos gates.

## I5 — Registros que preservam o veredito da QA

No § 4, substituir a frase que começa com “Um `R<n>` concluído reabre a QA” pelo texto abaixo.

Depois de um `R<n>` concluído, a comparação com a árvore avaliada exclui a pasta de handoff
da missão, o `TODO_FILE` configurado, a catraca `tests/health-baseline.txt`, os arquivos de raiz
`README.md`, `CONTEXT.md` e `KAIZEN_LOG.md` e os arquivos `.md` diretamente em `docs/`.
Qualquer outro caminho, inclusive em subpastas de `docs/` ou recém-criado, reabre a QA quando
a evidência anterior fica defasada.
