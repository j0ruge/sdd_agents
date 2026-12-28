---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
titulo: O merge delegado exige resposta do autor e o worker indica o próximo ato correto
data: 2026-12-27
versao:
branch: feat/20261227-l7e-threads-respondidos-e-textos-do-worker
aprovacao: humano-2026-12-27
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7e
---

# Missão — Threads respondidos e orientações do worker

## Problema (Gemba)

O `pr-ready` aceita uma conversa encerrada por outra conta sem participação do autor do PR. O registro do PR #458 em `TODO.md:56` relata 12 threads nessa situação. Na árvore desta missão, reproduzi a falha com a fixture do kit. Um achado único de bot, resolvido pelo próprio bot, passou em `review_findings_ready` com rc 0. `review_thread_stage` devolveu `resolved` antes de verificar a resposta.

O procedimento também deixa quatro decisões operacionais mal comunicadas. O LOW de comportamento pode voltar pelo Codex depois de adiado, o conflito repetitivo da linha F6 chega ao dono, uma escrita no diário pode interromper a fase na árvore da missão e o runner promete que só falta o merge quando a REVIEW ainda pode ter B. O último caso voltou no `expiry_guardian` em 21/12, segundo o registro do commit local `7f39963e`.

## Métrica

- Zero `ready` para thread resolvido por terceiro sem comentário posterior do autor do PR. A recusa identifica o thread.
- No caso autorizado, uma resposta verificável no thread de bot já encerrado, nenhuma reabertura, nenhuma segunda resolução e nenhuma resposta duplicada na retomada.
- Os controles de resolução pelo próprio autor, provas anteriores, comentários posteriores e paginação continuam verdes.
- As quatro orientações estão nos atos correspondentes. Com uma REVIEW em B aceita pelo runner, tanto `run` quanto `status` indicam `review` e nenhum promete merge imediato.
- Os cinco títulos do L7e têm conserto comprovado e marcador de resolução rastreável. Os dois Checks passam após os respectivos incrementos.

## Resultado esperado

A conta que resolveu um thread e a participação do autor do PR passam a integrar a prova de prontidão. O worker consegue completar a resposta de um bot já encerrado nas condições autorizadas, preservando todas as provas existentes.

A sessão trata os LOW de comportamento na leva correta, reconhece a exceção restrita de F6 e preserva a árvore do run ao registrar o diário. O fim do pipeline indica como chegar ao merge delegado.

## Fora de escopo

- Os cinco itens retirados da fila em relação ao rascunho de 22/12. Não alterar `Ahead`, stdin de `delegate`, argumentos do comando, `ListAgents` ou corpo do PR.
- Novos verbos, chaves, níveis de delegação, formatos de disposição, classificação automática de adiamentos, nova frase de resposta para achados recusados e revisão geral dos diagnósticos.
- Mudanças em `gate_REVIEW`, no piso de prosa, nos critérios de nota A do worker, no fluxo de publicação ou na autorização de merge. Não acrescentar aviso em `allows run`.
- Resolver conflitos fora das exceções expressas, responder automaticamente a pessoas ou adotar resolução automática de casos ambíguos.
- Limpeza pós-merge, alteração da catraca, publicação externa e catálogo completo de mutação. A campanha cuida dessas etapas no momento previsto.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Escopo e decisões recebidos no tópico. A única questão adicional foi respondida pela opção recomendada. |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | K1–K8 abaixo. Não há novo modelo de domínio. |
| c | Plano passa no teste de autocontenção | ✅ | Leitura independente pelo `sdd-plan-codex readback`, com recibo em `03-leitura-independente.md` ligado a esta versão. A aprovação recusa a versão sem recibo APTO. |
| d | Todo incremento tem Check executável, vermelho no HEAD, com vínculos de risco válidos | ✅ | Medido pelo relay sobre `5dc7bdfe`: `--check` rc 0, `--red` com 2 linhas vermelhas e rc 0, `--risks` rc 0. |
| e | `versao:` confirmada pelo humano ou `JIRA_ENABLED=false` | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | `adr:` é uma decisão | ✅ | `none`. I1 corrige a prova de tratamento prevista pelas ADRs 0022 §5 e 0027. A exceção operacional de F6 foi autorizada expressamente pelo dono neste lote. |

O aceite é do worker, sob a delegação `full` assinada pelo dono, com os recibos exigidos.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | ✅ | Fila canônica, cinco títulos locais, ADRs, código, fixtures, procedimento e commit histórico conferidos. Reprodução local do falso verde em memória. |
| K2 | Problema declarado com métrica | ✅ | Recusa por ID, contagem das escritas remotas simuladas, preservação das provas e saídas de `run` e `status`. |
| K3 | Desperdícios identificados e cortados | ✅ | Reutilizar a leitura paginada, a disposição e a resposta existentes. Sem novo protocolo ou incremento por frase. |
| K4 | Fatiamento incremental, cada fatia verificável | ✅ | I1 trata a lógica e I2 reúne procedimento e mensagens. Cada um termina em commit verificável. |
| K5 | Check por artefato | ✅ | Asserções dos sensores existentes sobre o comportamento, as escritas simuladas, as seções do comando e as duas saídas reais do runner em fixture. |
| K6 | Jidoka — o que para a linha está definido | ✅ | Prova ausente ou incoerente impede a prontidão. Escrita sem autorização, regressão de prova ou união ambígua interrompe o ato. |
| K7 | SDCA — a melhoria vira padrão | ✅ | Testes permanentes do kit, procedimento e documentação de prontidão atualizados no mesmo lote. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registra a missão, o antes/depois medido e os sensores em `KAIZEN_LOG.md`. Entrada obrigatória, ainda a produzir na execução. |

## Checklist DDD (`ddd`) — condicional

`n/a — sem toque de domínio`. O lote corrige uma condição de prova nos verbos existentes e orientações da sessão. Permanece o vocabulário atual de PR, thread, achado, disposição, rodada e ato, sem nova entidade, agregado ou contrato entre módulos.

## Decisões do grill (não re-litigar)

1. Question 5996754974ea4f798fcb54291a3005e2
   - question: O \`review\_disposition\_commit\` confirma o fingerprint, o SHA ancestral e a justificativa, mas não distingue conserto de adiamento. Como garantir que o worker só responda “Fixed in” quando houve conserto, sem trazer os outros achados do TODO para o L7e?&#10;&#10;A) \[recommended\] Manter o formato atual da disposição e exigir no ato \`review\` que o worker confirme o conserto antes de usar \`--resolve\`. Reaproveitar a validação existente.&#10;B) Exigir uma marca explícita de conserto na disposição para autorizar a resposta automática em threads já encerrados, com validação no código.&#10;&#10;Responda pela letra, pelo texto da opção ou em texto livre.
   - response: A) Manter o formato atual da disposição e exigir no ato \`review\` que o worker confirme o conserto antes de usar \`--resolve\`. Reaproveitar a validação existente.
   - answer: (recommended)

## Pendências para o humano

Nenhuma decisão técnica pendente. A aprovação segue o gate regular da campanha. A revisão do PR deve tornar visível a escolha delegada. O registro das resoluções permanece no TODO até a limpeza autorizada depois do merge.
