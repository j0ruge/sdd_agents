---
missao: 20261228-l8b-runner-sensores-e-chapeus
titulo: Retomar missões com segurança e corrigir os sensores e as orientações do runner
data: 2026-12-28
versao:
branch: feat/20261228-l8b-runner-sensores-e-chapeus
aprovacao: humano-2026-12-28
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0042-mission-approval-and-close.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L8b
---

# Missão — Runner, sensores e chapéus

> Lote L8b da campanha `20261117-zerar-as-issues`, com teto de autonomia `full`. Fila aprovada pelo dono em 2026-12-28. Este arquivo registra a intenção e `01-plano.md` registra a execução.

## Problema (Gemba)

A fila canônica contém treze achados ainda presentes na `main`. A relação integral e a prova de cada um estão no plano. O dono acrescentou em 2026-12-28 a simplificação obrigatória depois de dois consertos no mesmo lugar, sem abrir outro item no TODO.

- O `preflight` reaplica as condições de lançamento a missões já executadas. No `dotp-remake`, isso impediu a retomada com o F1 vermelho e, em outra campanha, com 36 arquivos gerados. O bloco `run` do worker também exige a mensagem de suíte verde no kit sob Codex. O `gate_EXEC` consulta os incrementos antes da suíte. Uma prova descartável confirmou que um F pendente impede a aprovação e que, depois de concluído, uma segunda falha continua reprovando.
- No `ui24_agent`, quatro dos 18.810 testes precisavam de sockets locais. O runner já oferece loopback ao `TEST_CMD` dos gates. A sessão EXEC possui permissões diferentes. A repetição adicional da suíte em todos os incrementos custaria tempo em todos os projetos.
- O baseline de TODO mede o passado com os arquivos presentes. No `expiry_guardian`, dois símbolos se deslocaram 71 linhas. Também houve um conserto que apagou o símbolo indicado. O sensor de checkpoint confunde um descarte com uma mescla e deixa implícitos dois limites da marca de aprovação.
- A aprovação trata um único ADR. O fechamento abandona a listagem quando a base está ocupada em outro worktree. A execução Codex deixa de avisar sobre cópias defasadas. O kit tampouco lembra a conferência periódica de terceiros.
- As instruções de autocontenção, sabotagem de segredo e abertura de F já produziram trabalho ou recusas indevidas. `fix_places_note` identifica reincidências, mas exclui o EXEC e não determina a substituição dos remendos.

## Métrica

1. Treze títulos da fila associados individualmente a conserto, prova funcional e recibo de resolução. Nenhum título adicional incorporado à entrega. Um pedido adicional do dono demonstrado no boot de três chapéus.
2. Seis incrementos com Check executável, vermelho antes do conserto e verde depois. Zero ocorrência de aprovação por medição ausente nos controles negativos descritos no plano.
3. Ambos os relançamentos medidos admitem retomada autônoma. Primeiro lançamento vermelho ou sujo continua recusado. Retomada vermelha sem F/R por concluir continua recusada. Uma falha real remanescente impede a passagem do gate.
4. Um aceite cobre os dois ADRs declarados e nenhum caminho alheio. O fechamento lista os itens comprovados sem alterar o worktree que detém a base.
5. Nenhuma suíte adicional por incremento para loopback, nenhuma confirmação humana nova, nenhuma atualização automática de terceiros. O aviso de conferência vence em 30 dias e não altera o resultado do `health`.

## Resultado esperado

A missão recomeça a partir de evidência em disco, registra o que encontrou e conserva os gates de qualidade. O EXEC distingue a limitação de socket local do restante das falhas. REVIEW e QA pedem uma única simplificação quando o mesmo lugar já recebeu dois consertos, e o EXEC recebe a mesma evidência para refazer a parte. Os sensores medem a árvore e a saída corretas, o aceite confere todos os vínculos declarados e o fechamento consulta a base comprovada. O `health` lembra a conferência dos terceiros sem depender de rede para esse aviso.

### Decisões vigentes do dono

A correção escrita da primeira resposta prevalece sobre a escolha A original. A retomada é autônoma, com aviso e registro, sem confirmação nova. A resposta final B sobre loopback substitui a proposta inicial de repetição. São decisões de 2026-12-28 e permanecem válidas se o relay reproduzir também os recibos históricos das respostas.

O segundo ADR é alocado sem `--spec`, recebe o vínculo com `00-missao.md` e entra na lista existente de `adr:`. A alocação com `--spec` conserva a recusa de sobrescrever uma decisão. O pedido adicional de simplificação usa a função e os incrementos F/R existentes. O teto `full` da campanha permanece sujeito à delegação e aos gates vigentes.

