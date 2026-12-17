---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 3
status: done
reviewed_head: 86fae482b158c48d688beeeb79866dd67cc985af
gate: 'TEST_CMD (bash tests/run-all.sh) registrado com rc 0 no head exato 86fae482b158c48d688beeeb79866dd67cc985af: 21 etapas, suite green, 1021 âncoras aplicáveis. REVIEW não aprova este head: cinco achados do CodeRabbit continuam abertos, sendo um confirmado com alcance mais restrito. Sem recibo de aprovação ou liberação de merge.'
data: 2026-11-30 22:21
---

# REVIEW independente r3 — L5c, PR #539

O delta de `5c3cf923d5271f91c485bd41a3501415aa381521` a `86fae482b158c48d688beeeb79866dd67cc985af` é só de prosa. As quatro correções da r1 continuam fechadas pela r2. Esta rodada confirma quatro apontamentos do CodeRabbit como descritos no essencial e um no sensor direto, sem a consequência de aprovar uma missão inteiramente em CRLF. O verde da suíte não cobre esses casos. Os encaminhamentos abaixo são propostas, não disposições finais.

**Escopo.** Branch `fix/l5c-o-runner-as-notas-e-o-turno`, base de publicação `main` conforme o readback privado. Base da revisão é o `reviewed_head` de `40-review-r2.md`, ancestral do head. Quatro commits, nove arquivos Markdown, +259/−6, 139 unidades de prosa (207 linhas), zero arquivos de código no delta. O agente independente conferiu as unidades da rodada de verificação e consultou os pontos de código ou evidência citados, além das fontes dos cinco apontamentos. Nenhum achado aberto foi herdado da r2. Sem varredura integral de código morto, pois o delta é de prosa. Checkout limpo na inspeção, sem mudar Git, PR, kit ou diário. Sem reproduções, nova suíte ou execução de `sdd health`.

## Nota da rodada

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O fluxo Claude depende de o planner conservar o marcador que distingue um plano novo de um legado. |
| Type Safety | B | O leitor de riscos confunde CRLF com marcador ausente e rejeita destinos que o runner aceita. |
| Error Handling | C | A versão ausente passa sem diagnóstico e a aprovação a partir da base não tem um caminho definido quando o planner altera o TODO. |
| Security | A | Regex e gitleaks não encontraram credenciais nas 259 linhas adicionadas. |
| Performance | A | O delta só altera prosa e não acrescenta trabalho ao runner. |
| Test Coverage | B | A suíte passou no head exato, mas os casos apontados não estão demonstrados e o fixture de projeção depende da configuração de assinatura do host. |
| Documentation | B | O KAIZEN atribui aos rascunhos novos em geral uma exigência que o relay Codex aplica de forma estrita. |
| **Overall** | **C** | A suíte verde não encerra os cinco apontamentos nem sustenta aprovar este head. |

## Secrets Detection

| Status | Escopo | Resultado |
|---|---|---|
| PASS | 9 arquivos, 259 linhas adicionadas | Regex e gitleaks, 0 achados e 0 erros |

## Inventário e avaliação

Inventário privado `review-dispatch-findings.jsonl`, revisão do CodeRabbit `6123292495` no head exato. As cinco threads estavam abertas e cada uma continha um comentário. A mensagem do Copilot `6123155667`, no head anterior, informa cota insuficiente. Ela não constitui achado técnico, pedido ativo de alteração, aprovação ou recibo.

