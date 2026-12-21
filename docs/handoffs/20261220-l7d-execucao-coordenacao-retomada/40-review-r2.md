---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: REVIEW
rodada: 2
status: done
sessao: 01a29817-10f8-7101-a316-458a60ade40e
data: 2026-12-21 07:42
gate: "`SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" tests/run-all.sh` executado sem reúso no SHA 171969aed29c0df1f9e1971702ae64559e1ebf1b, rc 0, 23 etapas e 1040 âncoras de mutação válidas. Nove Checks executados sem reúso no mesmo SHA, rc 0. Árvore limpa na medição. R1 confirmou a parada de TICKET forçada. A reprodução do achado 1 confirmou o falso verde quando os quatro sensores complementares falham após suas asserções e deixa R2 pendente."
reviewed_head: 171969aed29c0df1f9e1971702ae64559e1ebf1b
---

# Review — rodada r2 — Execução, coordenação e retomada

## TL;DR

Os nove Checks e as 23 etapas da suíte passaram no delta. R1 confirmou a parada da TICKET forçada antes da sessão. A sonda de R1 declarou verde em quatro controles com sensor complementar encerrado em erro. Um achado médio virou R2. Nota geral B.

## Nota da rodada

`codereview base=ebb1659d92ec86b0338aa5d9bd879f9afda357cb` delimitou a revisão ao intervalo até `171969aed29c0df1f9e1971702ae64559e1ebf1b`. Li 11 dos 12 caminhos do delta. Usei as notas de boot fornecidas para o diário, sem abrir seu conteúdo no checkout. A verificação de prosa seguiu pela leitura direta depois de duas saídas truncadas do verificador.

| Commit | Papel no delta |
|---|---|
| `59c03ddc` | Relatório da r1, entrada de R1 e dois itens de backlog. O contador e a baseline medem 78 itens. |
| `8777bbc7` | Correção de TICKET forçada com Jira desligado, controles de autonomia e aprovação e atualização das duas instruções correspondentes. |
| `93296afe` | R1 em `done`, célula de aceite e sonda complementar do handoff de EXEC. |
| `171969ae` | Handoff de QA no SHA de entrada da r2. O SHA testado pela QA é `93296afe`. Entre as duas árvores, o Git lista o handoff de QA e o diário. |

Comando dos Checks, executado na raiz:

~~~bash
SDD_MUTATION_FIXTURE_ROOT="$PWD" /home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md --review 20261220-l7d-execucao-coordenacao-retomada
~~~

O sensor retornou 0 no SHA `171969aed29c0df1f9e1971702ae64559e1ebf1b`. `verified_inputs` ficou vazio. Os Checks executam os fixtures e leem o Git, o runner e seus resultados locais. O checkpoint dispensa o reúso dessas células. A execução da suíte configurada foi independente e usou a raiz do checkout para o controle de autonomia que exige um diretório fora de `/tmp`. Os três casos opcionais de Codex nativo ficaram em `skipped`.

| Check | Decisão | Esperado e observado |
|---|---|---|
| I1 | Executado | `1 1 1 1 1 1 1 1` |
| I2 | Executado | `1 1 1` |
| I3 | Executado | `1 1 1 1` |
| I4 | Executado | `1 1 1` |
| I5 | Executado | `1 1` |
| I6 | Executado | `1 1` |
| I7 | Executado | `1 1 1` |
| F1 | Executado | `0 1 1 1 1 1 1` |
| R1 | Executado | `0 1 1 1 1 1 1 1` |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I1","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I2","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I3","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I4","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I5","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I6","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I7","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"F1","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1","got":"0 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R1","head":"171969aed29c0df1f9e1971702ae64559e1ebf1b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1 1","got":"0 1 1 1 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

#### Mitigações e cobertura

| Risco em `01-plano.md` | Propriedade medida e vínculo |
|---|---|
| Linha 217 · I1 | I1 confirma o bloqueio de TICKET derivada. R1 acrescenta TICKET forçada com Jira ligado e desligado, derivação com Jira desligado, liberação pós-bloqueio e bloqueio declarado pela própria sessão de QA. `tests/check-autonomy.sh:2231`, `:2257`, `:2271`, `:2277`, `:2285` e `:2381`. |
| Linha 218 · I2 | I2 confere as instruções. R1 comprova sessão própria e PID distinto do launcher, redirecionamentos e restauração por stash da edição e do arquivo novo. `tests/check-hat.sh:1338` e `:1356`. |
| Linha 219 · I3 | I3 mede o aviso. R1 compara ordem no journal, subtotal antes e depois, campos desconhecidos e controle com árvore suja e streams fechados ou tratados. `tests/check-dry-run.sh:1152`, `:1163` e `:1180`. |
| Linha 220 · I4 | I4 torna PLAN pendente depois de PR passar na primeira tentativa e no retry. Nos dois caminhos o aviso antecede o diagnóstico de PLAN, com uma e duas chamadas ao harness, respectivamente. |
| Linha 221 · I5 | I5 exercita o prompt. R1 usa `n` e `y` na base e na lateral e confere branch, pais dos commits e conteúdo dos artefatos. `tests/check-gates.sh:6056`, `:6075`, `:6110`, `:6116` e `:6138`. |
| Linha 222 · I6 | I6 cria refs locais. R1 confere uma informação em stdout para TODO e baseline e um aviso em stderr que conta uma vez o commit com dois caminhos de comportamento. `tests/check-preflight.sh:3519` e `:3528`. |
| Linha 223 · I7 | I7 consulta a missão nos dois worktrees. R1 confere cabeçalho, boot bill, ausência de aviso com pasta vazia e resumo de uma sessão, dois turnos e uma recusa no checkout ligado. `tests/check-hat.sh:1558`, `:1570`, `:1580` e `:1582`. |

As propriedades nominais que faltavam na r1 passaram a ter asserções. A validade dos resultados complementares de I2, I3, I5, I6 e I7 ainda exige a verificação do rc do sensor que os produziu. O achado 1 reproduz a lacuna e R2 fixa o aceite. A passada 6.11 da skill trata falso verde de sensor como achado de aceite, sem rebaixar a nota técnica por si só.

#### Credenciais

| Verificação | Resultado |
|---|---|
| Regex e Gitleaks | 11 arquivos e 385 linhas acrescentadas examinados. Zero achados e zero erros. |

#### Código sem uso

`gate_TICKET` continua a servir a derivação e o caminho explícito por `--handoff-only`. `ph_plan_content` tem chamadas nos exercícios de aprovação. `run_sensor` abastece o mapa de resultados e `measure` responde pelo vetor da sonda. A varredura do delta encontrou referências para os símbolos novos e nenhum símbolo órfão.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O gate de TICKET continua dono do marcador e o complemento de R1 usa as asserções dos sensores existentes. |
| Type Safety | A | A opção de inspeção trata a ausência do argumento e conserva os tokens de status e a fase do gate. |
| Error Handling | A | O relance de TICKET sobre handoff bloqueado retorna 3 antes da admissão. Os controles exercitam também Jira ligado e ausência de handoff. |
| Security | A | Regex e Gitleaks passaram. As reproduções usaram harness e serviços simulados, com estado temporário. |
| Performance | A | A leitura adicional de TICKET ocorre na seleção explícita. O Check de R1 usa a saída já capturada de autonomia. |
| Test Coverage | A | As asserções nominais de admissão e das sete mitigações foram exercitadas. R2 registra o aceite obrigatório da falha de consolidação. |
| Documentation | B | O guia documenta a TICKET explícita. As divergências de retomada e da tabela de autonomia da r1 seguem registradas no backlog. |
| **Overall** | **B** | A correção de admissão está comprovada. O novo falso verde da prova exige R2 antes do fechamento. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | R1 aceita a saída de um sensor complementar que terminou com erro após imprimir as asserções esperadas. | `20-handoff-exec.md:113`, `20-handoff-exec.md:123`, `checkpoint.md:18` |

Na r1, os seis vínculos de risco careciam de asserções específicas. `8777bbc75950b9b1af9fa263d856f382f078154d` passou a conferir essas asserções. A r2 encontrou uma causa distinta no complemento novo. `run_sensor` retorna só o stdout do subprocesso. `measure` usa as linhas `ok` para produzir os bits. Assim, I2 e I7 dependem de `hat`, I3 de `dry-run`, I5 de `gates` e I6 de `preflight`, mas seus bits podem ficar em 1 mesmo quando o sensor falha. O rc do sensor de autonomia já faz parte da saída de R1. A mudança de causa justifica outro ciclo. O incremento de aceite mede a falha reproduzida na consolidação dos sensores.

### Reprodução do achado 1

O bloco abaixo executa `bash tests/check-checkpoint.sh --green <checkpoint do fixture>` com a célula original de R1 como única linha `done`. O controle e as quatro variações emitem as mesmas 29 linhas `ok`. Cada variação termina um sensor complementar com rc 23 após emitir suas asserções. A testemunha confirma qual sensor chegou ao ramo de falha. No SHA desta rodada, o verificador devolveu rc 0 e declarou R1 verde com `0 1 1 1 1 1 1 1` nas cinco chamadas. A sonda imprimiu `1 0 0 0 0`. O esperado é `1 1 1 1 1`, com R1 verde no controle e vermelho nas quatro falhas. O verificador decide pelo stdout normalizado. Um rc isolado do comando da célula, com o vetor esperado preservado, ainda pode produzir verde. A prova nominal de R1 e a suíte acima rodaram com os sensores reais.

```python
# BEGIN REVIEW R2
import ast
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

