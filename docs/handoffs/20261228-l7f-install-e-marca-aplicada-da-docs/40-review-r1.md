---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: REVIEW
rodada: 1
status: done
sessao: 01a2bb58-bba6-7751-b779-99092291fc21
data: 2026-12-28 03:42
gate: Em `3f138b1de3217ca91175f7ad12dbcb08bae7ab13`, árvore limpa, o `TEST_CMD` foi executado integralmente com `npm_config_update_notifier=false nice -n 10 bash -c 'tests/run-all.sh'`. Resultado `suite green`, rc 0, 3285 linhas de aprovação em `/tmp/sdd-review-l7f.jFlb93/suite.log`. Replay dos três Checks com rc 0 em `/tmp/sdd-review-l7f.jFlb93/checks.log`. R1 e R2 pendentes por falhas reproduzidas na autorização inicial e na validação de JSON.
reviewed_head: 3f138b1de3217ca91175f7ad12dbcb08bae7ab13
---

# Review — rodada r1 — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## TL;DR

A revisão integral encontrou duas falhas funcionais de I1 e dois ajustes de documentação.
R1 cobre a autorização ampla ao resolver um link do plugin. R2 cobre o manifesto que o jq aceita e o npm recusa.
Os três Checks e a suíte passaram. O reteste independente confirmou F1. Os dois ajustes de prosa foram registrados em `TODO.md`.

## Nota da rodada

`codereview:codereview` em revisão integral. Base `origin/main`, ancestral comum `a426be0783fcdd1e2314e6bea6b7ef03116c5978`, HEAD avaliado `3f138b1de3217ca91175f7ad12dbcb08bae7ab13`.
O diff contém 23 caminhos. A leitura e a varredura cobriram 22, com as notas de execução tratadas pelo recorte fornecido no boot.
Foram lidos o executável Bash, os dois sensores alterados, o starter, o schema, a ADR, o espelho do publisher, os textos de I2 e os artefatos da missão.

`npm_config_update_notifier=false nice -n 10 bash /home/joruge/.wt/sdd-runtime-l7f/tests/check-checkpoint.sh --green docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/checkpoint.md --review 20261228-l7f-install-e-marca-aplicada-da-docs` deu rc 0 em `3f138b1de3217ca91175f7ad12dbcb08bae7ab13`. I1 executou e retornou `0 1`. I2 executou e retornou `0 5 0`.
F1 executou e retornou `0 1`. O checkpoint não declara os insumos opcionais. A rodada mediu os três Checks diretamente.
O `TEST_CMD` foi executado nesse mesmo SHA porque o registro verde da QA identifica `6da21a6f`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I1","head":"3f138b1de3217ca91175f7ad12dbcb08bae7ab13","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I2","head":"3f138b1de3217ca91175f7ad12dbcb08bae7ab13","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 5 0","got":"0 5 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"F1","head":"3f138b1de3217ca91175f7ad12dbcb08bae7ab13","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de credenciais

| Status | Detectores | Resultado |
|---|---|---|
| PASS | regex e gitleaks | 22 arquivos, 869 linhas adicionadas, zero achados e zero erros. |

### Cobertura e riscos

| Risco no plano | Check | Evidência da rodada |
|---|---|---|
| `01-plano.md:176` | I1 | A asserção combinada em `tests/check-preflight.sh:2948` mede Bun sem `test` e a leitura semeada. A suíte cobre ordem, gerenciadores, manifesto truncado, múltiplos documentos e falta de jq. Faltou um manifesto inválido que o jq aceita. Achado 2. |
| `01-plano.md:177` | I1 | Os controles em `tests/check-preflight.sh:2964` e `tests/check-preflight.sh:2993` medem reinstalação, gramática, plugin quebrado e destino de link fora da cobertura. Faltou verificar o alcance do destino canônico aceito. Achado 1. |
| `01-plano.md:178` | I1 | O controle em `tests/check-preflight.sh:2944` confronta a recomendação do preflight com a entrada semeada, confirma a cópia registrada e exige o pai sem versão. Reinstalações preservam os bytes. |
| `01-plano.md:179` | I2 | A estrutura mede cinco destinos e a igualdade do espelho. Na jornada de aplicação, a grafia correta passou após versionar `45-docs.md`. A orientação dos três destinos omite esse commit. Achado 3. |
| `01-plano.md:180` | I2 | O texto de `skills/sdd-worker/SKILL.md:3` anuncia a consulta avulsa. Os cinco fatos do changelog correspondem a `commands/sdd-worker.md:137`, `:140`, `:931`, `:1018` e `:710`. A conferência foi semântica, conforme a mitigação. |

