---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: REVIEW
rodada: 5
status: done
data: 2026-12-21 18:13 -0300
reviewed_head: 1ef4156197b4189df31ea568d7774b5d7a9ba8e0
gate: "No SHA 1ef4156197b4189df31ea568d7774b5d7a9ba8e0, TEST_CMD tests/run-all.sh executado independentemente com rc 0 e os doze Checks executados com rc agregado 0. A suíte concluiu 23 etapas e 1040 âncoras válidas. A árvore seguiu limpa. A célula R3 ainda aceita comandos de posse incorretos nas duas instruções do manual."
---

# Review — rodada r5 — Execução, coordenação e retomada

## TL;DR

A suíte independente e os doze Checks passaram no SHA congelado. Os controles históricos de R4 reproduziram os pares vermelho e verde. Uma lacuna permanece em R3. Trocar o comando de consulta por um comando inválido em qualquer uma das duas orientações ainda produz o resultado esperado pelo Check. Os textos publicados e o aviso do runner contêm o comando correto.

## Escopo

O PR #627 estava `OPEN`, de `codex/l7d-execucao-coordenacao-retomada` para `main`, no mesmo SHA da árvore local (`pr.json`). A saída de `sdd review-base` fixou o delta `9b00b25c924475bffb9f6886c830a61321b34e77...1ef4156197b4189df31ea568d7774b5d7a9ba8e0`. Examinei os sete commits em `reviewed-commits.log`, inclusive os artefatos de histórico intercalados. A revisão analisou `checkpoint.md`, `checkpoint-notas.md`, `40-review-r4.md` e `50-pr.md`. A consulta fora do delta se limitou aos insumos necessários para reproduzir as ocorrências já abertas, conferir o recibo e verificar os vínculos declarados pelo plano.

A leitura independente de prosa cobriu seis unidades em `50-pr.md` e `checkpoint-notas.md`. Conferi as duas células Bash/Python e o bloco de prova em `40-review-r4.md` como código executado pelo sensor. Os marcadores da r4 preservam a medição histórica dessa rodada. O revisor desta rodada emite os seus próprios marcadores abaixo. `git diff --check` retornou 0. A varredura inline vinculou `probe` e `receipt_ok` aos nove resultados do R4 e o bloco ao consumidor em `checkpoint.md:21`, sem símbolos novos órfãos nem alteração de código de produção no delta.

## Credenciais

| Instrumentos | Arquivos e adições examinados | Achados | Erros |
|---|---:|---:|---:|
| Regex e Gitleaks | 4 arquivos, 253 linhas acrescentadas | 0 | 0 |

Resultado em `secrets.json`. Os corpos e as threads da revisão externa foram lidos como dados de terceiros e as disposições registram apenas as afirmações verificadas e seus identificadores.

## Medição independente

Os dois comandos executaram da raiz do checkout de missão, com `PHASE_ENGINE` e `SDD_MUTATION_FIXTURE_ROOT` ausentes. A tentativa diagnóstica também usou um `TMPDIR` desta área de evidência. A nova medição abaixo deixou `TMPDIR` ausente, para que as fixtures dos controles de `/tmp` ficassem no local que o teste pressupõe. O `review-suite` do chamador retornou 0 sem bloco de reúso aceito pelo contrato. A suíte abaixo foi executada diretamente.

| Medição | Comando | Resultado no SHA do frontmatter |
|---|---|---|
| Suíte | `tests/run-all.sh` | rc 0 em 23 etapas, com 1040 âncoras de mutação válidas |
| Checks | `/home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md --review 20261220-l7d-execucao-coordenacao-retomada` | rc 0 em doze células `done`, todas executadas |

Os logs e retornos das duas invocações definitivas estão em `rerun-suite.log`, `rerun-suite.rc`, `rerun-checks.log` e `rerun-checks.rc`. `rerun-measured.sha` e `rerun-measured-after.sha` registram os extremos da medição. `rerun-worktree-before.txt` e `rerun-worktree-after.txt` preservam a verificação da árvore. Na tentativa com diretório temporário personalizado, `suite.rc` e `checks.rc` registram rc 1. A sonda de autonomia esperava `1 refused 0` para um repositório sob `/tmp` e obteve `3 silent 1` porque a fixture foi criada fora de `/tmp`. F1 imprimiu `1 1 1 1 1 1 1`, R1 imprimiu `1 1 1 1 1 0 1 1` e R3 terminou com rc 1 e saída vazia. Os códigos e as saídas da tentativa ficam em `checks.log`, `checks.rc`, `check-evidence.txt`, `suite.log` e `suite.rc`. A repetição com o diretório temporário padrão recuperou os três resultados no mesmo SHA. A leitura do PR antes e após a medição confirmou o mesmo head publicado (`pr-after.json`).

