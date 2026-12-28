---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: QA
status: done
sessao: 01a2bba1-5a00-71e1-ade6-0c1fe4a6f1a3
data: 2026-12-28 04:57
gate: 'Em `6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3`, com a árvore limpa, `tests/run-all.sh` terminou com `suite green`, rc 0 e 3.298 linhas de aprovação (log `.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-044231-zw98XM.log`). `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0 e 269 aprovações. I1/F1 deram `0 1` e R1/R2 deram `0 1 1`. Em fixtures Git, `env -u HOME -u SDD_SKILLS_ROOT PHASE_ENGINE=claude "$kit/bin/sdd" install` saiu com rc 0, avisou sobre a descoberta pendente e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`. `bin/sdd install` gravou `bun run lint && bun run build` com os dois scripts declarados e deixou `TODO` para o manifesto sem gates. `bin/sdd preflight` executou o comando Bun e recusou a pendência. `cmp` saiu com rc 0 após `bin/sdd install` e `bin/sdd install --force`. Com plugin registrado, `bin/sdd install` avisou e deixou `READ_EXTRA` vazio para o link amplo, e gravou apenas a pasta da skill para o link dedicado, reconhecida por `bin/sdd preflight`. `npm --offline test` recusou o manifesto com `retries:01` com `EJSONPARSE`. `bin/sdd install` avisou da falha de leitura e deixou `TEST_CMD="TODO"`, e `bin/sdd preflight` recusou esse valor. `bin/sdd why 20261228-docs-fixture DOCS` apontou uma área pendente com o SHA junto do símbolo em `Status` e retornou `drift checklist complete` com `✅` sozinho em `Status` e o SHA em `Evidence`. `cmp` confirmou a proposta preservada e a igualdade entre a fonte e o espelho do publisher.'
qa_tested_head: 6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3
---

# Handoff — QA — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