| Nº | Severidade | Thread / comentário | Avaliação independente | Encaminhamento proposto |
|---|---|---|---|---|
| 1 | HIGH | `PRRT_kwDOT4v71c690KFH` / `PRRC_kwDOT4v71c8AAAABGvz3Ow` | Confirmado para a entrada Claude/regular de planos novos. | Manter aberto para decidir a fronteira observável entre novo e legado, depois cobrar a versão nessa fronteira. |
| 2 | HIGH | `PRRT_kwDOT4v71c690KFR` / `PRRC_kwDOT4v71c8AAAABGvz3Rg` | Confirmado no fluxo explícito da base, com branch ainda inexistente e TODO alterado pelo planner. A recusa do CLI por si só é correta. | Manter aberto para definir o encaminhamento dos achados próprios do plano sem afrouxar o I5. |
| 3 | MEDIUM | `PRRT_kwDOT4v71c690KFb` / `PRRC_kwDOT4v71c8AAAABGvz3Vw` | Confirmado no `--risks` direto. Um arquivo de missão inteiramente CRLF também é ilegível para outros campos da porta regular, portanto não há prova de aprovação por essa via. | Corrigir a interpretação na validação de riscos e manter explícito o contrato de fim de linha nas demais portas. |
| 4 | MEDIUM | `PRRT_kwDOT4v71c690KF4` / `PRRC_kwDOT4v71c8AAAABGvz3ew` | Confirmado. O validador impõe uma gramática mais estreita que a de missão. | Adotar a gramática ASCII da missão para o destino e fixá-la com controles. |
| 5 | MEDIUM | `PRRT_kwDOT4v71c690KF_` / `PRRC_kwDOT4v71c8AAAABGvz3hw` | Confirmado como dependência condicional do fixture. Não é falha observada no log publicado nem afeta a projeção real. | Desligar assinatura apenas no repositório temporário do fixture. |

### 1. A porta regular não distingue um plano novo sem marcador de um legado

- **Evidência.** `templates/missao.md:8` inclui o marcador e `agents/sdd-planner.md:248–256` instrui mantê-lo. `bin/sdd:1413–1429` retorna sucesso para essa validação assim que `frontmatter_has` informa ausência, antes de verificar `aprovacao:`. `cmd_approve` usa essa mesma decisão antes do prompt e revalida depois da troca (`bin/sdd:10404–10407,10520–10530`). Assim, a ausência não impede um plano novo de completar as demais condições do gate ou receber aprovação. `agents/sdd-reviewer.md:57–60` condiciona a releitura das mitigações ao marcador. Isso não é uma revogação do R2: `bin/sdd-plan-codex:234–265` já exige exatamente um `v1` e valida os vínculos antes de publicar o diretório local do novo rascunho.
- **Compatibilidade e direção.** A opção aprovada no grill 4 (`00-missao.md:92–94`) exige a prova para planos criados sob o novo template e preserva missões em voo. O controle de `tests/check-gates.sh:5192–5212` demonstra um legado sem marcador e valida depois que insere o marcador, mas não demonstra a rejeição de um **novo** sem ele. Definir com o dono uma fronteira observável de criação ou de proveniência que não dependa da chave opcional que se quer exigir. Reusar a validação existente, tornar obrigatório o `v1` nessa fronteira para a rota Claude e assegurar que aceite regular e aprovação humana usem o veredito. Não revogar aprovações legadas, não tornar a chave universalmente obrigatória, não deduzir a época só do ID ou se o diretório está rastreado. Provas futuras mínimas: novo sem versão/versão inválida recusado, novo válido aceito e controle legado ainda legível.
- **Documentação no delta — 6.5.2 MEDIUM, behavior.** `KAIZEN_LOG.md:23` afirma sem qualificação que rascunho novo exige uma única declaração. O relay a exige, mas `bin/sdd:1415` não garante isso para o fluxo Claude. Qualificar como regra da materialização Codex até que exista uma fronteira regular equivalente. `docs/plan-only.md:71–73` é uma instrução de autoria, não uma promessa de que a rota regular mede a presença.

### 2. A preparação do `approve` fica sem saída com TODO do próprio plano na base

- **Evidência.** `agents/sdd-planner.md:129–133` manda registrar achados fora de escopo no `TODO_FILE`. `commands/sdd-plan.md:316–328` manda limpar caminhos externos sob as regras do passo 4 antes da pergunta e parar se sobrarem. O passo 4 só admite o commit de TODO na branch da missão e manda não commitar em outro lugar (`commands/sdd-plan.md:346–356,379–387`). `approval_check_changes` só admite missão e ADR (`bin/sdd:10356–10378`), é chamado antes de mostrar a confirmação (`10431–10435,10495–10517`) e a troca/criação da branch só vem após `y` (`10520–10530`). O caso de branch nova com árvore sem o TODO sujo permanece alcançável. O problema é a combinação do procedimento de PLAN com uma alteração que ele próprio manda criar.
- **Compatibilidade e direção.** O grill 2 (`00-missao.md:84–86`) e o I5 do plano mandam listar e interromper diante de alterações externas, sem mudar o índice ou gravar aprovação. Manter as duas guardas e os limites do commit (missão e ADR). A menor direção que preserva o contrato é o planner registrar a proposta de entrada do backlog em um artefato dentro da missão quando ainda estiver na base, mostrar a proposta no aceite e só efetivá-la na branch de missão depois de `YES` e da troca, em commit separado e com a catraca se aplicável. Se o TODO já estiver alterado, não mover, apagar nem esconder alterações automaticamente: identificar os caminhos e deixar o responsável tratar separadamente o que já existe. Não mudar branch antes da pergunta, não fazer commit na base para liberar o prompt, não isentar TODO ou trabalho alheio da guarda. Prova futura: a rota `YES` chega à nova branch com os commits separados, `NO`/EOF não mudam árvore, índice, branch ou aprovação, e mudanças alheias continuam barradas. `docs/plan-only.md:75–79` descreve a guarda corretamente e ainda não oferece esse tratamento para a colisão na base.

