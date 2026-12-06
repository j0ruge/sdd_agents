---
missao: 20261130-sdd-delta-checks
titulo: A REVIEW reexecuta Checks afetados e reaproveita provas válidas dos Checks e do TEST_CMD
data: 2026-11-30
versao:
branch: feat/sdd-delta-checks
aprovacao: humano-2026-12-06
adr: docs/adr/0029-selective-review-check-replay.md
ddd: aplicado
risk_links: v1
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L5e
---

# Missão — Reaproveitar provas dos Checks e da suíte na REVIEW

## Problema (Gemba)

Na L5c, a primeira REVIEW levou 1.243 s sobre uma diferença de 40 arquivos. A segunda levou 2.663 s sobre uma diferença de 18 arquivos. O relatório da segunda rodada atribui 1.244 s à suíte de 21 etapas e 1.298 s ao replay dos dez Checks. O contrato de I2 exigia medir novamente todas as linhas `done`, inclusive em REVIEW delta. O intervalo entre o fim do EXEC anterior e a entrada em REVIEW foi de 1.284 s. São observações de uma missão. As rodadas tiveram trabalhos diferentes e seus tempos totais, sozinhos, não medem o ganho possível. Os SHAs, relatórios e comandos de conferência estão no plano.

## Métrica

Comparar o replay integral e o seletivo no mesmo HEAD da segunda rodada, no mesmo ambiente, com as mesmas células e a mesma exigência de suíte. O piloto só avança se os vereditos coincidirem, R1 e R2 executarem, e pelo menos um dos oito Checks reais anteriores deixar de executar por uma razão verificável. Registrar por modo os IDs, contagens, decisão e motivo por Check, duração dos Checks, duração da suíte e tempo de rodada. Publicar a diferença observada, inclusive se o tempo total aumentar. O critério de economia é execução real evitada, sem meta percentual de tempo. Em um ensaio separado, manter a seleção de Checks fixa e comparar a REVIEW com e sem o reúso do `TEST_CMD` no mesmo SHA. Contar invocações integrais em cada modo, medir a duração e exigir o mesmo veredito, com pelo menos uma repetição comprovadamente evitada.

## Resultado esperado

A primeira REVIEW e o replay integral explícito executam todas as linhas `done`. Em reiteração, o revisor usa a base validada por `sdd review-base` e pode reaproveitar um verde cuja execução original, passagens intermediárias e insumos completos continuem verificáveis. Um Check novo, afetado ou incerto executa. O relatório identifica o que rodou, o que foi reaproveitado e por quê. Um Check obrigatório que diverge aparece no resultado agregado. O revisor registra a prova do `TEST_CMD` mesmo quando um Check diverge. Pode reaproveitar uma execução integral concluída e verde do dono da rodada quando a prova confirmar o mesmo SHA, comando e ambiente efetivos. Sem essa comprovação, roda a suíte integral. A integração exige execução independente do `TEST_CMD`, `local/ci` e o recibo no HEAD exato do PR.

## Fora de escopo

Mudanças na L5c, na fila ou na delegação da campanha ativa. A L5e mantém sua posição na fila assinada. Também ficam fora cache global, catálogo de dependências, interpretação de Bash arbitrário, seleção interna de etapas de `TEST_CMD`, reúso da suíte entre SHAs, alterações nos critérios de `pr-ready` e migração de checkpoints históricos. A execução usa fixtures benignas e testes nominais.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem questão de escopo em aberto | ✅ | Quatro decisões registradas abaixo. A terceira foi atualizada em 02/12 para incluir o `TEST_CMD`. |
| b | Kaizen e DDD | ✅ | As duas tabelas identificam a prova, o dono e a fronteira de cada decisão. |
| c | Autocontenção | ✅ | O plano contém a precedência, os dois HEADs históricos, o primeiro candidato, como produzir prova fresca, os comandos de aceitação e a condição de parada. |
| d | Checks vermelhos no HEAD integrado | ✅ | Três Checks pendentes medidos sobre `34de0bba`, com as fixtures saudáveis e as marcas novas ausentes. Forma e vínculos de risco válidos. O extrato de aceite guarda os resultados por ID. |
| e | Versão confirmada ou Jira desabilitado | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR alocado | ✅ | `docs/adr/0029-selective-review-check-replay.md` alocada e vinculada à missão. O sensor de ADR passou em PLAN. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Checkpoint, relatórios, contrato e log reais da L5c, com SHAs no plano. |
| K2 | Problema com métrica | ✅ | Menos execuções no mesmo HEAD com vereditos iguais. Tempo de Checks e de suíte medidos separadamente. |
| K3 | Desperdício | ✅ | O piloto dos Checks exige evitar ao menos uma execução real. O da suíte exige evitar uma invocação integral duplicada. |
| K4 | Fatiamento | ✅ | I1 prova seleção e viabilidade. I2 integra os Checks à REVIEW. I3 mede o reúso da suíte e sua fronteira com a integração. |
| K5 | Check por artefato | ✅ | Os Checks exigem rc da suíte de teste e presença da asserção nominal da entrega. O piloto conserva também as medições brutas. |
| K6 | Jidoka | ✅ | Incerteza executa. Divergência permanece visível. Piloto dos Checks sem economia interrompe o lote. Piloto da suíte sem ganho bloqueia I3. |
| K7 | Padronização | ✅ | Fixtures executáveis, contrato do revisor, templates e documentação acompanham a implementação. |
| K8 | Registro | ✅ | DOCS deve registrar os números medidos e os limites no `KAIZEN_LOG.md`, citando a missão. |

