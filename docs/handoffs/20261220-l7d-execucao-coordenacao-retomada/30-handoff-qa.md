---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: QA
status: done
sessao: 01a297de-79ac-7162-86f7-db23aaefee0a
data: 2026-12-21 06:40
gate: "No SHA 93296afee2eabf190ab58ffd0653704a39b7235a, `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/run-all.sh` retornou 0 em 23 etapas e imprimiu `suite green`. `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` retornou 0 nos nove Checks. `bash tests/check-autonomy.sh` confirmou os bloqueios antes da admissão e o aviso de PR antes da conferência final. Na sonda F1, `sdd run 20260101-fixture`, `sdd retry 20260101-fixture` e `sdd run 20260101-fixture --phase QA` retornaram 3 com TL;DR de 20 e 21 linhas, zero sessões e uma escalada QA por invocação. Em R1, `sdd run 20260101-fixture --phase TICKET --max-phases 1` com Jira desligado e handoff bloqueado retornou 3, abriu zero sessões, preservou HEAD e emitiu uma escalada TICKET. `bash tests/check-hat.sh` confirmou a retomada por stash, a ajuda do teto e a orientação do censo. `bash tests/check-dry-run.sh` confirmou `LEFTOVER-COST` com subtotal preservado. `bash tests/check-gates.sh` confirmou a aprovação na branch esperada e `bash tests/check-preflight.sh` contou um commit comportamental no intervalo misto."
qa_tested_head: 93296afee2eabf190ab58ffd0653704a39b7235a
---

# Handoff — QA — Execução, coordenação e retomada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Sete jornadas da CLI cobriram os nove achados da L7d. F1, o único defeito encaminhado por QA, passou nos seis relances.
Em R1, a TICKET forçada respeitou o handoff bloqueado com Jira desligado. Os nove Checks e as 23 etapas da suíte passaram.
O ciclo terminou com zero novos defeitos, zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `codex/l7d-execucao-coordenacao-retomada`, sem upstream configurado.
- **Último commit avaliado** `93296afee2eabf190ab58ffd0653704a39b7235a` (`docs(exec): registra o fechamento de R1`).
- **Working tree** limpa antes do reteste. As jornadas executaram em fixtures descartáveis.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/run-all.sh` retornou 0 em 23 etapas, com 1040 âncoras de mutação válidas.
- **E2E** O percurso foi pela CLI. `E2E_CMD` está vazio e `APP_URL` está ausente de `.sdd/config.sh`.

## O que foi feito

Na árvore indicada em `qa_tested_head`, `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` retornou 0 para I1–I7, F1 e R1. A variável aponta para uma raiz gravável fora de `/tmp`, exigida pelo controle de autonomia. `bash tests/check-todo.sh --anchors TODO.md` confirmou 78 âncoras, todas no alvo.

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
| `checkpoint.md` | Nove Checks verdes, com F1 e R1 em `done` e seus commits técnicos. |
| `20-handoff-exec.md` | Evidência da correção `8777bbc7` e a sonda das seis mitigações de R1. |
| `30-handoff-qa.md` | Reprodução original de F1 e resultados dos retestes offline de F1 e R1. |

As seis entradas de `docs/qa/bugs/` estão em `fixed` ou `verified`. A reprodução de F1 está neste handoff.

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

**Reteste.** No SHA `93296afee2eabf190ab58ffd0653704a39b7235a`, o comando de reprodução acima imprimiu `1 1 1 1 1 1`. Os seis relances retornaram 3, identificaram `30-handoff-qa.md` uma vez no terminal, registraram uma escalada `QA / handoff-blocked` por chamada e preservaram HEAD. A contagem de chamadas ao stub e de sessões no ledger ficou em zero. `bash tests/check-gates.sh` manteve a recusa do handoff `done` com 21 linhas. O Check combinou a saída 0 do sensor com a sonda e imprimiu `0 1 1 1 1 1 1`.

### R1 — A TICKET forçada respeita o handoff bloqueado com Jira desligado

Repeti `sdd run 20260101-fixture --phase TICKET --max-phases 1` com `10-ticket.md` em `blocked`. Com `JIRA_ENABLED=false` ou `true`, o comando retornou 3, fez zero chamadas ao harness simulado, registrou zero sessões, preservou HEAD e emitiu um aviso `BLOCKED in TICKET — 10-ticket.md` e uma escalada `TICKET / handoff-blocked` por invocação.

No controle sem handoff e com Jira desligado, a chamada forçada retornou 0 com uma sessão TICKET. No controle de derivação, com Jira desligado, handoff bloqueado e sem `--phase TICKET`, `sdd run 20260101-fixture --max-phases 1` retornou 0 com uma sessão EXEC na sonda local. No fixture de `bash tests/check-autonomy.sh`, a mesma derivação abriu uma sessão REVIEW, pois EXEC e QA já estavam satisfeitos.

O Check R1 retornou `0 1 1 1 1 1 1 1`. Depois do rc 0 da autonomia e da confirmação da TICKET forçada, os seis últimos valores confirmam as mitigações de I1, I2, I3, I5, I6 e I7.

## Boot da próxima fase

REVIEW começa pelas entradas F1 e R1 acima e pelo `checkpoint.md`. Da raiz, execute `SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md`. Confira `0 1 1 1 1 1 1` em F1 e `0 1 1 1 1 1 1 1` em R1. A seção R1 de `20-handoff-exec.md` mapeia as seis mitigações aos sensores. O SHA efetivamente avaliado está em `qa_tested_head`.

## Pendências / Decisions for a Human

Nenhuma decisão de QA.

## Riscos e não-feitos

- Jira, `gh`, harness e custos foram simulados em fixtures locais. Publicação e reconciliação do espelho seguem os atos previstos no plano.
- Os três testes opcionais do Codex nativo ficaram em `skipped` na configuração padrão.
- A rodada completa de mutações permanece reservada ao fechamento da campanha. A suíte desta fase conferiu as âncoras.

## Achados fora de escopo

A REVIEW já registrou no `TODO.md` a atualização do recibo do plano na retomada e as portas pré-sessão na tabela de autonomia. O reteste terminou com zero achados adicionais.
