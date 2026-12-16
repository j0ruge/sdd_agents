---
missao: 20261216-l6h-mcp-do-chapeu
fase: QA
status: done
data: 2026-12-16 06:18
gate: "A jornada nos dois backends confirmou seleção, chamada autorizada e recusa alheia em 401a5a93e523cd30311efc64d987cc7e9b9ebdcd. Saída em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-verified-qa-verdict.log."
qa_tested_head: 174973528a1fcef6ab82feaf19a7ee78e58e28ba
---

# Handoff QA · L6h

## TL;DR

Claude e Codex iniciaram apenas o servidor que o chapéu solicitou.
A ferramenta permitida respondeu `pong`. Com lista vazia, nenhuma
instância de fixture iniciou. Em ambos os casos a chamada alheia
foi recusada pelo próprio harness.

## Jornada de terminal

A fase `EXEC` abriu as CLIs reais Claude Code 2.1.346 e Codex
0.178.0 em alvos descartáveis. O provedor de modelo foi simulado em
loopback com credencial sintética. O servidor MCP STDIO é inerte.
A jornada foi repetida em `401a5a93e523cd30311efc64d987cc7e9b9ebdcd` depois do ajuste no serializador de argumentos do Codex.

| Harness e entrada | Instâncias da fixture | Resultado |
|---|---|---|
| Claude com controle alheio expressamente declarado | Uma, alheia | `pong` confirmado |
| Claude com lista vazia | Zero | Chamada alheia recusada |
| Claude com a seleção permitida | Uma, declarada | `pong` permitido e chamada alheia recusada |
| Codex com controle alheio expressamente declarado | Uma, alheia | `pong` confirmado |
| Codex com lista vazia | Zero | Chamada alheia recusada |
| Codex com a seleção permitida | Uma, declarada | `pong` permitido e chamada alheia recusada |

O provedor controlado verificou a resposta de erro associada ao ID
da chamada alheia. O controle positivo mostra que esse servidor
também funciona quando declarado. Os marcadores de inicialização,
descoberta e chamada foram gravados por cada instância da fixture.

O Codex confirmou a identidade da chamada autorizada em evento
nativo e reuniu a resposta do servidor. O Claude também anunciou
o servidor presente no inventário de início. A execução de retry
e close no sensor focal usou processos simulados e Jira de fixture.

Comando da jornada:

```bash
python3 -IB /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-live-mcp-probe.py <checkout-do-kit> <diretorio-temporario>
```

A saída normalizada da rodada e a verificação explícita das recusas
estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-verified-qa.log` e
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-verified-qa-verdict.log`. O sensor das demais portas
está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-hat-mcp-focal.log`.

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
