---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: QA
status: done
sessao: 01a2bc5f-9245-7643-91dd-0e5bab0a1809
data: 2026-12-28 08:24
gate: 'Em `a254a027524ae8df36fc7cf3ae1ca7765c0b9997`, com a árvore limpa, o runner executou `tests/run-all.sh` e registrou `suite green`, rc 0 e 3.298 linhas de aprovação em `.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-081018-FTGo9h.log`. `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0 e 269 aprovações. Em fixtures Git, `bin/sdd install` gerou `bun run lint && bun run build` e a entrada do plugin registrado. `bin/sdd preflight` aprovou a cadeia Bun e encontrou a skill. `cmp` saiu com rc 0 após `bin/sdd install` e `bin/sdd install --force`. Sem gates declarados, `bin/sdd install` gravou `TODO` com aviso e `bin/sdd preflight` recusou a pendência. `env -u HOME -u SDD_SKILLS_ROOT PHASE_ENGINE=claude "$kit/bin/sdd" install` saiu com rc 0, avisou da descoberta pendente e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`. Com plugin registrado, `bin/sdd install` recusou o link amplo e gravou apenas a pasta da skill para o link dedicado, reconhecida por `bin/sdd preflight`. `npm --offline test` recusou `retries:01` com `EJSONPARSE`. `bin/sdd install` informou a falha de leitura e gravou `TODO`, que `bin/sdd preflight` recusou. `bin/sdd why 20261228-docs-fixture DOCS` apontou uma pendência com símbolo e SHA em `Status` e retornou `DOCS: drift checklist complete` com `✅` sozinho em `Status` e o SHA em `Evidence`. `cmp` confirmou a proposta preservada e a igualdade do publisher com seu espelho.'
qa_tested_head: a254a027524ae8df36fc7cf3ae1ca7765c0b9997
---

# Handoff — QA — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

