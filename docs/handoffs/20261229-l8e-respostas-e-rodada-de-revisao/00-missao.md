---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
titulo: O worker responde pelo resultado real e exige as provas da rodada de revisão
data: 2026-12-29
versao:
branch: feat/20261229-l8e-respostas-e-rodada-de-revisao
aprovacao: humano-2026-12-29
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: none
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L8e
---

# Missão — Respostas e rodada de revisão do worker

> Lote L8e da campanha `20261117-zerar-as-issues`. Fila assinada pelo dono em 2026-12-29. Teto de autonomia `full`, condicionado à delegação e aos gates vigentes. Este arquivo registra a intenção. `01-plano.md` registra como executá-la.

## Problema (Gemba)

Os seis títulos da fila continuam presentes na `main` em `b884538f73cc1107bc9640e00c5fc321632b9cf7`. A conferência individual e os comandos estão no contexto verificado do plano. Nenhum dos seis tem conserto completo demonstrado por commit e teste.

- O leitor da disposição verifica o identificador, o fingerprint e o commit, mas entrega somente o SHA. A frase de resposta sempre diz `Fixed in`. Achados adiados ou recusados acabam descritos como consertados. Uma resposta divergente e uma edição do achado ainda podem produzir o mesmo diagnóstico.
- No PR #674, o CodeRabbit acrescentou uma confirmação terminal e fechou três conversas antes da resposta do worker. A recuperação existente exige que já exista uma segunda mensagem. O contorno registrado usou a resposta exata com o fingerprint anterior à confirmação.
- O ato `review` manda pedir a revisão do Codex e esperar. O leitor de `pr-ready` já interpreta o comentário de estado, mas o worker não oferece a espera reutilizável. O comentário pode mudar no lugar.
- O runner identifica as junções de uma rodada delta. O briefing pede sua leitura, mas o `pr-ready` não confere o registro de cada resultado. A rodada mais recente já contém o novo `reviewed_head`, o que muda o intervalo de uma consulta posterior.
- A admissão está escrita para o backlog. A REVIEW e a QA podem abrir `R<n>` e `F<n>` para uma falha demonstrável somente por injeção manual. Isso ocorreu no F3 do L9c e no R8 do L8b.

## Métrica

1. Seis títulos exatos da fila, cada um ligado a conserto, Check funcional e recibo de resolução. Nenhum título adicional incorporado.
2. Quatro incrementos verificáveis. Cada Check nasce vermelho e deve ficar verde. Os três grupos funcionais exigem rc 0 e uma aprovação exata do grupo inteiro. A fatia editorial exige os quatro arquivos modificados sem defeito de whitespace e revisão dos casos de admissão.
3. As três disposições explícitas produzem três respostas distintas. A disposição antiga mantém a resposta anterior. O caso #674 publica uma única resposta correta e preserva a conversa fechada. Nenhum controle de identidade, fingerprint, commit, posição ou autoria é dispensado.
4. O mesmo comentário do Codex, editado no lugar, entrega `receipt <sha>` para a revisão concluída do head solicitado. O prazo continua sendo 60 minutos contados do pedido explícito. O merge continua exigindo ausência de achados pendentes.
5. Uma rodada delta com duas junções elegíveis recebe duas linhas prontas no briefing. A ausência ou incompletude de qualquer resultado impede `ready`. Rodadas sem junção mantêm o comportamento anterior.
6. Falha exclusivamente injetada fica como limite registrado. Falha alcançável em uso real passa pela admissão antes de abrir conserto. Permanecem as exceções de segurança, perda de dados e aprovação sem medição.

## Resultado esperado

O worker informa corretamente o destino de cada achado e explica qual prova falta quando recusa uma conversa. O ato de revisão espera o recibo do Codex sem depender de um laço reescrito pela sessão. O revisor recebe os SHAs das junções já inseridos nas linhas que precisa completar. A prontidão exige esses registros no head publicado. QA e REVIEW aplicam a mesma admissão antes de comprar uma sessão de conserto.

