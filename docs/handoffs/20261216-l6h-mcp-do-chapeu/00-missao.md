---
missao: 20261216-l6h-mcp-do-chapeu
titulo: O executor usa o MCP declarado pelo chapéu com autorização do operador
data: 2026-12-16
versao:
branch: codex/l6h-mcp-do-chapeu
aprovacao: humano-2026-12-16
risk_links: v1
adr: docs/adr/0032-hat-mcp-authorization.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6h
---

# Missão — O MCP do chapéu

## Problema (Gemba)

O executor precisa poder usar `rea` nos projetos que o declaram. Hoje `hat_mcp` já lê os nomes do chapéu, mas `run_phase` interrompe a execução diante de qualquer lista preenchida. O `close` de Claude abre a sessão por outra porta. No Codex, o adaptador também trata qualquer chamada MCP como problema. As portas e os comandos que as localizaram estão no contexto verificado do plano. [Issue #359](https://github.com/j0ruge/sdd_agents/issues/359)

## Métrica

Em Claude e Codex, medir três resultados com a mesma fixture STDIO: lista vazia admite zero servidores de fixture, a ferramenta do servidor declarado devolve a resposta esperada e o servidor alheio fica indisponível mesmo quando sua configuração está habilitada no ambiente de teste. Nome sem definição ou definição HTTP solicitada implica zero sessões iniciadas. O executor distribuído continua funcionando sem arquivo de autorização.

## Resultado esperado

O operador fornece uma única fonte externa de definições. O chapéu escolhe nomes e o runner entrega à fase somente as definições correspondentes. A autorização vale também na retomada e no fechamento que abre sessão. A QA registra o que cada backend permite observar e a prova de isolamento obtida no terminal.

## Fora de escopo

HTTP, OAuth, descoberta automática de servidores pessoais, instalação do REA, ampliação de permissões de rede e habilitação global de `rea`. A suíte funcional continua obrigatória. A execução do catálogo integral de mutação fica para o fechamento da campanha canônica.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill concluído | ✅ | Fonte, transporte e comportamento do executor distribuído decididos abaixo. |
| b | Kaizen e DDD | ✅ | Checklists abaixo e responsabilidades no plano. |
| c | Autocontenção | ✅ | O plano identifica a fonte do chapéu, a forma da autorização, as portas, o contrato da fixture, o Check e as testemunhas da QA. |
| d | Check vermelho e vínculos válidos | ✅ | O leitor aceitou I1 e seus vínculos. Em c1254aaa, `--red` mediu `0 0` para o esperado `0 1`. |
| e | Versão | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR alocada | ✅ | [ADR 0032](../../adr/0032-hat-mcp-authorization.md) registra a fonte externa, o recorte STDIO e as responsabilidades dos backends. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Leitura das portas de sessão, das opções do harness e dos resultados das sondas de CLI. |
| K2 | Métrica | ✅ | Matriz de admissão, uso e recusa com marcadores por servidor. |
| K3 | Desperdício | ✅ | Uma declaração, uma fonte externa e uma fixture compartilhada. |
| K4 | Fatiamento | ✅ | I1 entrega o contrato com ambos os consumidores e seu sensor. |
| K5 | Artefato | ✅ | Resposta da ferramenta, marcadores da fixture, inventário Claude e eventos Codex. |
| K6 | Jidoka | ✅ | Recusa antes do lançamento para entrada inválida e parada por violação observada. |
| K7 | Padronização | ✅ | Sensor na suíte funcional e instrução de operador no schema. |
| K8 | Registro | ✅ | DOCS registra no `KAIZEN_LOG.md` o antes e o depois medidos pela QA. |

## Checklist DDD (`ddd`) — condicional

| # | Critério | Status | Aplicação |
|---|---|---|---|
| D1 | Vocabulário | ✅ | Chapéu, fase, servidor declarado e operador seguem o vocabulário do kit. |
| D2 | Autoridade | ✅ | Chapéu pede nomes. Operador fornece definições. |
| D3 | Invariante | ✅ | Todo nome pedido precisa de uma definição autorizada antes da sessão. |
| D4 | Limite entre módulos | ✅ | Runner seleciona. Cada backend aplica o mesmo conjunto pela sua interface nativa. |
| D5 | Evidência | ✅ | Inventário observado, configuração aplicada e chamada observada têm significados distintos. |
| D6 | Decisão duradoura | ✅ | O formato externo e a divisão de autoridade têm proposta de ADR no plano. |

## Decisões do grill (não re-litigar)

1. Question 1935a9e2bd4c432b8d60e0929e344915
   - question: Como o operador deve autorizar os servidores que um chapéu pode pedir pelo nome?&#10;&#10;A (recomendada) — O operador indica um único arquivo externo ao checkout com as definições autorizadas. O runner seleciona apenas os nomes declarados pelo chapéu. Uma lista vazia admite zero servidores e um nome sem definição interrompe a fase antes de abrir a sessão. Isso dá a Claude e Codex a mesma regra e permite testar ambos com uma fixture local.&#10;&#10;B — O operador indica um arquivo nativo para cada backend. A regra por nome é a mesma, mas quem usa Claude e Codex mantém duas configurações.&#10;&#10;Essa escolha define a fonte da autorização. Na QA, a prova será feita na sessão com um servidor inerte declarado e outro alheio. A sonda existente de \`codex mcp list --json\` mediu apenas o inventário da CLI.
   - answer: (other: O operador indica um único arquivo externo ao checkout com as definições autorizadas. O runner seleciona apenas os nomes declarados pelo chapéu. Uma lista vazia admite zero servidores e um nome sem definição interrompe a fase antes de abrir a sessão. Isso dá a Claude e Codex a mesma regra e permite testar ambos com uma fixture local.)

2. Question abdbed509701497980fadc2df3406f3d
   - question: Quais transportes o arquivo do operador precisa aceitar para atender ao caso do REA no L6h? O TODO identifica o servidor \`rea\`, mas deixa o transporte em aberto.&#10;&#10;A (recomendada se o REA usado pelo operador roda localmente por STDIO) — Aceitar STDIO com executável e argumentos. Claude e Codex usam a mesma fixture local para provar a admissão do servidor declarado e a recusa do alheio. Uma definição HTTP solicitada pelo chapéu recebe erro antes da sessão.&#10;&#10;B — Aceitar também HTTP no L6h, se o operador precisa conectar o REA por URL. A QA cobre os dois transportes com fixtures locais, incluindo um endpoint de loopback.
   - answer: (other: Aceitar STDIO com executável e argumentos. Claude e Codex usam a mesma fixture local para provar a admissão do servidor declarado e a recusa do alheio. Uma definição HTTP solicitada pelo chapéu recebe erro antes da sessão.)

3. Question c9701d6de5a84ea689443844e3da9869
   - question: O L6h deve habilitar \`rea\` por padrão no executor distribuído pelo kit?&#10;&#10;A (recomendada) — Manter \`mcp: &quot;&quot;\` no executor distribuído e entregar o suporte a declarações explícitas. A QA usa uma cópia isolada do kit cujo chapéu declara o servidor de fixture. A documentação mostra onde declarar \`rea\` em uma instalação que o utiliza. Projetos sem MCP continuam executando sem arquivo de autorização.&#10;&#10;B — Distribuir o executor com \`mcp: &quot;rea&quot;\`. Pela regra já escolhida, todo \`sdd run\` que chegar a EXEC vai exigir uma definição STDIO autorizada de \`rea\`, inclusive em projetos que hoje funcionam sem MCP.
   - answer: (other: Manter \`mcp: &quot;&quot;\` no executor distribuído e entregar o suporte a declarações explícitas. A QA usa uma cópia isolada do kit cujo chapéu declara o servidor de fixture. A documentação mostra onde declarar \`rea\` em uma instalação que o utiliza. Projetos sem MCP continuam executando sem arquivo de autorização.)

## Pendências para o humano

Nenhuma escolha de produto em aberto. O aceite regular ocorre depois da alocação da ADR e da validação dos três arquivos materializados.
