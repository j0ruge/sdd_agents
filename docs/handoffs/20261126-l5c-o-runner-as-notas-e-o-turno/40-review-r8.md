---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 8
status: done
reviewed_head: 7d4c6f0f24920cfcf8ef0bd4a6328f68035af981
base: b09ac6845cfeb1c2fdb6574eae6f4ff8a783588f
data: 2026-12-02 17:33
gate: 'TEST_CMD rc 0 no head revisado, 1.028 âncoras, dez Checks verdes e projeção de 71 âncoras.'
---

# Revisão independente r8 do L5c no PR #539

**Veredito B.** A normalização de `TODO_FILE` e o teste da validação após checkout passaram. Resta um bloqueador do achado 1 da r7. O leitor de evidências ainda trata linhas em cercas e comentários HTML aninhados em listas como Checks da missão.

O checkout estava limpo no head declarado, com inclusão de arquivos não rastreados na consulta. A base do delta coincide com o `reviewed_head` da r7 e é ancestral do head. O PR usa `main` no commit `ae3584c3d6ae2abe059181cc92d3f9784dec6874`. A rodada cobriu dois commits, sete arquivos, 228 inserções e sete remoções. A verificação de prosa leu 59 unidades de três arquivos, sem cortes. Os quatro scripts receberam revisão Bash, `bash -n` e `git diff --check`, ambos com rc 0. `l5c-r8.scope` · `l5c-r8-pr.json` · `l5c-r8-prose.json`

## Detecção de segredos

| Estado | Arquivos | Resultado |
|---|---:|---|
| PASS | 7 | Regex e gitleaks verificaram 228 linhas adicionadas e registraram zero achados e zero erros em `l5c-r8-secrets.json`. |

## Achados