### Qualidade e manutenção

O executável alterado tem cobertura por `tests/check-preflight.sh`, com apoio do catálogo `tests/check-mutation.sh`.
A busca de skills continua compartilhada. Os prefixos de comando saem de valores fixos e das quatro chaves conhecidas.
A comparação dos caminhos usa a gramática positiva existente. O problema de autorização está na extensão da regra canônica, descrita no achado 1.
A descoberta consome trabalho limitado às fases do starter. A varredura de código morto do diff confirmou os usos de
`INSTALL_READ_EXTRA` em `bin/sdd:7807` e dos dois auxiliares de fixture em `tests/check-preflight.sh:2932` e `:2947`.
O escopo da varredura foi o código introduzido ou órfão pelo diff.
Os snapshots dos recibos `77248348` e `3a58d5ec` contêm os três marcadores de resolução, com
ancestralidade do conserto para o recibo e do recibo para o HEAD. O destino e as três linhas
anteriores de `anatomy-proposal.md` conferem com `.claude/rules/anatomia-do-agente.md:93`.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | Os comandos têm escopo localizado e a instalação reutiliza a busca do preflight. |
| Type Safety | A | As chaves de script são fixas e a seleção exige valores textuais utilizáveis. |
| Error Handling | B | Um package.json recusado pelo gerenciador pode produzir comando ativo sem o diagnóstico de leitura. |
| Security | B | Um destino canônico amplo pode receber regra de leitura automática por meio de um link do plugin. |
| Performance | A | A seleção percorre quatro scripts fixos e a descoberta só roda na criação da configuração. |
| Test Coverage | B | Os sensores passaram e deixaram escapar os dois contraexemplos dos riscos de I1. |
| Documentation | B | As instruções precisam explicitar o commit do checklist e a grafia dos caminhos absolutos. |
| **Overall** | **B** | A autorização inicial e o tratamento do manifesto têm falhas reproduzidas com incrementos pendentes. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A primeira instalação pode autorizar todo o diretório pessoal ao resolver um link do diretório do plugin. | `bin/sdd:7331`, `bin/sdd:6584` |
| 2 | MEDIUM | Um manifesto JSON inválido para o npm é tratado como verificável e gera um comando ativo. | `bin/sdd:7395` |
| 3 | MEDIUM | A orientação de aplicação para antes do commit obrigatório do checklist. Prosa de comportamento. | `templates/pr-body.md:57`, `agents/sdd-publisher.md:118`, `docs/pipeline.md:742` |
| 4 | LOW | A documentação generaliza o uso de `$HOME` literal às entradas absolutas. Prosa de comportamento. | `config/schema.md:197`, `docs/adr/0041-seed-read-extra-on-install.md:18`, `anatomy-proposal.md:22` |

1. **Escopo do link.** Rodei `sdd install` em Git descartável com `HOME` fictício e um plugin de teste resolvido por link.
   Quando o pai lexical do plugin apontava para o diretório pessoal fictício, a configuração recebeu
   `READ_EXTRA="$HOME/.claude/plugins/cache/mk/codereview"`. Carreguei a configuração com as funções do próprio
   `bin/sdd` e `kit_read_rules` emitiu uma regra para todo aquele HOME. `read_rules_cover` devolveu rc 0
   para um arquivo fictício alheio ao plugin, sem ler seu conteúdo. A mensagem de autorização mostra
   somente a entrada lexical. No controle com o destino em diretório exclusivo do plugin,
   a entrada continuou válida e a cobertura do arquivo alheio devolveu rc 1. A verificação lexical e a cobertura
   do destino atual em `phase_skills_check` provam que a skill fica acessível. O caso amplo exige delimitar
   o que a instalação autoriza automaticamente.
2. **Leitura do manifesto.** Usei o manifesto `{"scripts":{"test":"true"},"config":{"retries":01}}` em Git
   descartável. Com jq 1.7, `sdd install` saiu com rc 0, escreveu `TEST_CMD="npm test"` e não informou falha
   de leitura. `npm --offline test` saiu com rc 1 e `EJSONPARSE`. Com o manifesto válido
   `{"scripts":{"test":"true"}}`, a mesma configuração executou com rc 0. O contrato pede pendência e
   diagnóstico já na instalação quando o manifesto é inválido.