## Fora de escopo

- Os demais lotes, inclusive L8e, e quaisquer mudanças funcionais nos demais itens de `TODO.md`. Âncoras deslocadas pelo próprio lote serão mantidas no mesmo commit.
- Nova opção de CLI, chave de configuração, arquivo de estado, protocolo de sessão, serviço, daemon, atualização automática de dependências ou consulta obrigatória à rede para o lembrete.
- Executar uma suíte extra no EXEC, ampliar permissões do sandbox, ignorar falhas reais, classificar automaticamente um vermelho como esperado, descartar arquivos, criar commits de limpeza ou desbloquear automaticamente um incremento `blocked`.
- Alterar o alocador de ADRs, inventar uma terceira prova de integração, forçar checkout, modificar outro worktree ou apagar resoluções durante o fechamento.
- Testes que leiam prosa de Markdown, um Check por orientação editorial, refatorações vizinhas e catálogo integral de mutantes. A campanha reserva a mutação completa para a rodada final.
- A limpeza dos itens resolvidos ocorre depois da integração comprovada, pelo ciclo existente do TODO.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Quatro respostas registradas, com as revisões expressas pelo dono. A nota de dimensionamento cobre a fila e o pedido adicional. |
| b | Checklist kaizen completo e DDD justificado | ✅ | K1–K8 abaixo. O trabalho conserva o domínio e os módulos existentes. |
| c | Leitura independente confirma a autocontenção | ✗ | Pendente do relay sobre a versão materializada, com resultado APTO em `03-leitura-independente.md`. O início, o teste e o resultado de I1 estão no plano. |
| d | Todo incremento tem Check executável e vermelho no HEAD, com vínculos de risco válidos | ✗ | O leitor do runtime aceitou a tabela por stdin, 6 linhas, 6 sob a regra de âncora, nenhuma cega, rc 0. Os oito resultados novos ainda não existem nos sensores. Faltam os rc oficiais de `--check`, `--red` e `--risks` sobre os arquivos materializados. |
| e | Versão confirmada ou Jira desativado | ✅ | `JIRA_ENABLED=false` na configuração desta árvore. |
| f | ADR decidido e alocado | ✅ | `docs/adr/0042-mission-approval-and-close.md`, `proposed` até o aceite. A decisão do plano altera a cardinalidade da decisão 0008 e o momento da consulta da decisão 0025 §3. |

O sandbox do planejamento é somente leitura. O relay materializa os arquivos, aloca e preenche o ADR, confere a correção das respostas, executa as medições de PLAN e obtém a leitura independente antes do aceite regular. `aprovacao:` permanece vazio. Nenhum resultado pendente foi antecipado.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Fila canônica, árvore `main`, código, sensores, contratos e histórico dos incidentes consultados. |
| K2 | Problema declarado com métrica | ✅ | Matriz de lançamento, provas de vínculo e integração, controles negativos e custo de execução definidos. |
| K3 | Desperdícios identificados e cortados | ✅ | Eliminados a repetição de suíte, o protocolo de loopback, a nova porta humana, a opção de append e os testes de prosa. |
| K4 | Fatiamento incremental | ✅ | Seis incrementos por responsabilidade, cada um com estimativa de até cerca de 60 linhas de produção. |
| K5 | Check por artefato | ✅ | Os Checks observam resultados de sensores que exercitam repositórios descartáveis, gates, comandos e prompts. Os recibos conservam as provas de fechamento. |
| K6 | Jidoka | ✅ | Falha real, escopo indevido, vínculo inválido, leitura inconclusiva de evidência obrigatória ou Check vermelho impedem conclusão. Avisos do lote não substituem gates. |
| K7 | SDCA | ✅ | Probes permanentes nos sensores existentes e contratos atualizados no mesmo incremento. Sem testes editoriais adicionais. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registra o antes e o depois medidos em `KAIZEN_LOG.md`, incluindo as exceções de retomada e o custo evitado. A entrada permanece obrigatória. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. A missão corrige o comportamento de comandos, sensores e instruções já existentes. Conserva as entidades missão, incremento, ADR e resolução, sem criar contexto de negócio, evento ou agregado. As alterações nas decisões técnicas registradas têm proposta de ADR própria no plano.

## Decisões do grill (não re-litigar)