5 jornadas de terminal revalidadas, 0 novos achados, 0 specs de navegador, 0 novos fixes e 0 decisões novas de QA.
F1, R1 e R2 passaram nos retestes em `a254a027`. A suíte de entrada registrou 3.298 aprovações.
A DOCS está concluída com uma proposta de anatomia a levar ao PR.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream configurado.
- **Último commit avaliado** `a254a027524ae8df36fc7cf3ae1ca7765c0b9997` — `docs(l7f): registrar a deriva e encaminhar a proposta de anatomia`.
- **Working tree** limpa durante os retestes. As fixtures ficaram em diretório temporário fora da worktree.
- **Suíte** `tests/run-all.sh` → `suite green`, rc 0 e 3.298 aprovações na execução de entrada. [Log do runner](../../../.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-081018-FTGo9h.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A interface verificada foi a linha de comando.

## O que foi feito

Todos os retestes abaixo foram executados no SHA de `qa_tested_head`. Nas fixtures, `kit` aponta para a raiz desta worktree e os comandos `bin/sdd` invocam `"$kit/bin/sdd"` a partir do repositório descartável.

- `f85c02d3` — I1 deu `0 1`. Com `bun.lock` e os scripts `lint`, `build` e `dev`, `bin/sdd install` gravou `TEST_CMD="bun run lint && bun run build"` e `READ_EXTRA="$HOME/.claude/plugins/cache/mk/codereview"` a partir do registro do plugin. `bin/sdd preflight` executou a cadeia com Bun e encontrou a skill com a cobertura registrada. `cmp` deu rc 0 depois de `bin/sdd install` e `bin/sdd install --force`. Com apenas `dev` e `test:arch`, o instalador avisou da falta de script utilizável e gravou `TODO`. O preflight exibiu `TEST_CMD not configured in .sdd/config.sh` e saiu com rc 1.
- `72b8c0b5` — F1 deu `0 1`. A primeira instalação sem `HOME` nem `SDD_SKILLS_ROOT` terminou com rc 0, aviso e configuração gravada. A entrada F1 traz a reprodução e o reteste.
- `41f526e8` — R1 deu `0 1 1`. Com o diretório registrado do plugin apontando para o `HOME` da fixture, `bin/sdd install` avisou da recusa e gravou `READ_EXTRA=""`. Com o link para um destino dedicado, gravou `READ_EXTRA="$HOME/.claude/plugins/cache/mk/codereview/1.0.0/skills/codereview"` e `bin/sdd preflight` encontrou a skill com essa cobertura. O sensor confirmou a cobertura da skill pelos caminhos textual e resolvido e a recusa de um arquivo vizinho.
- `750dc213` — R2 deu `0 1 1`. Com `{"name":"fixture","scripts":{"test":"true"},"config":{"retries":01}}`, o jq aceitou o manifesto e `npm --offline test` saiu com rc 1 e `EJSONPARSE`. `bin/sdd install` saiu com rc 0, informou a falha de leitura e gravou `TEST_CMD="TODO"`. `bin/sdd preflight` saiu com rc 1 e exibiu `TEST_CMD not configured in .sdd/config.sh`. O controle com BOM, `retries:1` e `"text":"01"` gerou `npm test`, que passou em `npm --offline test`.
- `be8a05e9` — I2 deu `0 5 0`. Em uma fixture, `bin/sdd why 20261228-docs-fixture DOCS` indicou uma área pendente com `⛔ → aplicado em <SHA>` em `Status`. Depois de commitar a linha com `✅` em `Status` e o SHA da aplicação em `Evidence`, o comando retornou `DOCS: drift checklist complete`. `cmp` confirmou a proposta preservada. A instrução sobre as duas células foi conferida nos três destinos, e `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md` deu rc 0. [Modelo do PR](../../../templates/pr-body.md#L57) · [Publisher](../../../agents/sdd-publisher.md#L118) · [Pipeline](../../pipeline.md#L741)
- `be8a05e9` — A descrição da skill anuncia a consulta avulsa. A nota da L7e confere com o roteiro sobre estado do PR e `pr-ready`, sim para `sdd close`, união exclusiva da linha F6, registros fora do checkout guardado e resposta verificada ao único achado do bot em thread fechada. [Skill](../../../skills/sdd-worker/SKILL.md) · [Changelog](../../../skills/sdd-worker/CHANGELOG.md) · [Roteiro](../../../commands/sdd-worker.md)
- `a254a027` — Na árvore da missão, `bash bin/sdd why 20261228-l7f-install-e-marca-aplicada-da-docs DOCS` retornou checklist completo e nomeou a proposta pendente de aplicação autorizada em `.claude/rules/anatomia-do-agente.md`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1, I2, F1, R1 e R2 em `done`, com Checks e commits dos consertos. |
| [tests/check-preflight.sh](../../../tests/check-preflight.sh) | Sensor do instalador e do preflight com 269 aprovações no reteste. |
| [F1](#f1--primeira-instalação-falha-quando-home-está-ausente) | Reprodução original e resultado dos retestes. |
| [45-docs.md](45-docs.md) | Checklist da DOCS e proposta de anatomia para o PR. |

### F1 — Primeira instalação falha quando `HOME` está ausente

Em `21e33c59`, a busca inicial de skills em `phase_skills_check` expandia `$HOME` sob `set -u` quando `SDD_SKILLS_ROOT` também estava ausente. Isso interrompia `sdd install` antes de gravar `.sdd/config.sh`. Um job de preparação com ambiente mínimo ficava sem o comando de verificação e sem a configuração inicial, embora o manifesto estivesse legível.

Reprodução em Bash, partindo da raiz do kit. A fixture não tem remote nem executa o script do manifesto.

```bash
kit=$PWD
. "$kit/tests/isolate-git.sh"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
fixture=$(mktemp -d /tmp/sdd-qa-l7f-install.XXXXXX)
git init -qb main "$fixture"
printf '%s\n' '{"name":"fixture","scripts":{"test":"true"}}' > "$fixture/package.json"
rc=0
(cd "$fixture" && env -u HOME -u SDD_SKILLS_ROOT PHASE_ENGINE=claude "$kit/bin/sdd" install) || rc=$?
printf 'rc=%s\n' "$rc"
if [ -f "$fixture/.sdd/config.sh" ]; then
  sed -n '/^TEST_CMD=/p; /^READ_EXTRA=/p' "$fixture/.sdd/config.sh"
else
  printf 'config=ausente\n'
fi
```

- **Observado em `21e33c59`** — `HOME: unbound variable`, rc 1 e ausência de `.sdd/config.sh`.
- **Controles da primeira rodada** — a base `a426be07`, extraída com `git archive`, concluiu com rc 0 sem `HOME`. Em `21e33c59`, a instalação também concluiu com rc 0 ao receber um `HOME` descartável sem skills. Nos dois controles, foram gravados `TEST_CMD="npm test"` e `READ_EXTRA=""`.
- **Esperado** — concluir com rc 0, gravar `TEST_CMD="npm test"` e `READ_EXTRA=""` e informar que a leitura ficou pendente quando não houver uma raiz de skills disponível. Limitar o conserto à descoberta inicial, preservando a busca quando houver raiz explícita ou `HOME` disponível.
- **Reteste em `6da21a6fc1de913fa3004d652eed89cbeb4789bf`** — `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0. O Check registrou `0 1`, com uma aprovação exata de `install creates a Node config without HOME and leaves reads empty`. O sensor também confirmou o aviso e a descoberta com um `SDD_SKILLS_ROOT` explícito na ausência de `HOME`.
- **Jornada repetida no mesmo SHA** — a reprodução acima saiu com rc 0, exibiu `skill discovery skipped: neither HOME nor SDD_SKILLS_ROOT is set. READ_EXTRA remains empty.` e criou `.sdd/config.sh` com `TEST_CMD="npm test"` e `READ_EXTRA=""`.
- **Revalidação em `6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3`** — O sensor `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0 e o Check deu `0 1`. A reprodução saiu com rc 0, publicou o aviso de descoberta pendente e gravou `npm test` com `READ_EXTRA` vazio. O sensor também confirmou o controle com raiz explícita e entrada absoluta.

- **Reteste de fechamento em `a254a027524ae8df36fc7cf3ae1ca7765c0b9997`** — `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0 e o Check deu `0 1`. A reprodução acima saiu com rc 0, exibiu o aviso de descoberta pendente e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`. O sensor também confirmou a entrada absoluta com `SDD_SKILLS_ROOT` explícito e `HOME` ausente. F1 está vinculado a esta entrada do handoff.

## Boot da próxima fase

1. Leia os retestes de F1, R1 e R2 acima e os SHAs no [checkpoint.md](checkpoint.md). O comando `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` repete o sensor dos três consertos. A segunda rodada de REVIEW está registrada em [40-review-r2.md](40-review-r2.md).
2. Para o PR, leia o checklist e a proposta em [45-docs.md](45-docs.md). Rode `bash bin/sdd why 20261228-l7f-install-e-marca-aplicada-da-docs DOCS` na raiz e confira a menção à anatomia. Leve o trecho integral e sua localização ao checklist do [modelo do PR](../../../templates/pr-body.md).

## Pendências / Decisions for a Human

A pessoa autorizada aplica a proposta de `.claude/rules/anatomia-do-agente.md` após a aprovação no PR, registra o SHA da aplicação em `Evidence` e preenche `Status` com `✅`. [Proposta](45-docs.md)

## Riscos e não-feitos

- Os retestes de `preflight` usaram stubs locais para `gh`, `claude`, `codex` e `agent-browser`. O rc global também inclui falhas desses stubs. As verificações observaram a execução ou a recusa de `TEST_CMD` e os diagnósticos de cobertura da skill.
- A jornada da DOCS usou um commit de aplicação local à fixture. A aplicação da proposta real depende da pessoa autorizada no PR.

## Achados fora de escopo

A REVIEW já registrou a orientação sobre o commit do checklist e a grafia de `READ_EXTRA` com raiz explícita. [TODO.md](../../../TODO.md#contrato-e-configuração)
