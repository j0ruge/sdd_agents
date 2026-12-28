---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: REVIEW
rodada: 2
status: done
sessao: subagente Claude (sdd-reviewer) lançado pelo worker da campanha, por decisão do dono, depois que o provedor recusou a sessão de revisão do Codex antes de ela ler qualquer arquivo
data: 2026-12-28 07:41
gate: Em `41f80e6599bc70de108fbd94b4e5ca3e92c8b462`, árvore limpa antes e depois, o worker executou o `TEST_CMD` integral com `npm_config_update_notifier=false nice -n 10 bash -c 'tests/run-all.sh'`. Resultado `suite green`, rc 0, 3298 linhas de aprovação e nenhum FAIL. Em seguida, o worker executou o replay dos cinco Checks no mesmo SHA, com rc 0. O revisor leu os logs e os códigos de saída e não repetiu a suíte.
reviewed_head: 41f80e6599bc70de108fbd94b4e5ca3e92c8b462
---

# Review — rodada r2 — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## TL;DR

Rodada delta sobre `3f138b1d`. R1 e R2 estão consertados: os dois contraexemplos da r1 falham no código antigo e passam no novo.
Dezesseis cenários de instalação e dezesseis manifestos, em fixtures com `HOME` fictício, não reabriram a leitura ampla nem o comando ativo sobre JSON inválido.
Cinco observações LOW, nenhuma com conserto requerido. Nenhum `R<n>` novo.
Os achados 3 e 4 da r1 são prosa, estão no `TODO.md` e sustentam o B de Documentation.

## Nota da rodada

`codereview:codereview base=3f138b1de3217ca91175f7ad12dbcb08bae7ab13`, HEAD avaliado `41f80e6599bc70de108fbd94b4e5ca3e92c8b462`.
O delta tem 13 caminhos. Oito são de código, configuração, testes e documentação do kit, com 163 linhas adicionadas e 24 removidas. Os outros são artefatos da missão.
A leitura foi feita na própria sessão, sem agentes auxiliares nem rodada de verificação de prosa separada.

O worker executou `npm_config_update_notifier=false nice -n 10 bash <kit>/tests/check-checkpoint.sh --green docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/checkpoint.md --review 20261228-l7f-install-e-marca-aplicada-da-docs` em `41f80e6599bc70de108fbd94b4e5ca3e92c8b462`, com rc 0.
Os cinco Checks foram executados, sem reúso de rodada anterior, porque a cobertura dos insumos não foi declarada. O sensor de preflight de I1, F1, R1 e R2 foi respondido pela suíte verde do mesmo commit, segundo o próprio log.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I1","head":"41f80e6599bc70de108fbd94b4e5ca3e92c8b462","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I2","head":"41f80e6599bc70de108fbd94b4e5ca3e92c8b462","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 5 0","got":"0 5 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"F1","head":"41f80e6599bc70de108fbd94b4e5ca3e92c8b462","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"R1","head":"41f80e6599bc70de108fbd94b4e5ca3e92c8b462","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"R2","head":"41f80e6599bc70de108fbd94b4e5ca3e92c8b462","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de credenciais

| Status | Detectores | Resultado |
|---|---|---|
| PASS | regex e gitleaks | 13 arquivos, 411 linhas adicionadas, zero achados e zero erros. |

### Cobertura dos riscos tocados pelo delta

| Risco no plano | Check | Evidência da rodada |
|---|---|---|
| Projeto sem teste recebe aprovação aparente | I1, R2 | As asserções exigem `TEST_CMD="TODO"`, o diagnóstico e a recusa no preflight. Desligar a validação estrita derruba cinco delas. |
| Entrada descoberta concede leitura ampla | I1, R1 | As asserções carregam a configuração gerada e perguntam a `read_rules_cover` por um arquivo alheio. Medem a regra efetiva, e não só o texto da entrada. |
| Instalação e preflight divergem depois de atualização do plugin | I1 | No caminho sem link a entrada continua sem versão. No caminho com link ela leva a versão. Observação 1. |

