---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: EXEC
status: done
sessao: 01a2984f-5cd2-7623-a0d6-7f186685cba9
data: 2026-12-21 09:12
gate: "`SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" tests/run-all.sh` retornou 0 em 23 etapas na referência `98f3c572bbe21174b4ced63b66484833c6e9e06d` e na árvore de `2642242be6ab6214c99843466819b110bf33307f` com o checkpoint de R2 atualizado. Na árvore candidata, as 1040 âncoras de mutação passaram. `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` retornou 0 para os dez Checks na mesma árvore. R1 imprimiu `0 1 1 1 1 1 1 1` e R2 imprimiu `1 1 1 1 1`."
---

# Handoff — EXEC — Execução, coordenação e retomada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os nove achados técnicos da L7d passaram nos Checks.
F1 cobre o bloqueio de QA com TL;DR acima do limite. R1 cobre o bloqueio de TICKET forçada com Jira desligado.
R2 faz o Check R1 reprovar quando um sensor complementar falha após imprimir as asserções.
A suíte passou em 23 etapas e os dez Checks passaram. QA começa pelo controle e pelas quatro falhas de R2.

## Estado do repo

- **Branch** `codex/l7d-execucao-coordenacao-retomada`. A branch está sem upstream configurado.
- **Commit técnico final** `2642242b` (`fix(exec): exige sucesso dos sensores complementares de R1`).
- **Working tree** limpa após o commit que registra o checkpoint, as notas e este handoff.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` retornou 0 em 23 etapas na árvore de R2.
- **E2E** `E2E_CMD` está vazio. Os sensores de CLI usam fixtures locais.

## O que foi feito

- `68b5b41a` · I1 · #472. A retomada bloqueada termina com rc 3 antes de abrir sessão. O Check retornou `1 1 1 1 1 1 1 1`. Sensor `tests/check-autonomy.sh`.
- `5f4359b5` · I2 · #479 e #485. O guia ensina a reabrir o incremento após decisão e a identificar o PID efetivo no lançamento destacado. O Check retornou `1 1 1`. Sensor `tests/check-hat.sh` e instruções em `docs/failure-modes.md`.
- `f697d3f7` · I3 · #480 e #484. A ajuda explica `--budget-override` e o journal registra que o subtotal pode excluir custo de sessão órfã. O Check retornou `1 1 1 1`. Sensores `tests/check-hat.sh` e `tests/check-dry-run.sh`.
- `c0575ee4` · I4 · #483. As duas passagens pelo gate de PR orientam esperar o término da conferência final. O Check retornou `1 1 1`. Sensor `tests/check-autonomy.sh`.
- `b356335d` · I5 · #487. A aprovação fora da base informa de onde TICKET corta a branch e o risco para o plano. O Check retornou `1 1`. Sensor `tests/check-gates.sh`.
- `3ae3bafe` · I6 · #503. O aviso conta commits que tocam os caminhos de comportamento. O Check retornou `1 1`. Sensor `tests/check-preflight.sh`.
- `537f1d57` · I7 · #508. O censo usa o caminho local de `log_dir` e orienta repetir o comando no worktree da execução quando a pasta está ausente. O Check retornou `1 1 1`. O fixture de `tests/check-hat.sh` confirmou o cabeçalho, o boot bill e o rc 0 nesse cenário. O checkout com pasta vazia preservou seu relatório. O ligado com logs mostrou uma sessão EXEC, dois turnos e uma recusa em REVIEW. O guia em `docs/pipeline.md` explica onde consultar os logs.

- `a878c812` — A resolução da #485 voltou ao limite de oito linhas. Em `6d65247c`, `bash tests/run-all.sh` retornou 1 somente pela nona linha do item. Na árvore idêntica à de `a878c812174793b96817dd0866ba019eb0a2e553`, a suíte retornou 0 em 23 etapas, com 1040 âncoras de mutação válidas. `bash tests/check-todo.sh --check TODO.md` e `--anchors` confirmaram os 76 itens e suas âncoras. `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` aprovou os sete Checks na árvore candidata.

### Retorno de QA — F1

- `7a2bd771` · F1 · O gate lê o bloqueio explícito de QA antes do limite do TL;DR. Com 21 linhas, os relances abriam 2, 1 e 2 sessões em `run`, `retry` e `run --phase QA`. Após a correção, os três retornam 3 com zero sessões, HEAD preservado e um evento `QA / handoff-blocked`, também no controle de 20 linhas. `tests/check-autonomy.sh` cobre as seis chamadas. O controle de `tests/check-gates.sh` manteve a recusa de um handoff `done` com 21 linhas.

### Retorno de REVIEW — R1