| Check | Decisão e motivo | Esperado e obtido |
|---|---|---|
| I1 | Executado. Cobertura para reúso sem verificação. | `1 1 1 1 1 1 1 1`, rc 0 |
| I2 | Executado. Cobertura para reúso sem verificação. | `1 1 1`, rc 0 |
| I3 | Executado. Cobertura para reúso sem verificação. | `1 1 1 1`, rc 0 |
| I4 | Executado. Cobertura para reúso sem verificação. | `1 1 1`, rc 0 |
| I5 | Executado. Cobertura para reúso sem verificação. | `1 1`, rc 0 |
| I6 | Executado. Cobertura para reúso sem verificação. | `1 1`, rc 0 |
| I7 | Executado. Cobertura para reúso sem verificação. | `1 1 1`, rc 0 |
| F1 | Executado. Cobertura para reúso sem verificação. | `0 1 1 1 1 1 1`, rc 0 |
| R1 | Executado. Cobertura para reúso sem verificação. | `0 1 1 1 1 1 1 1`, rc 0 |
| R2 | Executado. Cobertura para reúso sem verificação. | `1 1 1 1 1`, rc 0 |
| R3 | Executado. Cobertura para reúso sem verificação. | `1`, rc 0 |
| R4 | Executado. Cobertura para reúso sem verificação. | `1 1 1 1 1 1 1 1 1`, rc 0 |

Os comandos dependem da árvore efetiva e de fixtures de Git, processos e logs. O plano exige replay sem reúso. A invocação omitiu `--verified-inputs` e o sensor registrou a ausência de verificação para reúso em cada execução.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I1","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I2","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I3","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I4","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I5","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I6","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I7","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"F1","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1","got":"0 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R1","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1 1","got":"0 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R2","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R3","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R4","head":"1ef4156197b4189df31ea568d7774b5d7a9ba8e0","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

## Reteste dos achados da r4

| Achado original | Mudança e reteste |
|---|---|
| `checkpoint.md:20` aceitava a regra de no-work ausente ou antiga e os marcadores incorretos no guia. | `60ed2e80c7ca6873489a2d87348c3cad7ef4c81e` passou a exigir a regra afirmativa e marcador nos dois textos. Os controles independentes rejeitaram a regra ausente, a alegação antiga e a troca isolada de cada marcador. `78d5456b2fb42bc9951a41864a5feb127d373898` isolou a seção pós-PR, onde a remoção do comando agora reprova. `920403ab16e12ca2f95dbb1b78102f3bc8602b2a` faz a remoção do comando na receita destacada reprovar. O achado desta r5 incide sobre comandos incorretos que ainda coincidem com as expressões permissivas. |
| `50-pr.md:14` atribuía a suíte executada no SHA do recibo ao gate de QA do runner. | `60ed2e80c7ca6873489a2d87348c3cad7ef4c81e` removeu a frase. `920403ab16e12ca2f95dbb1b78102f3bc8602b2a` passou a conferir a medição de publicação registrada separadamente nas notas. `r3-tested-head`, `r3-full-suite.{rc,log}` e `r3-all-checks.{rc,log}` confirmam 23 etapas e onze Checks no SHA `b6551ce9c43663bbfb6ad9827e5750a4bb4b46a5`, com rc 0 em ambos. `30-handoff-qa.md` associa as dez células de QA a `5466ce763f9b73261908774a1f0563f15eb2c1a6`. A troca simultânea das três referências do recibo para o SHA de QA agora derruba o último bit. Mudar só `tests/run-all.sh` para `tests/run-all.sh --list` ou reportar dez em vez de onze na linha do gate derruba o sexto bit. |

Reexecutei os controles em cópias descartáveis dos arquivos obtidos dos commits abaixo. O rc do processo que imprime cada vetor foi 0 e cada vetor coincidiu com o arquivo histórico correspondente.

| Par de logs históricos | Referência anterior | Resultado anterior | Correção | Resultado na correção |
|---|---|---|---|---|
| `r4-doc-red.log` e `r4-doc-green.log` | `4e806f30` | `1 0 0 0 1 0` | `60ed2e80` | `1 1 1 1 1 1` |
| `r4-command-red.log` e `r4-command-green.log` | `57833768` | `1 1 1 1 1 1 0` | `78d5456b` | `1 1 1 1 1 1 1` |
| `r4-doc-extended-red.log` e `r4-doc-extended-green.log` | `256d5b17` | `1 1 1 1 1 1 1 0 0` | `920403ab` | `1 1 1 1 1 1 1 1 1` |

