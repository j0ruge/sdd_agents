---
missao: 20261220-l7d-execucao-coordenacao-retomada
titulo: O operador sabe quando retomar a missão e quando o checkout está livre
data: 2026-12-20
versao:
branch: codex/l7d-execucao-coordenacao-retomada
aprovacao: humano-2026-12-20
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7d
---

# Missão — Execução, coordenação e retomada

## Problema (Gemba)

Na base técnica `2703f7fac307f27d73427fafb745ccc69161e73b`, os nove títulos da L7d têm correspondência individual na fila canônica, no instantâneo do espelho e no `TODO.md`. O sensor de autonomia chega a exigir uma sessão para um handoff que o fixture já gravou como `blocked` antes do comando. O laço de PR imprime sucesso do gate e volta à derivação. O `census` percorre os streams do checkout corrente e chega ao relatório de boot mesmo quando falta o diretório da missão. O operador também recebe orientação incompleta sobre o teto, trabalho interrompido, origem da branch da TICKET e atraso do kit. As fontes, a distinção entre leitura de código e reprodução e os controles de cada caso estão no plano.

## Métrica

Nove achados com prova funcional ou documental específica no SHA técnico. Nos relances bloqueados, zero chamadas ao harness, `rc=3` e um evento `handoff-blocked` da fase correta por invocação. Nos dois caminhos de sucesso do PR, aviso antes da conferência final. No checkout sem logs da missão, caminho e orientação com `rc=0`. Entrada medida em 76 achados. A retirada exclusiva dos nove leva a 67 se a fila permanecer estável.

## Resultado esperado

O operador consegue decidir se precisa resolver um bloqueio, aguardar o processo ou retomar trabalho parcial. As mensagens identificam a origem dos dados de custo e dos logs. A aprovação informa onde a TICKET procurará o plano. O aviso de versão do kit distingue alterações executáveis das demais. Cada baixa remete à correção integrada e à prova no SHA correspondente.

## Fora de escopo

Outros lotes, armazenamento compartilhado ou migração dos streams, recuperação estimada de custos, novos campos obrigatórios de missão, alterações de lock, novo mecanismo de supervisão e mudança da política de orçamento. A campanha reservou as mutações para a rodada final. A limpeza do TODO e a baixa no espelho são atos posteriores ao PR técnico.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Decisões materiais respondidas | ✅ | Três respostas abaixo. A limpeza tem dono e condição de entrada. |
| b | Kaizen e DDD | ✅ | K1–K8 com instrumento e dono. DDD justificado abaixo. |
| c | Leitura independente | ✅ | O parecer APTO em `03-leitura-independente.md` identifica o ponto de partida, a mudança e o resultado esperado do Check de I1. |
| d | Checks vermelhos e riscos válidos | ✅ | No HEAD `2703f7fa`, `--check`, `--risks` e `--red` retornaram 0. As sete células imprimiram saídas binárias diferentes da expectativa, com os controles e testemunhas de cada fixture executados. |
| e | Versão | ✅ | `JIRA_ENABLED=false` neste kit. Os fixtures com JIRA ligado têm versão própria. |
| f | Decisão arquitetural | ✅ | `adr: none`. Permanecem as fontes de estado, a coordenação por checkout, o journal, a derivação de fase e os formatos persistidos. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Nove títulos únicos comparados com o TODO e o espelho local. Caminhos e sensores inspecionados. |
| K2 | Métrica | ✅ | Contar invocações, eventos e avisos, conferir fase, ordem, rc e conteúdo. |
| K3 | Desperdício | ✅ | Evitar a sessão sobre bloqueio conhecido e reutilizar os leitores, os gates e os fixtures existentes. |
| K4 | Incrementos | ✅ | Sete commits técnicos verificáveis para nove achados. |
| K5 | Artefato | ✅ | A sonda do plano mede o produto da base antes de existir um novo teste na suíte. |
| K6 | Jidoka | ✅ | Fixture sem testemunha, vermelho por erro de ambiente, dado perdido ou regressão de controle interrompe a execução. |
| K7 | SDCA | ✅ | EXEC incorpora os cenários aos sensores existentes e corrige as instruções operacionais correspondentes. |
| K8 | Registro | ✅ | DOCS registra em `KAIZEN_LOG.md` o antes/depois medido, SHA e sensor durável desta missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. Os incrementos aplicam os significados existentes de fase, bloqueio, custo registrado e dono do checkout. Nenhum deles introduz entidade, evento de domínio ou formato de persistência.

