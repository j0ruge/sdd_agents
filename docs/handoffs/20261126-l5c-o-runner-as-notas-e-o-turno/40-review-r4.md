---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 4
status: done
reviewed_head: cb1bcd4684d9c1a7cb2a6129f0f460f56a690ae0
data: 2026-12-01 09:16
gate: 'No head exato cb1bcd4684d9c1a7cb2a6129f0f460f56a690ae0, bin/sdd preflight executou TEST_CMD (tests/run-all.sh) com rc 0 e árvore limpa. O despacho executou bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md e confirmou 10 de 10 Checks done. A nota desta revisão não passa o gate de REVIEW.'
---

# REVIEW independente r4 — L5c, PR #539

Quatro reparos da r3 confirmados no escopo original. O próximo `sdd approve` implementa a fronteira de aceite aprovada pelo dono e o legado continua legível, mas dois leitores do marcador podem divergir no modo obrigatório. Há também uma ressalva de prosa para o caso em que TICKET ainda vai nomear a branch. A r4 não fecha a aprovação técnica nem autoriza publicar, resolver a thread pendente ou fazer merge.

**Escopo.** Delta de `86fae482b158c48d688beeeb79866dd67cc985af` a `cb1bcd4684d9c1a7cb2a6129f0f460f56a690ae0`, branch `fix/l5c-o-runner-as-notas-e-o-turno`, quatro commits, 12 arquivos (+194/−27). `prose_units.py` identificou oito arquivos de prosa, 77 unidades, e quatro arquivos de código/sensores. O relatório r3 adicionado é histórico e fica como medido no seu SHA. A avaliação ficou nos caminhos tocados e nas dependências dos cinco achados da r3. O checkout estava limpo, com o HEAD idêntico ao despacho. Não houve reprodução de vulnerabilidade, modificação de checkout nem nova execução do runner ou de `sdd health`.

## Nota da rodada

**Gate medido no SHA acima.** O `review-dispatch.sh` vinculou o HEAD publicado ao checkout antes e depois de `bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md`. `review-checks.log` mostra rc 0 para I1–I8, R1 e R2 e o resumo `10 done Check(s), every one green`. `recovered.head`, `recovered-preflight.rc` e `recovered-preflight.log` vinculam o mesmo SHA ao rc 0 com `TEST_CMD ran green (tests/run-all.sh)` e árvore limpa. O log da suíte `.sdd/logs/_geral/preflight-test-20261201-083227-vtI508.log` confirma `suite green` na linha 2970 e 1.021 âncoras aplicáveis na linha 2968, sem comprovar execução completa ou carimbo do catálogo de mutação.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | A exigência de presença e a validação consultam leitores diferentes que podem discordar sobre o frontmatter. |
| Type Safety | B | O sucesso de `--risks` não distingue um `v1` validado da ausência de marcador permitida apenas no legado. |
| Error Handling | B | O aceite novo pode seguir sem diagnóstico quando a presença é reconhecida por um leitor e descartada pelo outro. |
| Security | A | Regex e gitleaks não encontraram credenciais no delta, e o achado de integridade não elimina a exigência de YES. |
| Performance | A | O aceite acrescenta uma releitura estrutural local e não executa os Checks de mitigação durante a validação. |
| Test Coverage | B | O verde cobre aceite legítimo, ausência em LF e legado, mas não a divergência entre leitores nem uma recusa específica de riscos após checkout. |
| Documentation | B | O roteiro do TODO descreve corretamente a branch declarada, mas generaliza a troca para o caso em que TICKET ainda vai nomeá-la. |
| **Overall** | **B** | Quatro reparos da r3 foram confirmados no escopo original, mas o modo obrigatório ainda pode aceitar a ausência de uma declaração válida. |

## Achados da rodada

| Nº | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O modo obrigatório confunde ausência no sensor com validação positiva se os dois leitores divergirem nos limites do frontmatter. | `bin/sdd:398–415,1413–1423,10435,10533` e `tests/check-checkpoint.sh:1677–1687` |
| 2 | MEDIUM, behavior | O procedimento de TODO descreve a troca no YES como geral, mas não encaminha a proposta quando a branch ainda vai ser nomeada pelo TICKET. | `agents/sdd-planner.md:134–136` e seu espelho, `docs/pipeline.md:216–218`, `docs/plan-only.md:80–83` |

