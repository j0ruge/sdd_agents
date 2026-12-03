---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 17
status: done
reviewed_head: 4343874ecc769efecd2f2c1cec7df886fb1b9886
data: 2026-12-03 12:05
gate: 'TEST_CMD rc 0, dez Checks verdes no head revisado e projeção com 71 âncoras sem duplicatas de números abertos.'
---

# Revisão independente final da R17 do L5c no PR #539

A revisão final encerra R17.1. A regra de projeção exige as 16 sondas que o autoteste executa. Ao retirar a sonda do alias em uma cópia, o autoteste mede 15, retorna 92 e omite o marcador verde que I3 exige. No head publicado, a suíte e os dez Checks retornaram 0. A orientação para citar o destino regular atende à ADR 0028.

O intervalo desde a R16, `79ef80a785915941cd506c962fc55e931c9e9ca3`, contém três commits, quatro arquivos, 149 inserções e nove remoções. A comparação com a primeira revisão da R17 confirma que a única alteração posterior foi o piso de 14 para 16 em `tests/check-todo.sh:2961`. O conteúdo dos três arquivos de prosa é idêntico entre os heads da R17. A revisão documental reaproveita as mesmas 72 unidades verificadas, sem cortes. `r17-final.scope` · `r17-independent.md` · `r17-delta-prose.json`

## Detecção de segredos

| Estado | Ferramentas | Arquivos | Linhas adicionadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | Regex e gitleaks | 4 | 149 | 0 | 0 |

Fonte `r17-final-delta-secrets.json`.

## Fechamento de achados

| Item | Veredito | Evidência |
|---|---|---|
| R17.1, piso da regra de projeção | **Encerrado.** O piso 16 faz o contador reprovar se uma das novas sondas deixar de rodar. | O controle negativo remove a sonda de projeção e retorna 92, registra 15 de 16 e deixa de emitir o marcador verde. O autoteste íntegro emite o marcador e mede 16 sondas de projeção e 283 no total. `r17-floor-negative.log` · `r17-floor-negative.rc` · `r17-floor-selftest.log` |
| R17.2, localização da varredura histórica | **Forma baixa.** A referência “abaixo” em `40-review-r16.md:60` pode apontar à tabela da R14, cujas linhas 72–75 registram os zeros da varredura de R12 e R13. | `40-review-r14.md` · `40-review-r15.md:28` |
| Novos achados | Nenhum no delta final. | A alteração ajusta somente a asserção de contagem do autoteste. |

## Contrato da projeção e inventário