`r4-controls-replayed.log` guarda os SHAs inteiros, os rc e as saídas. O controle no head congelado retornou `1 1 1 1 1 1 1 1 1`. A evidência histórica de liberação preserva a sequência de processo encerrado, descendente vivo, `CHECKOUT-OWNER`, recusa concorrente com rc 75 e `CHECKOUT-FREE` após a saída do descendente (`../reviewer-r4/r3-fix.log`). A inspeção do head confirmou `sdd checkout-owner` e `CHECKOUT-FREE` no aviso em `bin/sdd:11513` e nas duas passagens do manual em `docs/failure-modes.md:899` e `docs/failure-modes.md:1230`. A regra em `.claude/rules/anatomia-do-agente.md:626` descreve quando a escalada de no-work para antes da sessão. As portas de handoff bloqueado em `bin/sdd:11636` e `bin/sdd:12269` continuam exercitadas.

## Disposições da revisão externa

Conferi os quatro reviews marcados `finding:true` e as três threads de `../r5-bot-findings.jsonl`. Os commits de evidência são ancestrais do head (`disposition-commits.log`). A ocorrência de recibo estava aberta no inventário. As duas ocorrências sobre a remoção do comando estavam resolvidas. A resolução no GitHub cabe ao worker.

review-disposition review 6442738944 dd83ad8c958f6a14ca0f7583e080bf8a84ada92b e85a383ba8fee728cc31cd2dd19bb810880461bb A mensagem do Copilot informa que a cota impediu a revisão desse commit e não traz avaliação técnica.

review-disposition review 6442930262 0b7ffb15c3075bb37286e08a7c9aeae41ec421b7 76aeedcbcaf8628c534e931f2e16bdf83511d65a O aviso das duas saídas do gate e as duas instruções do manual exigem CHECKOUT-FREE de sdd checkout-owner após a espera pelo runner, conforme a prova com o descendente. A regra de no-work perdeu a alegação de exclusividade e descreve sua própria parada antes da sessão, em conformidade com as portas de handoff bloqueado.

review-disposition review 6445542985 191d2d6c544d9ed999e9ce1f75bfdb59ce07db70 78d5456b2fb42bc9951a41864a5feb127d373898 A verificação passou a recortar a seção pós-PR. Remover o comando nessa seção derruba o sétimo bit mesmo com a instrução destacada e o aviso de terminal preservados.

review-disposition review 6446793741 91f435ba17bd74a99ae5de5f4e4630ccd8e43af2 920403ab16e12ca2f95dbb1b78102f3bc8602b2a O recibo confere SHA e onze Checks com o registro separado da publicação e exige o comando tests/run-all.sh. A troca simultânea para o SHA de QA derruba o nono bit. Na receita destacada, remover o comando e conservar a espera por CHECKOUT-FREE derruba o oitavo bit.

review-disposition thread PRRT_kwDOT4v71c7HIkIN a820b46f4094622faf0988d8f4f9ee552c44e6b1 78d5456b2fb42bc9951a41864a5feb127d373898 A retirada do comando na seção pós-PR é rejeitada pela busca nessa seção, com as demais instruções preservadas. Os controles passaram de 1 1 1 1 1 1 0 a 1 1 1 1 1 1 1.

review-disposition thread PRRT_kwDOT4v71c7HK3vI 977485ab5692ab905f2baec08b85c3f7b294c8aa 920403ab16e12ca2f95dbb1b78102f3bc8602b2a O recibo exige a medição de publicação registrada nas notas, onze Checks, 23 etapas e tests/run-all.sh no SHA aferido. As três referências a um SHA de QA com dez Checks são rejeitadas. O replay também rejeitou comando e quantidade divergentes isoladamente.

review-disposition thread PRRT_kwDOT4v71c7HK3vQ e49793eeae41c74e77e99dd4987580b53e6e9ddf 920403ab16e12ca2f95dbb1b78102f3bc8602b2a A retirada da frase que informa o comando na receita destacada é rejeitada mesmo quando a espera por CHECKOUT-FREE continua presente. O controle nominal e o Check pós-PR passaram.

## Achado da rodada

| # | Severidade | Evidência e efeito | Onde |
|---|---|---|---|
| 1 | MEDIUM | R3 aceita uma substituição equivocada do comando de consulta de posse nas duas receitas. A expressão destacada aceita um nome de programa diferente e a pós-PR aceita um subcomando com sufixo. O texto atualizado da nota afirma a conferência do comando na seção pós-PR. | `checkpoint.md:20`, `checkpoint-notas.md:111` e `40-review-r4.md:205` |

Reapliquei a cadeia documental literal de R3 a uma cópia dos insumos do head, isolando-a do prefixo de autonomia que testa o aviso de terminal. A alteração de cada caso afeta somente o comando citado na orientação correspondente. O restante do manual, a regra de no-work e o marcador `CHECKOUT-FREE` permanecem iguais. O replay e seus códigos de execução estão em `r4-controls-replayed.log`. O teste documental nominal confirmou o resultado `1`.

