---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
titulo: Projetos usam um kit fixo e os gates do kit evitam repetir a suíte verde
data: 2026-12-27
versao:
branch: feat/20261227-l9b-kit-fixo-e-suite-reaproveitada
aprovacao: humano-2026-12-27
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0040-pin-project-kit-and-reuse-mission-only-gate-suite.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L9b
---

# Missão — Kit fixo por corrida e suíte reaproveitada

> Lote L9b da campanha `20261117-zerar-as-issues`. Teto `plan`. As decisões do dono em 2026-12-27 substituem o recorte original da fila. O dono confirma o desenho, aprova o plano e autoriza o merge separadamente.

## Problema (Gemba)

Na L9c, os logs dos gates registram 18 suítes completas. O cruzamento dos horários com o reflog e o diff entre as medições encontrou oito suítes de QA e uma de REVIEW depois de mudanças restritas à pasta da missão. Somadas, consumiram aproximadamente 4.065 segundos, cerca de 1h08 das nove horas da corrida. O `run_check_cmd` já guarda o commit e o log verdes em `bin/sdd:1084`. Depois da sessão, `bin/sdd:6914` invalida a memória das consultas dos gates. Hoje a próxima consulta executa a suíte novamente.

Em dezembro, o ledger registrou 21 paradas `kit-touched` no `expiry_guardian`. Em 20, o commit permaneceu igual. A última foi em 16/12. Entre 17 e 21/12, 82 das 85 sessões desse projeto ainda registraram `kit_dirty=true`. A guarda observa o checkout de onde saiu o runner. A campanha já demonstrou que é possível executar o kit a partir de um worktree destacado preparado à mão.

O Claude recebe o nome do agente em `bin/sdd:6685` e lê o espelho instalado no projeto. Encontrei dez projetos com o executor ligado por symlink ao kit principal. Esses links exigem uma verificação adicional para respeitar o commit escolhido.

## Métrica

| Entrega | Antes | Aceite |
|---|---|---|
| I1 — suíte dos gates | Nove repetições candidatas na L9c, aproximadamente 4.065 s | Na mesma jornada controlada com EXEC, QA e REVIEW e somente registros da missão entre eles, três execuções reais passam a uma, com dois reaproveitamentos identificando o SHA de origem. Cada controle inelegível exige nova execução. O resultado funcional dos gates permanece igual. |
| I2 — versão do kit | 21 paradas em dezembro, 20 com SHA inalterado. Na reprodução, uma edição do journal principal durante a sessão interrompe a corrida | Na reprodução pareada, zero interrupções por mudança no checkout de origem, uma cópia válida por clone e commit e zero sessões iniciadas com cópia inválida ou agente ligado divergente. A alteração da própria cópia continua detectável. |

Registrar em cada incremento os contadores, duração, códigos de saída, commits e resultados observados antes e depois. O histórico dimensiona o problema. A economia real depende dos commits e das corridas efetivamente elegíveis.

## Resultado esperado

Nas missões do kit, os gates podem aproveitar a última suíte verde da corrida enquanto a árvore estiver limpa e a diferença se limitar à pasta daquela missão. A saída identifica a prova utilizada.

Nos projetos, `run`, `retry` e `close` executam o kit no commit escolhido no início de cada chamada. Alterações locais do checkout principal ficam de fora e a saída informa isso.

Nos dez projetos com agentes ligados, editar ou atualizar o agente que será carregado ainda pode parar a corrida antes da sessão. As demais mudanças no kit principal deixam de interrompê-la. A suíte final de `review-ci` continua inteira no HEAD do PR que será integrado.

## Fora de escopo

