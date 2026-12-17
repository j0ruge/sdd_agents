---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 5
status: done
reviewed_head: ee8dd740c45fbbd749912138cf77ee3fd7d5224b
data: 2026-12-01 10:28
gate: 'No head exato ee8dd740c45fbbd749912138cf77ee3fd7d5224b, TEST_CMD (tests/run-all.sh) encerrou com rc 0 e suite green, e bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md confirmou os 10 Checks done. Checkout limpo e HEAD confirmado.'
---

# REVIEW independente r5 — L5c, PR #539

As duas ressalvas da r4 estão fechadas. O próximo `sdd approve` valida a declaração `risk_links: v1` e seus vínculos antes da pergunta e após a troca de branch. A leitura de missões já aprovadas sem marcador permanece legada. A tolerância do runner a pipe escapado não muda o contrato dos Checks do kit.

**Escopo.** Delta de `cb1bcd4684d9c1a7cb2a6129f0f460f56a690ae0` a `ee8dd740c45fbbd749912138cf77ee3fd7d5224b` em `fix/l5c-o-runner-as-notas-e-o-turno`, dois commits, sete arquivos (+119/−19). Foram inspecionados `bin/sdd`, `tests/check-checkpoint.sh`, `tests/check-gates.sh`, `commands/sdd-plan.md`, `docs/pipeline.md`, `docs/plan-only.md` e o registro histórico `40-review-r4.md`, com as dependências dos achados e o inventário despachado. A revisão independente cobriu o delta inteiro, sem delegação adicional. O delimitador de prosa identificou quatro arquivos e 53 unidades. O registro r4 continua associado apenas ao SHA que mediu.

## Nota da rodada

`r5-content.head`, as leituras remotas e `r5-verified-scope.txt` vinculam o despacho ao head exato. `r5-content-suite.rc` é 0 e `r5-content-suite.log:2965–2967` confirma 1.021 âncoras aplicáveis e `suite green` para `tests/run-all.sh`. `r5-checks.log` confirma `10 done Check(s), every one green` para o comando `bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md`. O preflight no commit de correção `da6e7c374de82d1312e00dc6e4c500355d93b6c0` registrou `TEST_CMD ran green (tests/run-all.sh)`, árvore limpa e rc 0 em `strict-preflight.{log,rc}`. Sintaxe Bash e `git diff --check` verdes no checkout em revisão. Não se mediu o placar integral do catálogo nem seu carimbo.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | As duas portas de aceite usam o resultado estrito do mesmo sensor e preservam a leitura legada. |
| Type Safety | A | O modo obrigatório aceita apenas uma declaração v1 e não confunde ausência com validação positiva. |
| Error Handling | A | A recusa indica o marcador faltante ou o vínculo inválido e impede a gravação da aprovação. |
| Security | A | Regex e gitleaks não encontraram credenciais no delta, e o aceite continua exigindo confirmação humana sem executar os Checks. |
| Performance | A | O modo estrito valida arquivos locais e substitui a consulta de presença por uma leitura no mesmo sensor. |
| Test Coverage | A | A suíte cobre ausência estrita, legado e CRLF, e o contrato isolado comprova a recusa após a troca de branch. |
| Documentation | A | As instruções distinguem a branch declarada do caso em que TICKET ainda precisa nomeá-la e dizem onde guardar a proposta de TODO. |
| **Overall** | **A** | Os dois achados da r4 foram fechados no escopo aprovado, sem regressão no legado ou novo achado acionável. |

## Achados e verificação das rodadas anteriores

Sem novo achado acionável no escopo. Nenhum incremento de reparo.