**1. A aprovação exige o veredito estrito do mesmo leitor que interpreta a versão.** Frente a `e194d452`, `2cf968f9` acrescenta `plan_risk_links required` antes do prompt (`bin/sdd:10435,10500`) e depois de `ensure_mission_branch`, antes da gravação (`10532–10543`). O retorno idempotente de um plano já aprovado fica antes da exigência (`10424–10432`). O problema novo é a composição. `frontmatter_has` usa os limites do parser geral, que não normaliza CR, já o sensor de riscos normaliza CR e devolve sucesso quando não encontra marcador. Com fins de linha mistos, os dois leitores podem delimitar o frontmatter de formas diferentes. O sucesso legado do sensor pode então ser interpretado pela porta como validação estrita, embora o próprio sensor não tenha lido versão nem vínculos. Isso é uma conclusão de inspeção estática, sem execução de um cenário de bypass. Não é pedido de restaurar a heurística de proveniência rejeitada pelo dono.

**Direção.** Fazer presença e validade serem uma decisão única do sensor no modo obrigatório, acionado pelas duas portas atuais. Preservar a ausência admitida exclusivamente na leitura legada. O controle normal de contrato deve distinguir ausência, versão inválida e versão válida pelo mesmo leitor. A releitura depois da troca também precisa de uma asserção de riscos própria: o teste pós-checkout de `tests/check-gates.sh:5174–5184` mede a guarda de alterações externas, não a recusa de risco. O positivo de aceite passa pela releitura, mas não detecta sua remoção.

**2. Distinguir branch declarada de placeholder.** Para o caso apontado na r3, a branch tem nome real e ainda não existe. O novo roteiro conserva a proposta no plano, não altera `TODO_FILE` na base, não esconde alterações externas e só transporta itens em commit próprio após YES e entrada na branch (`commands/sdd-plan.md:316–334,385–393`). As guardas e os limites do commit permanecem. O novo texto de `docs/pipeline.md:216–218` e `docs/plan-only.md:80–83` também abrange o caso legítimo em que a branch ainda é placeholder. Nesse caso `mission_branch_declared` devolve vazio e `ensure_mission_branch` é no-op (`bin/sdd:7434–7451`). A suíte mostra o aceite com placeholder permanecendo e commitando na base (`tests/check-gates.sh:5667–5713`, log atual linha 731). Qualificar o roteiro de troca no YES para uma branch real declarada. Se TICKET for nomeá-la, explicitar que a proposta continua no plano até a branch existir e não entra no TODO da base. Não é necessário mudar o comportamento do CLI para isso.

## Prova dos reparos da r3

| R3 | Verificação no delta |
|---|---|
| 1. Fronteira explícita | O modo obrigatório está nos dois sítios esperados. `tests/check-gates.sh:5203–5217` preserva a leitura legada e testa recusa de marcador ausente antes da pergunta, com arquivo inalterado. O fixture ordinário usa o template real e o YES grava `humano-*`, sai de PLAN e muda para a branch declarada sem mover a base (`5063–5069,5107,5350–5398`, log atual 720–724). `cb1bcd46` elimina a herança involuntária da chave no fixture legado e o irmão sem veredito continua `auto` sem commit (`6786–6829`, log 769). O achado novo impede fechar esta thread. |
| 2. TODO na base | Os espelhos do planner e `commands/sdd-plan.md:321–325,385–393` instruem preservar propostas dentro da missão, inclusive no NO/EOF. O controle de `approval_check_changes` mede as duas portas e a recusa sem mutação de HEAD, índice, missão ou ADR (`10360–10382,10438,10535`, `tests/check-gates.sh:5127–5192`, log atual 719). Não houve teste automatizado do operador registrando o TODO, que é procedimento de prosa. |
| 3. CRLF no sensor direto | `tests/check-checkpoint.sh:1677–1686` normaliza CR antes dos delimitadores. `tests/check-gates.sh:5239–5251` executa o sensor direto em configuração válida e requer falha diagnóstica sem `01-plano.md`. Em `run.ZmpfkK`, `fix-r3-crlf-red.rc` registra 0 antes e `fix-r3-crlf-green.log` registra o diagnóstico esperado depois. Isso não declara suporte CRLF geral na aprovação. |
| 4. Destino adiado | A expressão em `tests/check-checkpoint.sh:1738` usa os mesmos conjuntos ASCII de `bin/sdd:344`. O teste de `check-gates.sh:5219–5227` aceita os hífens consecutivos (e o caso comum) e recusa destino incompleto. Em `run.ZmpfkK`, o par `fix-r3-deferred-red.{log,rc}` registra a recusa anterior com rc 1 e `fix-r3-deferred-green.log` é silencioso, como esperado para sucesso. |
| 5. Assinatura do fixture | `tests/check-todo.sh:1092–1119` desliga assinatura local antes dos quatro commits. O selftest arma assinatura na configuração global só do fixture, com programa de assinatura que falha (`2944–2953`), e chega aos 12 probes (log atual e `fix-r3-suite.log:49–50`). A configuração do usuário e a projeção real não são alteradas. |

