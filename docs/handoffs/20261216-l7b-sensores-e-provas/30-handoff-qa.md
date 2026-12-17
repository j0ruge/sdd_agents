---
missao: 20261216-l7b-sensores-e-provas
fase: QA
status: done
sessao: 01a282d4-74d4-7040-b9af-c1e7855dafc6
data: 2026-12-17 04:33
gate: Em `ea18e2a0eb42257eff11761b057b258c9ba6446a`, `tests/run-all.sh` retornou 0 em 23 etapas (`suite green`). `tests/check-preflight.sh` confirmou que o filho já executava sleep no retorno da fixture. `tests/check-gates.sh` identificou as falhas de push e clone antes de close e conferiu as duas pontas do rename na REVIEW. `tests/check-hat.sh` conferiu origem e destino nos dois sentidos e aceitou o controle inteiramente permitido. `tests/check-adr.sh` confirmou dois IDs distintos e a reutilização do ID após rollback. `bash docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/check-i18.sh` retornou 17. `bash docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh` retornou 5. `bash docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh --selftest` retornou 1 com o Git herdado e 0 sem as duas variáveis. A reprodução descartável segue em F1.
qa_tested_head: ea18e2a0eb42257eff11761b057b258c9ba6446a
---

# Handoff — QA — Sensores e provas de aceitação do L7b

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Verifiquei seis jornadas de terminal. Um achado virou o incremento `F1`, agora `pending` para EXEC.
A suíte terminou verde. O I18 retornou 17 pares e a conferência nominal da L7b retornou 5.
Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `codex/l7b-sensores-e-provas`
- **Commit avaliado** `ea18e2a0eb42257eff11761b057b258c9ba6446a` `docs(l7b): registra a medição das provas de aceitação`
- **Árvore de trabalho** limpa ao executar os Checks
- **Suíte** `tests/run-all.sh` → rc 0 em 23 etapas, com saída final `suite green`
- **E2E** projeto CLI com `E2E_CMD` vazio e `APP_URL` ausente

## O que foi feito

- `cf11fc37` — o filho começou com atraso e a fixture confirmou o executável `sleep` pelo PID antes de devolver o controle ao preflight.
- `f8251c56` — os erros injetados de push e clone produziram diagnóstico da operação e do Git antes de `close`. Os controles de fast-forward, divergência, árvore suja e erro de fetch passaram.
- `8288eccf` — o chapéu e a REVIEW recusaram os renames com uma ponta fora do escopo, nos dois sentidos. O controle com ambas as pontas permitidas passou.
- `efc6a28d` e `48fc2929` — duas chamadas concorrentes reservaram `0001` e `0002`. Na falha de declaração da primeira, a segunda reutilizou `0001` após o rollback.
- `551df60b` — conferi a célula histórica I18 e reexecutei seu comando. Ela conserva `done` e `a033008` e devolve 17.
- `e3805ad5` — o modo nominal devolveu 5. O `--selftest` passou com o ambiente Git isolado. No ambiente herdado, reproduzi `F1`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Encaminhamento de `F1` ao EXEC e critérios de reteste. |
| `checkpoint-notas.md` | Referência à reprodução abaixo. |

### F1 — O autocontrole da L7b herda o repositório Git do chamador

**Jornada.** Na raiz do checkout, executar o Check I6 em um ambiente que fornece
`GIT_DIR` e `GIT_WORK_TREE`, como o da sessão de QA. O ponto de entrada é
`bash docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh --selftest`.

**Comando e entrada.** Usar um repositório descartável como destino das variáveis.
Executar os comandos na raiz do checkout da missão.

```bash
s=docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh
p=$(mktemp -d /tmp/sdd-l7b-git-env.XXXXXXXX)
env -u GIT_DIR -u GIT_WORK_TREE git init -q -b main "$p"
env -u GIT_DIR -u GIT_WORK_TREE git -C "$p" config --local user.name 'Controle QA'

env -u GIT_DIR -u GIT_WORK_TREE bash "$s" --selftest
printf 'controle rc=%s\n' "$?"
GIT_DIR="$p/.git" GIT_WORK_TREE="$p" bash "$s" --selftest
printf 'herdado rc=%s\n' "$?"
env -u GIT_DIR -u GIT_WORK_TREE git -C "$p" config --local user.name
```

**Observado.** O controle saiu com rc 0. Com as variáveis herdadas, saiu com
rc 1, avisou `re-init: ignored --initial-branch=main`, falhou ao criar
`valid/.git/expected.tsv` e mudou `user.name` do repositório descartável de
`Controle QA` para `fixture`. Na primeira execução, as mesmas chamadas atingiram
o Git temporário da sessão. Removi as três chaves locais gravadas pela fixture
e conferi o HEAD e a árvore limpa.

**Esperado.** Os dois chamados devem sair com rc 0, concluir os controles de
integração em repositórios próprios e preservar a configuração do repositório
descartável.

**Causa e reteste.** Em `check-resolutions.sh:93-103`, `closure_fixture` chama
`git init`, `git config` e `git add` com o ambiente Git do chamador. Em EXEC,
isolar as variáveis Git locais antes do primeiro comando Git do autocontrole.
O modo nominal consulta o histórico do checkout avaliado. Usar o mecanismo
existente em `tests/isolate-git.sh` como referência. Na suíte, reproduzir com
o repositório descartável e conferir tanto o rc como a preservação de
`user.name`. O Check de `F1` exige a asserção
`  ok    resolution selftest preserves the caller Git repository` em
`tests/check-todo.sh --selftest`, o autocontrole com
`GIT_DIR=/dev/null GIT_WORK_TREE=/dev/null` e a saída nominal `5`.

**Reteste.** Aguarda o commit de `F1`.

## Boot da próxima fase

EXEC começa pela entrada `F1` em **Artefatos**. Observar a regressão vermelha antes da correção e registrar o Check verde no checkpoint.
Na volta a QA, repetir a reprodução descartável e o Check I6, conferir a configuração do repositório descartável e regravar este handoff com o SHA testado. REVIEW usa esse SHA para reexecutar os Checks concluídos e a suíte.

## Pendências / Decisions for a Human

Nenhuma.

## Riscos e não-feitos

- A suíte atual passou sem exercitar o ambiente Git herdado do `--selftest` da L7b. O sensor de `F1` deve cobrir essa condição.
- Os recibos de revisão Codex e CI independente são medidos no SHA publicado, conforme o plano.

## Achados fora de escopo

Nenhum.
