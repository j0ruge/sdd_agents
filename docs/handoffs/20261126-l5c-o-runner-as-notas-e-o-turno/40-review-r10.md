---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 10
status: done
reviewed_head: 778d82eace60d1d07584d365020883b665ca1123
base: e30bfd9e31b4bf9579bac338b4b71fd364a68134
data: 2026-12-02 19:15
gate: 'TEST_CMD rc 0 no head revisado, 1.028 âncoras, dez Checks verdes e projeção de 71 âncoras.'
---

# Revisão independente r10 do L5c no PR #539

**Veredito B.** Os casos da r9 agora passam, inclusive a cerca externa com falso fechamento e a evidência real após código indentado. Uma regressão no estado de parágrafo ainda pode fazer uma cerca válida dentro de uma lista ocultar o resto do documento. Confirmei a perda de um Check real e a recusa de uma declaração real de riscos em Markdown válido que a base aceitava.

O checkout estava limpo no head acima, com arquivos não rastreados incluídos na consulta. A base do delta é o `reviewed_head` da r9 e é ancestral do head. O instantâneo do PR registra `OPEN`, `MERGEABLE` e `CLEAN` para o head exato, com `main` em `ae3584c3d6ae2abe059181cc92d3f9784dec6874`. Foram revisados dois commits, quatro arquivos, 166 inserções e 15 remoções. `git diff --check` e `bash -n` dos dois scripts passaram. A verificação de prosa leu 52 unidades em dois arquivos, sem cortes. `l5c-r10.scope` · `l5c-r10-pr.json` · `l5c-r10-prose.json`

## Detecção de segredos

| Estado | Arquivos | Resultado |
|---|---:|---|
| PASS | 4 | Regex e gitleaks analisaram 166 linhas adicionadas, com zero achados e zero erros. `l5c-r10-secrets.json` |

## Achado

| ID | Severidade | Área | Efeito |
|---|---|---|---|
| 1 | MÉDIA | Correção do leitor Markdown | Após um título Setext sublinhado por `=`, uma lista válida iniciada por número maior que 1 pode perder sua margem. Uma cerca dentro da lista fica aberta no leitor e oculta os artefatos reais que vêm depois. [Estado de parágrafo](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L1324) · [Admissão da lista](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L1300) |

**1. Título Setext mantém ativo um parágrafo que o Markdown já encerrou.** Uma linha de sublinhado formada por `=` mantém `example_paragraph` verdadeiro. A próxima lista numerada, que começa em 2, entra na regra que só admite o marcador 1 quando ele interrompe um parágrafo. Assim, o leitor deixa a margem em zero. Uma cerca que abre com três espaços e fecha com quatro é válida dentro de uma lista com margem três. Sem essa margem, o fechamento é recusado e exemplos e conteúdo real posterior permanecem sob o mesmo estado de cerca. [Margem e fechamento](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L1275)

Comparei os programas AWK exatos da base e do head com MarkdownIt em modo CommonMark, usando documentos sintéticos em memória. O MarkdownIt identificou um título Setext, uma lista iniciada em 2, uma cerca fechada no nível 2 e a evidência subsequente no nível 0. No documento de checkpoint a base emitiu `I1` e o head emitiu zero linhas, situação que leva o replay a `--green measured nothing`. No plano a base retornou 0 para a declaração real subsequentemente lida e o head retornou 1 com `missing risk rows or explicit no-risks declaration`. O ensaio executou somente a leitura dos documentos. Reconheça o limite do título na transição que valida o início da lista e fixe o caso nas duas rotas. [Leitura de vínculos](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L1816) · [Leitura de replay](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L1864)

## Verificação do reparo e evidências