mission = Path("docs/handoffs/20261220-l7d-execucao-coordenacao-retomada")
checkpoint = mission / "checkpoint.md"
handoff = mission / "20-handoff-exec.md"
lines = checkpoint.read_text().splitlines()
first = next(index for index, line in enumerate(lines) if line.startswith("| ID |"))
row = next(line for line in lines if line.startswith("| R1 |"))
replay = Path("tests/check-checkpoint.sh").resolve()
git_scope = {"GIT_DIR", "GIT_COMMON_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE",
             "GIT_OBJECT_DIRECTORY", "GIT_ALTERNATE_OBJECT_DIRECTORIES"}
env = {key: value for key, value in os.environ.items() if key not in git_scope}
script = handoff.read_text().split("# BEGIN REVIEW R1\n", 1)[1].split("# END REVIEW R1", 1)[0]
labels = next(ast.literal_eval(node.value) for node in ast.parse(script).body
              if isinstance(node, ast.Assign)
              and any(isinstance(target, ast.Name) and target.id == "checks"
                      for target in node.targets))
by_sensor = {}
for _, sensor, assertions in labels:
    by_sensor.setdefault(sensor, []).extend(assertions)
assert set(by_sensor) == {"autonomy", "hat", "dry-run", "gates", "preflight"}