1. Question 34f4aa68070a4038a4695855b7c99055
   - question: Na retomada de uma missão, quem pode reconhecer o vermelho esperado de F/R e os arquivos gerados pela fase? O protótipo em memória mostrou que o mesmo código de saída pode esconder uma segunda falha e que a mesma lista de caminhos pode conter arquivos alterados.&#10;&#10;A) \[recommended\] Exigir confirmação explícita do operador para aquela retomada, após conferir o log completo e a origem dos arquivos. O worker para se faltar confirmação. Os gates continuam exigindo a suíte verde.&#10;B) Permitir retomada automática somente quando um verificador específico do projeto comprovar as falhas esperadas e a origem dos arquivos. Sem verificador, parar.&#10;C) Manter o preflight estrito e documentar a retomada manual pelo operador, sem criar uma opção nova no runner.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: A, substituída no mesmo dia por ordem do dono, antes de o plano fechar
   - answer: (other: retomada autônoma, com aviso e registro)

2. Question 8fdc6e3e455b442186acb47a6bef14b6
   - question: Com \`CODEX\_TEST\_LOOPBACK=on\`, como o EXEC deve pedir a repetição da suíte? Confirmei que o adaptador reserva \`--qa-host\` à QA e que o sandbox dos gates aceita o \`TEST\_CMD\` com \`127.0.0.1\`. A prova em memória conferiu os argumentos e o retorno, sem executar a suíte real.&#10;&#10;A) \[recommended\] O EXEC pede a suíte ao encerrar o turno. O runner executa apenas o \`TEST\_CMD\` configurado no sandbox dos gates e devolve o resultado ao EXEC na retomada. A sessão continua sem rede, ao custo de um turno adicional.&#10;B) O EXEC pede a suíte durante o turno por uma ferramenta dedicada, sem aceitar comandos livres. Exige um novo canal de comunicação e uma prova de isolamento mais ampla.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - answer: (other: A.&#10;&#10;E a resposta da primeira pergunta MUDOU, por ordem do dono hoje &#40;&quot;a ideia é o kit ser autônomo&quot;&#41;. Descarte a opção A dela: nenhuma confirmação humana nova, em lugar nenhum deste plano. Registre a decisão como \`- answer: &#40;other: retomada autônoma, com aviso e registro&#41;\` e use esta regra:&#10;&#10;- O \`sdd preflight\` reconhece a retomada pelos artefatos em disco: a missão da branch atual já tem fase rodada. Missão nova continua com suíte verde e árvore limpa obrigatórias.&#10;- Suíte vermelha na retomada, com ao menos um F&lt;n&gt; ou R&lt;n&gt; por concluir no checkpoint: aviso com o log e os IDs pendentes, e segue. Sem F&lt;n&gt;/R&lt;n&gt; por concluir, continua reprovando, porque aí a falha é do ambiente ou não registrada.&#10;- Árvore suja na retomada: aviso com os caminhos, e segue. O boot da sessão seguinte já recebe essa lista &#40;\`session\_leftovers\`&#41; e manda resolver antes de editar. Nada é apagado nem commitado pelo preflight.&#10;- Quem barra são os gates, que continuam exigindo suíte verde. Uma segunda falha escondida no mesmo código de saída é pega ali, não no preflight. O texto do aviso não pode afirmar que o vermelho é o esperado: diz só o que mediu.&#10;- O bloco \`run\` do \`commands/sdd-worker.md\` exige a linha \`TEST\_CMD ran green\` para o kit sob Codex: ajuste para a retomada também passar, sem afrouxar o primeiro lançamento.&#10;&#10;Confira esse desenho no código. Se um gate não pegar algum dos casos, diga qual e proponha uma saída que também não dependa de uma pessoa.)

3. Question 82ab8bc3608b4566879c01eb54a14c47
   - question: A ADR 0008 determina que \`sdd adr new --spec\` recuse uma missão que já declara um ADR. Como registrar o segundo ADR para que ambos sejam verificados e aceitos no mesmo \`sdd approve\`?&#10;&#10;A) \[recommended\] Aceitar uma lista de caminhos em \`adr:\` e acrescentar \`--append\` ao \`sdd adr new --spec\`. Sem essa opção, preservar a recusa atual. O planner pode usar a opção sem pedir confirmação.&#10;B) Aceitar a mesma lista e fazer \`sdd adr new --spec\` acrescentar automaticamente cada novo ADR. Isso muda o comportamento de chamadas existentes.&#10;&#10;As duas opções mantêm a validação de cada vínculo e a guarda de escopo. A mudança da decisão registrada exige ADR para esta missão.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - answer: (other: Outra, mais simples que A e B: aceitar a lista de caminhos em \`adr:\` e mais nada. Sem \`--append\` e sem mudar o \`sdd adr new --spec\`, que continua recusando. O segundo ADR nasce com \`sdd adr new\` sem \`--spec\`, e o planner escreve a linha \`Spec:\` e acrescenta o caminho no \`adr:\`. O gate e o \`sdd approve\` validam cada vínculo da lista e o escopo. Se o \`sdd adr new\` sem \`--spec\` não servir para isso, diga por quê antes de propor opção nova. Aconteceu uma vez num projeto real, então vale só a mudança mínima.&#10;&#10;O dono reforçou agora: KISS e YAGNI têm de sair do planejamento, é para isso que o Ponytail está nele. Antes de fechar, carregue o Ponytail original e passe por TODOS os itens, inclusive os que já respondi:&#10;&#10;1. Para cada item, na ordem: precisa existir? O kit já faz? Dá para resolver mudando texto ou uma condição? Só depois, código novo. Escreva a resposta em uma linha por item na nota de dimensionamento do \`01-plano.md\`, com o que foi cortado.&#10;2. Reveja a repetição da suíte no EXEC Codex. A minha resposta A pode ser supérflua: o \`gate\_EXEC\` já roda o \`TEST\_CMD\` no sandbox de loopback depois de cada sessão, e o runner já retoma a sessão com o motivo quando o gate reprova. Se isso cobre o caso, o conserto é só dizer ao EXEC, com a opção ligada, que falha de socket local dentro do sandbox dele não se conserta e que o gate decide. Sem protocolo novo. Confira no código e use essa forma se ela bastar.&#10;3. Nenhuma opção de linha de comando, chave de config, arquivo de estado ou formato novo sem um caso real medido que nada mais resolva.&#10;4. Incremento que passar de umas 60 linhas de produção, fora testes, volta para você cortar. Diga a estimativa de cada um.&#10;&#10;Pedido do dono que entra no lote &#40;pequeno, na função que já existe&#41;: \`fix\_places\_note\` do \`bin/sdd\` avisa REVIEW e QA no segundo conserto do mesmo lugar, mas não o EXEC, e só pede explicação no relatório. Na prática o dono é quem manda simplificar e refazer na terceira vez. Mudança: com dois consertos já feitos no lugar, REVIEW e QA abrem um único incremento &quot;simplificar e refazer &lt;parte&gt;&quot;, nunca um terceiro remendo, e o EXEC recebe a mesma lista com a ordem de retirar os remendos e escrever a versão mais simples que passa nos mesmos testes. Sem parada e sem confirmação humana. Alinhe a frase dos chapéus que fala do terceiro conserto. O pedido é do dono em 2026-12-28 e não tem item no TODO.md.)

4. Question 86575142fb304b6ab3aff5a61d1bdcd5
   - question: A orientação ao EXEC, sozinha, deixa uma lacuna. Em \`bin/sdd:1892\`, o \`gate\_EXEC\` retorna antes de rodar a suíte enquanto houver \`pending\` ou \`doing\`. O protótipo confirmou isso. Além disso, o runner só retoma a mesma sessão quando ela não avançou no disco. Qual cobertura devemos preservar com \`CODEX\_TEST\_LOOPBACK=on\`?&#10;&#10;A) \[recommended\] Medir a suíte também entre incrementos pelo \`run\_check\_cmd\` existente e entregar o resultado no boot seguinte. Reusar o fluxo atual, sem protocolo, opção nova ou turno extra obrigatório.&#10;B) Mudar só a orientação do EXEC e deixar a suíte completa com loopback para o último incremento. Uma regressão de socket nos incrementos intermediários pode aparecer apenas no fim.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - answer: (other: B, só o texto. A suíte a mais por incremento custa tempo em todo projeto, e o caso medido são 4 testes de 18.810 no \`ui24\_agent\`. O EXEC já roda o resto da suíte em cada incremento, e nada chega ao PR sem o gate com loopback. O texto diz ao EXEC, com a opção ligada: falha que é só de socket local negado pelo sandbox não se conserta nem vira \`blocked\`; anote os testes na nota do checkpoint e siga; qualquer outra falha continua sendo dele. Declare a lacuna &#40;regressão de socket pode aparecer só no último incremento&#41; como limite, no lugar onde o kit já documenta a chave.&#10;&#10;Se não sobrar pergunta que mude o plano, feche o rascunho com a nota de dimensionamento pedida.)

## Pendências para o humano

Nenhuma decisão de produto ou de implementação em aberto. Permanecem o aceite regular do SDD e as responsabilidades de integração já existentes. Não há confirmação humana adicional neste lote.
