---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: QA
status: done
sessao: 01a298ee-249d-7762-95eb-bd03277fac9c
data: 2026-12-21 11:33
gate: "No SHA `5466ce763f9b73261908774a1f0563f15eb2c1a6`, `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/run-all.sh` retornou 0 em 23 etapas com `suite green`. `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` aprovou os dez Checks. Em `bash tests/check-autonomy.sh`, os relances bloqueados devolveram rc 3 antes de abrir sessão e os dois sucessos de PR avisaram sobre a conferência antes de PLAN. A sonda F1 devolveu `1 1 1 1 1 1` para `sdd run 20260101-fixture`, `sdd retry 20260101-fixture` e `sdd run 20260101-fixture --phase QA`, com TL;DR de 20 e 21 linhas, zero sessões e uma escalada por relance. R1 confirmou rc 3, zero sessões e HEAD preservado em `sdd run 20260101-fixture --phase TICKET --max-phases 1` com Jira desligado. R2 manteve o controle verde e rejeitou os quatro sensores que imprimiram as asserções e saíram com rc 23. `bash tests/check-hat.sh` confirmou o lançamento destacado, a retomada, a ajuda do teto e o censo. `bash tests/check-dry-run.sh` confirmou `LEFTOVER-COST` sem alterar o subtotal registrado. `bash tests/check-gates.sh` confirmou o aviso antes de aprovar na lateral. `bash tests/check-preflight.sh` contou um commit comportamental no intervalo misto."
qa_tested_head: 5466ce763f9b73261908774a1f0563f15eb2c1a6
---