O P2 em `PRRT_kwDOT4v71c6_HMon` documentou a diferença entre o checkout e a árvore projetada. O recibo `6168458465` revisou `7e2dffc05d14794fdfc2e585d786243c969e0d83`. O manual e o diagnóstico orientam citar o destino regular diretamente. A projeção lê blobs de modos `100644` e `100755`. A checagem local permite resolver aliases internos sob a guarda de contenção por `realpath`. A fixture comprova o arquivo regular aceito, o alias interno aceito localmente e a recusa do mesmo alias na projeção, com a orientação e o rc 1 previstos. [ADR 0028](https://github.com/j0ruge/sdd_agents/blob/4343874ecc769efecd2f2c1cec7df886fb1b9886/docs/adr/0028-review-checks-and-projected-merge.md#L34-L42)

O inventário fresco registra dez reviews, sete discussões e dois acompanhamentos. A releitura reconciliou 14 disposições, com 12 provas ancestrais e duas atualizadas para o head exato. Foram preservados os 19 fingerprints. Na captura, havia zero pedidos ativos de alteração e uma discussão de P2 aberta. `r17-final-selection-inventory.jsonl` · `r17-floor-dispositions.txt`

A R16 encerrou o achado de margem de lista da R15. Os leitores de checkpoint e de riscos, as duas verificações estritas de novo aceite e a leitura legada permanecem com as disposições anteriores. A varredura de código sem uso encontrou zero definições novas ou removidas e zero arquivos removidos no delta.

## Validação do head publicado

| Controle | Resultado |
|---|---|
| Sintaxe e whitespace | `bash -n tests/check-todo.sh` e `git diff --check` retornaram 0. |
| Piso e presença das sondas | O negativo retorna 92 com 15 de 16 e o positivo mede 16. O controle verifica a ausência do mesmo marcador que I3 exige na saída verde. `r17-floor-negative.log` · `r17-floor-negative.rc` · `r17-floor-selftest.log` |
| Projeção TODO | O par formado pela base de integração `ae3584c3d6ae2abe059181cc92d3f9784dec6874` e pelo head revisado produz 71 âncoras medidas, zero fora do alvo e ausência de números de itens abertos duplicados. `r17-floor-projection.log` |
| Suíte | `TEST_CMD` terminou com rc 0, com 1.028 âncoras de mutação aplicáveis e código válido. `r17-floor-suite.head` · `r17-floor-suite.rc` · `r17-floor-suite.log` |
| Replay dos Checks | I1–I8 e R1–R2 verdes, com rc 0. Os vínculos da suíte, do replay e da publicação coincidem com o head revisado. `r17-floor-checks.head` · `r17-floor-checks.rc` · `r17-floor-checks.log` · `r17-floor-published.head` |

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O piso de 16 reutiliza o contador por regra e corresponde às sondas que a fixture executa. |
| Type Safety | A | A contagem e os códigos de saída permanecem numéricos. Caminhos e SHAs são passados como argumentos protegidos por aspas. |
| Error Handling | A | A projeção identifica a âncora recusada e orienta citar o destino regular. O autoteste retorna 92 e suprime o marcador verde quando falta uma sonda. |
| Security | A | A varredura encontrou zero segredos. A projeção admite arquivos regulares e o modo local confere a contenção do destino. |
| Performance | A | O reparo ajusta apenas o limiar do contador, com as mesmas 16 sondas no autoteste. |
| Test Coverage | A | O controle negativo falha com 15 sondas, o íntegro confirma 16 e a suíte e os dez Checks passaram no head publicado. |
| Documentation | A | As 72 unidades verificadas têm conteúdo idêntico entre os candidatos da R17. A referência histórica tem um apontamento de forma. |
| **Overall** | **A** | R17.1 foi encerrado, a orientação do P2 atende à ADR 0028 e as provas do head publicado passaram. |

## Ações recomendadas

- **Críticas** — nenhuma.
- **Altas** — nenhuma.
- **Médias ou baixas** — nenhuma correção de comportamento pendente.
- **Forma** — apontar a referência histórica da R16 à tabela da R14.
- **Fora do escopo** — segue a decisão registrada sobre classificação global da proveniência de PLAN-AUTO em `gate_PLAN`.

_Codereview 2.30.1, perfil Bash genérico. Releitura de código e evidências na sessão principal. Duas verificações de prosa gpt-6.1-terra, com 6 e 13 chamadas declaradas, reaproveitadas após a comparação dos arquivos._

## Disposições do inventário publicado

review-disposition review 6123155667 fa1520894e3985c9d226c33574068058f7655726 f2940adcb38ddada886a261a9aa9b2b43642ad2e Aviso de cota no inventário, no commit associado pelo próprio inventário. Não é revisão técnica, pedido ativo, aprovação ou recibo.
review-disposition review 6123292495 4c4ff3bc2d5e53d513b0ae2ea853c1830b2cee38 da6e7c374de82d1312e00dc6e4c500355d93b6c0 Cinco apontamentos. (1) Fronteira autorizada de novo aceite nas duas portas de bin/sdd e releitura estrita no sensor, com legado preservado e provas strict-contract e branch-contract. (2) TODO permanece no plano até a branch da missão, sem esconder mudanças da base, e o cenário TICKET fica explícito em commands/sdd-plan.md:321–326. (3) CRLF verificado no sensor direto em tests/check-gates.sh (controle CRLF). (4) Destino adiado com hífens consecutivos verificado em tests/check-gates.sh:5225–5233. (5) Assinatura local desativada no fixture, com controle em tests/check-todo.sh:1092–1119,2944–2953. Os três últimos reparos vieram de e194d452.
review-disposition review 6130943572 d7896b4718e71a1e371bea30249504a2bca430f1 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 A regra de autoria preserva a proibição e o diagnóstico específico cobre o pipe no Check vinculado. tests/check-gates.sh confirma a recusa, e a leitura tolerante do runner permanece.
review-disposition review 6160760383 5f9343d0f8c10f5f506af881f88092191d81b9d6 79ef80a785915941cd506c962fc55e931c9e9ca3 O filtro compartilhado distingue comentários inline de marcadores literais e encerra o contexto nos limites do parágrafo. O autoteste de checkpoint cobre comentário válido e trecho de código multilinha. O teste de riscos confirma as declarações visíveis após o título e o trecho literal. As sondas estáticas confirmam as continuações de lista e parágrafo e a contagem de colunas. O controle de tabela também distingue o separador no bloco do separador recuado como código. Os controles distinguem a tabela no item da lista da continuação que omite o recuo.
review-disposition thread PRRT_kwDOT4v71c690KFH 74270e59384a75534527ea47228a58e6f8d7105b da6e7c374de82d1312e00dc6e4c500355d93b6c0 O novo aceite exige validação estrita antes do prompt e depois do checkout, antes de gravar. tests/check-gates.sh:5203–5223 distingue ausência legada de recusa estrita. branch-contract.log comprova recusa específica após troca e aprovação inalterada. Não se impôs classificação de proveniência a gate_PLAN.
review-disposition comment PRRC_kwDOT4v71c8AAAABG3AHuA 6c26dfdcd7d85c33a2682612a7c479ce47006f0d da6e7c374de82d1312e00dc6e4c500355d93b6c0 O pedido de distinguir todo plano novo no gate_PLAN excede a decisão do dono. O próximo sdd approve exige a declaração antes do prompt e após trocar de branch. tests/check-gates.sh distingue recusa estrita da leitura do plano já aprovado.
review-disposition thread PRRT_kwDOT4v71c690KFR 5bc14595f49711f6fc16780a3ad3d5ca47d0c626 da6e7c374de82d1312e00dc6e4c500355d93b6c0 commands/sdd-plan.md:321–326 conserva a proposta no plano e não altera o TODO da base. Materialização só na branch da missão, depois de YES, ou depois que TICKET a nomear. As duas guardas de alterações externas permanecem em bin/sdd:10438,10535.
review-disposition thread PRRT_kwDOT4v71c690KFb c500f17119abb6cca6040eb72e22a0d019961233 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce O leitor direto normaliza CR antes dos delimitadores. tests/check-gates.sh (controle CRLF) no head atual mede o sucesso estrito e a recusa diagnóstica sem 01-plano.md, conforme correção e par histórico fix-r3-crlf.
review-disposition thread PRRT_kwDOT4v71c690KF4 b09632d6771a23b4a6d9bf6bedcae0da1765337e e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce A restrição de destino adiado coincide com a gramática do runner. tests/check-gates.sh:5225–5233 no head atual aceita hífens consecutivos e recusa destino incompleto. A evidência histórica está no par fix-r3-deferred.
review-disposition thread PRRT_kwDOT4v71c690KF_ 0fce7e4e1a9f5bb083eef469eef09aa78a814760 e194d45202ab1e2bda1cb0c1ac28a46fbb8dd9ce Fingerprint atualizado após registro de resolução. tests/check-todo.sh:1092–1119,2944–2953 desliga a assinatura só no repo do fixture antes dos quatro commits. O controle de assinatura global incompatível alcança 12 probes em r5-content-suite.log:49.
review-disposition thread PRRT_kwDOT4v71c6-CPH8 0be082469d124a6e76a1e77f2d4678ef9cb92493 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 O vínculo preserva a rejeição de pipe e agora identifica a linha e o pipe escapado. Controle antes e depois em tests/check-gates.sh. O CodeRabbit registrou o aceite do reparo no primeiro comentário em a2f55f20.
review-disposition comment PRRC_kwDOT4v71c8AAAABG3BBbg cc405c73b6a6d7711ede78f5466b2796e6aa2250 a2f55f2067f7c329301047e3ef8bdf0038b04ea8 O controle de tests/check-gates.sh exige diagnóstico do Check vinculado com pipe escapado. O validador continua recusando a célula, com a gramática preservada.
review-disposition review 6168458465 d837ca97ab310bcd272037cbc7296d7ae4050266 4343874ecc769efecd2f2c1cec7df886fb1b9886 O corpo registra o recibo da R16. O P2 associado está tratado na disposição da thread PRRT_kwDOT4v71c6_HMon. A ADR 0028 exige arquivo regular na projeção; o sensor e docs/pipeline.md agora orientam citar diretamente o destino regular. A fixture projected_fixture comprova arquivo regular aceito, link interno aceito pelo modo local e o mesmo link recusado com orientação pela projeção.
review-disposition thread PRRT_kwDOT4v71c6_HMon 55498fe20f7b1f807da5b88029310e02ea3fcac4 4343874ecc769efecd2f2c1cec7df886fb1b9886 O relato reproduz a diferença entre --anchors, que mede o checkout e aceita um alias interno, e --projected-merge, que exige o caminho do arquivo regular na árvore de mescla pela ADR 0028. O diagnóstico de projeção e docs/pipeline.md orientam citar o destino regular no TODO. projected_fixture confirma o caminho regular verde, o alias interno verde no modo local e a recusa orientada na projeção. A seleção de modos do Git e a checagem de contenção permanecem preservadas.
