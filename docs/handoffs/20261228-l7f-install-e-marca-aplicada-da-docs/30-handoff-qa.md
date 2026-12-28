---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: QA
status: done
sessao: 01a2bb2f-1105-7220-b8e5-d668911ac5e6
data: 2026-12-28 02:51
gate: Em 21e33c590c0f8d028a3caa488aff3976131af47a, tests/run-all.sh terminou com suite green no log .sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-023748-eJqNMV.log. npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh saiu com rc 0, gerou bun run lint && bun run build, confirmou READ_EXTRA da cópia registrada, preservou a configuração até com --force e recusou TEST_CMD=TODO sem scripts de gate. Em um Git descartável, bin/sdd why 20261228-docs-fixture DOCS apontou uma área pendente com ⛔ → aplicado em SHA e respondeu drift checklist complete com ✅ em Status e SHA em Evidence, com a proposta preservada. A primeira instalação sem HOME saiu com rc 1 antes de gravar a configuração. F1 pendente para reteste.
qa_tested_head: 21e33c590c0f8d028a3caa488aff3976131af47a
---

# Handoff — QA — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

2 jornadas de terminal percorridas, 1 defeito confirmado, 0 specs de navegador, 1 fix pendente e 0 achados para decisão humana.
A jornada da DOCS e os cenários previstos de instalação passaram. A primeira instalação sem `HOME` falhou e segue para a EXEC como F1.

## Estado do repo

- **Branch:** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, com base em `origin/main` (`a426be07`) e sem referência remota local para a branch da missão.
- **Último commit avaliado:** `21e33c590c0f8d028a3caa488aff3976131af47a`, `chore(exec): fechar o incremento I2 e encaminhar a QA`.
- **Working tree:** limpa na medição. O commit da QA registra o parecer e F1.
- **Suíte:** `tests/run-all.sh` → `suite green` no log `.sdd/logs/20261228-l7f-install-e-marca-aplicada-da-docs/gate-exec-test-20261228-023748-eJqNMV.log`, produzido pelo runner para o SHA avaliado.
- **E2E:** `E2E_CMD` e `APP_URL` vazios. As duas jornadas foram verificadas pelo CLI.

## O que foi feito

- `f85c02d3` — `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` saiu com rc 0. Com Bun, o comando ficou `bun run lint && bun run build`. Sem scripts utilizáveis, o install deixou `TEST_CMD="TODO"` e o preflight recusou o valor sem aprová-lo. O install adotou o diretório da cópia registrada do plugin e o preflight reconheceu a skill sem pedir outra entrada. A fixture confirmou arquivos idênticos nas duas reinstalações, inclusive com `--force`. A variação sem `HOME` está em F1.
- `be8a05e9` — `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md` saiu com rc 0. Os três destinos indicam `✅` sozinho em `Status` e o SHA em `Evidence`. O modelo e o publisher conservam o item e os trechos no PR. [Modelo do PR](../../../templates/pr-body.md#L57), [publisher](../../../agents/sdd-publisher.md#L118) e [pipeline](../../pipeline.md#L741).
- `be8a05e9` — na fixture Git `20261228-docs-fixture`, `bin/sdd why 20261228-docs-fixture DOCS` reconheceu a proposta pendente com o marcador `⛔`. Depois de aplicar e commitar o trecho, a grafia `⛔ → aplicado em a0595f9b8b78ac69a4ebefaafb32b267744d8b4a` em `Status` deixou uma área pendente. Após o commit com `✅` sozinho em `Status` e o SHA em `Evidence`, a saída foi `DOCS: drift checklist complete`. O `cmp` da seção `Proposed text` devolveu rc 0.
- `be8a05e9` — a descrição da skill anuncia a consulta avulsa. A nota da L7e confere com `commands/sdd-worker.md` quanto a `pr-ready` e ao estado do PR, ao sim explícito para `sdd close`, à união limitada à linha F6, aos registros fora do checkout guardado e à resposta verificada ao achado único de bot com a thread fechada.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 pendente, com Check dirigido e nova passagem pela primeira instalação sem `HOME`. |
| [anatomy-proposal.md](anatomy-proposal.md) | Trecho que a DOCS deve levar ao checklist e ao PR para aplicação autorizada. |

### F1 — Primeira instalação falha quando `HOME` está ausente

A busca inicial de skills em `phase_skills_check` (`bin/sdd:7288`) expande `$HOME` sob `set -u` quando `SDD_SKILLS_ROOT` também está ausente. Isso interrompe `sdd install` antes da criação de `.sdd/config.sh`. Um job de preparação com ambiente mínimo fica sem o comando de verificação e sem a configuração inicial, embora o manifesto esteja legível.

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
- **Controles** — a base `a426be07`, extraída com `git archive`, concluiu com rc 0 sem `HOME`. O HEAD também concluiu com rc 0 quando recebeu um `HOME` descartável sem skills. Nos dois controles, foram gravados `TEST_CMD="npm test"` e `READ_EXTRA=""`.
- **Esperado** — concluir com rc 0, gravar `TEST_CMD="npm test"` e `READ_EXTRA=""` e informar que a leitura ficou pendente quando não houver uma raiz de skills disponível. Limitar o conserto à descoberta inicial, preservando a busca quando houver raiz explícita ou `HOME` disponível.
- **Regressão e reteste** — a EXEC acrescenta a fixture em `tests/check-preflight.sh`, observa a falha antes do conserto e valida o Check do checkpoint. A QA repete separadamente a reprodução acima no commit corrigido. Reteste pendente. Nenhum registro `BUG` está vinculado a F1.

## Boot da próxima fase

1. A EXEC começa por [F1](#f1--primeira-instalação-falha-quando-home-está-ausente) e pela linha correspondente em [checkpoint.md](checkpoint.md). Use `tests/check-preflight.sh` como sensor e a instalação em Git descartável como jornada de reteste.
2. Depois de F1, a QA registra o Check e o resultado da nova instalação no SHA corrigido. Para a REVIEW, compare a correção com o comportamento medido em `21e33c59` e confira os três destinos da orientação da DOCS e os cinco fatos do roteiro da L7e.
3. Na DOCS, registre o antes e depois em `KAIZEN_LOG.md` com o ID completo `20261228-l7f-install-e-marca-aplicada-da-docs`. Leve [anatomy-proposal.md](anatomy-proposal.md) ao checklist de `45-docs.md` e ao PR.

## Pendências / Decisions for a Human

Nenhum achado de QA exige decisão humana. A aplicação da proposta de anatomia continua com a pessoa autorizada pelo plano, que registra o SHA efetivo em `Evidence`.

## Riscos e não-feitos

- A conclusão da primeira instalação sem `HOME` aguarda F1.
- A prova da DOCS foi local e usou o SHA de aplicação da fixture. A aplicação da proposta desta missão e sua publicação seguem o fluxo da DOCS e do PR.

## Achados fora de escopo

Nenhum achado admitido para `TODO.md` nesta rodada.