Os riscos ligados a I2 não foram tocados pelo delta. O Check de I2 deu `0 5 0` e a leitura semântica da r1 continua válida.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A guarda fica no único ramo de instalação e a validação reutiliza o Python que o kit já exige, sem função nem opção nova. |
| Type Safety | A | O manifesto só é lido depois de validado como um único objeto JSON e os inteiros não passam por conversão numérica. |
| Error Handling | A | As grafias inválidas testadas que o npm recusa viram pendência com o motivo impresso, na instalação e no preflight. |
| Security | A | Nenhum dos links testados deu leitura fora da pasta da skill, incluindo ancestrais, pasta irmã, cadeia de links e link abaixo do plugin. |
| Performance | A | O acréscimo é uma resolução de caminho na criação da configuração e um processo Python curto por leitura do manifesto. |
| Test Coverage | A | Nove sabotagens independentes derrubaram as asserções de R1 e R2 esperadas em cada uma, e o controle íntegro passou. |
| Documentation | B | Seguem abertos no TODO.md os dois ajustes de prosa da r1, o commit do checklist e a grafia de caminhos absolutos. |
| **Overall** | **B** | O código fecha os dois achados funcionais da r1 e resta somente a prosa já registrada. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | LOW | Com link no caminho do plugin, inclusive um `HOME` que é link, a entrada gravada leva a versão e deixa de cobrir a skill quando o plugin é atualizado. | `bin/sdd:7332` |
| 2 | LOW | Depois da recusa por link amplo, o preflight sugere a entrada do diretório do plugin sem dizer que ela alcança o destino inteiro do link. Texto anterior à missão. | `bin/sdd:7362` |
| 3 | LOW | Um manifesto com byte UTF-8 inválido, que o npm aceita, passa a ficar pendente com aviso. | `bin/sdd:7418` |
| 4 | LOW | Sem registro de instalação do plugin, um link dedicado também é recusado, porque o diretório achado é o próprio link. | `bin/sdd:7326` |
| 5 | LOW | As duas guardas novas têm asserção no sensor e não têm mutante próprio no catálogo. | `tests/check-mutation.sh:4404` |

Os números de linha se referem ao HEAD avaliado. Todos preservam a nota do critério e nenhum precisa de conserto nesta missão.

1. **Entrada com versão.** Reproduzido com o registro passando de `1.0.0` para `2.0.0`. O preflight avisou e nomeou a entrada a declarar. O comportamento segue a ADR 0041 e o schema, falha fechado e tem saída indicada. `Error Handling` conserva a nota.
2. **Sugestão do preflight.** Reproduzido com o link para o `HOME` fictício. A autorização depende de a pessoa colar a entrada, e o aviso mostra o destino do link. A instalação automática, que era o defeito da r1, não concede nada. `Security` conserva a nota.
3. **UTF-8 inválido.** `npm --offline test` saiu com rc 0 para o mesmo arquivo. O desfecho é uma pendência explicada, nunca um comando ativo sobre algo não verificado. `Error Handling` conserva a nota.
4. **Link sem registro.** O código antigo autorizava o destino inteiro. O novo recusa com aviso. É a direção segura. `Security` conserva a nota.
5. **Catálogo.** O mutante existente `mut_PRE_node_manifest_unread_blind` foi reancorado e o passo de âncoras da suíte confirmou que os 1080 mutantes se aplicam. As sabotagens abaixo mostram que as asserções novas reprovam. `Test Coverage` conserva a nota.

## Incrementos de conserto (R<n>)

Nenhum. Não houve achado HIGH nem MEDIUM reproduzido.

## O que virou incremento

Nada nesta rodada. Verificação dos incrementos anteriores.