- `8777bbc7` · Achado 1 · `sdd run <missão> --phase TICKET --max-phases 1` respeita `10-ticket.md` bloqueado com `JIRA_ENABLED=false`. O vermelho abriu uma sessão e alterou HEAD. O teste verde confere rc 3, zero chamadas e sessões, HEAD preservado e um único evento `TICKET / handoff-blocked`. Os controles cobrem Jira ligado, handoff ausente e fase derivada com Jira desligado.
- `8777bbc7` · Achado 2 · O Check de R1 retornou `0 1 1 1 1 1 1 1`. Os seis últimos valores correspondem a I1, I2, I3, I5, I6 e I7. A célula reaproveita a saída de `tests/check-autonomy.sh` pelo descritor 3 e executa os demais sensores. A retirada de cada uma das 29 asserções da entrada da sonda reprovou apenas o seu grupo.

| Vínculo | Evidência complementar |
|---|---|
| I1 | Fases derivada e forçada, recusa ordinária após liberar TICKET e bloqueio declarado pela sessão de QA. |
| I2 | A receita publicada lança um filho em sessão própria e redireciona as saídas. O stash identificado recupera a edição rastreada e o arquivo novo. |
| I3 | O aviso segue o `LEFTOVER` do stream órfão. O subtotal e os campos de custo desconhecido se mantêm. A rodada com árvore suja e streams fechados ou já tratados preserva a contagem de avisos. |
| I5 | As recusas preservam os três artefatos, a branch e o tip. As aprovações preservam o conteúdo esperado e fazem commit no checkout escolhido pelo operador. |
| I6 | As refs locais medem o atraso informativo no stdout e o atraso misto no stderr, com a contagem de commits pertinente a cada caso. |
| I7 | O principal sem pasta orienta onde consultar e preserva cabeçalho, boot bill e rc. Com pasta vazia não há aviso. O ligado conta uma sessão, dois turnos e uma recusa. |

```python
# BEGIN REVIEW R1
from concurrent.futures import ThreadPoolExecutor
import os
import subprocess
import sys

# Cada grupo exige as asserções que faltavam à célula original.
checks = [
    ("I1", "autonomy", (
        "run 20260101-fixture --phase TICKET: preexisting TICKET block returns 3 without a session or intervention",
        "run 20260101-fixture --phase TICKET: one escalation names the TICKET handoff in the ledger and on the terminal",
        "a forced TICKET with Jira disabled stops before admission when its handoff is blocked",
        "a forced TICKET with Jira disabled still opens a session without a handoff",
        "derived execution skips a blocked TICKET when Jira is disabled",
        "run after the ticket block is cleared reaches the ordinary no-progress stop",
        "retry after the ticket block is cleared admits one session",
        "a QA session that declares blocked stops even under --max-phases 1",
    )),
    ("I2", "hat", (
        "help: the published recipe forks from a shell without job control and redirects all streams",
        "doc: an identified stash restores the tracked edit and the untracked file",
    )),
    ("I3", "dry-run", (
        "the journal writes LEFTOVER before the session opened over a dead session's leftovers",
        "an orphan stream adds a cost warning immediately after its LEFTOVER row",
        "an orphan cost warning preserves the recorded subtotal and unknown cost fields",
        "a dirty tree with closed or retired streams adds no cost warning",
    )),
    ("I5", "gates", (
        "approval on the configured base is quiet when TICKET will cut the branch",
        "declining approval on the configured base preserves the plan and git state",
        "approval off the base warns before the prompt where TICKET cuts and why the plan is at risk",
        "declining approval leaves the tip, branch and pending artifacts alone",
        "approval with a placeholder branch and yes commits the whole directory on the current branch",
        "approval on the current branch commits the original plan and checkpoint",
        "approval on the configured base commits the plan there without a warning",
    )),
    ("I6", "preflight", (
        "lag from findings and their baseline is reported once on stdout",
        "mixed lag warns once on stderr and counts two behavior paths in one commit once",
    )),
    ("I7", "hat", (
        "census: missing logs preserve the header, boot bill and successful exit",
        "census: missing logs name the path and where to rerun the command",
        "census: an existing empty directory keeps the boot bill without missing-directory advice",
        "census: the worktree with logs receives no missing-directory advice",
        "census: EXEC counts its one session and its turns",
        "census: denials are summed off the result",
    )),
]


def run_sensor(sensor):
    result = subprocess.run(
        ["bash", f"tests/check-{sensor}.sh"],
        stdout=subprocess.PIPE, text=True, check=False,
    )
    return result.stdout.splitlines() if result.returncode == 0 else []


def measure(outputs):
    bits = []
    for increment, sensor, assertions in checks:
        missing = [label for label in assertions
                   if outputs[sensor].count(f"  ok    {label}") != 1]
        for label in missing:
            print(f"{increment}: asserção ausente ou duplicada em check-{sensor}.sh — {label}",
                  file=sys.stderr)
        bits.append(int(not missing))
    return bits


if __name__ == "__main__":

    # O Check já executou autonomia. O descritor 3 carrega aquela mesma saída.
    with os.fdopen(3) as autonomy:
        outputs = {"autonomy": autonomy.read().splitlines()}
    sensors = dict.fromkeys(sensor for _, sensor, _ in checks if sensor != "autonomy")
    with ThreadPoolExecutor() as executor:
        outputs.update(zip(sensors, executor.map(run_sensor, sensors)))
    print(*measure(outputs))
# END REVIEW R1
```

