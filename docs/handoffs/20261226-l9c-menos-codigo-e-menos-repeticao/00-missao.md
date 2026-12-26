---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
titulo: Menos código e menos repetição
data: 2026-12-26
versao:
branch: feat/l9c-menos-codigo-e-menos-repeticao
aprovacao: humano-2026-12-26
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0039-reuse-green-suite-sensor-output.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L9c
---

# Missão — Menos código e menos repetição

> Lote L9c da campanha `20261117-zerar-as-issues`. O dono definiu os três itens em 2026-12-25. As duas escolhas complementares foram respondidas por delegação escrita, sem leitura do dono no momento das perguntas. O aceite segue o gate regular.

## Problema (Gemba)

Na r9 da L9a, a suíte levou 480 s e os dez Checks do mesmo commit levaram mais 446 s, conforme `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r9.md:7`. O `red_beside` em `tests/check-checkpoint.sh:2294` já reparte a execução entre células, mas ainda lança os sensores que a suíte acabou de executar. A decisão 11 da L9a registra a retirada do leitor do log agregado após 11 consertos em 7 h. O novo protótipo aplica limpo na base desta missão.

O item de `TODO.md:75` identifica sete pontos em que a orientação sobre achados precisa ser alinhada. O executor já pede a solução mais simples em `agents/sdd-executor.md:115`, mas ainda manda registrar indiscriminadamente em `agents/sdd-executor.md:176`. O template já distingue o incômodo contornado da reincidência em `templates/todo.md:37`.

Em `tests/run-all.sh:152`, o prazo vencido leva diretamente à falha. Em uma chamada isolada do `run()` atual, com prazo de 1 s e um comando de 2 s, observei uma tentativa e `fails=1`. Com `SDD_MUTANT=1`, a mesma chamada retornou 124. A fila relata que um lint parado custou cerca de 50 min em 2026-12-25.

## Métrica

| Item | Antes | Aceite |
|---|---|---|
| I1 | 446 s por dez Checks na r9 da L9a. Nenhum `pool_kept` nos três arquivos do protótipo. | Mesmo veredito com e sem reúso. No controle elegível, zero novas execuções do sensor após a suíte. Em cada um dos quatro controles negativos, uma nova execução comprovada. A leva comparável com reúso leva menos tempo que a fria, com segundos e sensores evitados registrados. |
| I2 | Um dos quatro chapéus já cita YAGNI. A regra completa de entrada está pendente nos sete pontos identificados. | Quatro de quatro chapéus cobrem as decisões de simplicidade sem duplicar instruções. Sete de sete pontos aplicam a mesma admissão e indicam onde procurar a primeira ocorrência. Os dois itens do `TODO.md` levam `RESOLVED by`. |
| I3 | Uma tentativa em estouro, inclusive no controle isolado de 1 s. | Estouro seguido de sucesso dá duas tentativas, um aviso e suíte verde. Dois estouros dão duas tentativas e suíte vermelha. Falha comum e mutante fazem uma tentativa. O mutante que excede o prazo continua inconclusivo com rc 124. Nenhum outro passo se repete. |

A referência histórica de aproximadamente 450 s orienta a comparação. O ganho é medido em condições pareadas no mesmo equipamento, sem impor um prazo absoluto dependente da carga.

## Resultado esperado

Os Checks elegíveis usam a saída individual que a suíte verde produziu no mesmo checkout e commit limpos. Na dúvida, executam o sensor.
Os quatro chapéus procuram o que já existe, provam o risco mais cedo e param para redesenhar antes do terceiro remendo.
A entrada de achados segue uma regra curta e rastreável nos sete pontos.
Um estouro transitório custa uma tentativa adicional do passo afetado. A saída avisa o que ocorreu e o catálogo conserva o veredito inconclusivo.

## Fora de escopo

