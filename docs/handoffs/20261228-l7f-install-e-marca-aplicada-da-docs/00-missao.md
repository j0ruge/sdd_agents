---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
titulo: Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS
data: 2026-12-28
versao:
branch: feat/20261228-l7f-install-e-marca-aplicada-da-docs
aprovacao: humano-2026-12-28
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0041-seed-read-extra-on-install.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7f
---

# Missão — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## Problema (Gemba)

O instalador termina todo `TEST_CMD` de Node com `npm test`, mesmo quando o projeto não declara `scripts.test`. Em `bin/sdd:7395` essa inclusão é incondicional. O incidente registrado em `TODO.md:130` ocorreu num projeto com `bun.lock`, `lint` e `build`. A configuração gerada encerrou a sequência com um comando inexistente. Na árvore atual do mesmo projeto, a função do kit ainda devolveu `npm run lint && npm test` para um manifesto sem `test`.

O instalador também deixa `READ_EXTRA` vazio em `config/starter.conf:61`. O preflight já sabe localizar as skills necessárias e informar as entradas que faltam. Hoje o responsável pelo projeto precisa copiar essas entradas. A ADR 0019 §2 reserva essa autorização ao projeto e precisa de uma revisão explícita para permitir a configuração inicial ativa decidida neste grill.

O registro de `TODO.md:122` relata uma nova sessão DOCS depois de uma aplicação humana marcada como `⛔ → aplicado em 756d51b`. O leitor de `bin/sdd:2670` aceita o valor exato `✅`. O checklist tem outra coluna para a evidência. A instrução de aplicação falta no modelo efetivamente usado pelo publisher, no exemplo do agente e no pipeline.

A skill do worker já ensina a consulta avulsa, mas sua descrição anuncia apenas campanhas. Seu changelog termina em 22/12 e ainda não registra as mudanças do roteiro da L7e.

## Métrica

- Em instalação nova, zero invocações de scripts Node ausentes. Com `bun.lock`, `lint` e `build`, sem `test`, o resultado exato é `bun run lint && bun run build`.
- Sem nenhum dos quatro scripts ou sem leitura confiável do manifesto, `TEST_CMD="TODO"`, aviso com a causa e preflight sem aprovação fictícia.
- Para as fases habilitadas, todas as entradas válidas que a busca compartilhada indicaria são gravadas uma vez. A instalação informa as autorizações e as pendências. Uma segunda instalação preserva a configuração byte a byte.
- Depois da aplicação humana, a orientação nos três destinos leva a `Status` igual a `✅` e ao SHA em `Evidence`. A proposta permanece no PR. Nenhuma mudança em `gate_DOCS`.
- Os três itens da fila têm conserto e recibo rastreáveis. Os dois acertos autorizados da skill aparecem juntos no segundo incremento.

## Resultado esperado

Um projeto novo recebe um comando compatível com seus scripts e seu gerenciador, ou uma pendência explícita quando ainda não há o que executar.
As leituras externas necessárias ficam declaradas na configuração nova, limitadas ao que a busca existente consegue resolver com segurança.
O PR ensina como concluir o checklist da DOCS sem provocar outra sessão por causa da grafia.
A skill anuncia a consulta avulsa e seu histórico explica as mudanças da L7e.

## Fora de escopo

- Reescrever configurações existentes, migrar projetos-alvo, instalar dependências ou criar scripts de teste nos alvos.
- Detectar outros gerenciadores, inventar scripts, procurar skills por outra rota ou ampliar permissões de escrita.
- Alterar os gates, a resolução de plugins, a política de merge, a máquina de estados, o procedimento do worker ou o comportamento do Codex.
- Criar um interpretador de prosa Markdown, um teste por frase ou um novo catálogo de mutação.
- Resolver outros itens do backlog, editar a fila ou a delegação da campanha, apagar itens resolvidos antes do merge ou executar a rodada completa de mutação.
- Achados sem impacto em projeto real ficam de fora. Para os demais vale a admissão do kit, sem ampliar esta missão.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Três respostas A recebidas pelo relay. Escopo e motivo registrados abaixo. |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | K1–K8 e D1–D6 abaixo. O registro K8 é obrigatório na DOCS. |
| c | Plano passa no teste de autocontenção | ✅ | Leitura independente pelo `sdd-plan-codex readback`, com recibo em `03-leitura-independente.md` ligado a esta versão. A aprovação recusa a versão sem recibo APTO. |
| d | Todo incremento tem Check executável, vermelho no HEAD, com vínculos de risco válidos | ✅ | Medido pelo relay sobre `a426be07`: `--check` rc 0, `--red` com 2 linhas vermelhas e rc 0, `--risks` rc 0. |
| e | `versao:` confirmada pelo humano ou `JIRA_ENABLED=false` | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. Versão sem preenchimento. |
| f | `adr:` é uma decisão alocada ou `none` | ✅ | ADR 0041 alocada por `sdd adr new`, ligada nos dois sentidos. `sdd adr check --phase plan` rc 0. |