# Handoff — QA — Execução, coordenação e retomada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Sete jornadas de terminal cobriram os nove achados da L7d. Os retestes de F1, R1 e R2 passaram no HEAD revisado.
Os dez Checks e as 23 etapas da suíte passaram. R2 manteve o controle verde e rejeitou as quatro falhas dos sensores complementares.
O ciclo registrou um conserto de QA (F1), zero novos defeitos, zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `codex/l7d-execucao-coordenacao-retomada`, sem upstream configurado.
- **Último commit avaliado** `5466ce763f9b73261908774a1f0563f15eb2c1a6` (`docs(missão): repõe os identificadores na nota de DOCS`).
- **Working tree** limpa antes e depois da medição. As jornadas executaram em fixtures descartáveis.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/run-all.sh` retornou 0 em 23 etapas e validou 1040 âncoras de mutação.
- **E2E** O percurso foi pela CLI. `E2E_CMD` está vazio e `APP_URL` está ausente de `.sdd/config.sh`.

## O que foi feito

Na árvore indicada em `qa_tested_head`, `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` retornou 0 para I1–I7, F1, R1 e R2. A variável fornece ao controle de autonomia uma raiz gravável fora de `/tmp`. `bash tests/check-todo.sh --anchors TODO.md` mediu 78 âncoras, todas no alvo.

| Check e commit técnico | Jornada e observação no reteste |
|---|---|
| I1 · `68b5b41a` · #472 | `bash tests/check-autonomy.sh` percorreu `sdd run`, `sdd retry` e fase forçada. Os handoffs bloqueados de TICKET, QA, REVIEW e PR devolveram rc 3, zero sessões e uma escalada da fase correta. O controle de bloqueio declarado durante a sessão de QA admitiu a sessão e encerrou a execução. |
| I2 · `5f4359b5` · #479 e #485 | A sonda I2 conferiu a receita de retomada no guia e na ajuda. `bash tests/check-hat.sh` confirmou que `setsid -f nohup` lançou um filho em sessão própria, com streams redirecionados. O stash identificado recuperou a edição rastreada e o arquivo novo. |
| I3 · `f697d3f7` · #480 e #484 | `bash tests/check-hat.sh` confirmou a ajuda de `sdd run --help` e `sdd retry --help` sobre `--budget-override`. `bash tests/check-dry-run.sh` confirmou `LEFTOVER-COST` imediatamente após `LEFTOVER`, com subtotal de US$ 12,40 e custos desconhecidos em `?`. A árvore suja com streams encerrados ou já tratados ficou sem aviso adicional. |
| I4 · `c0575ee4` · #483 | A sonda I4 executou `sdd run 20260101-fixture --phase PR` com publicação simulada. Na primeira tentativa e no retry, o aviso saiu entre o sucesso do gate de PR e a pendência de PLAN. A sonda contou uma e duas chamadas ao harness, respectivamente, e ambos os percursos retornaram 2 pela pendência de PLAN. |
| I5 · `b356335d` · #487 | `bash tests/check-gates.sh` percorreu `sdd approve` com Jira simulado. No checkout lateral, o aviso citou as duas branches e o risco para o plano antes de `[y/N]`. Na base, a aprovação fez o commit sem aviso de risco. A recusa preservou os artefatos, a branch e HEAD. |
| I6 · `3ae3bafe` · #503 | `bash tests/check-preflight.sh` comparou refs locais. O atraso só do TODO e da catraca saiu uma vez em stdout. No intervalo misto, um commit que tocou dois caminhos de comportamento foi contado uma vez no aviso em stderr. |
| I7 · `537f1d57` · #508 | `bash tests/check-hat.sh` conferiu `sdd census 20260101-fixture`. Sem a pasta de logs, retornou 0, preservou cabeçalho e boot bill, identificou o caminho local e orientou a repetir a consulta no checkout da execução. Com pasta vazia, preservou o relatório de boot. Com logs no worktree ligado, contou uma sessão e dois turnos de EXEC e uma recusa de REVIEW. |

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Dez Checks verdes e SHAs técnicos de I1–I7, F1, R1 e R2, todos em `done`. |
| `20-handoff-exec.md` | Prova de R1 e correção `2642242b`, que exige código de saída 0 dos sensores complementares. |
| `40-review-r2.md` | Reprodução do falso verde de R1 com um controle e quatro falhas. |
| `30-handoff-qa.md` | Reprodução original de F1 e retestes offline de F1, R1 e R2. |

Os seis registros em `docs/qa/bugs/` estão em `fixed` ou `verified`. F1 tem reprodução própria neste handoff.

### F1 — O limite do TL;DR mascara o handoff bloqueado de QA

**Entrada.** PLAN, TICKET e EXEC satisfeitos. O arquivo `30-handoff-qa.md` do fixture declara `status: blocked`. O TL;DR tem 21 linhas não vazias. O controle repete os três relances com 20 linhas.

**Comando de reprodução.** Na raiz, reutilize a preparação dos fixtures do plano e acrescente a prova abaixo.

```bash
qa_dir=docs/handoffs/20261220-l7d-execucao-coordenacao-retomada
python3 -I -B - F1 < <(
  sed -n '/^# BEGIN L7D$/,/^    if case == /{ /^    if case == /d; p; }' "$qa_dir/01-plano.md"
  sed -n '/^# BEGIN QA F1$/,/^# END QA F1$/p' "$qa_dir/30-handoff-qa.md"
)
```

```python
# BEGIN QA F1
    done = git('rev-parse', 'HEAD')
    checkpoint = hand/'checkpoint.md'
    checkpoint.write_text(checkpoint.read_text().replace('pending | —', 'done | ' + done))
    (hand/'20-handoff-exec.md').write_text('---\nfase: EXEC\nstatus: done\n---\n')
    ledger = state/'autonomy-log.jsonl'
    results = []
    for lines in (21, 20):
        for args in [('run', mission), ('retry', mission), ('run', mission, '--phase', 'QA')]:
            body = '---\nfase: QA\nstatus: blocked\n---\n## TL;DR\n'
            (hand/'30-handoff-qa.md').write_text(body + 'Linha de evidência.\n' * lines)
            git('add', '-A')
            git('commit', '--allow-empty', '-qm', 'Prepara o handoff para o relance')
            assert call(sdd, 'phase', mission).stdout.strip().endswith('QA')
            calls.write_text('')
            ledger.write_text('')
            before = git('rev-parse', 'HEAD')
            p = call(sdd, *args, check=False)
            rows = [json.loads(line) for line in ledger.read_text().splitlines()]
            harness = len(calls.read_text().splitlines())
            sessions = sum(x.get('event') == 'session' for x in rows)
            blocked = [(x.get('phase'), x.get('kind')) for x in rows if x.get('event') == 'blocked']
            committed = git('rev-parse', 'HEAD') != before
            print(lines, ' '.join(args), 'rc', p.returncode, 'harness', harness,
                  'sessions', sessions, 'blocked', blocked, 'commit', committed, file=sys.stderr)
            results.append(p.returncode == 3 and harness == sessions == 0 and not committed
                           and blocked == [('QA', 'handoff-blocked')]
                           and p.stdout.count('BLOCKED in QA — 30-handoff-qa.md') == 1)
    bits(*results)
