---
missao: 20261216-l6h-mcp-do-chapeu
fase: EXEC
status: done
data: 2026-12-16 05:30
gate: "O sensor de autorização MCP passou. O adaptador verificou os eventos por servidor e o reteste real confirmou os dois backends no SHA d75261a1668282c5287dc976ee28f7329b29222c."
---

# Handoff EXEC · L6h

## TL;DR

O catálogo do operador governa a seleção STDIO do chapéu. O runner
valida a lista e entrega as definições selecionadas para Claude e
Codex. A seleção é refeita antes de uma nova sessão e no close
Claude.

## Provas

- A porta de EXEC recusou uma declaração preenchida com rc 1 e
  zero sessões no código inicial. Saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-claude-runtime-red.log`.
- O adaptador inicial recusou a chamada Codex declarada de fixture
  com rc 1. Com a correção, ela terminou com rc 0. Chamada alheia
  e chamada sem identidade devolveram rc 1 nos controles.
- `tests/check-hat-mcp.sh` passou na admissão e recusa,
  retry, retirada da autorização, close e dry-run. A saída é
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-hat-mcp-focal.log`.
- Os sensores do adaptador Codex e da projeção passaram. O
  commit de implementação é `5e5bc5303d109d65dc3db0e75afdc61bec530cc9`. O ajuste em
  `d75261a1668282c5287dc976ee28f7329b29222c` preserva as âncoras dos mutantes das regras de leitura.
- A prova nas CLIs reais está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-verified-qa-verdict.log`.

## Boot da próxima fase

Conferir a seleção nas duas CLIs e o veredito do dispatcher
na tentativa de chamar a fixture alheia. A jornada usa servidores
inertes e provedor simulado em loopback.

## Reteste da serialização

O ensaio local reproduziu uma recusa do leitor TOML quando um
argumento JSON continha DEL. A correção `401a5a93e523cd30311efc64d987cc7e9b9ebdcd` conserva o
caractere com escape, como mostram `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-del-red.log` e
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-del-green.log`. As duas jornadas com as CLIs reais
passaram de novo nesse SHA.

## Integração do sensor na suíte

A primeira suíte completa encontrou o sensor MCP ausente da tabela
de prazos do `run-all.sh`. Acrescentei a janela mínima de 60
segundos em `572b7cfce0e0e4a7a62afa3ec0d6652eb78ca29c`. A prova com os sensores de fixture
exerceu a ordem natural, a seleção de uma etapa inicial e o nome
ausente. As três execuções chegaram ao sensor MCP com rc 0.

[Verificação do prazo](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-timeout-failfast-verdict.log)

O censo do modo de mutação passou depois de a etapa MCP adotar a
primitiva de falha da suíte em `174973528a1fcef6ab82feaf19a7ee78e58e28ba`. O sensor focal passou
em modo normal e no modo de mutação, sem executar o catálogo.
Saída do controle em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-census-green.log`.

Na primeira QA, o sensor do worker perdeu a testemunha do recibo
em uma execução. O mesmo sensor, reexecutado isoladamente no
sandbox Codex no SHA anterior, passou os 142 controles. Saída
em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-native-worker-check.log`.


## Correção após a revisão do PR

O commit `d668f161c301364965feb6a89a195afb2e642c13` passa ao servidor as
variáveis adicionais que o operador indicou. O harness fornece também
variáveis padrão, como `PATH`. O Codex transporta argumentos privados
pelo ambiente de lançamento e o prompt usa a seleção aplicada pela porta.
As recusas de configuração identificam o servidor. Os
quatro pisos da suíte acompanham os novos totais observados, com ajuste
da fixture de pipefail. O Check R1 verifica a projeção e as chamadas.


## Encaminhamento de variáveis de Git

O Codex encontrou uma diferença entre o catálogo e o lançador.
O catálogo aceitava o nome exportado, e a limpeza do ambiente
do provedor impedia repassá-lo. Em `6ca8b410a840f9395139413aa1b2ef4d22c78882` o lançador recebe
a definição e as variáveis autorizadas por servidor. Permanecem a
limpeza do ambiente do provedor e a política da shell do modelo.
O Check R2 mede os três pontos.