## Decisões do grill (não re-litigar)

1. Question c0b4cc06a112409b86863f4158ba3749
   - question: Quando \`sdd census\` for chamado fora do checkout que executou a missão, qual resultado deve satisfazer a #508?&#10;&#10;A) \[recommended\] Manter os logs por checkout. Se a pasta da missão estiver ausente, o \`census\` informa o caminho consultado, orienta a repetir o comando no checkout da execução e preserva o código de saída atual (\`0\`). É o menor recorte previsto no \`TODO.md\` e mantém a leitura dos dados existentes.&#10;B) Tornar os logs de novas sessões acessíveis a partir de qualquer checkout ligado, inclusive depois de remover o worktree da execução. Isso exige definir o armazenamento comum e preservar a leitura dos logs legados ainda presentes em cada checkout.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: Manter os logs por checkout. Se a pasta da missão estiver ausente, o \`census\` informa o caminho consultado, orienta a repetir o comando no checkout da execução e preserva o código de saída atual (\`0\`). É o menor recorte previsto no \`TODO.md\` e mantém a leitura dos dados existentes.
   - answer: (recommended)

2. Question 659eb5368bbb455da079898dadb08302
   - question: Na #472, quando o gate da fase atual encontra um handoff que já declara \`status: blocked\`, o comando explícito \`sdd retry\` deve respeitar a mesma parada que \`sdd run\`?&#10;&#10;A) \[recommended\] Sim. Ambos retornam \`3\`, identificam a fase e registram \`handoff-blocked\` antes de abrir qualquer sessão. O operador resolve a pendência indicada no handoff, atualiza o status e retoma. Isso vale também para \`50-pr.md\` e para a rodada mais recente de REVIEW.&#10;B) Apenas \`sdd run\` para antes da sessão. O operador pode usar \`sdd retry\` para abrir deliberadamente uma sessão mesmo com o handoff ainda bloqueado. A ajuda e o guia de retomada explicam essa exceção.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: Sim. Ambos retornam \`3\`, identificam a fase e registram \`handoff-blocked\` antes de abrir qualquer sessão. O operador resolve a pendência indicada no handoff, atualiza o status e retoma. Isso vale também para \`50-pr.md\` e para a rodada mais recente de REVIEW.
   - answer: (recommended)

3. Question 91b1ef0183d74c299792c3b4ef9408ba
   - question: Na #483, o que \`sdd run\` deve fazer quando o gate de PR passa, seja na primeira tentativa ou no retry interno?&#10;&#10;A) \[recommended\] Manter a conferência final dos gates. Assim que o gate de PR passar, avisar no terminal que a execução continua e que o operador deve aguardar o código de saída antes de editar ou remover o worktree. Registrar a mesma orientação em \`docs/failure-modes.md\`. Isso preserva a detecção de um artefato que mudou durante a publicação.&#10;B) Encerrar a execução com \`0\` assim que o gate de PR passar. O operador pode usar o worktree quando o comando retornar. Se algum artefato anterior tiver mudado durante a publicação, sua conferência fica para uma nova execução.&#10;&#10;Pode responder pela letra, pelo texto da opção ou em texto livre.
   - response: Manter a conferência final dos gates. Assim que o gate de PR passar, avisar no terminal que a execução continua e que o operador deve aguardar o código de saída antes de editar ou remover o worktree. Registrar a mesma orientação em \`docs/failure-modes.md\`. Isso preserva a detecção de um artefato que mudou durante a publicação.
   - answer: (recommended)

## Pendências para o humano

O relay materializa os arquivos, confere critérios c/d e encaminha o aceite regular com `aprovacao:` em branco. O operador autorizado pela delegação vigente conduz o pós-merge. Primeiro comprova o merge técnico na `origin/main` e o resultado de cada Check. Depois prepara e confere a limpeza exclusiva dos nove registros. Por último reconcilia o espelho por número, título e evidência, conforme o roteiro de `01-plano.md`. Nenhum desses atos administrativos bloqueia o checkpoint técnico.
