---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 7
status: done
reviewed_head: b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f
base: ae3584c3d6ae2abe059181cc92d3f9784dec6874
data: 2026-12-02 16:32
gate: 'TEST_CMD rc 0 no head revisado, 1.027 âncoras, dez Checks verdes e projeção de 71 âncoras.'
---

# Revisão independente do L5c no PR #539

**Veredito B.** O aceite estrito pode aceitar um exemplo Markdown como a declaração real de riscos, e a publicação pode bloquear um repositório que configura `TODO_FILE=./TODO.md`, valor aceito pelo runner. Ambos os problemas afetam o contrato entregue pelo PR e precisam de correção antes de liberar o lote.

A revisão cobriu o diff integral do PR contra `main`, com 43 commits, 52 arquivos, 2.930 inserções e 232 remoções. Foram lidos os três executáveis, 13 sensores e fixtures modificados, a catraca e 35 arquivos de prosa e templates, incluindo os espelhos em `.claude/`. O checkout `fix/l5c-o-runner-as-notas-e-o-turno` estava limpo com arquivos não rastreados incluídos. O merge-base e a base do PR são o SHA declarado acima. O escopo salvo em `l5c-r7.scope` é integral porque o merge `b09ac684` entrou depois de `40-review-r6.md`. Comparei os três espelhos dos chapéus byte a byte com suas fontes. `git diff --check` terminou com rc 0.

## Detecção de segredos

| Estado | Arquivos | Resultado |
|---|---:|---|
| PASS | 52 | Regex e gitleaks, 2.930 linhas adicionadas, zero achados e zero erros. Evidência em `l5c-r7-secrets.json`. |

## Achados