### 3. `--risks` trata o frontmatter CRLF como se a chave não existisse

- **Evidência.** `tests/check-checkpoint.sh:1675–1686,3784–3785` compara a primeira linha bruta com `---` e sai com sucesso legado se não recolher a versão. `---` seguido de CR não casa. O valor da versão e as linhas da tabela já têm tratamento para CR (`1681,1695–1701`), mas esse tratamento não é alcançado quando o delimitador de abertura falha. A qualificação de impacto importa: o parser geral de `bin/sdd:398–415` também não reconhece o delimitador CRLF. Num arquivo inteiramente CRLF ele não lê nem `aprovacao:`, e `gate_PLAN` então para por esse campo (`1429–1441`). Não há base para dizer que um plano inteiramente CRLF atravessa a aprovação por essa razão.
- **Compatibilidade e direção.** Normalizar um CR terminal antes das comparações de delimitadores na entrada direta de `--risks` e garantir que a porta regular possa diagnosticar um marcador presente sem confundi-lo com legado. Não declarar suporte CRLF em toda a aprovação sem medir leitura e escrita de frontmatter, inclusive o readback. Testar formato versionado em CRLF com vínculo válido e inválido, e legado realmente sem a chave. O requisito de plano novo do nº 1 é separado e não se resolve apenas com normalização.

### 4. O destino adiado rejeita IDs de missão válidos com hífens consecutivos

- **Evidência.** `bin/sdd:339–344,378` usa oito dígitos, hífen e uma sequência não vazia de letras ASCII minúsculas, dígitos ou hífen (classes enumeradas). `commands/sdd-plan.md:176` documenta a mesma gramática. `tests/check-checkpoint.sh:1735–1751` exige grupos alfanuméricos separados por um hífen, então `20270101-followup--cleanup` é válido para o runner mas não para o destino. Depois de errar a classificação, a rotina tenta comparar a expressão toda com um ID de Check e recusa. O caso verde existente usa um hífen simples (`tests/check-gates.sh:5200–5209`).
- **Compatibilidade e direção.** Manter o prefixo do adiamento e alinhar o sufixo exatamente ao contrato ASCII já adotado pelo runner, inclusive a enumeração que evita ampliar a classe em locales. Não acrescentar consulta à existência de uma missão futura nem mexer na lista de Checks ou na isenção de legados. Prova futura: destino com hífens consecutivos aceito e destino vazio ou fora da gramática recusado.

### 5. O fixture de projeção não neutraliza `commit.gpgSign` global

- **Evidência.** `tests/check-todo.sh:1092–1118` inicializa um repositório temporário, define nome e e-mail fictícios, e cria quatro commits sem desativar assinatura. `tests/isolate-git.sh:22–28,47–57`, usado pelo sensor e pela suíte, remove o roteamento local do Git e preserva a configuração global. O manual local `git-commit(1)` documenta a identidade do committer como padrão da chave quando nenhuma é informada. Se a assinatura global estiver habilitada e a chave não estiver disponível para o commit do fixture, a preparação falha com rc 92, antes de `projected_probe` (`tests/check-todo.sh:1124–1131,2943–2952`). `bl_commit` e `rr_commit` no mesmo arquivo já usam `commit.gpgsign=false` (`2383–2385,2610–2611`). A configuração isolada dentro de `projected_merge` (`3248`) é posterior e não protege a montagem.
- **Compatibilidade e direção.** Definir `commit.gpgsign=false` localmente logo após `git init` no fixture temporário ou usar a opção equivalente em todos os seus quatro commits. Isso não toca a configuração do usuário, a projeção de publicação, o fluxo de aprovação ou a regra de legado. Preservar os probes e a falha ruidosa se a montagem falhar por outra causa. Uma prova futura em fixture descartável deve fixar que a assinatura global não interfere nos probes, sem depender de uma chave real.