| Controle | Resultado no head |
|---|---|
| Cerca externa com delimitador literal indentado | Em leitura independente, emitiu somente `I1` real e omitiu `I9` do exemplo. A versão anterior emitia o exemplo e perdia o Check real. O fixture versionado exige a presença de `I1` e a ausência de `I9`. [Controle](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L3825) · `l5c-r9-checkpoint-red.log` · `l5c-r9-checkpoint-green.log` |
| Declaração só em cerca externa e evidência real após código indentado | O leitor exato rejeitou a declaração que existia só no exemplo, emitiu o Check real após um marcador literal de cerca e aceitou a declaração real após um marcador literal de comentário indentado. Os controles nominais passaram no head. [Controle de risco](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-gates.sh#L5277) · `l5c-r9-gates-red.log` · `l5c-r9-repair-suite.log` |
| Exemplos dentro de lista | A cerca e o comentário do caso da r8 continuaram excluídos, e a tabela real seguinte forneceu uma linha. A comparação independente confirmou o controle versionado. |
| Pisos dos sensores | O red instrumentado mediu 479 sondas de checkpoint, piso atual. O log da suíte registra 14 sondas da projeção e o piso correspondente permanece 14. [Checkpoint](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-checkpoint.sh#L2022) · [Projeção](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/tests/check-todo.sh#L2955) |
| Aceite estrito e legado | As duas chamadas estritas precedem a escrita, e o fixture de destino passou no head. O teste direcionado mostra controle verde e rc 1 no sensor quando remove somente a segunda chamada. O caso de leitura de plano já aprovado sem marcador continua passando. [Primeira porta](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/bin/sdd#L10435) · [Segunda porta](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/bin/sdd#L10533) · `l5c-r9-post-switch-mutant.log` |

O registro da suíte atribui rc 0 ao head exato, com 1.028 âncoras de mutação aplicáveis e sintaxe válida. O registro do mutante direcionado é a evidência de captura, distinta do censo de âncoras. Os dez Checks concluídos I1–I8, R1 e R2 passaram. A projeção com `./TODO.md` confirma 71 âncoras no alvo e zero números repetidos para a base do PR e o head. O inventário de despacho tem oito reviews, seis threads resolvidas, dois acompanhamentos e zero pedidos ativos. `l5c-r9-repair-suite.head` · `l5c-r9-repair-suite.rc` · `l5c-r9-repair-suite.log` · `l5c-r9-repair-checks.log` · `l5c-r9-repair-projection.log` · `l5c-r10-dispatch-inventory.jsonl`

## Documentação e referências

O verificador confirmou as 52 unidades, que abrangem duas âncoras atualizadas no TODO e o relatório histórico da r9. O vínculo de risco e o replay continuam seguindo a regra documentada de excluir exemplos. O achado desta rodada está no cálculo da margem e na consequente omissão da evidência real. A busca de referências encontrou consumidores para os novos auxiliares e nenhum símbolo introduzido ou deixado órfão pelo delta. [Contrato](https://github.com/j0ruge/sdd_agents/blob/778d82eace60d1d07584d365020883b665ca1123/docs/pipeline.md#L192)

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O novo estado de parágrafo erra a transição após título Setext e altera a margem atribuída à cerca. |
| Type Safety | A | Colunas medidas e margens são numéricas, e as linhas selecionadas preservam a representação anterior dos campos. |
| Error Handling | B | Um plano válido volta com diagnóstico de declaração ausente, e um Check real pode parecer inexistente. |
| Security | A | A varredura registrou zero achados, os exemplos da r9 foram excluídos e a regressão observada omite evidência. |
| Performance | A | A leitura trabalha linha a linha na passagem AWK existente, sem subprocessos novos por linha. |
| Test Coverage | B | Os controles da r9, os pisos e o mutante passaram. Falta a transição de título Setext para lista numerada com cerca. |
| Documentation | A | As 52 unidades editadas conferem, inclusive o relatório histórico e as referências do TODO. |
| **Overall** | **B** | O reparo cobre os casos da r9. A regressão reproduzível ainda impede validar evidências reais em um documento válido. |

## Ações recomendadas

- **Correções críticas** — nenhuma.
- **Correções de alta severidade** — nenhuma.
- **Correções de média ou baixa severidade** — fechar a transição de título para lista no leitor e testar a preservação da evidência real nas duas rotas.
- **Questões de forma adiadas** — nenhuma.
- **Fora do escopo** — classificação global da proveniência de PLAN-AUTO em `gate_PLAN`.

_Codereview 2.30.1, perfil Bash genérico. Um grupo de análise, uma varredura e um verificador gpt-6.1-terra em duas vagas reutilizadas. O verificador leu 52 unidades sem cortes. A prova independente usou AWK e MarkdownIt com documentos em memória, e a suíte e os Checks usam os resultados guardados no head exato._

## Disposições vigentes herdadas da r6

review-disposition review 6123155667 fa1520894e3985c9d226c33574068058f7655726 f2940adcb38ddada886a261a9aa9b2b43642ad2e Aviso de cota no inventário, no commit associado pelo próprio inventário. Não é revisão técnica, pedido ativo, aprovação ou recibo.
review-disposition review 6123292495 4c4ff3bc2d5e53d513b0ae2ea853c1830b2cee38 da6e7c374de82d1312e00dc6e4c500355d93b6c0 Cinco apontamentos. (1) Fronteira autorizada de novo aceite nas duas portas de bin/sdd e releitura estrita no sensor, com legado preservado e provas strict-contract e branch-contract. (2) TODO permanece no plano até a branch da missão, sem esconder mudanças da base, e o cenário TICKET fica explícito em commands/sdd-plan.md:321–326. (3) CRLF verificado no sensor direto em tests/check-gates.sh:5249–5257. (4) Destino adiado com hífens consecutivos verificado em tests/check-gates.sh:5225–5233. (5) Assinatura local desativada no fixture, com controle em tests/check-todo.sh:1092–1119,2944–2953. Os três últimos reparos vieram de e194d452.
review-disposition review 6130943572 d7896b4718e71a1e371bea30249504a2bca430f1 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 A regra de autoria preserva a proibição e o diagnóstico específico cobre o pipe no Check vinculado. tests/check-gates.sh confirma a recusa, e a leitura tolerante do runner permanece.
review-disposition thread PRRT_kwDOT4v71c690KFH 74270e59384a75534527ea47228a58e6f8d7105b da6e7c374de82d1312e00dc6e4c500355d93b6c0 O novo aceite exige validação estrita antes do prompt e depois do checkout, antes de gravar. tests/check-gates.sh:5203–5223 distingue ausência legada de recusa estrita. branch-contract.log comprova recusa específica após troca e aprovação inalterada. Não se impôs classificação de proveniência a gate_PLAN.
review-disposition comment PRRC_kwDOT4v71c8AAAABG3AHuA 6c26dfdcd7d85c33a2682612a7c479ce47006f0d da6e7c374de82d1312e00dc6e4c500355d93b6c0 O pedido de distinguir todo plano novo no gate_PLAN excede a decisão do dono. O próximo sdd approve exige a declaração antes do prompt e após trocar de branch. tests/check-gates.sh distingue recusa estrita da leitura do plano já aprovado.
review-disposition thread PRRT_kwDOT4v71c690KFR 5bc14595f49711f6fc16780a3ad3d5ca47d0c626 da6e7c374de82d1312e00dc6e4c500355d93b6c0 commands/sdd-plan.md:321–326 conserva a proposta no plano e não altera o TODO da base. Materialização só na branch da missão, depois de YES, ou depois que TICKET a nomear. As duas guardas de alterações externas permanecem em bin/sdd:10438,10535.
review-disposition thread PRRT_kwDOT4v71c690KFb c500f17119abb6cca6040eb72e22a0d019961233 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce O leitor direto normaliza CR antes dos delimitadores. tests/check-gates.sh:5249–5257 no head atual mede o sucesso estrito e a recusa diagnóstica sem 01-plano.md, conforme correção e par histórico fix-r3-crlf.
review-disposition thread PRRT_kwDOT4v71c690KF4 b09632d6771a23b4a6d9bf6bedcae0da1765337e e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce A restrição de destino adiado coincide com a gramática do runner. tests/check-gates.sh:5225–5233 no head atual aceita hífens consecutivos e recusa destino incompleto. A evidência histórica está no par fix-r3-deferred.
review-disposition thread PRRT_kwDOT4v71c690KF_ 0fce7e4e1a9f5bb083eef469eef09aa78a814760 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce Fingerprint atualizado após registro de resolução. tests/check-todo.sh:1092–1119,2944–2953 desliga a assinatura só no repo do fixture antes dos quatro commits. O controle de assinatura global incompatível alcança 12 probes em r5-content-suite.log:49.
review-disposition thread PRRT_kwDOT4v71c6-CPH8 0be082469d124a6e76a1e77f2d4678ef9cb92493 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 O vínculo preserva a rejeição de pipe e agora identifica a linha e o pipe escapado. Controle antes e depois em tests/check-gates.sh. O CodeRabbit registrou o aceite do reparo no primeiro comentário em a2f55f20.
review-disposition comment PRRC_kwDOT4v71c8AAAABG3BBbg cc405c73b6a6d7711ede78f5466b2796e6aa2250 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 O controle de tests/check-gates.sh exige diagnóstico do Check vinculado com pipe escapado. O validador continua recusando a célula, com a gramática preservada.