with tempfile.TemporaryDirectory(prefix="l7d-r1-sensor-", dir="/tmp") as scratch:
    root = Path(scratch)
    (root / mission).mkdir(parents=True)
    (root / handoff).write_text(handoff.read_text())
    (root / checkpoint).write_text("\n".join([*lines[first:first + 2], row]) + "\n")
    subprocess.run(["git", "init", "-q"], cwd=root, env=env, check=True)
    (root / "tests").mkdir()
    for sensor, assertions in by_sensor.items():
        stub = root / f"tests/check-{sensor}.sh"
        output = "printf '%s\\n' " + " ".join(shlex.quote(f"  ok    {a}") for a in assertions)
        stub.write_text(output + '\nif [ "${R2_FAILED_SENSOR:-}" = ' + shlex.quote(sensor)
                        + ' ]; then printf "%s\\n" "$R2_FAILED_SENSOR" > failed-sensor; exit 23; fi\n')
    witness = root / "failed-sensor"
    verdicts = []
    for failed in ("", "hat", "dry-run", "gates", "preflight"):
        witness.unlink(missing_ok=True)
        result = subprocess.run(["bash", str(replay), "--green", str(checkpoint)], cwd=root,
                                env={**env, "R2_FAILED_SENSOR": failed},
                                capture_output=True, text=True, timeout=30, check=False)
        if failed:
            assert witness.read_text().strip() == failed
            passed = result.returncode == 1 and "R1: expected " in result.stdout + result.stderr
        else:
            assert not witness.exists()
            passed = result.returncode == 0 and "R1 is green" in result.stdout
        print(f"{failed or 'controle'}: rc={result.returncode} "
              f"saída={result.stdout.strip()!r} {result.stderr.strip()}", file=sys.stderr)
        verdicts.append(int(passed))
    print(*verdicts)
