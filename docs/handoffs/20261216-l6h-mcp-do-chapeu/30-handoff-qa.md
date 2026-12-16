---
missao: 20261216-l6h-mcp-do-chapeu
fase: QA
status: done
data: 2026-12-16 08:35
gate: "O reteste cobre o boot, a recusa de nomes reservados antes da sessão e o encaminhamento de valores grandes. Evidências em evidence-L6h.md."
qa_tested_head: bd8f53388dad99321b1d5f597debfef381e87ec1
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

[Verificação do prazo](evidence-L6h.md#janela-do-sensor)

O censo do modo de mutação passou depois de a etapa MCP adotar a
primitiva de falha da suíte em `174973528a1fcef6ab82feaf19a7ee78e58e28ba`. O sensor focal passou
em modo normal e no modo de mutação, sem executar o catálogo.
Saída do controle em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-mcp-census-green.log`.

Na primeira QA, o sensor do worker perdeu a testemunha do recibo
em uma execução. O mesmo sensor, reexecutado isoladamente no
sandbox Codex no SHA anterior, passou os 142 controles. Saída
em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-native-worker-check.log`.


## Reteste após a revisão pública

O Codex real deixou de responder ao servidor que exigia a variável
sintética quando a definição ainda não a encaminhava. No mesmo controle,
o argumento do servidor aparecia em seu argv. Em `d668f161c301364965feb6a89a195afb2e642c13`,
a variável permitida chegou ao servidor e a alheia ficou de fora.
As duas CLIs responderam `pong` pelo servidor escolhido e recusaram
a chamada ao servidor alheio. O Codex manteve o argumento privado
fora do argv do provedor. A fase usou o mesmo provedor local
sintético da rodada anterior.

A configuração inválida de um segundo servidor agora nomeia esse
servidor e omite seus argumentos. O sensor focal mede o diagnóstico,
a ausência de sessão em recusas e a instrução de uso da seleção.
O teste de adaptador também mede a política de ambiente da shell
e o lançamento da ferramenta com argumentos que incluem DEL.

- [Antes da correção](evidence-L6h.md#jornada-nas-clis).
- [Medição de ambiente e argv](evidence-L6h.md#jornada-nas-clis).
- [Reteste de Claude e Codex](evidence-L6h.md#jornada-nas-clis).
- [Matriz de autorização](evidence-L6h.md#testes-do-adaptador).
- [Testes do adaptador Codex](evidence-L6h.md#testes-do-adaptador).


## Reteste de variáveis Git

O adaptador antes recusava uma variável exportada que o catálogo
autorizava. O controle usou somente um marcador inerte e não executou
conexões Git. A correção foi aplicada em `6ca8b410a840f9395139413aa1b2ef4d22c78882`. No reteste, o marcador chegou ao servidor escolhido e sem a variável de Git no provedor nem na shell
do modelo. O teste com dois servidores simultâneos provou que cada um recebeu a variável do próprio catálogo. A jornada nas CLIs usa um provedor local sintético.

- [Recusa antes da correção](evidence-L6h.md#recusa-anterior).
- [Testes do adaptador](evidence-L6h.md#testes-do-adaptador).
- [Reteste das CLIs](evidence-L6h.md#jornada-nas-clis).


## Reteste das portas de lançamento

O boot exibe a mesma seleção autorizada que a fase. Um nome reservado
no catálogo foi rejeitado antes de uma sessão em ambos os backends.
O adaptador entregou duas variáveis de fixture de 70.000 bytes ao
servidor, mantendo os valores fora do argv do provedor.
[Testes públicos](evidence-L6h.md#testes-do-adaptador)


## Logs de QA e revisão

As duas execuções de `tests/run-all.sh` no SHA `bd8f53388dad99321b1d5f597debfef381e87ec1` terminaram com rc 0.
[Log de QA](evidence/qa-suite.txt) · [Log de REVIEW](evidence/review-suite.txt)


## Jornadas de retry e close

A prova em `781c8954379d8f4a393699efeb1c63ab62ff1274` cobre o retry com as duas CLIs reais,
a retirada da autorização entre tentativas e o close com o Claude real.
No close, Jira e PR responderam por fixtures locais. A tabela registra
o rc, o init do Claude, a identidade da chamada do Codex e as contagens
por instância. [Resultados por porta](evidence-L6h.md#jornada-por-porta)