| ID | Severidade | Tipo | Evidência |
|---|---|---|---|
| 1 | MÉDIA | Comportamento de seleção de evidências | O leitor aceita linhas de exemplo em cercas e comentários HTML dentro de listas. Afeta vínculo estrito e replay. [tests/check-checkpoint.sh](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L1261) · [rows_of](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L1321) |
| 2 | MÉDIA | Cobertura de sensores | Os pisos que acusam deleção de probes ficaram atrasados nos dois sensores. [Checkpoint](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L1983) · [Projeção](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-todo.sh#L2955) |

**1. Exemplos aninhados ainda são selecionados como Checks.** O filtro remove no máximo três espaços para decidir se uma linha abre cerca ou comentário. O leitor de linhas aceita qualquer recuo à esquerda de `|`. Comparei o AWK exato do head com o MarkdownIt no modo CommonMark, com documentos sintéticos em memória. Uma cerca de nível superior produziu zero linhas no leitor. Dentro de uma lista numerada, o MarkdownIt reconheceu uma cerca e, em outro documento, um bloco de comentário HTML, ambos no nível 2. Em cada um, o leitor emitiu a linha de exemplo `R9` como `done`, com sete campos. O ensaio analisou apenas o texto. O vínculo estrito recebe as linhas de `rows_of` e pode contar essa ocorrência como a prova do ID. `--green` recebe a mesma linha com status `done`, que a rota de execução seleciona. A regra documentada afirma que cercas e comentários HTML não fornecem linhas de Check. Preserve o descarte de exemplos também em listas e acrescente esse caso ao controle. [Vínculo](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L1777) · [Replay](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L1897) · [Contrato](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/docs/pipeline.md#L192)

**2. Os pisos de contagem deixam passar perda de cobertura.** O checkpoint acrescenta um probe que incrementa `PROBES` e conserva o piso 474 que a base já atingia. O fixture de projeção passa de 12 para 14, número registrado no log verde, mas `rule_end` continua exigindo 12. Assim, retirar os novos probes pode devolver contagens que ainda satisfazem os respectivos pisos. Sincronize os pisos com as sondas. Este achado de cobertura é independente do bloqueador de comportamento. [Probe do checkpoint](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-checkpoint.sh#L3773) · [Probes da projeção](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-todo.sh#L1127)

## Disposições da r7 e evidência do head

| Item | Veredito |
|---|---|
| Exemplos de nível superior | Reparados. O red do replay contou quatro linhas, inclusive os três exemplos. A primeira tentativa ainda contou três, e o verde final passou com o controle de uma linha prevista. A prova nominal de risco recusa seção que só aparece em cerca ou comentário de nível superior e aceita a declaração real acompanhada de exemplo. O caso de listas do achado 1 permanece aberto. `l5c-r7-check-checkpoint-red.log` · `l5c-r7-check-checkpoint-green.log.attempt1` · `l5c-r7-check-checkpoint-green.log` · `l5c-r7-check-gates-red.log` · `l5c-r7-repair-suite.log` |
| Normalização da projeção | Encerrado. A função de projeção remove prefixos `./` repetidos e barras finais antes da guarda relativa, como o runner. O teste com caminho subdiretório e espaços falhou na base e ficou verde no reparo. O controle rejeita `..` mesmo depois de normalizar. A projeção integrada confirmou 71 âncoras no alvo e zero números repetidos para o par exato. `l5c-r7-check-todo-red.log` · `l5c-r7-check-todo-green.log` · `l5c-r7-repair-projection.log` |
| Vínculo inválido após checkout | Encerrado. O fixture versionado usa um Check existente na base e renomeado no destino. Exige rc 1 e o diagnóstico do vínculo, branch e SHA de destino, árvore limpa e `aprovacao:` em branco. O mutante remove somente a segunda validação e faz o sensor falhar após um controle verde. [Fixture](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-gates.sh#L5307) · [Mutante](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-mutation.sh#L7154) · `l5c-r7-post-switch-mutant.log` |
| Fronteira do dono | As portas anteriores ao prompt e posteriores à troca continuam chamando o modo estrito antes da escrita. O teste nominal conserva a leitura do legado já aprovado sem marcador. A classificação de proveniência de todo PLAN-AUTO permanece fora da fronteira do aceite. [Primeira porta](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/bin/sdd#L10435) · [Segunda porta](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/bin/sdd#L10533) · [Controle legado](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/tests/check-gates.sh#L5203) |

A suíte guardada associa rc 0 ao head exato e termina com 1.028 âncoras de mutação aplicáveis e sintaticamente válidas. A medida de aplicação das âncoras é distinta do mutante direcionado que o sensor pegou. Os dez Checks I1–I8, R1 e R2 passaram. Os três testes optativos do adaptador Codex aparecem como pulados na suíte. O instantâneo do PR registra `OPEN`, `MERGEABLE` e `CLEAN`, com oito reviews, seis threads resolvidas, dois acompanhamentos e zero pedidos ativos no inventário. `l5c-r7-repair-suite.head` · `l5c-r7-repair-suite.rc` · `l5c-r7-repair-suite.log` · `l5c-r7-repair-checks.log` · `l5c-r8-dispatch-inventory.jsonl`

## Documentação e referências

A verificação das 59 unidades de prosa confirmou as três âncoras realinhadas no TODO, o caráter histórico do relatório da r7 e o contrato de normalização no pipeline. A leitura cruzada encontrou a divergência de comportamento sobre exemplos aninhados em [docs/pipeline.md](https://github.com/j0ruge/sdd_agents/blob/7d4c6f0f24920cfcf8ef0bd4a6328f68035af981/docs/pipeline.md#L192). A busca de referências dos quatro scripts encontrou uso dos símbolos introduzidos. A busca cobriu apenas código introduzido ou órfão no delta.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O filtro compartilhado resolve o nível superior e ainda deixa exemplos de listas entrarem na leitura. |
| Type Safety | A | A normalização preserva caminhos relativos válidos e o leitor entrega campos e IDs inteiros ao vínculo. |
| Error Handling | B | Uma linha de exemplo ainda pode contar como evidência válida. Traversal e Check ausente na branch de destino são recusados. |
| Security | B | A varredura registrou zero segredos, mas o replay ainda seleciona texto apresentado como exemplo dentro de uma lista. |
| Performance | A | O filtro roda na leitura AWK existente, e a normalização faz trabalho proporcional aos prefixos e sufixos removidos. |
| Test Coverage | B | Suíte, dez Checks e mutante da segunda porta passaram. Faltam o caso aninhado e a atualização das catracas de probes. |
| Documentation | B | O contrato de normalização confere. A afirmação sobre a exclusão de exemplos excede o que o leitor implementa em listas. |
| **Overall** | **B** | O achado de Markdown continua acionável nas rotas de evidência de risco e replay. A normalização e o teste da segunda porta estão fechados. |

## Ações recomendadas

- **Correções críticas** — nenhuma.
- **Correções de alta severidade** — nenhuma.
- **Correções de média ou baixa severidade** — fechar a seleção de exemplos aninhados e sincronizar os pisos das sondas.
- **Questões de forma adiadas** — nenhuma.
- **Fora do escopo** — classificação de proveniência global de PLAN-AUTO em `gate_PLAN`.

_Codereview 2.30.1, perfil Bash genérico. Dois grupos de análise, uma varredura e um verificador gpt-6.1-terra em duas vagas reutilizadas. A verificação cobriu 59 unidades, sem cortes. A leitura cruzada usou arquivos no head exato e evidência de execução guardada._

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