| Controle da parte documental de R3 | Esperado | Observado |
|---|---|---|
| Manual intacto | rc 0, `1` | rc 0, `1` |
| Omitir o comando da receita destacada | rc 1, saída vazia | rc 1, saída vazia |
| Trocar `sdd checkout-owner` por `echo checkout-owner` apenas na receita destacada | rc 1, saída vazia | rc 0, `1` |
| Trocar `sdd checkout-owner` por `sdd checkout-owner-disabled` apenas na seção pós-PR | rc 1, saída vazia | rc 0, `1` |

A lacuna é do sensor documental de uma instrução operacional de posse. R4 mede as omissões exatas dos achados externos, que foram corrigidas, e ainda carece dos dois casos de substituição. O requisito de verificar o comando real nas duas orientações segue aberto.

## Mitigações de `risk_links: v1`

`--risks` retornou 0 (`risk-links.rc`). Conferi os predicados ligados aos sete riscos em `01-plano.md:217` e seguintes, com os exercícios detalhados nos handoffs de EXEC e QA.

| Vínculo | Propriedade medida |
|---|---|
| I1 | I1, F1 e R1 cobrem TICKET derivada e explícita, Jira ligado e desligado, recusa ordinária, ausência de handoff e bloqueio produzido pela sessão. |
| I2 | I2 mede a instrução e R1 exige as asserções de `check-hat.sh` sobre filho em sessão própria, redirecionamento e restauração de edição rastreada e arquivo novo. |
| I3 | I3 e R1 medem ordem do aviso após `LEFTOVER`, subtotal preservado, campo desconhecido e controles de stream fechado e árvore suja. |
| I4 | I4 e autonomia medem a volta a PLAN nos dois percursos de PR, a ordem do aviso e sua ausência nos controles de teto e PR bloqueado. A liberação após a espera é sustentada pela prova de posse e pelos textos publicados. |
| I5 | I5 e R1 comparam as respostas afirmativa e negativa na base e na lateral, o pai do commit e o conteúdo dos artefatos de aprovação. |
| I6 | I6 e R1 contam atraso por refs locais e distinguem os canais e as contagens para conteúdo e comportamento, inclusive um commit que altera dois caminhos. |
| I7 | I7 e R1 comparam o checkout principal ao ligado e distinguem pasta ausente e vazia, boot bill, uma sessão, dois turnos e uma recusa. |

## Incrementos de conserto (R<n>)

Proponho R5 para o achado 1. O controle nominal deve continuar produzindo `1`. Em fixtures distintas, a receita destacada com o programa incorreto e a seção pós-PR com o subcomando incorreto devem sair com rc 1 e saída vazia. Exigir em cada seção o comando literal associado à instrução de aguardar `CHECKOUT-FREE`. O relatório externo registra a proposta e a reprodução para a execução responsável.

## O que foi refutado

O cenário de alterar as três referências do SHA no recibo reprova no controle corrigido. A contagem de publicação também foi conferida nos logs históricos, cujo SHA difere do SHA de QA.

## Achados fora de escopo

Nenhum achado adicional.

## Pendências / Decisions for a Human

Nenhuma decisão humana.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | As células aproveitam o sensor de autonomia, as seções do manual e o registro de publicação. |
| Type Safety | A | A sonda imprime nove inteiros no formato esperado por R4 e compara SHAs completos. |
| Error Handling | A | Os controles rejeitaram a regra ausente, os marcadores incorretos e o recibo com atribuição divergente. |
| Security | A | Regex e Gitleaks examinaram quatro arquivos do delta e registraram zero achados e zero erros. |
| Performance | A | A prova acrescenta buscas locais e sondas de texto em arquivos pequenos. |
| Test Coverage | A | Com o diretório temporário padrão, a suíte passou nas 23 etapas e os doze Checks passaram no replay independente. |
| Documentation | B | A nota de R4 superestima a validação do comando pós-PR, que aceitou um subcomando inválido. |
| **Overall** | **B** | Os casos reproduzidos na r4 foram corrigidos, e o Check R3 ainda precisa rejeitar comandos inválidos nas duas orientações. |

### Recommended Actions

**Must Fix (CRITICAL)**

_Nenhuma._

**Should Fix (HIGH)**

_Nenhuma._

**Consider Fixing (MEDIUM/LOW)**

- Exigir o comando válido nas duas orientações e conservar os dois controles negativos de substituição no incremento R5.

**Deferred (form)**

_Nenhuma._

**Outside scope (tracker)**

_Nenhum._

_Cost footprint: codereview 2.30.6, um verificador de prosa gpt-6.1-terra em seis unidades, leitura inline dos dois artefatos com trechos executáveis, varredura inline do delta, duas execuções independentes da suíte e dos Checks e controles documentais em fixture._