### Decisões vigentes do dono

A resposta pública é uma frase fixa por resultado, com o SHA da evidência e o fingerprint. A justificativa integral permanece na disposição da rodada.

Cada junção exige `review-junction <sha-completo> <resultado>`. O texto já entregue pelo worker ao revisor deve fornecer uma linha pronta por SHA. O revisor preenche o resultado, inclusive para diff vazio. Esta condição adicional da segunda resposta integra o aceite.

O grill segue a delegação escrita para o worker responder pela recomendação. As escolhas registradas vieram pelo relay. A ordem adicional sobre o briefing foi recebida junto da segunda resposta. A aprovação permanece em branco para o gate regular.

## Fora de escopo

- Outros títulos do TODO, inclusive o de cercas recuadas, outros lotes, limpeza pós-merge e remoção de worktrees. A manutenção das âncoras deslocadas pelos próprios consertos continua obrigatória.
- Novas etapas de aprovação, espera pelo dono, teto de sessão maior, alteração da delegação, do orçamento ou dos critérios existentes de merge.
- Nova infraestrutura, arquivo persistente de estado, daemon, dependência, mecanismo alternativo de cálculo de junções ou reescrita geral dos leitores.
- Inferir a disposição pela justificativa livre, publicar essa justificativa automaticamente ou aceitar resposta aproximada. Nenhuma dispensa da prova do fingerprint e do commit.
- Exigir um comentário novo do Codex, casar recibos por horário ou transformar revisão com achados pendentes em autorização de merge.
- Testes novos que leiam prosa de Markdown, um Check por frase, catálogo integral de mutação e execução simultânea de suítes ou ShellCheck avulso ao lado de uma suíte.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Duas respostas recebidas. A segunda inclui a obrigação de preencher os SHAs no briefing. Nenhuma decisão pendente do dono. |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | K1–K8 e D1–D6 abaixo. A entrada de melhoria permanece obrigatória na DOCS. |
| c | Plano passa no teste de autocontenção | ✗ | Pendente da leitura independente do relay sobre os três arquivos materializados, sem histórico do grill. Exigir APTO para a versão apresentada. |
| d | Todo incremento tem Check executável, vermelho no HEAD, e riscos vinculados | ✗ | A tabela integral passou em `--check /dev/stdin`, rc 0, quatro linhas e três sob a regra de âncora. Os três rótulos funcionais estão ausentes e I4 imprimiu `0 0 0`. `--red /dev/stdin` devolveu 95 antes de executar as células, pois o caminho precisa pertencer ao repositório. A validação dos vínculos em memória reproduziu a recusa anterior e passou com rc 0 após a correção. `--red` e `--risks` nos arquivos materializados ainda dependem do relay. |
| e | `versao:` confirmada pelo humano ou Jira desabilitado | ✅ | `JIRA_ENABLED=false` na configuração. |
| f | `adr:` decidido | ✅ | `none`. As ADRs 0022, 0023, 0027 e 0037 já exigem recibo no head, evidência do tratamento e leitura das junções. O lote torna essas decisões verificáveis e conserva a autoridade de cada componente. |