- **Achado 1 da r1 — R1, fechado em `41f526e8`.** No código de `3f138b1d`, a instalação com o plugin apontando para o `HOME` fictício cobriu um arquivo alheio. Em `41f80e65`, saiu com rc 0, avisou, gravou `READ_EXTRA=""` e negou o mesmo arquivo. Também negaram leitura alheia: destino acima do `HOME`, em `.claude` e na pasta do cache, cadeia de dois links, link na versão, link no marketplace, link na pasta da skill com e sem plugin dedicado, e `installPath` fora do cache. Com destino numa pasta irmã compartilhada, só a pasta da skill ficou coberta.
- **Controles bons de R1.** O plugin sem link continuou com a entrada sem versão. O link dedicado cobriu a skill pelos dois caminhos, e o preflight a encontrou sem pedir entrada. A reinstalação simples e a com `--force` conservaram os bytes.
- **Achado 2 da r1 — R2, fechado em `750dc213`.** O manifesto com `retries:01` deu `EJSONPARSE` no npm, e a instalação avisou e gravou `TEST_CMD="TODO"`. O mesmo ocorreu com `NaN`, `nan`, `-Infinity`, `1.`, `.5`, `+1`, vírgula final, comentário e tabulação crua em texto. O arquivo vazio também ficou pendente, com o motivo de forma. BOM, `1e999`, texto `"01"`, acentos e CRLF continuaram gerando `npm test`.
- **F1 da QA, fechado em `72b8c0b5`.** Sem `HOME` nem `SDD_SKILLS_ROOT`, a instalação saiu com rc 0, avisou da descoberta pendente e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`. O delta não a regrediu.

Sabotagens numa cópia descartável do kit, sobre o trecho do sensor que cobre R1 e R2:

| Sabotagem | Asserções vermelhas |
|---|---|
| Desligar o ramo do link | 6 |
| Tirar a recusa de destino ancestral | 1, a do link amplo |
| Tirar a recusa de link adicional | 2 |
| Gravar o diretório do plugin em vez da pasta da skill | 1, a do link dedicado |
| Calar o aviso da recusa | 2 |
| Desligar a validação estrita | 5 |
| Aceitar constantes fora do JSON | 3 |
| Tirar o suporte a BOM | 2 |
| Converter inteiros em número | 2 |

## O que foi refutado

- **A regra ainda poderia ser ampla para destino que não é ancestral.** Refutado. Nesse ramo a entrada é a pasta da skill, e o arquivo vizinho no destino foi negado.
- **O install quebraria as skills simples instaladas por link.** Refutado para a configuração inicial. O starter habilita só a `codereview:codereview`, com JIRA e e2e desligados, então nenhuma skill simples passa pelo ramo.
- **`HOME` com barra final teria regredido.** Refutado. O código de `3f138b1d` já recusava essa grafia. Mudou só o texto do aviso.
- **O escape `"\ud800"` teria virado pendência por causa do Python.** Refutado. Quem o recusa é o jq, e o código de `3f138b1d` já deixava `TODO`.

## Achados fora de escopo

Os achados 3 e 4 da r1 estão na seção aberta do [TODO.md](../../../TODO.md), sob "A orientação de aplicação da DOCS omite o commit do checklist" e "A documentação de READ_EXTRA generaliza a grafia com HOME". A catraca foi de 38 para 40, e as 40 âncoras conferem.
As observações desta rodada ficam só aqui, pela régua do dono: nenhuma atingiu projeto real.

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

**Must Fix (CRITICAL)** — nenhuma.

**Should Fix (HIGH)** — nenhuma.

**Consider Fixing (MEDIUM/LOW)** — nenhuma nesta missão. Se a observação 2 aparecer num projeto real, o aviso do preflight deve sugerir a pasta da skill.

**Deferred (form)** — nenhum novo.

_Custo da revisão: codereview v2.30.7, 0 agentes, 0 verificadores, leitura e varredura na própria sessão._