## Evidência e verificação da prosa

| Unidades do delta | Fonte confrontada | Resultado |
|---|---|---|
| `CONTEXT.md:49`, `docs/pipeline.md:639–647` | ADR 0028, `agents/sdd-publisher.md:44–84`, `bin/sdd:2940–2968` e logs de envio | Prova vale para o par exato, distinta de `verified_head:`. Diagnóstico e estado bloqueado precedem o URL, e o novo par precisa de nova medição. |
| `docs/pipeline.md:213–215`, `docs/plan-only.md:71–73` | `bin/sdd:10356–10378,10431–10435,10520–10530`, template e materialização Codex | O texto novo descreve as duas guardas e instrui como escrever plano novo. O impasse do nº 2 segue aberto no procedimento, sem invalidar a descrição da guarda. |
| `TODO.md:193–197,279–284`, `KAIZEN_LOG.md:7–36` | `6ca59ad5`, espelhos do planner, `docs/pipeline.md:2026`, `tests/health-baseline.txt:26`, aceite, checkpoint, QA e REVIEW r2 | Espelho e reâncora conferidos, resolução/recorrência não alteram a contagem. O registro de rascunho novo precisa da qualificação no nº 1. |
| `40-review-r2.md`, `45-docs.md`, `checkpoint-notas.md:87` | Checkpoint, `aceite-do-plano.md:17–31`, `30-handoff-qa.md:29–43` e SHAs citados | Dez linhas `done` e seus dez commits são ancestrais de `5c3cf923` e `91e74918`; os artefatos preservam as medições históricas no SHA declarado. Não trato os tempos, o estado da árvore ou o smoke histórico como novas medições desta r3. |
| `50-pr.md` | `publish-first-push.log`, `publish-handoff-push.log`, `pr-first-readback.json` e `pr-published-final.json` | `f2940adc` é o head verificado antes do commit exclusivo de `50-pr.md`. Os dois logs exibem a prova dos pares enviados, cada um com base `8419a3ec`, 71 âncoras medidas e zero fora do alvo ou números abertos repetidos. O readback final fixa o head publicado em `86fae482`. |

**Suíte no head publicado.** `review-published-suite.rc` contém `0`, e `review-published-suite.log` termina em `suite green` com 21 cabeçalhos e 1.021 âncoras de mutantes aplicáveis. O log mostra os controles nominais de projeção, aprovações externas e vínculo de riscos nas linhas 49–50 e 718–719. `tests/check-gates.sh:5184–5239` e `tests/check-codex-planner.py:61–83` mostram o que esses controles cobrem. Três casos do bloco Python foram marcados como skipped. O log não comprova a execução do catálogo completo de mutação nem um carimbo desse catálogo. O log anterior `publish-gate.log` registrava a ausência desse carimbo, sem medição nova nesta rodada.

**Prontidão.** A nota e os encaminhamentos não são recibo. Pelo contrato de `docs/pipeline.md:2450–2467`, os fios abertos e as disposições ainda não registradas impedem tratar a revisão publicada como resolvida. Nenhum commit de evidência ou fingerprint de correção foi fabricado e nenhuma thread foi encerrada.

## Recommended Actions

- **Must Fix (CRITICAL)** — nenhum no escopo medido.
- **Should Fix (HIGH)** — definir separação verificável entre novo e legado no nº 1 e encaminhamento do TODO na aprovação explícita no nº 2, preservando as decisões do grill.
- **Consider Fixing (MEDIUM/LOW)** — qualificar o KAIZEN e tratar CRLF, gramática de destino e assinatura do fixture conforme nº 1, 3, 4 e 5.
- **Deferred (form)** — nenhum.
- **Outside scope (tracker)** — sem varredura de dívida antiga e sem novos apontamentos fora dos cinco e das unidades de prosa autorizadas.

_Cost footprint — codereview v2.30.1, um agente independente de verificação, sem delegação adicional ou sweep de código morto, 9 arquivos de prosa e 139 unidades, 2 handoffs integralmente lidos por serem novos no delta; installPath não consultado._