| Achado | Veredito e evidência |
|---|---|
| R4 #1, leitura estrita única | Fechado em `da6e7c37`. Em `bin/sdd:1413–1424`, o modo obrigatório pula a sondagem legada e exige `--risks-required`. O mesmo leitor que remove CR e reconhece o marcador exige exatamente `v1` e então valida os vínculos (`tests/check-checkpoint.sh:1675–1758,3789–3791`). A ausência é sucesso apenas no modo legado. As portas em `bin/sdd:10435,10533` continuam antes do prompt e depois do checkout, antes da escrita. |
| R4 #2, TODO se TICKET ainda vai nomear a branch | Fechado em `da6e7c37`. `commands/sdd-plan.md:321–326`, `docs/pipeline.md:215–220` e `docs/plan-only.md:79–84` mantêm a proposta no plano nesse caso e só permitem materializá-la na branch da missão. O fluxo permanece sem troca quando não há nome real (`bin/sdd:7434–7451`), medido por `tests/check-gates.sh:5673–5720` e `r5-content-suite.log:730`. |
| R3 #1, fronteira e legado | Fechado pela fronteira autorizada, sem heurística de autoria ou de data. A leitura legada em `gate_PLAN` não é convertida em aceite estrito global. O retorno idempotente fica antes do modo obrigatório (`bin/sdd:10424–10435`). `tests/check-gates.sh:5203–5223` prova leitura legada, recusa estrita antes do prompt e aprovação inalterada. |
| R3 #2, TODO na base | Guardas de alterações externas intactas antes do prompt e depois do checkout (`bin/sdd:10438,10535`). As propostas da branch real declarada, mas ainda inexistente, ficam no plano e vão ao TODO em commit separado na branch, só depois de YES. NO/EOF não altera o TODO da base. |
| R3 #3, CRLF no sensor direto | `tests/check-gates.sh:5249–5257` aceita a declaração em CRLF no modo estrito e exige o diagnóstico de plano ausente na leitura direta. Não afirma suporte CRLF geral ao CLI de aprovação. |
| R3 #4, destino adiado | `tests/check-checkpoint.sh:1742–1744` mantém a gramática do runner. `tests/check-gates.sh:5225–5233` exercita sufixos válidos com hífens consecutivos, além de recusar um destino incompleto. |
| R3 #5, assinatura do fixture | `tests/check-todo.sh:1092–1119,2944–2953` desliga assinatura somente no repo descartável antes dos quatro commits. O selftest com a assinatura global incompatível alcança 12 probes em `r5-content-suite.log:49`. |

`strict-contract-red.rc` e `strict-contract-red.log` registram rc 96 e opção ainda não implementada. `strict-contract-green.log` registra a recusa esperada pela ausência no sensor novo, com rc 1 também exigido no teste versionado. A suíte cobre o aceite válido em `r5-content-suite.log:719–724`. O contrato isolado já registrado em `branch-contract.sh:20–33`, `branch-contract.rc` e `branch-contract.log` mede algo diferente. Depois de YES, a branch de destino conserva o mesmo plano, mas seu Check foi renomeado. O teste exige a recusa de vínculo, a permanência no commit de destino, árvore limpa e `aprovacao:` em branco. O rc 0 é do teste e o rc 1 é do CLI. A prova específica pós-troca é externa à suíte versionada.

## O que foi refutado

**Pipe escapado num Check ligado.** A diferença de leitura é real e intencional. `bin/sdd:624–654` recompõe células por paridade de barras para manter as colunas legíveis, inclusive por compatibilidade com repos-alvo. O teste do runner em `tests/check-gates.sh:767–772` confirma isso e não comprova aprovação ou execução do comando da célula. Para os checkpoints do próprio kit, `templates/checkpoint.md:13–19` proíbe pipe cru e escapado e indica herestring. `tests/check-checkpoint.sh:24–37,1256–1262,1335–1350` explicita a assimetria na Rule 1, e o selftest de `3434–3438` reprova a forma escapada. O compromisso é anterior ao PR, em `5434a65d183faa927fc7fd965867fad19aba9949`.

O validador de riscos exige a célula no formato estrito (`tests/check-checkpoint.sh:1740–1756`). Um Check com pipe escapado que o runner apenas consegue ler não é um Check admissível para novo aceite no kit. A rejeição do vínculo já existia para missões com marcador e o delta não muda a gramática nem estende o modo obrigatório à leitura legada. O diagnóstico de `--risks-required` cita o ID e o vínculo, não o pipe. O diagnóstico de `--check` nomeia o pipe e sugere herestring. Não há efeito acionável para um plano válido no escopo aprovado. Alinhar os parsers ou ampliar o diagnóstico em alvos com outra convenção seria um contrato à parte.

## Disposições do inventário

O inventário `findings-r5-dispatch.jsonl` contém três corpos classificados como finding e seis threads. As disposições abaixo usam os fingerprints de r5. São registros locais de revisão, sem alteração no GitHub.

