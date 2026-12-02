---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 9
status: done
reviewed_head: e30bfd9e31b4bf9579bac338b4b71fd364a68134
base: 7d4c6f0f24920cfcf8ef0bd4a6328f68035af981
data: 2026-12-02 18:24
gate: 'TEST_CMD rc 0 no head revisado, 1.028 âncoras, dez Checks verdes e projeção de 71 âncoras.'
---

# Revisão independente r9 do L5c no PR #539

**Veredito B.** O fixture confirma a exclusão dos exemplos aninhados em lista, e os dois pisos de sondas correspondem às medições. A remoção irrestrita de recuo introduziu uma regressão no leitor compartilhado. Um delimitador literal pode abrir ou encerrar estado de cerca ou comentário, de modo que o sensor às vezes admite um exemplo e às vezes omite evidência real.

O checkout estava limpo no head acima, com arquivos não rastreados incluídos na consulta. A base do delta é o `reviewed_head` da r8 e é ancestral do head. O PR #539 estava `OPEN`, `MERGEABLE` e `CLEAN` para o head exato e base `main` em `ae3584c3d6ae2abe059181cc92d3f9784dec6874`. O delta inclui dois commits, dois scripts e o relatório histórico da r8, com 96 inserções e cinco remoções. A verificação de prosa leu 45 unidades, sem cortes. `git diff --check` e `bash -n` dos dois scripts retornaram 0. `l5c-r9.scope` · `l5c-r9-pr.json` · `l5c-r9-prose.json`

## Detecção de segredos

| Estado | Arquivos | Resultado |
|---|---:|---|
| PASS | 3 | Regex e gitleaks cobriram 96 linhas adicionadas, com zero achados e zero erros. `l5c-r9-secrets.json` |

## Achado

| ID | Severidade | Área | Efeito |
|---|---|---|---|
| 1 | MÉDIA | Seleção de evidências Markdown | Interpretar delimitadores depois de retirar todo o recuo pode encerrar uma cerca válida antes da hora ou iniciar uma cerca ou comentário a partir de texto literal. Vinculação de risco e replay voltam a decidir sobre evidência incorreta. [Filtro compartilhado](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L1261) |

**1. O recuo de um delimitador precisa ser interpretado no contexto do bloco.** Rodei somente os programas AWK extraídos da base e do head e comparei sua leitura com o MarkdownIt no modo CommonMark com tabelas. Passei documentos sintéticos em memória. O ensaio analisou o texto e registrou as linhas selecionadas.

| Documento | Estrutura lida pelo MarkdownIt | Resultado na base | Resultado no head |
|---|---|---|---|
| Cerca e comentário aninhados antes de tabela real | Cerca e comentário no nível 2 e tabela real no nível 0 | Três linhas de Check | Apenas a linha real |
| Delimitador literal com quatro espaços dentro de cerca externa, seguido de linha de exemplo | Uma cerca, sem tabela de Check | Nenhuma linha de Check | Emite a linha de exemplo como `done` |
| Delimitador literal com quatro espaços dentro de cerca externa, seguido de declaração de risco no exemplo | Uma cerca, sem seção de riscos | rc 1 por falta de declaração real | rc 0 com a declaração do exemplo |
| Marcador literal de cerca em bloco de código indentado, antes de tabela real | Bloco de código seguido de tabela real | Emite a linha real | Nenhuma linha de Check |
| Marcador literal de comentário em bloco de código indentado, antes de declaração real | Bloco de código seguido das seções reais | rc 0 | rc 1 por falta de declaração |