- Checklist da DOCS em JSON. O dono retirou o item após o conserto do leitor na L8a e informou que não houve pendência perdida em 18.500 documentos. Reavaliar somente se o problema voltar.
- Encurtar `CLAUDE.md` e a regra de anatomia. Permanece em `TODO.md`, issue #665, para missão própria. Só cabem aqui as atualizações factuais exigidas pelos contratos alterados.
- Mudar quando o texto da DOCS reabre QA ou reunir consertos pequenos numa sessão.
- Reaproveitar a suíte entre processos, projetos, missões ou checkouts. Ampliar o reúso dos Checks da ADR 0039 ou alterar a medição independente exigida do publisher.
- Fixar a versão de uma missão inteira através de várias chamadas, escolher versões por configuração, limpar automaticamente worktrees antigos, alterar permissões dos projetos ou instalar agentes automaticamente.
- Alterar a fila canônica, a delegação, a autorização de merge, o eixo do juiz ou a política de mutação da campanha.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Quatro respostas registradas. As três últimas seguem para confirmação do dono no aceite. |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | K1–K8 abaixo. Decisão técnica tratada pela ADR proposta. |
| c | Plano passa no teste de autocontenção | ✅ | Leitura independente pelo `sdd-plan-codex readback`, com recibo em `03-leitura-independente.md` ligado a esta versão. A aprovação recusa a versão sem recibo APTO. |
| d | Todo incremento do `checkpoint.md` tem Check executável, vermelho no HEAD e riscos vinculados | ✅ | Medido pelo relay sobre `ec4771bf`: `--check` rc 0, `--red` 2 linhas vermelhas, rc 0, `--risks` rc 0. |
| e | `versao:` confirmada pelo humano ou `JIRA_ENABLED=false` | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | `adr:` é uma decisão alocada ou `none` | ✅ | ADR 0040 alocada pelo relay com `sdd adr new`, corpo escrito e `sdd adr check` rc 0. |

O relay preencheu as evidências pendentes do gate regular. Em 27/12/2026 o dono autorizou a aprovação deste plano com "Pode aprovar". O merge continua dependendo da palavra dele.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | ✅ | Runner, gates, publisher, worker, ledger, logs e reflog da L9c, instalações ligadas, fila e TODO conferidos. |
| K2 | Problema declarado com métrica | ✅ | Contadores de suítes, segundos, interrupções, cópias e sessões abertas. |
| K3 | Desperdícios identificados e cortados | ✅ | Evitar repetição de suíte e interrupções externas. Sem novo serviço, configuração ou coleta automática de cópias. |
| K4 | Fatiamento incremental, cada fatia verificável | ✅ | Dois incrementos independentes, cada um com reprodução, Check e reversão. |
| K5 | Check por artefato (rótulo ≠ artefato) | ✅ | As novas asserções dependem de contadores externos, SHA, logs, resultado dos gates e conteúdo observado pelo processo filho. |
| K6 | Jidoka — o que para a linha está definido | ✅ | Dúvida sobre reúso exige executar. Cópia Git inválida ou agente ligado divergente impede abrir a sessão. Parar diante de falso verde ou terceiro remendo na mesma parte. |
| K7 | SDCA — a melhoria vira padrão (doc/rule/teste) | ✅ | Provas no sensor existente da suíte e atualização das instruções operacionais e contratos afetados. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS deve registrar a missão em `KAIZEN_LOG.md` com as duas comparações medidas e os caminhos conferidos. Entrada ainda a produzir, sem dispensa. |

## Checklist DDD (`ddd`) — condicional

`n/a — sem toque de domínio`. O lote preserva missão, fase, sessão, artefatos, eventos e identidade do repositório. A validade da prova e a seleção da instalação executada são decisões de infraestrutura do runner, registradas na ADR proposta.

## Decisões do grill (não re-litigar)