review-disposition review 6123155667 fa1520894e3985c9d226c33574068058f7655726 f2940adcb38ddada886a261a9aa9b2b43642ad2e Aviso de cota no inventário, no commit associado pelo próprio inventário. Não é revisão técnica, pedido ativo, aprovação ou recibo.
review-disposition review 6123292495 4c4ff3bc2d5e53d513b0ae2ea853c1830b2cee38 da6e7c374de82d1312e00dc6e4c500355d93b6c0 Cinco apontamentos. (1) Fronteira autorizada de novo aceite nas duas portas de bin/sdd e releitura estrita no sensor, com legado preservado e provas strict-contract e branch-contract. (2) TODO permanece no plano até a branch da missão, sem esconder mudanças da base, e o cenário TICKET fica explícito em commands/sdd-plan.md:321–326. (3) CRLF verificado no sensor direto em tests/check-gates.sh:5249–5257. (4) Destino adiado com hífens consecutivos verificado em tests/check-gates.sh:5225–5233. (5) Assinatura local desativada no fixture, com controle em tests/check-todo.sh:1092–1119,2944–2953. Os três últimos reparos vieram de e194d452.
review-disposition review 6130943572 d7896b4718e71a1e371bea30249504a2bca430f1 da6e7c374de82d1312e00dc6e4c500355d93b6c0 O único apontamento repete CPH8. A assimetria é intencional desde 5434a65d. templates/checkpoint.md:13–19 e Rule 1 proíbem pipe cru ou escapado nas células do kit. bin/sdd:624–654 preserva a leitura tolerante, e tests/check-checkpoint.sh:1740–1756 conserva a recusa no vínculo. Nenhuma regressão para Check válido na fronteira aprovada.
review-disposition thread PRRT_kwDOT4v71c690KFH b403039112cf915238a2dd908bd5917c8681890e da6e7c374de82d1312e00dc6e4c500355d93b6c0 O novo aceite exige validação estrita antes do prompt e depois do checkout, antes de gravar. tests/check-gates.sh:5203–5223 distingue ausência legada de recusa estrita. branch-contract.log comprova recusa específica após troca e aprovação inalterada. Não se impôs classificação de proveniência a gate_PLAN.
review-disposition thread PRRT_kwDOT4v71c690KFR b7de12435fbff2b88d9cec852d88badcdf0cd6af da6e7c374de82d1312e00dc6e4c500355d93b6c0 commands/sdd-plan.md:321–326 conserva a proposta no plano e não altera o TODO da base. Materialização só na branch da missão, depois de YES, ou depois que TICKET a nomear. As duas guardas de alterações externas permanecem em bin/sdd:10438,10535.
review-disposition thread PRRT_kwDOT4v71c690KFb c500f17119abb6cca6040eb72e22a0d019961233 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce O leitor direto normaliza CR antes dos delimitadores. tests/check-gates.sh:5249–5257 no head atual mede o sucesso estrito e a recusa diagnóstica sem 01-plano.md, conforme correção e par histórico fix-r3-crlf.
review-disposition thread PRRT_kwDOT4v71c690KF4 b09632d6771a23b4a6d9bf6bedcae0da1765337e e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce A restrição de destino adiado coincide com a gramática do runner. tests/check-gates.sh:5225–5233 no head atual aceita hífens consecutivos e recusa destino incompleto. A evidência histórica está no par fix-r3-deferred.
review-disposition thread PRRT_kwDOT4v71c690KF_ 0fce7e4e1a9f5bb083eef469eef09aa78a814760 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce Fingerprint atualizado após registro de resolução. tests/check-todo.sh:1092–1119,2944–2953 desliga a assinatura só no repo do fixture antes dos quatro commits. O controle de assinatura global incompatível alcança 12 probes em r5-content-suite.log:49.
review-disposition thread PRRT_kwDOT4v71c6-CPH8 11f3405ce2193970dd0ca830ce187918689a17bf da6e7c374de82d1312e00dc6e4c500355d93b6c0 Recusa intencional no contrato do kit, não correção pendente. templates/checkpoint.md:13–19, tests/check-checkpoint.sh:24–37,1335–1350,3434–3438 e bin/sdd:624–654 distinguem proibição de autoria e tolerância de leitura. O diagnóstico específico já está em --check. Nenhum Check válido no kit ficou inacessível nesta fronteira.

## Secrets Detection

| Status | Escopo | Resultado |
|---|---|---|
| PASS | Sete arquivos, 119 linhas adicionadas | Regex e gitleaks, sem achados ou erros. |

## Ações recomendadas

- **Must Fix (CRITICAL)** — nenhuma.
- **Should Fix (HIGH)** — nenhuma.
- **Consider Fixing (MEDIUM/LOW)** — nenhuma no delta e na fronteira aprovada.
- **Deferred (form)** — nenhum.
- **Outside scope (tracker)** — sem pedido de mudar a gramática de Check ou o contrato do legado.

_Versão do codereview 2.30.1. Revisão defensiva restrita ao delta e às dependências dos achados. Não houve reprodução de vulnerabilidade, execução do runner ou de `sdd health`, nem publicação ou resolução no GitHub._