## Checklist DDD (`ddd`) — condicional

| # | Aspecto | Status | Aplicação |
|---|---|---|---|
| D1 | Linguagem | ✅ | Check, incremento, rodada, `reviewed_head` e recibo conservam seus significados no kit. |
| D2 | Identidade | ✅ | A missão e o ID identificam a linha. O HEAD identifica o código medido. A célula, o esperado e o contrato identificam o que foi medido. |
| D3 | Fronteiras | ✅ | `review-base` decide a base. O sensor decide por Check. O runner ou o worker atesta a suíte da rodada. O worker julga a integração. |
| D4 | Invariantes | ✅ | Toda decisão de reúso chega a uma execução verde original. Cada passagem de um Check precisa de prova válida. A suíte só é reutilizável no mesmo SHA e contexto efetivo. |
| D5 | Donos | ✅ | O autor do Check declara os insumos, o revisor inspeciona a célula e a declaração, o sensor produz o resultado, o executor corrige uma divergência. |
| D6 | Compatibilidade | ✅ | Check ou rodada sem o novo contrato continua executável pelo fluxo integral. |

## Decisões do grill (não re-litigar)

1. Question f00a087c67b440afb36be31001079167
   - question: Que prova de economia deve autorizar a implementação do modo seletivo? Na REVIEW 2 da L5c, a suíte de 21 etapas levou 1.244 s e o replay dos dez Checks levou 1.298 s. R1 e R2 eram novos e precisavam executar. A oportunidade de reúso estava entre I1 e I8.&#10;&#10;A) Exigir economia demonstrada em pelo menos um Check real da L5c (recomendada). Após a integração e o rebase, começar o piloto em uma cópia isolada do par de rodadas. Identificar pelo menos um Check entre I1 e I8 cujos insumos completos possam ser comprovados. Comparar os dois modos no mesmo HEAD, registrar contagem e tempo e exigir que o seletivo execute ao menos um Check a menos, com o mesmo veredito e a mesma exigência de suíte. Se nenhum Check real se qualificar, registrar o motivo e devolver a decisão ao dono antes de ampliar a implementação.&#10;&#10;B) Aceitar a economia demonstrada em uma fixture benigna com oito Checks anteriores e dois novos. Usar os Checks reais da L5c para documentar quais exigiriam replay. A missão pode seguir mesmo que todos os dez reais precisem executar.
   - answer: (other: A) Exigir economia demonstrada em pelo menos um Check real da L5c (recomendada). Após a integração e o rebase, começar o piloto em uma cópia isolada do par de rodadas. Identificar pelo menos um Check entre I1 e I8 cujos insumos completos possam ser comprovados. Comparar os dois modos no mesmo HEAD, registrar contagem e tempo e exigir que o seletivo execute ao menos um Check a menos, com o mesmo veredito e a mesma exigência de suíte. Se nenhum Check real se qualificar, registrar o motivo e devolver a decisão ao dono antes de ampliar a implementação.)

