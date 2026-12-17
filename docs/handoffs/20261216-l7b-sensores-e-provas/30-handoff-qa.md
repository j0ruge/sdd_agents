---
missao: 20261216-l7b-sensores-e-provas
fase: QA
status: done
sessao: 01a282d4-74d4-7040-b9af-c1e7855dafc6
data: 2026-12-17 09:52
gate: Reteste após R1 em 0362728eec41a4aa6c269103988e0958cc9a7769. tests/run-all.sh passou no sandbox Codex. Os controles verificaram as duas pontas do renome no índice, o ADR já vinculado após interrupção e a resolução no upstream configurado. F1 ficou verde, I6 retornou 5 e I18 retornou 17.
qa_tested_head: 0362728eec41a4aa6c269103988e0958cc9a7769
---

# Handoff — QA — Sensores e provas de aceitação do L7b

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O QA verificou seis jornadas de terminal. O reteste de `F1` confirmou que o Git dos repositórios descartáveis fica isolado do roteamento do chamador.
A suíte terminou verde. O I18 retornou 17 pares e a conferência nominal da L7b retornou 5.
Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `codex/l7b-sensores-e-provas`
- **QA inicial** `ea18e2a0eb42257eff11761b057b258c9ba6446a`.
- **Reteste de F1 no sandbox Codex** `585feeaadf2dcde6ce47cae1648ae6dffb698a55`.
- **Reteste de R1 no sandbox Codex** `0362728eec41a4aa6c269103988e0958cc9a7769`.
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
`git init`, `git config` e `git add` com o ambiente Git do chamador. A fixture
carrega `tests/isolate-git.sh` do checkout que contém o script antes do primeiro
comando Git. O modo nominal consulta o histórico do checkout avaliado.
O Check usa `check-resolutions.sh --selftest-git-routing` para testar
o ambiente herdado com um repositório descartável.

**Reteste.** Em `585feeaadf2dcde6ce47cae1648ae6dffb698a55`, a suíte completa e o autocontrole rodaram
no sandbox Codex. O probe conferiu configuração, índice, HEAD, refs e árvore
do Git isca. O histórico I18 devolveu 17, e o Check nominal devolveu 5.
Uma execução a partir de um diretório com helpers de teste de controle
também usou o isolador do checkout original.

## Reteste das correções da revisão

Em `0362728eec41a4aa6c269103988e0958cc9a7769`, a suíte completa no sandbox confirmou os renomes
preparados no índice, incluindo o estado anterior à sessão, e
preservou um ADR cujo vínculo com a spec já tinha sido gravado
quando o alocador recebeu a interrupção. O autoteste executou
a prova do I6 pelo upstream configurado.

Os controles de isolamento Git, I6 e I18 passaram no mesmo SHA.

## Boot da próxima fase

REVIEW usa `0362728eec41a4aa6c269103988e0958cc9a7769` para conferir os oito Checks e a suíte do host.

## Pendências / Decisions for a Human

Nenhuma.

## Riscos e não-feitos

- O controle de isolamento executa o autocontrole com roteamento Git herdado por meio de um repositório descartável.
- Os recibos de revisão Codex e CI independente são medidos no SHA publicado, conforme o plano.

## Achados fora de escopo

Nenhum.