`run.ZmpfkK/fix-r3-tested-tree` coincide com a árvore de `e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce`. A suíte histórica encerra verde com rc 0. Já a suíte do head despachado mediu os fixtures da nova fronteira. As sete reâncoras de `TODO.md` conferem nos destinos e o preflight mediu 71 itens. `KAIZEN_LOG.md:23` agora limita a obrigação de materialização ao relay Codex, cujo controle exige uma declaração `v1` (`bin/sdd-plan-codex:234–265`).

## Disposições do inventário

`findings-review.jsonl` contém dois corpos `finding: true` e cinco threads. As disposições abaixo registram o que está comprovado, sem executar qualquer ação no GitHub. Duas threads haviam sido resolvidas no inventário (`KFb`, `KF4`) e três ainda estavam abertas. A mensagem de cota é informativa e não é revisão, aprovação ou recibo.

review-disposition review 6123155667 fa1520894e3985c9d226c33574068058f7655726 f2940adcb38ddada886a261a9aa9b2b43642ad2e Aviso informativo de cota no inventário, no commit associado pelo inventário. Não houve revisão técnica, pedido ativo de alteração nem aprovação.
review-disposition thread PRRT_kwDOT4v71c690KFR b7de12435fbff2b88d9cec852d88badcdf0cd6af e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce O roteiro da branch real ainda inexistente guarda a proposta no plano e aplica o TODO só na branch após YES, conforme commands/sdd-plan.md:321–325. Os controles de recusa externa e troca de branch mantêm as duas guardas. A ressalva de prosa para placeholder é separada.
review-disposition thread PRRT_kwDOT4v71c690KFb c500f17119abb6cca6040eb72e22a0d019961233 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce Delimitadores CRLF reconhecidos no sensor direto, com controle de sucesso e diagnóstico de ausência do plano em tests/check-gates.sh:5239–5251 e logs fix-r3-crlf.
review-disposition thread PRRT_kwDOT4v71c690KF4 b09632d6771a23b4a6d9bf6bedcae0da1765337e e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce A gramática do destino adiado é a do runner. O controle de hífens consecutivos e destino incompleto está em tests/check-gates.sh:5219–5227 e o par histórico fix-r3-deferred registra a diferença.
review-disposition thread PRRT_kwDOT4v71c690KF_ f5be2fce9a66a7774b330cc7c846e094d60b419e e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce Assinatura local desligada antes dos quatro commits. O selftest fornece assinatura global incompatível e chega aos 12 probes, conforme tests/check-todo.sh:1092–1119,2944–2953 e fix-r3-suite.log:49–50.

**Sem disposição fechada.** A thread `PRRT_kwDOT4v71c690KFH` (`b403039112cf915238a2dd908bd5917c8681890e`) e o corpo agregado CodeRabbit `6123292495` (`4c4ff3bc2d5e53d513b0ae2ea853c1830b2cee38`) ficam pendentes pelo primeiro achado. O corpo não traz um sexto achado técnico, mas remete aos cinco acima. A cobertura nominal em `2cf968f9c83b9ab9ca0f7c9397a8d402f65e9b47` e `cb1bcd4684d9c1a7cb2a6129f0f460f56a690ae0` é evidência parcial, não commit para fechar esse apontamento. Uma linha mecânica de disposição faria o worker aceitar a evidência como encerramento, inclusive com texto de ressalva.

## Secrets Detection

| Status | Escopo | Resultado |
|---|---|---|
| PASS | 12 arquivos, 194 linhas adicionadas | Regex e gitleaks, sem achados ou erros |

## Ações recomendadas

- **Must Fix (CRITICAL)** — nenhum no escopo medido.
- **Should Fix (HIGH)** — usar o veredito estrito de um único leitor antes da pergunta e depois do checkout, preservar o legado e verificar as duas portas com controles de contrato.
- **Consider Fixing (MEDIUM/LOW)** — qualificar o encaminhamento do TODO para o placeholder de TICKET.
- **Deferred (form)** — nenhum.
- **Outside scope (tracker)** — nenhum item novo procurado fora do delta e das dependências da r3.

_Rodada independente com codereview v2.30.1, sem delegação adicional ou varredura integral, com quatro diffs de código/sensor, oito arquivos de prosa e os registros de prova do despacho._