2. Question f5853febc51f4c58a9c0ac793920d423
   - question: Na terceira REVIEW, como tratar um Check que executou na primeira rodada e foi reaproveitado na segunda? Essa escolha define que evidência o sensor precisa guardar por Check.&#10;&#10;A) Exigir execução na rodada imediatamente anterior (recomendada). Se a segunda rodada reaproveitou o Check, a terceira o executa novamente. O sensor precisa consultar apenas uma rodada e pode distinguir diretamente quais resultados foram medidos no HEAD que o \`sdd review-base\` validou. O piloto entre a primeira e a segunda rodada continua medindo todo o ganho previsto.&#10;&#10;B) Permitir reúso em rodadas consecutivas. A terceira pode reaproveitar o Check se o sensor conseguir rastrear o verde até a execução original e comprovar a validade de cada passagem, inclusive a da segunda para a terceira. Qualquer lacuna obriga a executar. Essa opção pode poupar mais execuções em missões com três ou mais rodadas e exige testar a cadeia de evidências.
   - answer: (other: B) Permitir reúso em rodadas consecutivas. A terceira pode reaproveitar o Check se o sensor conseguir rastrear o verde até a execução original e comprovar a validade de cada passagem, inclusive a da segunda para a terceira. Qualquer lacuna obriga a executar. Essa opção pode poupar mais execuções em missões com três ou mais rodadas e exige testar a cadeia de evidências. Priorize revalidar contra a prova original referenciada e o conjunto completo de insumos, sem armazenamento global nem uma abstração nova para a cadeia.)

3. Question 5856295835fc4f8b86e7b8b476658232
   - question: Esta missão deve otimizar também a chamada de \`TEST\_CMD\` feita pelo revisor? Na L5c, o revisor roda a suíte para preencher o campo \`gate:\`. Na integração, \`sdd-worker review-ci\` executa o \`TEST\_CMD\` configurado em uma cópia limpa do HEAD do PR e publica \`local/ci\` nesse SHA.&#10;&#10;A) Limitar a mudança aos Checks do checkpoint (recomendada). O revisor continua executando \`TEST\_CMD\`, inclusive quando um Check do delta falha. Isso permite atribuir a diferença medida no piloto à seleção de Checks. A suíte e o recibo seguem obrigatórios no HEAD exato do PR.&#10;&#10;B) Permitir que o revisor aproveite uma execução de \`TEST\_CMD\` quando já existir prova do mesmo SHA, do produtor autorizado e da cobertura integral do comando configurado. O piloto mede esse ganho separadamente. Se a prova faltar, o revisor roda a suíte, inclusive quando o delta falha. A integração continua exigindo \`local/ci\` e recibo no HEAD exato do PR.
   - answer: (other: B) Incluir o reúso de \`TEST\_CMD\` na REVIEW por solicitação do dono em 02/12/2026. A decisão inicial A limitava a missão aos Checks. Reaproveitar uma execução integral e verde do mesmo SHA e contexto efetivo, atestada pelo produtor autorizado da rodada. Sem prova válida, executar a suíte integral, inclusive quando o delta falhar. Medir o ganho separadamente dos Checks. A integração conserva execução independente da suíte, \`local/ci\` e recibo no HEAD exato do PR.)

4. Question d60ad1c174e145bf83cb3780055b0d75
   - question: No piloto, que comparação deve invalidar a prova quando muda um arquivo compartilhado? Entre as duas rodadas reais da L5c, \`bin/sdd\` mudou. Ele contém tanto o leitor que determina a base da REVIEW quanto funções de outras fases. A escolha pode decidir se algum dos oito Checks anteriores é reaproveitável.&#10;&#10;A) Comparar arquivos inteiros por padrão e admitir uma exceção comprovada para um leitor compartilhado (recomendada). Se o arquivo mudar, o reúso só vale quando for possível verificar que o leitor efetivamente usado, suas dependências transitivas e a forma de invocá-lo continuam idênticos. Isso também exige inspecionar os efeitos do carregamento do arquivo. Qualquer dúvida manda executar o Check. O piloto começaria pela comparação de arquivos inteiros e só usaria a exceção se ela fosse necessária para demonstrar o ganho real.&#10;&#10;B) Comparar sempre os arquivos inteiros. Qualquer alteração em um arquivo que participe do contrato de confiança invalida os Checks que dependem dele. A regra é mais simples. Se ela impedir todo reúso no par real da L5c, o piloto registra o resultado e volta ao dono.
   - answer: (other: B) Comparar sempre os arquivos inteiros. Qualquer alteração em um arquivo que participe do contrato de confiança invalida os Checks que dependem dele. A regra é mais simples. Se ela impedir todo reúso no par real da L5c, o piloto registra o resultado e volta ao dono. O conjunto é por Check e inclui apenas os insumos realmente necessários e provados, mais a identidade do ambiente e do mecanismo de evidência quando relevantes. No piloto, prefira um Check que não dependa de bin/sdd se a prova confirmar independência.)

## Pendências para o humano

Se um piloto não demonstrar economia no caminho real, registrar o resultado e devolver a decisão do incremento correspondente ao dono. A L5e já integra a fila assinada. A aprovação regular é posterior à alocação do ADR e à verificação na base integrada.