# END QA F1
```

**Observado antes da correção.** Em `3f255ace62f6b5fee1c2c2d9b76ebd327cec6097`, a saída da sonda foi `0 0 0 1 1 1`. As seis chamadas retornaram 3. Com 21 linhas, a validação do TL;DR produziu estes resultados.

| Comando | Chamadas ao harness e sessões no ledger | Escalada no ledger | Git |
|---|---:|---|---|
| `sdd run 20260101-fixture` | 2 | `QA / no-progress` | HEAD preservado |
| `sdd retry 20260101-fixture` | 1 | `QA / retry-gate-red` | Commit de intervenção |
| `sdd run 20260101-fixture --phase QA` | 2 | `QA / no-progress` | Commit de intervenção |

No controle de 20 linhas, as três chamadas registraram zero sessões e uma única escalada `QA / handoff-blocked` cada. O terminal identificou `30-handoff-qa.md` e o HEAD ficou preservado.

**Esperado.** Com 21 ou 20 linhas, os três comandos retornam 3, identificam o handoff de QA no terminal, registram um único `handoff-blocked` de QA, preservam HEAD e abrem zero sessões. A saída esperada é `1 1 1 1 1 1`.

**Causa e correção.** `gate_QA` retornava ao recusar o formato do TL;DR antes de armar `GATE_HANDOFF_BLOCKED`. Em `7a2bd771`, o gate dá precedência ao `status: blocked`. O sensor `tests/check-autonomy.sh` cobre as seis chamadas. O controle de `tests/check-gates.sh` confirmou que um handoff `done` com 21 linhas segue recusado.

**Reteste.** No SHA `5466ce763f9b73261908774a1f0563f15eb2c1a6`, o comando acima imprimiu `1 1 1 1 1 1`. Com 20 e 21 linhas de TL;DR, os três relances devolveram rc 3, citaram `30-handoff-qa.md` uma vez, preservaram HEAD e registraram uma escalada `QA / handoff-blocked` por chamada. O harness recebeu zero chamadas e o ledger registrou zero sessões. O controle de `bash tests/check-gates.sh` manteve a recusa do handoff `done` com 21 linhas. O Check F1 combinou o rc 0 da autonomia com a sonda e imprimiu `0 1 1 1 1 1 1`.

### R1 — A TICKET forçada respeita o handoff bloqueado com Jira desligado

`bash tests/check-autonomy.sh` repetiu `sdd run 20260101-fixture --phase TICKET --max-phases 1` com `JIRA_ENABLED=false` e `10-ticket.md` em `blocked`. O relance devolveu rc 3, preservou HEAD, fez zero chamadas ao harness, abriu zero sessões e emitiu uma escalada `TICKET / handoff-blocked` e um aviso `BLOCKED in TICKET — 10-ticket.md`. O controle com Jira ligado também parou antes da sessão. Com Jira desligado e sem handoff, a TICKET forçada abriu uma sessão. Com o handoff bloqueado e sem `--phase TICKET`, a derivação admitiu uma sessão REVIEW no fixture, onde EXEC e QA já estavam satisfeitos.

O Check R1 imprimiu `0 1 1 1 1 1 1 1`. Após o rc 0 da autonomia e a confirmação da TICKET forçada, os seis valores finais confirmam as mitigações de I1, I2, I3, I5, I6 e I7.

### R2 — O Check R1 reprova quando o sensor complementar termina em erro

A revisão reproduziu o falso verde de R1 quando o sensor imprimia as asserções e saía com rc 23. No SHA `5466ce763f9b73261908774a1f0563f15eb2c1a6`, repeti a sonda de `40-review-r2.md` na raiz.

~~~bash
qa_dir=docs/handoffs/20261220-l7d-execucao-coordenacao-retomada
python3 -I -B - < <(
  sed -n '/^# BEGIN REVIEW R2$/,/^# END REVIEW R2$/p' "$qa_dir/40-review-r2.md"
)
~~~

| Entrada da sonda | Resultado do Check R1 |
|---|---|
| Controle com todos os sensores em rc 0 | rc 0, vetor `0 1 1 1 1 1 1 1` |
| `check-hat.sh` imprime as asserções e sai com rc 23 | rc 1, vetor `0 1 1 0 1 1 1 0` |
| `check-dry-run.sh` imprime as asserções e sai com rc 23 | rc 1, vetor `0 1 1 1 0 1 1 1` |
| `check-gates.sh` imprime as asserções e sai com rc 23 | rc 1, vetor `0 1 1 1 1 0 1 1` |
| `check-preflight.sh` imprime as asserções e sai com rc 23 | rc 1, vetor `0 1 1 1 1 1 0 1` |

A sonda confirmou a execução de cada sensor simulado e terminou em rc 0 com `1 1 1 1 1`. O Check R1 também passou com os sensores reais na execução nominal do checkpoint.

## Boot da próxima fase

Para REVIEW, comece pelos retestes de F1, R1 e R2 acima e pelas células em `checkpoint.md`. Da raiz, execute `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md`. Confira `0 1 1 1 1 1 1` em F1, `0 1 1 1 1 1 1 1` em R1 e `1 1 1 1 1` em R2. A publicação técnica segue a matriz de `45-docs.md` e a base `main` prevista em `01-plano.md`.

## Pendências / Decisions for a Human

Nenhuma decisão de QA.

## Riscos e não-feitos

- Jira, `gh`, harness e custos foram simulados em fixtures locais. Publicação e reconciliação do espelho seguem os atos previstos no plano.
- Os três testes opcionais de Codex nativo ficaram em `skipped` na configuração padrão.
- A suíte conferiu as âncoras de mutação. A execução completa do catálogo permanece reservada ao fechamento da campanha.

## Achados fora de escopo

O reteste terminou com zero achados adicionais. Os dois itens que REVIEW registrou em `TODO.md` sobre o recibo do plano e as portas de autonomia já citam a resolução `01db5292`.
