---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: QA
status: done
sessao: 01a2bb53-0c99-77a1-a30d-61576a7cd3b9
data: 2026-12-28 03:30
gate: Em `6da21a6fc1de913fa3004d652eed89cbeb4789bf`, com a árvore limpa, `tests/run-all.sh` terminou com `suite green` (rc 0, log `.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-031708-3Mr8S0.log`). `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` retornou rc 0 e o Check de F1 deu `0 1`. Em Git descartável, `env -u HOME -u SDD_SKILLS_ROOT PHASE_ENGINE=claude "$kit/bin/sdd" install` saiu com rc 0, avisou que a descoberta de skills ficou pendente e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`. Na primeira rodada, em `21e33c590c0f8d028a3caa488aff3976131af47a`, `bin/sdd why 20261228-docs-fixture DOCS` acusou uma área pendente com `⛔ → aplicado em SHA` em `Status` e retornou `DOCS: drift checklist complete` com `✅` em `Status` e o SHA em `Evidence`, com o trecho proposto preservado.
qa_tested_head: 6da21a6fc1de913fa3004d652eed89cbeb4789bf
---

# Handoff — QA — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

2 jornadas de terminal percorridas no ciclo, 1 defeito confirmado e corrigido em F1, 0 specs de navegador e 0 achados para decisão humana.
O Check de F1 e a primeira instalação sem `HOME` passaram em `6da21a6f`. A jornada da DOCS passou na primeira rodada. A REVIEW começa pelas evidências de F1 e I2.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream configurado.
- **Último commit avaliado** `6da21a6fc1de913fa3004d652eed89cbeb4789bf`, `docs(exec): registrar o fechamento de F1`.
- **Working tree** limpa durante o Check e a instalação.
- **Suíte** `tests/run-all.sh` → `suite green`, rc 0, com 3.285 linhas de aprovação. O runner mediu o SHA avaliado e gravou `.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-031708-3Mr8S0.log`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. O ciclo percorreu as jornadas pelo CLI.

## O que foi feito

- `f85c02d3` — o sensor de instalação passou. Na primeira rodada em `21e33c59`, registrou `bun run lint && bun run build`, a recusa de `TEST_CMD="TODO"` sem scripts utilizáveis e a preservação da configuração nas reinstalações, inclusive com `--force`. O install gravou o diretório da cópia registrada do plugin e o preflight reconheceu a cobertura. A asserção agrupada passou de novo em `6da21a6f`.
- `be8a05e9` — a primeira rodada registrou uma área pendente para `⛔ → aplicado em a0595f9b8b78ac69a4ebefaafb32b267744d8b4a` em `Status`. Com `✅` sozinho em `Status` e o SHA em `Evidence`, retornou `DOCS: drift checklist complete`. O `cmp` da seção `Proposed text` saiu com rc 0. Em `6da21a6f`, `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md` voltou a sair com rc 0. [Modelo do PR](../../../templates/pr-body.md#L57), [publisher](../../../agents/sdd-publisher.md#L118) e [pipeline](../../pipeline.md#L741).
- `be8a05e9` — a descrição da skill anuncia a consulta avulsa. A nota da L7e confere com `commands/sdd-worker.md` quanto ao estado do PR e ao `pr-ready`, ao sim para `sdd close`, à união da linha F6, aos registros fora do checkout guardado e à resposta verificada ao único achado de bot em thread fechada.
- `72b8c0b5` — F1 corrige a primeira instalação sem `HOME` nem `SDD_SKILLS_ROOT`. O Check e a nova passagem pela jornada foram confirmados em `6da21a6fc1de913fa3004d652eed89cbeb4789bf`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 em `done`, com o Check e o SHA do conserto. A entrada abaixo registra o reteste. |
| [anatomy-proposal.md](anatomy-proposal.md) | Trecho que a DOCS leva ao checklist e ao PR para aplicação autorizada. |
| [F1](#f1--primeira-instalação-falha-quando-home-está-ausente) | Reprodução original e reteste de terminal. O registro da descoberta está nesta entrada. |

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

## Boot da próxima fase

1. A REVIEW começa pela [entrada F1](#f1--primeira-instalação-falha-quando-home-está-ausente) e pela linha correspondente em [checkpoint.md](checkpoint.md). Compare o rc 1 e a configuração ausente em `21e33c59` com o aviso, o rc 0 e a configuração gerada em `6da21a6f`. O sensor também comprova a descoberta com uma raiz explícita sem `HOME`.
2. Confira a orientação de I2 nos três destinos citados e os cinco fatos do changelog da L7e em `commands/sdd-worker.md`.
3. Na DOCS, registre o antes e o depois em `KAIZEN_LOG.md` com o ID completo `20261228-l7f-install-e-marca-aplicada-da-docs`. Leve [anatomy-proposal.md](anatomy-proposal.md) ao checklist de `45-docs.md` e ao PR.

## Pendências / Decisions for a Human

Nenhum achado de QA exige decisão humana. A pessoa autorizada pelo plano aplica a proposta de anatomia e registra o SHA em `Evidence`, com `✅` em `Status`.

## Riscos e não-feitos

- A prova da DOCS foi local e usou o SHA de aplicação da fixture. A aplicação da proposta desta missão e sua publicação seguem o fluxo da DOCS e do PR.
- Na redação da proposta de anatomia, considere o caso coberto pelo teste de F1 com `SDD_SKILLS_ROOT` explícito e sem `HOME`. A entrada gerada é absoluta. `skill_read_entry` usa `$HOME` literal para caminhos sob esse diretório.
- O ambiente recusou a remoção da fixture de reteste em `/tmp/sdd-qa-l7f-install.6xwpKh`.

## Achados fora de escopo

Nenhum achado admitido para `TODO.md` no fechamento.
