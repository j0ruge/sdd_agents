---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 21
status: done
sessao: 01a26088-a1ab-74d3-a2e7-211a94d981b6
data: 2026-12-10 12:54
gate: No HEAD limpo `074596e12aaa65433a76657730383155969f41c0`, o replay integral de `bash /home/joruge/repos/sdd_agents/tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` saiu 0 em 2129 s com 8 Checks verdes. A execução independente de `tests/run-all.sh` saiu 0 em 1302 s nas 21 etapas e encerrou com `suite green`. Três casos opcionais do adaptador Codex ficaram `skipped`. Gate de notas abaixo do mínimo em Code Quality (Zen), Type Safety, Error Handling, Security, Test Coverage e Overall.
reviewed_head: 074596e12aaa65433a76657730383155969f41c0
---

# Review — rodada r21 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

Revisão integral do HEAD publicado no PR 559. Os oito Checks e as 21 etapas da suíte nominal passaram.
Dois controles focais falharam sob as flags do catálogo de mutação, sem alterar o código.
A leitura identificou divergências na admissão e na validação da prova. Os pilotos conservam recibos locais. A nota geral é **C**.

## Nota da rodada

O checkout estava limpo no início e após as medições. Fixei o SHA com `git rev-parse HEAD` e conferi o PR antes e depois dos comandos. Rodei o sensor instalado com `bash /home/joruge/repos/sdd_agents/tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` a partir do checkout da missão. As oito células foram inspecionadas e executadas em replay integral explícito. O checkpoint ativo não declara insumos para reúso, e o sensor não emitiu registros reutilizáveis. O rc agregado foi 0 em 2129 s.

| Check | Decisão | Esperado | Observado | rc |
|---|---|---|---|---|
| I1 | executed | `0 1` | `0 1` | 0 |
| I2 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | executed | `0 1 1` | `0 1 1` | 0 |
| R2 | executed | `0 1 1` | `0 1 1` | 0 |
| R3 | executed | `ok findings baseline matches the open count` | `ok findings baseline matches the open count` | 0 |
| R4 | executed | `0 1 1` | `0 1 1` | 0 |
| R20 | executed | `0 1` | `0 1` | 0 |

A suíte configurada em `.sdd/config.sh`, `tests/run-all.sh`, teve execução própria em Bash no mesmo SHA, em paralelo ao replay. As duas medições usaram stdin de `/dev/null` e retiraram `PHASE_ENGINE` e `CODEX_PHASE_MODEL` do ambiente. A suíte percorreu 21 etapas, saiu 0 em 1302 s e encerrou com `suite green`. O adaptador marcou três cenários nativos opcionais como `skipped`.

Os recibos da r21 estão no estado local da campanha `l5e-publish.w3yLP5UO`. O SHA-256 de `review.r21-checks` é `bedc2846b0ce5dd92edc38c48fb6d4dbb231742f428479ffbe8990d8534f6e17`. O de `review.r21-suite` é `4f93304507bb067b25573885b1ce9e412c8d7953c6c5c5f1ba3d5745ee730c85`. O worker registrou sua própria execução nominal anterior em `review.pre-suite`, também com 21 etapas e rc 0. Os controles focais constam em `review.r21-mut-codex` e `review.r21-mut-worker` com rc 1 independente para cada sensor.

## Escopo e evidência