### Retorno de REVIEW — R2

- `2642242b` · Achado 1 da r2 · A sonda de R1 só usa as asserções complementares de
  subprocessos que retornam 0. Com rc 23 após emitir todas as asserções, `hat`
  reprova I2 e I7, `dry-run` reprova I3, `gates` reprova I5 e `preflight` reprova I6.
  O verificador de R1 retornou 1 nos quatro casos e 0 no controle.
- O Check de R2 passou de `1 0 0 0 0` na referência para `1 1 1 1 1` após a correção.
  Restaurar a linha que aceitava o stdout sem verificar o rc reproduziu `1 0 0 0 0`.
  Os sensores reais mantiveram o vetor nominal de R1 em `0 1 1 1 1 1 1 1`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Os dez Checks, resultados esperados e SHAs técnicos. |
| `checkpoint-notas.md` | Evidência por incremento, em ordem de execução. |
| `01-plano.md` | A sonda dos Checks e as jornadas de aceite local. |
| `40-review-r2.md` | O fixture de R2 com o controle e as quatro falhas após a emissão das asserções. |
| `TODO.md` | Os nove achados com seus SHAs de resolução e os dois registros abertos por REVIEW. A fila contém 78 itens. |

## Boot da próxima fase

QA começa pela seção R2 deste handoff e pela reprodução do achado 1 em `40-review-r2.md`. Rode o Check de R2 e confirme `1 1 1 1 1`. O primeiro valor confirma o controle verde. Os quatro seguintes confirmam a recusa de R1 quando cada sensor complementar retorna 23 depois de imprimir as asserções. No Check R1 com os sensores reais, confira `0 1 1 1 1 1 1 1`.

Na jornada de admissão de R1, force TICKET com Jira desligado e o handoff bloqueado. Confira rc 3, zero chamadas e sessões, HEAD preservado e uma escalada TICKET. Repita com Jira ligado e use os controles sem handoff e por derivação normal. A seção F1 de `30-handoff-qa.md` contém a jornada de relances de QA. Registre o SHA avaliado no handoff de QA.

Ler `00-missao.md`, `01-plano.md` e `checkpoint.md`. Da raiz, rodar `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` e repetir as jornadas do plano com Bash, Git, Python 3 e jq. Os sensores criam a configuração e os repositórios descartáveis. As jornadas usam JIRA, gh, harness e custos simulados.

Para #508, consultar a mesma missão no checkout principal e no ligado com streams. Conferir o caminho e a instrução no principal sem pasta, a saída com pasta vazia e os totais no checkout ligado. Para #472, #483 e #487, observar a ordem das mensagens e a contagem de sessões ou chamadas. As demais jornadas conferem a recuperação documentada, a ajuda do teto, o journal e o aviso de versão.

## Pendências / Decisions for a Human

- Após a integração, o operador confirma cada correção na base remota antes do PR de limpeza e da baixa no espelho, conforme `01-plano.md`.

## Riscos e não-feitos

- Os streams continuam locais a cada worktree. A consulta depende de o checkout da execução e seus logs ainda existirem.
- A publicação, a limpeza dos nove itens e a baixa no espelho são atos posteriores.
- As cópias ignoradas `.sdd-tmpguard-i7.aY5Vhg` e `.sdd-tmpguard-i7-candidate.ktnelz` ficaram no workspace após o harness recusar a remoção recursiva da referência.

- As cópias ignoradas de teste de F1 ficaram no workspace após o harness recusar a remoção recursiva da cópia usada para observar a regressão.

## Achados fora de escopo

Nenhum achado funcional fora do escopo no I7.

Nenhum achado funcional fora do escopo em F1.

Os achados 3 e 4 de `40-review-r1.md` estão no `TODO.md` em registros sobre o recibo do plano e a tabela de autonomia.