5 jornadas de terminal retestadas, 0 novos achados, 0 specs de navegador, 0 novos fixes e 0 decisões humanas de QA.
F1, R1 e R2 passaram no sensor e nas jornadas em `6bd9d058`. A suíte de entrada da fase registrou 3.298 aprovações.
A REVIEW começa pelos retestes de R1 e R2 e pela simulação do checklist da DOCS.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream configurado localmente.
- **Último commit avaliado** `6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3` — `docs(exec): registrar o fechamento de R2`.
- **Working tree** limpa durante a suíte de entrada e os retestes de terminal.
- **Suíte** `tests/run-all.sh` → `suite green`, rc 0 e 3.298 linhas de aprovação. [Log do runner](../../../.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-044231-zw98XM.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas foram percorridas pelo CLI em fixtures Git descartáveis.

## O que foi feito

- `f85c02d3` — I1 deu `0 1`. Com `bun.lock` e só `lint` e `build` entre os gates, `bin/sdd install` gravou `bun run lint && bun run build` e a entrada do plugin registrado. `bin/sdd preflight` executou a cadeia com Bun e encontrou a skill sem pedir `READ_EXTRA`. `cmp` saiu com rc 0 após a reinstalação simples e com `--force`. O controle com apenas `dev` e `test:arch` conservou `TEST_CMD="TODO"`, com aviso de ausência de script utilizável e recusa explícita no preflight.
- `be8a05e9` — I2 deu `0 5 0`. `bin/sdd why 20261228-docs-fixture DOCS` apontou uma área pendente com `⛔ → aplicado em <SHA>` na célula. Em seguida retornou `DOCS: drift checklist complete` com `✅` em `Status` e o SHA do commit da aplicação em `Evidence`, após commitar o checklist da fixture. `cmp` confirmou a preservação do trecho proposto e a igualdade do publisher com seu espelho. A leitura do diff confirmou a instrução nos três destinos. [Modelo do PR](../../../templates/pr-body.md#L57) · [Publisher](../../../agents/sdd-publisher.md#L118) · [Pipeline](../../pipeline.md#L741)
- `be8a05e9` — A descrição da skill anuncia a consulta avulsa. A nota da L7e confere com o roteiro do worker sobre o estado do PR e o `pr-ready`, o sim para `sdd close`, a união exclusiva da linha F6, os registros fora do checkout guardado e a resposta verificada ao único achado do bot em thread fechada. [Skill](../../../skills/sdd-worker/SKILL.md) · [Changelog](../../../skills/sdd-worker/CHANGELOG.md) · [Roteiro](../../../commands/sdd-worker.md)
- `72b8c0b5` — F1 deu `0 1`. A primeira instalação sem `HOME` nem `SDD_SKILLS_ROOT` voltou a passar na jornada da reprodução.
- `41f526e8` — R1 deu `0 1 1`. `bin/sdd install` avisou da recusa do link que resolvia para um ancestral e gravou `READ_EXTRA=""`. Para o destino dedicado, gravou `READ_EXTRA="$HOME/.claude/plugins/cache/mk/codereview/1.0.0/skills/codereview"`. `bin/sdd preflight` encontrou a skill sem pedir cobertura. O sensor confirma a cobertura para os caminhos textual e resolvido da skill e a recusa de um arquivo vizinho.
- `750dc213` — R2 deu `0 1 1`. Para `{"name":"qa","scripts":{"test":"true"},"config":{"retries":01}}`, o jq aceitou a leitura e `npm --offline test` saiu com rc 1 e `EJSONPARSE`. `bin/sdd install` saiu com rc 0, apontou a falha de leitura e gravou `TEST_CMD="TODO"`. `bin/sdd preflight` saiu com rc 1 e exibiu `TEST_CMD not configured in .sdd/config.sh`, sem aprovar o comando. O controle com BOM, número válido e `"01"` entre aspas gerou `npm test` e passou em `npm --offline test`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1, I2, F1, R1 e R2 em `done`, com os Checks e os commits dos consertos. |
| [tests/check-preflight.sh](../../../tests/check-preflight.sh) | Sensor do instalador e do preflight. A execução independente registrou 269 aprovações. |
| [F1](#f1--primeira-instalação-falha-quando-home-está-ausente) | Reprodução original e retestes de terminal. Esta entrada é o registro de F1. |
| [anatomy-proposal.md](anatomy-proposal.md) | Trecho que a DOCS leva ao checklist e ao PR para aplicação autorizada. |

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

## Boot da próxima fase

1. Comece pelas linhas R1 e R2 de [checkpoint.md](checkpoint.md) e pelos resultados acima. Reproduza os Checks com `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh`. A árvore medida foi `6bd9d058ab475cb3130707f0e7a8c2fb04a1b8e3`.
2. Confira a entrada F1, a orientação de I2 nos três destinos e a simulação com `bin/sdd why 20261228-docs-fixture DOCS`.
3. Na DOCS, registre o antes e o depois em `KAIZEN_LOG.md` com o ID completo `20261228-l7f-install-e-marca-aplicada-da-docs`. Leve [anatomy-proposal.md](anatomy-proposal.md) ao checklist de `45-docs.md` e ao PR.

## Pendências / Decisions for a Human

Nenhum achado de QA exige decisão humana. A pessoa autorizada aplica a proposta de anatomia após a aprovação no PR e registra o SHA em `Evidence`, com `✅` em `Status`.

## Riscos e não-feitos

- As jornadas de `preflight` usaram stubs locais de `gh` e `claude` que retornam falha. O rc global também inclui essas falhas. O aceite verificou as mensagens específicas de `TEST_CMD` e de cobertura da skill.
- A simulação da DOCS usou um commit de aplicação local. A publicação do PR e a aplicação da proposta real seguem após esta fase.
- O ambiente recusou a remoção da fixture em `/tmp/sdd-qa-l7f-close.csxxTB`. Os processos das verificações terminaram.

## Achados fora de escopo

A REVIEW já registrou a orientação sobre o commit de `45-docs.md` e a grafia de `READ_EXTRA` com raiz explícita. [TODO.md](../../../TODO.md#contrato-e-configuração)
