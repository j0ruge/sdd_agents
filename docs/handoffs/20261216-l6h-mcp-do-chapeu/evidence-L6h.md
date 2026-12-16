# Evidências da L6h

## Jornada nas CLIs

Os testes usaram servidores STDIO de ping e um provedor de inferência
local sintético. O teste de ambiente usa valores de fixture. A saída
abaixo contém somente os resultados observados.

```text
Revisão no SHA 182d49776671b1c726d3318d117b853c0d26b18e
Codex: variável Git ausente no ambiente do provedor
Argumento privado presente no argv do Codex antes da correção: sim
Argumento privado presente no argv do Codex após a correção: não
codex: variável Git nomeada chegou ao servidor autorizado
codex: variável nomeada recebida com valor de fixture esperado
codex: variável de fixture alheia ausente no ambiente do servidor
claude: variável Git nomeada chegou ao servidor autorizado
claude: variável nomeada recebida com valor de fixture esperado
codex: controle do servidor alheio respondeu quando explicitamente declarado
codex: lista vazia iniciou zero servidores; chamada alheia recusada
codex: chamada autorizada respondeu; chamada alheia recusada
claude: controle do servidor alheio respondeu quando explicitamente declarado
claude: lista vazia iniciou zero servidores; chamada alheia recusada
claude: chamada autorizada respondeu; chamada alheia recusada
```

## Testes do adaptador

`python3 -I tests/check-codex-adapter.py` exercitou 38 casos.
Três casos condicionados ao ambiente foram ignorados, e os demais
passaram. Um controle lança dois servidores na mesma seleção e
verifica o isolamento dos valores. Outro encaminha duas variáveis
de 70.000 bytes sem exceder o limite por entrada do processo.

`bash tests/check-hat-mcp.sh` confirmou o boot sem sessão, a recusa
prévia dos nomes reservados nas duas CLIs e no close, o retry e
a seleção de ferramentas.

## Suítes e Checks

[Log completo de QA](evidence/qa-suite.txt) · [Log completo de REVIEW](evidence/review-suite.txt)

| Rodada | SHA avaliado em QA e REVIEW | Resultado |
|---|---|---|
| R1 | `b7986c8a89805fb902c2a4f763930243f18a1037` | Suítes completas com rc 0. I1 = 0 1. |
| R2 | `22b31100c4261fe045f58482585805c8a71c0ee8` | Suítes completas com rc 0. I1 = 0 1, R1 = 0. |
| R3 | `182d49776671b1c726d3318d117b853c0d26b18e` | Suítes completas com rc 0. I1 = 0 1, R1 = 0, R2 = 0. |
| R4 | `bd8f53388dad99321b1d5f597debfef381e87ec1` | Suítes completas com rc 0. I1 = 0 1, R1 = 0, R2 = 0, R3 = 0 0. |

A omissão isolada do sensor MCP foi recusada nos quatro pisos.
A prova mediu 25 caminhos de lint, 24 de pipefail, 19 sensores
de prefixo e 20 pontos de entrada Git. O catálogo reconheceu as
1.028 âncoras no teste estático. [Revisão da R2](40-review-r2.md)


## Janela do sensor

A tabela de prazos inclui a etapa MCP com piso de 60 segundos.
Os três controles executados após a inclusão da entrada tiveram
estes resultados.

```text
natural: rc 0, 14 sensores, MCP presente
reorder: rc 0, 14 sensores, MCP presente
absent: rc 0, 14 sensores, MCP presente
```

## Recusa anterior

Antes da correção do encaminhamento de variáveis Git, o adaptador
recusou a definição da fixture com o seguinte diagnóstico. A linha
contém o nome sintético do servidor e o erro.

```text
Could not start Codex CLI: MCP server 'fixture_allowed': a variable named in env_vars is unavailable
```

## Portas de lançamento

No controle anterior, dois valores de 70.000 bytes foram aceitos
separadamente pelo sistema operacional. Ao combinar os dois valores
em uma entrada, o provedor não iniciou e o sistema retornou `E2BIG`.
O sensor executado após a correção iniciou o servidor e conferiu os
dois comprimentos. O boot anterior também imprimia a proibição de
MCP para o chapéu com seleção. A matriz agora confere a instrução
correta e verifica o fechamento sem abrir uma sessão para nomes
reservados.

```text
Revisão no SHA bd8f53388dad99321b1d5f597debfef381e87ec1
Codex: variável Git ausente no ambiente do provedor
Argumento privado presente no argv do Codex antes da correção: sim
Argumento privado presente no argv do Codex após a correção: não
codex: variável Git nomeada chegou ao servidor autorizado
codex: variável nomeada recebida com valor de fixture esperado
codex: variável de fixture alheia ausente no ambiente do servidor
claude: variável Git nomeada chegou ao servidor autorizado
claude: variável nomeada recebida com valor de fixture esperado
codex: controle do servidor alheio respondeu quando explicitamente declarado
codex: lista vazia iniciou zero servidores; chamada alheia recusada
codex: chamada autorizada respondeu; chamada alheia recusada
claude: controle do servidor alheio respondeu quando explicitamente declarado
claude: lista vazia iniciou zero servidores; chamada alheia recusada
claude: chamada autorizada respondeu; chamada alheia recusada
```
