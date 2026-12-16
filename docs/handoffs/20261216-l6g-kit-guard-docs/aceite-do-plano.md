# Aceite delegado · L6g

O plano da [#311](https://github.com/j0ruge/sdd_agents/issues/311) foi
revalidado na base `0c17e6a5ecbc2306d5a6fc15bb21638878e5aa73`. A exceção exige um único fast-forward
externo comprovado, a igualdade das amostras de sujeira e a conferência
dos caminhos em cada commit novo. Os merges laterais exigem prova do
pai de base e diff permitido. A [ADR 0031](../../../adr/0031-kit-guard-external-docs-fast-forward.md)
registra os critérios.

O [Ponytail original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md)
orientou o incremento único no guardião e em seu sensor existente.
O caminho normal de parada e a leitura da sujeira continuam usados
nos regimes em que falta evidência para o aviso.

As sondagens locais dos PRs #246 e #254 verificaram a ancestralidade
do pai importado em ambos os casos. Os três comandos do checkpoint
passaram na estrutura e nos vínculos. I1 observou o vermelho
`0 0` antes de implementar, com alvo `0 1`. Os recibos estão em
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-historical-proof-verified.log`, `l6g-plan-red.log`,
`l6g-plan-risks.log` e `l6g-adr-check.log`.