- O antigo I3 da L9a, recorte do log agregado, nova interpretação das células, refatoração de funções compartilhadas, expansão da gramática, novas opções de configuração ou dependências.
- Reúso entre commits, entre checkouts ou em árvore suja. Mudanças nos gates, no protocolo de evidência delta da REVIEW, no `review-ci`, no runner e no worker.
- Alterar os prazos, o número de vagas, o tratamento de interrupções, a política de sessões de conserto ou o catálogo completo de mutação. A rodada completa pertence ao fim da campanha.
- Espalhar KISS e YAGNI para outros chapéus, fazer uma limpeza geral do backlog ou resolver os demais itens do `TODO.md`. A remoção dos itens resolvidos continua sendo pós-merge.
- L9b e os demais lotes. A fila canônica permanece sob responsabilidade do orquestrador.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas (🚩 vazia ou itens deferidos com dono) | ✅ | Duas respostas A entregues pelo relay. Escopo e tratamento do passo repetido decididos. |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | K1 a K8 abaixo, com registro obrigatório pela DOCS. DDD justificado. |
| c | Plano passa no teste de autocontenção (sessão nova só com 00/01/checkpoint executa) | ✅ | Leitura independente pelo `sdd-plan-codex readback`, com recibo em `03-leitura-independente.md` ligado a esta versão. A aprovação recusa a versão sem recibo APTO. |
| d | Todo incremento do `checkpoint.md` tem Check executável (comando → esperado), vermelho no HEAD pelo `tests/check-checkpoint.sh --red` do kit | ✅ | `--check` rc 0, três linhas sob a regra de âncora. `--red` em 2026-12-26: I1, I2 e I3 imprimem `0 0` e esperam `0 1`, linha final `3 pending Check(s), every one red at HEAD`, 89 s. `--risks` rc 0. |
| e | `versao:` confirmada pelo humano (ou `JIRA_ENABLED=false`) | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | `adr:` é uma decisão — um caminho, ou o literal `none` (alocado por `sdd adr new`) | ✅ | `docs/adr/0039-reuse-green-suite-sensor-output.md`, alocada por `sdd adr new`. `sdd adr check --phase plan` rc 0. |

`aprovacao:` permanece vazio. O planejamento foi feito em ambiente de leitura. A aprovação é pelo fluxo regular.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | ✅ | Fila canônica, patch, histórico da L9a, código, contratos de escrita, TODO e controle isolado do prazo conferidos. |
| K2 | Problema declarado com métrica | ✅ | Segundos por leva, execuções por sensor, cobertura por chapéu e tentativas por passo. |
| K3 | Desperdícios identificados e cortados | ✅ | Repetição de sensores, remendos sucessivos, achados sem consumidor e sessão aberta por um estouro transitório. |
| K4 | Fatiamento incremental, cada fatia verificável | ✅ | Três incrementos, um por item da fila, com reversão e prova próprias. |
| K5 | Check por artefato (rótulo ≠ artefato) | ✅ | Contadores de execução, saídas, rc, conteúdo dos chapéus. Cada marca de aprovação depende das respectivas asserções. |
| K6 | Jidoka — o que para a linha está definido | ✅ | Divergência de veredito, ausência de prova, falha final ou terceiro conserto na mesma parte exigem parada e diagnóstico. |
| K7 | SDCA — a melhoria vira padrão (doc/rule/teste) | ✅ | Sondas nos sensores já integrantes de `TEST_CMD`, fontes dos chapéus, espelhos instalados e documentação operacional. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS deve registrar esta missão, medições e caminhos efetivamente entregues em `KAIZEN_LOG.md`. Entrada ainda a produzir, sem dispensa. |

## Checklist DDD (`ddd`) — condicional

`n/a — sem toque de domínio`. O lote altera a execução de instrumentos internos e instruções dos agentes. Não cria entidades, agregados, eventos de domínio ou contextos delimitados. O contrato técnico de validade da saída temporária é tratado pela ADR proposta.

## Decisões do grill (não re-litigar)

1. Question 6f3338fca0de4808a68c6c4eab7aa910
   - question: O item do TODO.md cita sete pontos de entrada de achados. Como fechar o item sem espalhar KISS e YAGNI além dos quatro chapéus pedidos?&#10;&#10;A) \[recommended\] Aplicar KISS e YAGNI só ao planner, executor, QA e revisor. Nos sete pontos, incluindo DOCS, kaizen e commands/sdd-plan.md, alinhar apenas a regra de entrada e indicar onde buscar a primeira ocorrência nas notas da campanha ou no handoff.&#10;B) Alterar só os quatro chapéus e manter o item do TODO.md aberto até alinhar os outros três pontos.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: A
   - answer: (recommended)

2. Question d7a4361f2095450b93f075e41e16c4d8
   - question: Quando um passo estoura o prazo e passa na segunda tentativa, o log do protótipo mistura a saída parcial com a válida. O que os Checks devem reaproveitar se a suíte terminar verde?&#10;&#10;A) \[recommended\] Reaproveitar a saída dos demais passos e executar de novo apenas o sensor que precisou de repetição, se algum Check o pedir. Isso evita usar a saída parcial sem mudar a captura dos logs.&#10;B) Separar as saídas das tentativas e reaproveitar também a do passo repetido, usando só a segunda. Isso exige mudar a captura dos logs.&#10;C) Descartar o reúso da suíte inteira sempre que houver repetição. Todos os sensores pedidos pelos Checks rodam de novo.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: A
   - answer: (recommended)

## Pendências para o humano

Nenhuma decisão funcional em aberto. O relay apresenta a decisão de confiança proposta e as duas escolhas delegadas no aceite regular. Se a medição pareada não demonstrar ganho ou se surgir um terceiro conserto na mesma parte, interromper e apresentar a evidência ao dono antes de redesenhar.