O planejamento ocorreu em sandbox somente leitura. O relay materializa os rascunhos, mede o vermelho real, valida os vínculos e registra a leitura independente. Manter `aprovacao:` vazio para o aceite regular. Os critérios pendentes não representam uma nova consulta ao dono.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Fila canônica, seis títulos, base, código, sensores, ADRs, ocorrências e histórico conferidos. Protótipo descartável executado em memória. |
| K2 | Problema declarado com métrica | ✅ | Matriz de resultados, provas de identidade, prazo, junções e admissão definidos acima. |
| K3 | Desperdícios identificados e cortados | ✅ | Um leitor de disposição, uma interpretação do recibo, um cálculo de junções e uma revisão editorial conjunta. Sem espera humana adicional. |
| K4 | Fatiamento incremental | ✅ | Quatro sessões com responsabilidades separadas. A primeira reúne os três sintomas do mesmo defeito. |
| K5 | Check por artefato | ✅ | Probes sobre respostas e escritas simuladas, comentário atualizado e rodadas Git. Revisão editorial sobre o diff real dos quatro arquivos. |
| K6 | Jidoka | ✅ | Evidência inválida impede prontidão. Teste funcional vermelho impede conclusão. A falha exclusivamente artificial segue para limite registrado. |
| K7 | SDCA | ✅ | Probes funcionais no sensor existente, contratos atualizados e admissão nas duas variantes e nos dois chapéus. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS deve registrar em `KAIZEN_LOG.md` a missão, os resultados antes e depois efetivamente medidos e os limites que restarem. |

## Checklist DDD (`ddd`) — condicional

Validação dos contratos pelo vocabulário e pelas decisões do próprio kit. A skill `ddd:ddd` não consta do catálogo desta sessão.

| # | Item | Status | Aplicação |
|---|---|---|---|
| D1 | Linguagem | ✅ | Achado, disposição, resposta, recibo, rodada, junção e prontidão têm significados distintos. Os tokens de contrato permanecem em inglês. |
| D2 | Identidade | ✅ | Achado vinculado ao PR, tipo, ID e fingerprint. Evidência vinculada a commit ancestral. Recibo vinculado ao head. Junção vinculada ao SHA integral do merge elegível. |
| D3 | Fronteiras | ✅ | O runner calcula o escopo. O worker conduz a revisão e mede a prontidão. O revisor declara o resultado da leitura. |
| D4 | Invariantes | ✅ | Resposta exata, evidência verificável, autoria, histórico e SHA atual continuam obrigatórios. Toda junção elegível possui resultado. |
| D5 | Donos | ✅ | O ato `review` registra a disposição e pede a revisão. O worker verifica antes de escrever. REVIEW e QA aplicam a admissão antes de encaminhar consertos. |
| D6 | Compatibilidade | ✅ | A disposição antiga equivale a `fixed`. Uma rodada sem junção conserva o contrato. A revisão integral continua seguindo a decisão de escopo existente. |

## Decisões do grill (não re-litigar)

1. Question 05d1fa4b245544b2a48a1d27f73cb6d4
   - question: Quando o achado for adiado ou recusado, quanto da justificativa o worker deve publicar na conversa do PR?&#10;&#10;A) \[recommended\] Publicar uma frase fixa para cada resultado, com o commit de evidência e o fingerprint. Manter a justificativa completa na disposição da rodada. Assim, o \`pr-ready\` confere a resposta exata sem depender de prosa livre.&#10;B) Publicar também a justificativa da disposição e exigir que o \`pr-ready\` confira o texto integral.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: A
   - answer: (recommended)

2. Question b0a264a98a7747ccb197a2ff724234c8
   - question: Se o último commit revisado for a própria junção, o SHA já aparece em \`reviewed\_head\` sem provar que alguém leu o merge. Que registro o \`pr-ready\` deve exigir na rodada?&#10;&#10;A) \[recommended\] Uma linha \`review-junction &lt;sha-completo&gt; &lt;resultado&gt;\` por junção, inclusive quando o diff estiver vazio. O gate confere o SHA e a presença do resultado.&#10;B) O comando \`git show --remerge-diff &lt;sha-completo&gt;\` no corpo da rodada, como já aparece no L8a. O resultado continua a cargo do revisor, sem validação automática.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - answer: (other: A. O texto que o worker já entrega ao revisor deve mostrar a linha pronta com o SHA de cada junção, para a rodada não ser recusada por esquecimento.)

## Pendências para o humano

Nenhuma decisão material pendente. A aprovação segue a rota regular da campanha.