# END REVIEW R2
```

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R2 | 1 | `python3 -I -B - < <(sed -n '/^# BEGIN REVIEW R2$/,/^# END REVIEW R2$/p' docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/40-review-r2.md)` → `1 1 1 1 1` |

## O que virou incremento

- R2 fica `pending` até que o Check de R1 preserve o controle verde e rejeite cada falha dos quatro subprocessos depois da emissão das asserções. A linha acrescentada ao checkpoint é a seguinte.

~~~md
| R2 | Reprovar o Check R1 se um sensor complementar falhar após emitir as asserções | `python3 -I -B - < <(sed -n '/^# BEGIN REVIEW R2$/,/^# END REVIEW R2$/p' docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/40-review-r2.md)` → `1 1 1 1 1` | pending | — |
~~~

- Achado 1 da r1 fechado em `8777bbc75950b9b1af9fa263d856f382f078154d`. O Check R1 e a sonda de TICKET confirmaram que, com ou sem Jira, o relance explícito sobre handoff bloqueado retorna 3, mantém HEAD, faz zero chamadas e sessões e registra uma escalada TICKET.
- Achado 2 da r1 teve as asserções acrescentadas em `8777bbc75950b9b1af9fa263d856f382f078154d`. O reteste nominal de R1 confirmou os seis grupos. R2 trata a nova lacuna de propagação de erro na própria medição.

## O que foi refutado

- A correção obrigaria TICKET na derivação comum com Jira desligado. A sonda da r2 retornou 0, fez uma chamada ao harness simulado e abriu uma sessão EXEC com o handoff TICKET bloqueado. Sem handoff e com fase forçada, retornou 0 e admitiu uma sessão TICKET. O Check R1 repetiu os dois controles no fixture de autonomia.
- O fechamento de R1 removeria a precedência de `blocked` de QA sobre o limite do TL;DR. F1 retornou `0 1 1 1 1 1 1` cobrindo `run`, `retry` e QA forçada com 20 e 21 linhas. Nos seis casos houve zero sessões, HEAD preservado e uma escalada QA por invocação.

## Achados fora de escopo

Os achados 3 e 4 da r1 seguem em `TODO.md`, nos itens sobre a renovação do recibo de leitura ao retomar um incremento e a tabela das portas de autonomia. Esta rodada não reabriu esses itens.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Fechar R2 em EXEC e confirmar os seis grupos de R1 com o rc de cada sensor complementar.

**Deferred (form)**

- `docs/failure-modes.md:883`, critério Documentation. A orientação para limpar `CLAUDECODE` acompanha o exemplo de execução destacada no parágrafo anterior. A ausência da limpeza dentro do bloco é uma diferença de apresentação registrada na r1 que preserva a nota.

_Cost footprint: skill 2.30.6 em `~/.codex/skill-versions/codereview/2.30.6`. A cópia local no commit `b728a69e` do marketplace informa 2.30.5. Dois agentes por grupo com `gpt-6.1-terra` concluíram a leitura da sonda e dos testes. A verificação de prosa teve duas tentativas com leituras truncadas e seguiu pela análise direta no mesmo delta. Uma varredura de referências em linha. Dois replays de medição sem reúso e uma reprodução de R2 em fixture isolado._