| ID | Severidade | Área | Local | Efeito |
|---|---|---|---|---|
| 1 | MÉDIA | Correção do contrato de Markdown | [tests/check-checkpoint.sh](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/tests/check-checkpoint.sh#L1706) | Um exemplo cercado pode suprir uma seção real ausente ou tornar duplicada uma seção real válida. A leitura usada pelos vínculos e pelo replay também seleciona linhas de checkpoint cercadas. |
| 2 | MÉDIA | Compatibilidade do publisher | [agents/sdd-publisher.md](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/agents/sdd-publisher.md#L65), [tests/check-todo.sh](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/tests/check-todo.sh#L3242) | O caminho configurado com prefixo `./` provoca bloqueio antes do push, mesmo quando o backlog e o par de commits são válidos. |

**1. Exemplos cercados entram no contrato de risco e no replay.** Isolando os programas AWK exatos do head, usei somente documentos de exemplo em memória. Uma declaração real de ausência de riscos retornou 0. A mesma declaração, apenas dentro de um bloco de código Markdown que continha o título da seção seguinte, também retornou 0 sem produzir vínculos. Quando a declaração real e o exemplo estavam no mesmo plano, o leitor retornou 1 com `duplicate risk section`. O caminho sem vínculos retorna 0 em `tests/check-checkpoint.sh:1740`. As duas portas de aprovação chamam esse leitor em `bin/sdd:10435` e `bin/sdd:10533`, e a materialização Codex o chama em `bin/sdd-plan-codex:259`. O mesmo ensaio de leitura mostrou que `rows_of` emite a linha `done` de uma tabela presente só em bloco cercado. O replay usa esse resultado em `tests/check-checkpoint.sh:1789` e seleciona a linha para execução em `tests/check-checkpoint.sh:1843` e `tests/check-checkpoint.sh:1861`. O ensaio ficou limitado à interpretação dos documentos e das linhas. Faça os leitores ignorarem conteúdo cercado e cubra os casos de seção ausente, seção real acompanhada de exemplo e replay de uma tabela real acompanhada de exemplo. [Leitura de linhas](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/tests/check-checkpoint.sh#L1281) · [Contrato do replay](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/docs/pipeline.md#L449)

**2. O publisher não preserva a normalização de `TODO_FILE`.** O esquema e `load_config` aceitam e removem `./` inicial e barra final. O procedimento do publisher lê a configuração do alvo e encaminha o valor diretamente à projeção. Extraí a função `projected_merge` do head e passei os SHAs desta revisão com `./TODO.md`. Ela retornou rc 1 e `expected a repository-relative TODO path: ./TODO.md` antes de criar o repositório temporário. Para o mesmo par e `TODO.md`, o registro integrado confirma 71 âncoras no alvo e zero números repetidos. O fixture de publicação passa um caminho canônico, portanto o verde dele não verifica essa variante configurável. Preserve a mesma normalização do runner na fronteira da projeção ou passe ao chapéu o valor já normalizado, e fixe o caso `./TODO.md` no sensor. [Esquema](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/config/schema.md#L130) · [Normalização](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/bin/sdd#L316) · [Fixture](https://github.com/j0ruge/sdd_agents/blob/b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f/tests/check-templates.sh#L485)

A execução e a PR permanecem verificadas para o par integrado e o caminho canônico da missão. O achado 1 pede fechar a validação de novos aceites dentro da fronteira decidida pelo dono. A leitura de planos já aprovados sem marcador e a exigência de proveniência em `gate_PLAN` ficam nas disposições descritas abaixo.

## Evidências e cobertura

| Área | Sensor e evidência |
|---|---|
| REVIEW e worker | A suíte registra paridade dos nomes e limites da tabela. Os leitores exigem os oito critérios e encerram a leitura ao sair da tabela. O replay explícito mostrou divergência, normalização de stdout e preservação das linhas pendentes. A lacuna de exemplos cercados é o achado 1. |
| Aprovação | Os testes exercitam alterações externas antes do prompt e após checkout, legado sem marcador, marcador estrito, ID exato, CRLF no sensor direto, destino adiado e o diagnóstico de pipe no Check. A chamada estrita após checkout permanece antes de `frontmatter_write`. A r5 registra uma prova isolada do vínculo inválido só na branch de destino. A suíte versionada aciona essa segunda porta com alteração externa, e o mutante de vínculo atual remove a chamada de `gate_PLAN`. Vale consolidar a prova isolada do vínculo na branch de destino em teste nominal. |
| Publicação | A suíte registra as 12 sondas do medidor, o teste que executa o bloco Bash do chapéu com push observado por fixture, as recusas por Git sem `--write-tree` e por branch divergente. O achado 2 expõe uma forma válida de configuração ausente do fixture. |
| Planner e turno | O relay testa materialização com um único marcador e vínculos exatos. Os fixtures Claude e Codex distinguem skills ativas, cache e capacidades ausentes. O sensor de dry-run e o de KAIZEN conferem a entrega da regra Bash compartilhada. O log registra três testes optativos do adaptador Codex pulados, além de aprovação nos fixtures executados. |

`l5c-suite.head` identifica o head revisado e `l5c-suite.rc` registra 0. O log termina com `suite green` e 1.027 âncoras de mutação aplicáveis com sintaxe válida. A contagem corresponde à aplicabilidade das âncoras. `l5c-integrated-checks.rc` registra 0, e o log enumera I1–I8, R1 e R2 verdes. Usei essas medições guardadas do head para a suíte e os Checks. `l5c-integrate-stage.log` registra o conflito em `TODO.md`, com 71 âncoras no alvo após a resolução e zero violações novas contra a base. `l5c-integrated-publish.log` identifica a projeção verde para o par exato desta revisão e o envio do mesmo head.

## Documentação e disposições anteriores

| Contrato | Conferência |
|---|---|
| Tabela e replay | O chapéu, o template e o pipeline descrevem a tabela contígua de oito linhas, a chamada explícita com `--green` e o propósito separado da consulta de estado. O comportamento de cercas diverge da seleção de Checks e vínculos prometida. |
| Projeção e preflight | README, ADR 0028, anatomia e pipeline distinguem sonda de capacidade do Git, prova pré-push e repetição se a base avançar. A forma `./` documentada para o runner diverge do bloco entregue ao publisher. |
| Aprovação e planner | O guia de planejamento, o comando e o pipeline preservam o TODO no plano até a branch existir, inclusive quando TICKET vai nomeá-la. O contrato do próximo aceite continua estrito nas duas portas e preserva planos já aprovados sem marcador. |

Os reparos de R1 e R2 para capacidade do Git, branch da missão, versão do rascunho Codex e catraca de 34 asserções têm resultados nominais no log da suíte. A r6 conserva as disposições de CRLF, hífens consecutivos, assinatura local do fixture, proposta de TODO durante TICKET e diagnóstico específico de pipe. O controle estrito atual continua recusando a ausência do marcador antes de aprovação. A proposta do bot de classificar proveniência de todo plano aprovado dentro de `gate_PLAN` excede a decisão do dono. A diferença histórica observada na simulação do verificador canônico permanece registrada na r6.

`l5c-r7-pr.json` registra o PR aberto, `MERGEABLE` e estado agregado `UNSTABLE` para o head exato. O inventário registra oito reviews, seis threads resolvidas, dois comentários de acompanhamento e zero pedidos ativos. Esses registros delimitam o estado no despacho e deixam o resultado do bot no head novo em aberto.

## Código morto

A varredura de referências dos três executáveis observou consumidores para os símbolos novos e nenhuma referência órfã introduzida pelo PR. A busca foi limitada às mudanças do PR.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O leitor de riscos e o replay confundem exemplos cercados com artefatos da missão. |
| Type Safety | A | A fronteira usa IDs inteiros como texto, contagens geradas pelo parser, enum de status e SHAs verificados como commits. |
| Error Handling | B | Um documento só com exemplo recebe sucesso e uma forma de caminho suportada recebe bloqueio. |
| Security | B | A varredura deu zero achados. A seleção do replay inclui conteúdo que o documento apresenta como exemplo de código. |
| Performance | A | A revisão repete os Checks uma vez por rodada e o publisher faz uma projeção por envio. O par integrado completou as duas operações. |
| Test Coverage | B | A suíte e os dez Checks passaram no head. Os fixtures atuais deixam escapar cercas Markdown, a forma normalizável de TODO e a perda isolada da segunda chamada estrita. |
| Documentation | B | A projeção contradiz a garantia de normalização da configuração e o leitor diverge da seleção contratada de Checks e riscos. |
| **Overall** | **B** | Existem dois defeitos de comportamento confirmados nas rotas novas. Corrigi-los e rever o novo head é condição para liberar o lote. |

## Ações recomendadas

- **Correções críticas** — nenhuma.
- **Correções de alta severidade** — nenhuma.
- **Correções de média ou baixa severidade** — fechar os achados 1 e 2 com controles negativos e positivos, incluindo a validação após a troca de branch na cobertura do aceite.
- **Questões de forma adiadas** — nenhuma.
- **Fora do escopo** — classificação de proveniência de todos os planos em `gate_PLAN` e comportamento histórico do verificador canônico.

_Codereview 2.30.1, perfil Bash/Python genérico. Sete grupos de análise e uma varredura de referências em duas vagas reutilizadas de gpt-6.1-terra. A leitura cruzada, a calibração e os ensaios de interpretação em memória foram locais. As evidências guardadas dão a cobertura observada dos testes e Checks._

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