A integração 8e4d1e54 entrou depois da r20. O leitor oficial selecionou revisão integral. O diff parte de 41d29ce4efdd6621a154872119db3fbfecb75ddc, base main do PR 559, e cobre 56 arquivos em 85 commits, com 6.581 adições e 71 remoções. A verificação do PR retornou OPEN e MERGEABLE no SHA revisado. O merge conciliou a contagem de achados. O Check R3 voltou a confirmar a contagem no baseline do SHA publicado. A análise cobre o runner, o worker, os sensores e a documentação do fluxo. [PR 559](https://github.com/j0ruge/sdd_agents/pull/559) · [ADR 0029](../../adr/0029-selective-review-check-replay.md).

### Detecção de credenciais

| Arquivos | Linhas adicionadas | Scanners | Ocorrências | Erros | Resultado |
|---|---|---|---|---|---|
| 56 | 6.581 | Regex e Gitleaks | 0 | 0 | PASS |

### Vínculos de risco

O comando integral `bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0. Os vínculos abaixo foram conferidos contra as asserções que os Checks exigem. [Plano](01-plano.md#riscos-e-não-feitos).

| Linha | Check | O que a asserção mede |
|---|---|---|
| 81 | I1 | O selftest mede a seleção com testemunha por ID. O piloto separado registrou 10 execuções integrais e 9 seletivas, com R1 e R2 nos dois grupos e os mesmos vereditos. O material bruto existe localmente. A publicação do bundle e dos recibos continua pendente. |
| 82 | I1 | A fixture muda célula, esperado, declaração, insumo lido pelo script, nome do arquivo, configuração, leitor, sensor e ambiente. Ela exige replay quando a identidade muda. A marca não exercita a admissão de uma declaração em comentário inline multilinha nem verifica o SHA durante a execução de uma célula. |
| 83 | I2 | A fixture usa três rodadas e um contador de execuções, exige a origem da primeira e reexecuta I1 se a prova intermediária faltar, divergir ou tiver sido editada. |
| 84 | I2 | A fixture exige o diagnóstico de I2, Check rc 1 e suíte rc 0. A asserção de conclusão da suíte no auxiliar da fixture pode ler um log anterior e o rc do runner fica só no diagnóstico. |
| 85 | I2 | A fixture do worker exige o status e o recibo no SHA publicado, recusa evidência de outro SHA e mantém a integração barrada por um Check vermelho com `local/ci` verde. |
| 86 | I3 | O contador cobre oferta válida e rejeição por ausência, log, modo, comando, SHA, árvore e ferramenta. R1 acrescenta bytes e permissões efetivos. Falta exercer a coordenação com um dono de checkout ativo. O controle focal sob as flags de mutação falhou nas duas fixtures. |
| 87 | I3 | O worker executa `review-ci` no SHA publicado com prova local reutilizável presente na fixture, observando suíte, status e recibo independentes. |

### Qualidade, cobertura e documentação

| Superfície | Evidência |
|---|---|
| Runner e worker | `bash -n bin/sdd` e `bash -n bin/sdd-worker` retornaram 0. A suíte nominal exerce produção, consumo, fallback e integração no SHA exato. A admissão do checkout e a identidade do diretório de missão ficam sem cobertura nominal. |
| Replays | I1–I3 medem seleção, cadeia e suíte. R1 mede deriva efetiva. R2 mede grafias equivalentes. R3, R4 e R20 conferem a entrada única do baseline e o tratamento de comentários. |
| Pilotos | Os resultados resumidos de I1 e I3 são verificáveis no host pelos hashes registrados. O leitor do PR tem acesso aos resumos e fica sem os artefatos de reprodução. |
| Documentação de contrato | O ADR, o pipeline, o chapéu e seu espelho documentam a execução integral e o reúso. O bloco executável diverge da própria instrução sobre suíte vazia. As pendências de r19 e a nota de R3 ainda descrevem estado anterior no handoff. |

### Código sem uso

A busca no repositório encontrou entradas e consumidores para `review-suite` e suas quatro rotas internas, para o leitor de provas dos Checks e para `--findings-baseline`. A opção antiga de leitura de linhas aparece nos registros históricos. Nenhum símbolo introduzido foi apontado como órfão na varredura; o acervo preexistente ficou fora dela.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O produtor de prova passa fora da coordenação do checkout e o worker perde o caminho canônico da missão antes de resolver a execução. |
| Type Safety | B | Os leitores discordam sobre a forma canônica do SHA e o consumo da prova admite stdout normalizado vazio. |
| Error Handling | C | A prova pode preceder a validação final e os caminhos de comando vazio e falha de emissão sinalizam sucesso indevido. |
| Security | B | O pré-scan encontrou zero credenciais e a análise apontou riscos à integridade da prova local na admissão e na validação. |
| Performance | A | Os pilotos registram um Check e uma chamada integral evitados, com replay conservador quando a evidência fica incompleta. |
| Test Coverage | C | Os dois controles focais sem mutação falharam com as flags do catálogo e a fixture de rodadas pode aceitar log anterior. |
| Documentation | B | Os artefatos de reprodução dos pilotos ficam fora do alcance do leitor do PR e o handoff ainda exibe uma pendência superada. |
| **Overall** | **C** | O resultado nominal convive com falhas na prova seletiva, na coordenação da suíte e nos controles que sustentam a revisão. |

## Achados da rodada

O inventário do worker registrou duas reviews sem pedido ativo de alterações e 18 threads abertas com um comentário cada. A review do Copilot é informativa. O corpo do CodeRabbit referencia as 18 threads e acrescenta um comentário próprio. O inventário conferido tem SHA-256 `308c30b6557cb9d4044a43d162fd6a38c12176c06d42cc91375a850408ebf761`.

| Review | Fingerprint | Veredito |
|---|---|---|
| [Copilot 6282219992](https://github.com/j0ruge/sdd_agents/pull/559#pullrequestreview-6282219992) | `7410ef58774491391356f3e47346a6e93b0330f2` | O corpo no SHA `213fd3e71be45c87bee1ed2100c6ef79a9f395fe` informa falta de cota. A review traz zero achados de código e nenhuma aprovação. |
| [CodeRabbit 6282477262](https://github.com/j0ruge/sdd_agents/pull/559#pullrequestreview-6282477262) | `956ec057212becf64af07499a771f2652933f4ee` | Está no HEAD revisado. Os 18 apontamentos inline estão abaixo. O comentário adicional sobre portabilidade dos logs segue aberto. |

review-disposition review 6282219992 7410ef58774491391356f3e47346a6e93b0330f2 213fd3e71be45c87bee1ed2100c6ef79a9f395fe Registro informativo de cota esgotada no corpo da própria review 6282219992. Zero achados de código e zero aprovação.

| # | Severidade | Thread e fingerprint | Evidência e direção |
|---|---|---|---|
| 1 | HIGH | `PRRT_kwDOT4v71c7CY-gd` · `a23dab946795d220f7e13e3a62701db6feada73e` | A entrada `_review-suite-produce` despacha antes de `coordination_enter`. O worker usa verificações pontuais de SHA e árvore, enquanto o dono da execução pode modificar o checkout durante a suíte. A ausência de exclusão está comprovada pelo fluxo. A eventual leitura de estado transitório segue sem ensaio. Proteger a produção pela admissão existente e verificar que descendentes autorizados preservam a REVIEW do dono. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443867) · [Runner](../../../bin/sdd#L13991). |
| 2 | HIGH | `PRRT_kwDOT4v71c7CY-h4` · `e7980aff0a632352c60f8f024fe1e02ea23824d9` | A execução integral exige stdout normalizado não vazio. O seletor emite o registro antes dessa validação, e `review_record` só exige igualdade entre esperado e obtido e rc 0. Os dois predicados divergem quando os valores normalizados são vazios. Validar o mesmo requisito ao consumir uma prova e preservar a medição inválida como diagnóstico. Conclusão por leitura de ambos os ramos. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443996) · [Validação](../../../tests/check-checkpoint.sh#L2094) · [Execução](../../../tests/check-checkpoint.sh#L2306). |
| 3 | HIGH | `PRRT_kwDOT4v71c7CY-i4` · `ec49d60f81c793fc458c24206319368985ceb57d` | O controle focal sem alteração no código, com `SDD_MUTANT=1` e `SDD_MUTANT_FIRST` vazio, saiu 1 em `tests/check-codex-runner.sh` com `FAIL valid: selected suite source`. O produtor recusa a flag, e a fixture espera reúso. Isolar as flags só no subprocesso que simula essa execução nominal. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444090) · [Fixture](../../../tests/check-codex-runner.sh#L582) · [Controle](../../../tests/check-mutation.sh#L9492). |
| 4 | HIGH | `PRRT_kwDOT4v71c7CY-jB` · `bcd386f76adfd99b8d778a66c64a7e8d00c36962` | O controle focal sem alteração no código, com as mesmas flags, saiu 1 em `tests/check-worker.sh`. O produtor registrou rc 0 e a fixture parou em `worker measures review integration on the exact PR head` por não receber a oferta exigida. Isolar as flags só na fixture nominal e conservar a recusa do produtor e o fail-fast externo. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444107) · [Fixture](../../../tests/check-worker.sh#L2068). |
| 5 | MEDIUM | `PRRT_kwDOT4v71c7CY-gn` · `4eb4a59ffdfae14dc153df05e6f7f81fb7355a37` | O worker canonicaliza a entrada e perde o caminho ao transmitir só o basename. O runner resolve esse nome em outro ponto, pelo diretório configurado e com busca por correspondência parcial. A fixture de R2 confirma grafias equivalentes. Falta comparar a entrada canônica com a missão efetivamente resolvida antes da execução. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443883) · [Worker](../../../bin/sdd-worker#L1630) · [Resolução](../../../bin/sdd#L356). |
| 6 | MEDIUM | `PRRT_kwDOT4v71c7CY-iX` · `38dfc227937d71e9e73fc431cc0d252f2c6a82d8` | O seletor fixa `REVIEW_HEAD` no começo. Os controles antes e depois da célula comparam o manifesto, que não carrega o SHA do checkout. Uma mudança de SHA pode passar despercebida se os insumos coincidirem. Validar o SHA fixado antes do reúso e após a execução, recusando a atribuição quando ele divergir. A janela foi identificada por leitura. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444042) · [Captura](../../../tests/check-checkpoint.sh#L2049) · [Registro](../../../tests/check-checkpoint.sh#L2305). |
| 7 | MEDIUM | `PRRT_kwDOT4v71c7CY-hz` · `b3104632483106877bc28d5a83462ce04c3cb7e7` | O leitor de declarações só verifica estados de cerca e comentário de bloco antes de procurar um opt-in. O parser usa `inline_close_row` para a continuação de comentário inline, estado ausente dessa guarda. O leitor precisa respeitar a classificação de Markdown antes de admitir um opt-in. Esta conclusão vem da leitura dos predicados. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443989) · [Declaração](../../../tests/check-checkpoint.sh#L1957) · [Parser](../../../tests/check-checkpoint.sh#L1383). |
| 8 | MEDIUM | `PRRT_kwDOT4v71c7CY-gV` · `6178aed2e880fb9d90fdf81239720ffb26b4151a` | Em Bash, avaliar um comando vazio devolveu rc 0. O bloco do chapéu grava `suite_source=executed` antes dessa avaliação, embora a instrução peça `unconfigured`. O fallback do produtor também devolve rc 0 sem suíte quando a configuração está vazia. Tratar esse estado de forma explícita nos dois caminhos, conservando os resultados independentes. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443855) · [Chapéu](../../../agents/sdd-reviewer.md#L70) · [Produtor](../../../bin/sdd#L14869). |
| 9 | MEDIUM | `PRRT_kwDOT4v71c7CY-ii` · `9362236efdbb15f495ea5172eb4947ca7ec9c121` | O auxiliar limpa prompt e contadores e mantém os arquivos de veredito, Checks e suíte. A asserção de conclusão lê texto do log sem vinculá-lo à rodada. Limpar os artefatos de medição antes de cada execução e exigir o testemunho da suíte no SHA corrente. O fluxo nominal atual regrava os arquivos. A lacuna é a capacidade do teste de detectar uma regressão. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444061) · [Fixture](../../../tests/check-codex-runner.sh#L505). |
| 10 | MEDIUM | `PRRT_kwDOT4v71c7CY-hc` · `94af8c7c78b335529cfcc2d6735a8ef7c339718f` | O bundle local é legível, declara `6de9a41eefe34bb2951a7f3b9904113c07767d9c` e o pré-requisito `004c06c65290ca024722ce0aea6e48466f2b663d`, e seu SHA-256 e os dos cinco logs conferem. O endpoint de commits respondeu HTTP 422 para o SHA reconstruído. Os quatro arquivos do instrumento podem ser recuperados do commit `e0f69ebc`, com SHA-256 idênticos aos registrados. O bundle e os logs ficam fora do checkout publicado. Documentar como recuperar o instrumento e disponibilizar a reconstrução e a evidência revisada em local acessível ao leitor do PR. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443960) · [Registro I1](record-I1.md#reconstrução-e-controle). |
| 11 | MEDIUM | `PRRT_kwDOT4v71c7CY-ho` · `5fab9bcd204634cf6d63b092199f29b13d4e1c6e` | O script pareado foi encontrado localmente e os hashes dos três recibos coincidem. O script e os logs não estão na árvore publicada. O endpoint de commits respondeu HTTP 422 para o SHA pareado `eb472acf676865bfccffb0989c61cfb9fa5ef972`. Um bundle incremental local foi validado para esse HEAD com pré-requisito `4cb15156cd8b4d0c2d59887de47244791d851ce3`. Disponibilizar a reconstrução, o script e os recibos revisados com a calibração da janela concluída. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443977) · [Registro I3](record-I3.md#comparação-real-após-isolar-a-fixture). |
| 12 | LOW | `PRRT_kwDOT4v71c7CY-gy` · `68f3defb5d3e9ab615bc95877b0fc144e1d3d1fc` | O produtor pode escrever a oferta antes de a última checagem do worker devolver o rc. O fluxo oficial descarta a saída de chamada malsucedida e o consumidor recalcula o contexto. A inconsistência do CLI permanece. Liberar o stdout só depois da última checagem, preservando stderr e sucesso sem bloco. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443899) · [Worker](../../../bin/sdd-worker#L1637) · [Comando](../../../commands/sdd-worker.md#L636). |
| 13 | LOW | `PRRT_kwDOT4v71c7CY-iL` · `2ee2f9696c0acbc7259b1617e0912ab22c2e3b9c` | Uma falha do jq pode deixar a linha de decisão e suprimir o registro com rc 0 da emissão. Uma sonda do limite de argumentos executou `true` com 100 bytes e obteve `E2BIG` com 140.000 bytes, sem executar o seletor. Transmitir campos extensos por fluxo de dados e diagnosticar a perda da prova sem substituir o veredito do Check. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444028) · [Emissão](../../../tests/check-checkpoint.sh#L2170). |
| 14 | LOW | `PRRT_kwDOT4v71c7CY-it` · `f4583c3cf1cccbdf6cea25af6f510c677f4b2bac` | O auxiliar captura e imprime `run_rc` e só exige o rc do Check e da suíte no arquivo da fixture. O runner retorna 0 quando atinge o limite de fases. Os logs nominais exibem `runner_rc=0`. Falta asserir esse resultado para detectar uma regressão. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444074) · [Fixture](../../../tests/check-codex-runner.sh#L505) · [Runner](../../../bin/sdd#L11463). |
| 15 | LOW | `PRRT_kwDOT4v71c7CY-iA` · `ba95bdd8be465d9ea965dfa2f1892a3554dfbca4` | O runner retira aspas e resolve o SHA de origem. O leitor seletivo exige um valor literal igual ao SHA completo, embora cheque a unicidade do campo. Um formato que o primeiro admite pode forçar replay. Manter a unicidade e adotar a mesma resolução ou declarar a restrição de portabilidade. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874444007) · [Leitor do runner](../../../bin/sdd#L14548) · [Seletor](../../../tests/check-checkpoint.sh#L2110). |
| 16 | LOW | `PRRT_kwDOT4v71c7CY-g-` · `0f88319561ad4fcf4ecd1167bdee9d6166bf37b4` | O boot do EXEC já aponta para R20 no commit `ddfb910a`. A seção de pendências ainda pede a decisão anterior a r20, que registrou nenhuma pendência humana. A nota do risco de R3 na linha 268 também atribui à sonda o vínculo literal retirado em R20. Atualizar ambas as passagens preservando a referência histórica. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443913) · [EXEC](20-handoff-exec.md#L262) · [r20](40-review-r20.md#pendências--decisions-for-a-human). |
| 17 | LOW | `PRRT_kwDOT4v71c7CY-hN` · `6bcf8982f892bccf38b8117b932a1278cb25918b` | A mesma expressão de `boot_notes_tail` leu R19 como o último evento elegível. As linhas novas de R20 e DOCS, em 919–920, são parágrafos. Usar o prefixo de lista do contrato preserva ambos no próximo boot. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443940) · [Leitor](../../../bin/sdd#L3856) · [Notas](checkpoint-notas.md#L919). |
| 18 | LOW | `PRRT_kwDOT4v71c7CY-gJ` · `ad8e01c801a3fcfe0143f5e1ddf3d28fb9b8e4ef` | O replay sem parâmetro de missão executa tudo e emite zero registros reutilizáveis. A REVIEW integral com missão já registra medições quando o leitor da base seleciona `full`. O fallback integral explícito está documentado e pode exigir novo replay na rodada seguinte. A sugestão de preservar evidência dos Checks verificáveis nesse fallback é uma extensão de contrato a decidir. [Discussão](https://github.com/j0ruge/sdd_agents/pull/559#discussion_r4874443835) · [Chapéu](../../../agents/sdd-reviewer.md#L48) · [Sensor](../../../tests/check-checkpoint.sh#L2306). |
| 19 | LOW | Corpo da review `6282477262` · `956ec057212becf64af07499a771f2652933f4ee` · marcador `205544241a387d11a8e8cf12` | Conferi a existência e leitura dos seis logs citados em r16, r17 e r20. Os destinos Markdown são arquivos locais em `/tmp` e ficam fora do checkout publicado. O problema é a disponibilidade para o leitor do PR. Vincular evidência sanitizada durável ou declarar a guarda local junto aos comandos, SHAs e resultados reproduzíveis. [Corpo da review](https://github.com/j0ruge/sdd_agents/pull/559#pullrequestreview-6282477262) · [r16](40-review-r16.md#L22) · [r17](40-review-r17.md#L22) · [r20](40-review-r20.md#L34). |

Os achados de atribuição temporal e de admissão da prova foram examinados por leitura do código. A existência das guardas pontuais está demonstrada. As consequências que dependem de concorrência no checkout ainda exigem prova controlada de exclusão e estabilidade pelo executor. A revisão de código não reexecutou cenários adversariais.

## Incrementos de conserto (R<n>)

A rodada registra o relatório. Os itens 1 e 2 requerem consertos separados da coordenação e da validação de prova. Os itens 3 e 4 têm a mesma causa nas fixtures e precisam de controles verdes separados nos dois sensores. Os demais achados funcionais podem compor um lote com uma asserção por veredito. As lacunas de evidência e handoff seguem para atualização documental.

## O que virou incremento

As entregas anteriores `0da06123` e `6b659157` medem respectivamente a rejeição de deriva em bytes e modos e a aceitação de grafias equivalentes do diretório da missão. `fd03d2d50689b344316945f84e35bc41899ac510` levou R3 e R20 ao validador sobre dados. R4 continua validando duplicatas e comentário final. O merge `8e4d1e54` conciliou o baseline com a base do PR. [Checkpoint](checkpoint.md).

## O que foi refutado

- O boot ativo e o índice do EXEC já apontam para R20 e para os Checks ativos após `ddfb910a`. O item 16 trata das duas passagens remanescentes. [Boot do EXEC](20-handoff-exec.md#L161).
- Os bundles e logs locais continuam disponíveis. Os hashes confirmam os registros I1 e I3, e os seis logs históricos continuam legíveis no host. Os itens 10, 11 e 19 seguem abertos pela portabilidade. [Registro I1](record-I1.md) · [Registro I3](record-I3.md).

## Achados fora de escopo

A r20 registrou a deriva do alvo de um Check no backlog. R3 apontou para o baseline ativo neste HEAD e devolveu o veredito esperado. A r20 também registrou falha do controle do catálogo pela ausência de três guias do chapéu na cópia isolada. As falhas focais dos itens 3 e 4 surgem nas duas fixtures da missão, independentemente desse diagnóstico anterior. [r20](40-review-r20.md#achados-fora-de-escopo).

## Pendências / Decisions for a Human

A r21 tem vereditos inferiores aos da r20 em critérios estritos. A regra de regressão do chapéu encaminha ao dono a decisão sobre a retomada após os consertos. Os 18 apontamentos inline e o item adicional de CodeRabbit mantêm seu estado aberto. As respostas e resoluções dependem da entrega ou da refutação verificável por achado.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

- Proteger a execução da suíte pela coordenação do checkout e exigir a mesma regra de stdout na execução e no consumo do Check.
- Restabelecer os controles nominais das fixtures do worker e do runner em modo de mutação, mantendo a política de produção de provas.

**MEDIUM e LOW**

- Conferir identidade da missão, estabilidade do SHA, gramática dos marcadores, emissão atômica da oferta e estados da suíte.
- Fortalecer as asserções de rodada e publicar evidência reproduzível dos pilotos e das medições históricas.

**Prosa de forma**

Nenhuma.

_Custo da revisão. Skill codereview 2.30.1. Seis lotes de revisão por arquivo e uma varredura de referências em dois agentes gpt-6.1-terra, com 2–14 chamadas por lote de arquivo e 7 na varredura. A análise cruzada e as medições foram conduzidas nesta sessão._