O `sub` em `markdown_example` retira a informação de recuo antes de reconhecer a abertura e o fechamento. A função trabalha em uma cópia da linha, e o defeito está na decisão de ignorá-la ou deixá-la passar. O leitor de riscos e `rows_of` usam a mesma decisão. O modo estrito pode aceitar a declaração do exemplo ou perder a declaração real nas duas portas de aprovação. O replay toma a linha selecionada como elegível para execução quando seu status é `done`. Faça a decisão de abertura e fechamento respeitar o contêiner e as colunas de recuo do Markdown. Cubra no mesmo sensor a lista aninhada, o falso fechamento de uma cerca externa e o código indentado seguido de evidência real. [Delimitadores](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L1267) · [Vínculo](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L1776) · [Replay](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L1824) · [Contrato](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/docs/pipeline.md#L192)

## Disposições da r8 e evidências

| Item | Veredito e evidência |
|---|---|
| Exemplos dentro de lista | O caso medido na r8 foi reparado. O red guardado devolveu rc 91 porque contou três Checks, inclusive os dois exemplos. O mesmo controle no reparo devolveu rc 0 e exige um Check. A comparação independente acima confirmou a diferença. O achado 1 da r9 identifica a regressão complementar. [Fixture](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L3774) · `l5c-r8-nested-red.log` · `l5c-r8-checkpoint-green.log` |
| Pisos de sondas | Encerrado. O red instrumentado mediu 476 sondas de checkpoint, número que o piso exige agora. O autocontrole verde de TODO registrou 14 sondas de projeção e o piso subiu para 14. [Piso de checkpoint](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-checkpoint.sh#L1982) · [Piso de projeção](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/tests/check-todo.sh#L2955) · `l5c-r8-nested-red.log` · `l5c-r8-todo-green.log` |
| Projeção, checkout e legado | A projeção guardada para este head confirmou 71 âncoras no alvo e zero números repetidos com a forma normalizável de caminho. A suíte confirma o fixture do Check ausente após checkout, e o mutante direcionado da r7 já comprovou que o fixture distingue a remoção somente da segunda chamada. O modo estrito continua antes da pergunta e após a troca, ambas antes de `frontmatter_write`. O controle legado continua lendo plano aprovado sem marcador. [Primeira porta](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/bin/sdd#L10435) · [Segunda porta](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/bin/sdd#L10533) · `l5c-r8-repair-projection.log` · `l5c-r7-post-switch-mutant.log` |

O registro da suíte atribui rc 0 ao head exato e 1.028 âncoras de mutação aplicáveis com sintaxe válida. A execução anterior do mutante direcionado tem controle verde e captura observada. Os dez Checks concluídos I1–I8, R1 e R2 retornaram rc 0. Três testes optativos do adaptador Codex aparecem como pulados. O inventário de despacho contém oito reviews, seis threads resolvidas, dois acompanhamentos e zero pedidos ativos. `l5c-r8-repair-suite.head` · `l5c-r8-repair-suite.rc` · `l5c-r8-repair-suite.log` · `l5c-r8-repair-checks.log` · `l5c-r9-dispatch-inventory.jsonl`

## Documentação e referências

A verificação leu as 45 unidades do relatório histórico da r8, com zero achados e zero cortes. O contrato de que exemplos ficam fora da seleção continua em [docs/pipeline.md](https://github.com/j0ruge/sdd_agents/blob/e30bfd9e31b4bf9579bac338b4b71fd364a68134/docs/pipeline.md#L192) e diverge do comportamento medido na r9. A varredura de referências do delta encontrou zero símbolos introduzidos ou deixados órfãos.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O filtro comum corrige o caso da lista, mas perde a informação de recuo ao decidir o estado dos blocos. |
| Type Safety | A | A mudança preserva os campos e IDs inteiros das linhas selecionadas e usa contagens numéricas verificáveis. |
| Error Handling | B | Casos reais dão sucesso indevido para uma declaração escondida ou recusa indevida para uma declaração válida. |
| Security | B | A varredura registrou zero segredos. O replay ainda pode selecionar uma linha apresentada como exemplo. |
| Performance | A | A filtragem permanece na mesma passagem AWK e o ajuste dos pisos só muda as contagens exigidas pelo autocontrole. |
| Test Coverage | B | Suíte e dez Checks passaram, com 476 sondas de checkpoint e 14 de projeção calibradas. Faltam controles para o falso delimitador e para a evidência real depois de código indentado. |
| Documentation | B | O relatório histórico confere. A exclusão de exemplos prometida no pipeline diverge da leitura demonstrada neste head. |
| **Overall** | **B** | O caso aninhado e os pisos da r8 foram tratados. A nova regressão na seleção de evidência ainda bloqueia o avanço. |

## Ações recomendadas

- **Correções críticas** — nenhuma.
- **Correções de alta severidade** — nenhuma.
- **Correções de média ou baixa severidade** — corrigir a interpretação dos delimitadores e fixar os controles do achado 1.
- **Questões de forma adiadas** — nenhuma.
- **Fora do escopo** — classificação global da proveniência de PLAN-AUTO em `gate_PLAN`.

_Codereview 2.30.1, perfil Bash genérico. Um grupo de análise, uma varredura e um verificador gpt-6.1-terra em duas vagas reutilizadas. O verificador leu 45 unidades sem cortes. A comparação dos leitores usou somente AWK, MarkdownIt e documentos sintéticos em memória. A suíte e os Checks usam as medições guardadas no head exato._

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