O teto `full` da delegação não preenche `aprovacao`. O relay fecha os critérios pendentes com provas da versão que apresentará ao gate regular. Não promover um critério por expectativa.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | ✅ | Fila canônica, três registros locais, manifesto histórico e atual do alvo, funções, configurações, testes, modelo do PR e roteiro da L7e lidos. |
| K2 | Problema declarado com métrica | ✅ | Comandos exatos, cobertura de leitura, preservação de configuração, grafia do checklist e recibos. |
| K3 | Desperdícios identificados e cortados | ✅ | Uma busca de skills, um sensor funcional já existente e revisão humana da prosa. Nenhum novo detector de Markdown. |
| K4 | Fatiamento incremental | ✅ | I1 entrega toda a lógica de instalação. I2 reúne as correções de texto em uma sessão. |
| K5 | Check por artefato | ✅ | I1 lê configurações geradas em alvos descartáveis. I2 confere o conjunto de fontes alteradas e a igualdade do agente instalado. A leitura do diff completa o aceite textual. |
| K6 | Jidoka | ✅ | Parar diante de falso verde, autorização indevida, alteração de configuração existente, Check insuficiente, suíte vermelha ou divergência no espelho. |
| K7 | SDCA | ✅ | Cobertura em `tests/check-preflight.sh`, contrato de configuração atualizado, modelo e documentação de aplicação no mesmo lote. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS responsável por entrada nova com o ID completo, comparação antes/depois das fixtures e referência aos destinos conferidos. Não há dispensa. |

## Checklist DDD (`ddd`) — condicional

A decisão sobre leitura externa afeta o contrato entre instalação, configuração e execução. Aplicada a revisão de fronteiras e invariantes do kit com o vocabulário existente. A skill DDD específica não estava disponível nesta sessão.

| # | Item | Status | Nota |
|---|---|---|---|
| D1 | Linguagem | ✅ | Script declarado, gate, fase habilitada, entrada de leitura, proposta e evidência conservam os nomes do kit. |
| D2 | Identidade | ✅ | O script é identificado pela chave exata de `scripts`. A skill mantém a forma de invocação e a identidade do plugin. A aplicação identifica documento e commit. |
| D3 | Fronteiras | ✅ | O install gera a configuração inicial. O projeto pode revisá-la. O preflight verifica e o runner aplica as regras declaradas. |
| D4 | Invariantes | ✅ | Sem script real não há aprovação. Uma entrada inválida não concede acesso. Configuração existente é preservada. O SHA fica fora de `Status`. |
| D5 | Donos | ✅ | EXEC corrige o instalador e as fontes. DOCS registra evidências e propostas protegidas. A pessoa autorizada aplica estas últimas. |
| D6 | Compatibilidade | ✅ | Mesmas chaves, gramática, tokens e mecanismos de busca. A mudança de autorização inicial fica explicitada na ADR proposta. |

## Decisões do grill (não re-litigar)

1. Question 15c99b9f39e3499c9784ad1ebeb73126
   - question: Quando o package.json não declarar nenhum dos quatro scripts de gate (lint, typecheck, build e test), o que o install deve gravar em TEST\_CMD?&#10;&#10;A) \[recommended\] Gravar &quot;TODO&quot; e avisar que o projeto precisa configurar um comando real. O preflight já reconhece esse valor e recusa avançar sem medição.&#10;B) Gravar &quot;false&quot; e avisar que o gate falhará até o projeto configurar um comando real.&#10;C) Interromper o install antes de criar a configuração e pedir que o projeto declare um script de gate.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: A
   - answer: (recommended)

2. Question 438bbe6c9dbf4be2b1e09adff380441b
   - question: A ADR 0019 §2 deixa a autorização de leitura externa a cargo do projeto. Como o install deve semear o READ\_EXTRA na configuração nova?&#10;&#10;A) \[recommended\] Gravar ativas apenas as entradas válidas que o preflight indicaria para as fases habilitadas, mostrar o que foi autorizado e avisar sobre as pendências. Registrar em ADR a mudança na autorização inicial.&#10;B) Gravar as entradas como sugestões comentadas, para o responsável pelo projeto ativá-las. Preservar a ADR 0019 e manter os avisos do preflight até a ativação.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: A
   - answer: (recommended)

3. Question 788edfe63e9b4c8889cb359c02928fbc
   - question: A linha que aparece no PR vem de templates/pr-body.md, linha 57. O publisher manda usar esse modelo e também mostra um exemplo. Onde deve ficar a orientação sobre o ⛔ aplicado?&#10;&#10;A) \[recommended\] Atualizar a linha do modelo, o exemplo do publisher e o docs/pipeline.md. Assim, o próprio PR orienta a gravar apenas ✅ em Status e o hash do commit em Evidence no 45-docs.md.&#10;B) Atualizar apenas o publisher e o docs/pipeline.md. O publisher acrescentará a orientação ao montar o PR, e o modelo continuará como está.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: A
   - answer: (recommended)

## Pendências para o humano

Nenhuma escolha técnica em aberto no grill. As três escolhas foram delegadas por escrito ao worker e devem ficar visíveis no PR. O dono já autorizou a união com L7g, a descrição da consulta avulsa e a entrada da L7e no changelog.

O aceite da ADR e do plano segue o gate regular. Se houver proposta para `.claude/rules/anatomia-do-agente.md`, a pessoa autorizada aplica os trechos apresentados no PR e registra o SHA na evidência do checklist. A limpeza dos três itens resolvidos pertence ao pós-merge autorizado.