3. **Checklist versionado.** Em Git descartável, `sdd why 20261228-docs-fixture DOCS` acusou uma área pendente
   para o registro antigo, já versionado. Após colocar `✅` sozinho em `Status` e o SHA em `Evidence` no disco,
   a resposta foi `DOCS: 45-docs.md is not committed`. Depois do commit de `45-docs.md`, a resposta foi
   `DOCS: drift checklist complete` e a proposta permaneceu com uma ocorrência. A guarda está em `bin/sdd:2732`.
4. **Grafia da entrada.** Instalei com `env -u HOME SDD_SKILLS_ROOT=<raiz-absoluta> PHASE_ENGINE=claude`.
   A configuração gravou `READ_EXTRA="<raiz-absoluta>/plugins/cache/mk/codereview"`. A substituição por
   `$HOME` ocorre sob esse diretório em `bin/sdd:7157`. O cenário faz parte do reteste de F1.

## Incrementos de conserto (R<n>)

| Incremento | Achado | Aceite |
|---|---|---|
| R1 | 1 | Assertar a recusa e o aviso para o destino amplo. Repetir a instalação com destino dedicado e verificar a regra efetiva para o plugin. |
| R2 | 2 | Assertar a pendência e o diagnóstico no install para JSON inválido aceito pelo jq. Repetir o preflight com a configuração gerada e exigir a recusa da pendência. |

Os dois Checks exigem rc 0 do sensor e uma aprovação exata por asserção. Reutilizar as fixtures de
`tests/check-preflight.sh`. Conservar o controle de manifesto válido, a descoberta com raiz explícita
e os vínculos dos riscos de I1.

## O que virou incremento

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| R1 | Recusar leitura ampla na instalação e repetir a jornada com um link dedicado | `o=$(npm_config_update_notifier=false bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    install refuses broad read access through a plugin symlink$' <<< "$o"); b=$(grep -c '^  ok    install preserves access through a dedicated plugin symlink$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
| R2 | Deixar pendente um manifesto Node inválido que o jq aceita e repetir o preflight | `o=$(npm_config_update_notifier=false bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    install rejects invalid Node JSON silently accepted by jq$' <<< "$o"); b=$(grep -c '^  ok    preflight refuses the pending command from an invalid Node manifest$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |

## O que foi refutado

- **F1 ainda falha na instalação nova.** Extraí o kit de `21e33c59` em diretório descartável e repeti o
  comando da QA. A cópia anterior saiu com rc 1, `HOME: unbound variable` e configuração ausente.
  Em `3f138b1d`, o comando saiu com rc 0, avisou da descoberta pendente e gravou `TEST_CMD="npm test"`
  e `READ_EXTRA=""`. Com raiz explícita e sem `HOME`, a instalação gravou a entrada absoluta.
- **A linha antiga de aplicação ainda seria necessária.** A jornada de I2 comprovou a aceitação de `✅`
  sozinho e do SHA em `Evidence` quando o checklist está versionado. Os três destinos preservam o
  nome do documento na orientação e o exemplo mantém a proposta no PR.
- **A contraprova de leitura ampla também invalida todo link.** Na fixture com destino dedicado,
  a skill ficou coberta e a regra recusou o arquivo fictício alheio. O controle separa o alcance
  do destino da presença do link.

## Achados fora de escopo

Os achados 3 e 4 são ajustes de prosa e foram registrados na seção aberta de [TODO.md](../../../TODO.md).
O primeiro tem custo observado de reentrada na DOCS. O segundo descreve a grafia divergente na jornada de F1.

## Pendências / Decisions for a Human

Nenhuma decisão nova. Após o fechamento dos incrementos e a nova REVIEW, a DOCS tem o registro K8
em `KAIZEN_LOG.md` e a incorporação de [anatomy-proposal.md](anatomy-proposal.md) ao checklist de `45-docs.md` e ao PR.

### Ações recomendadas

**Must Fix (CRITICAL)**

Nenhuma.

**Should Fix (HIGH)**

- R1. Restringir a autorização automática ao diretório efetivamente necessário e repetir os dois controles de link.

**Consider Fixing (MEDIUM/LOW)**

- R2. Validar a leitura do manifesto para manter a pendência e o diagnóstico do install.
- Aplicar as duas correções de prosa registradas na fila.

**Deferred (form)**

- `03-leitura-independente.md:4`. Espaço final depois de uma chave de valor vazio.
  O valor lido é o mesmo e `Documentation` e `Overall` conservam a nota. As quebras de linha
  Markdown da mesma leitura, nas linhas 7 e 10, são intencionais.

_Custo da revisão: codereview v2.30.6, 4 agentes em revisão por arquivo (gpt-6.1-terra), 0 verificadores, varredura inline, 16 arquivos lidos integralmente pelos agentes e 2–6 chamadas por agente._