1. Question 0f463b9d8c9b4883b8b1ee8f0dd4721c
   - question: O reaproveitamento da suíte verde deve valer só nas missões do próprio kit ou também nos projetos que usam o SDD?&#10;&#10;A) \[recommended\] Só no kit. Foi onde medimos a economia e conhecemos o risco de adiar a validação do checkpoint. Nos projetos, cada suíte pode depender de outros arquivos da missão.&#10;B) No kit e em todos os projetos. Aplicar a mesma regra de reaproveitamento e aceitar que falhas ligadas à pasta da missão possam aparecer só na próxima suíte completa.&#10;&#10;Pode responder com a letra, o texto da opção ou em palavras próprias.
   - response: A
   - answer: (recommended)

2. Question a61947906b0546ef8da7f14f96c94a80
   - question: Em projetos, quais comandos devem usar a cópia fixa do kit? Hoje, tanto o \`retry\` quanto o \`close\` podem abrir uma sessão própria.&#10;&#10;A) \[recommended\] \`run\`, \`retry\` e \`close\`. Cada chamada usa o commit atual do kit ao começar. Se o kit avançar entre chamadas, a próxima já usa a versão nova.&#10;B) Só \`run\` e \`retry\`. O \`close\` continua usando o kit de onde foi chamado.&#10;C) Só \`run\`. O \`retry\` e o \`close\` continuam como hoje.&#10;&#10;Pode responder com a letra, o texto da opção ou em palavras próprias.
   - answer: (other: A. Resposta do worker, não vista pelo dono na hora; registre assim na decisão, para ele confirmar na aprovação do plano.)

3. Question ad0071c8b37e47cd989588b027eb5e87
   - question: Se o kit não tiver Git ou se a cópia fixa não puder ser preparada, quando a corrida deve parar?&#10;&#10;A) \[recommended\] Sem Git, manter o funcionamento atual com aviso e \`kit\_sha\` vazio. Se houver Git e a cópia falhar, estiver alterada ou apontar para outro commit, parar antes de abrir sessão e explicar como corrigir.&#10;B) Parar nos dois casos. Projetos só podem rodar com uma cópia fixa verificada.&#10;C) Avisar e seguir com a instalação original nos dois casos, mesmo que alterações locais do kit possam afetar a corrida.&#10;&#10;Pode responder com a letra, o texto da opção ou em palavras próprias.
   - answer: (other: A. Resposta do worker, não vista pelo dono na hora; registre assim na decisão, para ele confirmar na aprovação do plano.)

4. Question 2c0746f5fffb407cb47a2b56bc5280a2
   - question: Encontrei 10 projetos em que o Claude lê o agente por um link para o kit principal. Mesmo com o \`sdd\` rodando da cópia fixa, uma edição local pode mudar as instruções da próxima sessão. Como tratar esses links?&#10;&#10;A) \[recommended\] Antes de cada sessão, conferir se o agente ligado tem o mesmo conteúdo da cópia fixa. Se divergir, parar e explicar o motivo. Os links do projeto ficam intactos.&#10;B) Fazer o Claude carregar o agente diretamente da cópia fixa, sem alterar os links. Isso exige provar no protótipo que o Claude preserva as permissões e instruções do agente.&#10;C) Fixar só o que o \`sdd\` lê diretamente e documentar que os agentes ligados ao kit principal ainda podem mudar durante a corrida.&#10;&#10;Pode responder com a letra, o texto da opção ou em palavras próprias.
   - answer: (other: A. Resposta delegada por escrito pelo dono em 2026-12-27 &#40;&quot;pode seguir respondendo, a opção recomendada&quot;&#41;. Registre no plano o efeito que ele precisa saber: editar ou atualizar um agente no kit principal ainda para a corrida desses 10 projetos; qualquer outra mudança no kit deixa de parar.)

## Pendências para o humano

- O dono aprovou antes de ler o plano pronto. Conferir no resumo do worker ou no corpo do PR as decisões 2, 3 e 4, especialmente a interrupção por agente ligado divergente e a retenção manual das cópias. Confirmar o caminho proposto para elas e a ADR alocada.
- Autorizar o merge separadamente quando houver revisão e evidências no HEAD final. O teto `plan` continua vigente.
