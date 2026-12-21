---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: QA
status: done
sessao: 01a2974e-4708-7573-a24a-cdc801e11c70
data: 2026-12-21 04:06
gate: "Em 0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3, bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md retornou 0 com os oito Checks verdes e F1 imprimiu 0 1 1 1 1 1 1. bash tests/run-all.sh retornou 0 em 23 etapas, com 1040 âncoras de mutação válidas. Na sonda F1, sdd run 20260101-fixture, sdd retry 20260101-fixture e sdd run 20260101-fixture --phase QA retornaram 3 com TL;DR de 20 e de 21 linhas. Cada chamada identificou o handoff, registrou um evento handoff-blocked de QA, abriu zero sessões e preservou o HEAD. bash tests/check-gates.sh confirmou a recusa do handoff done com 21 linhas. bash tests/check-hat.sh confirmou a recuperação por stash, a ajuda do teto e a orientação do censo quando falta a pasta de logs. bash tests/check-dry-run.sh confirmou LEFTOVER-COST com subtotal preservado. bash tests/check-preflight.sh contou um commit comportamental no intervalo misto."
qa_tested_head: 0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3
---

# Handoff — QA — Execução, coordenação e retomada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Sete jornadas de terminal cobriram os nove achados da L7d. Um defeito de #472 virou `F1` e passou no reteste dos três relances.
Os oito Checks e as 23 etapas da suíte passaram. O ciclo teve zero specs de navegador e zero decisões para o humano.
REVIEW recebe a prova dos seis relances de F1, com zero sessões por chamada.

## Estado do repo

- **Branch** `codex/l7d-execucao-coordenacao-retomada`, sem upstream configurado.
- **Último commit avaliado** `0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3` (`docs(exec): fecha F1 com evidência para o reteste de QA`).
- **Working tree** limpa antes dos testes, executados em clone local descartável no mesmo SHA.
- **Suíte** `bash tests/run-all.sh` retornou 0 em 23 etapas, com 1040 âncoras de mutação válidas.
- **E2E** O percurso foi pela CLI. `E2E_CMD` está vazio e `APP_URL` está ausente da configuração.

## O que foi feito

Em `0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` aprovou I1–I7 e F1. `bash tests/check-todo.sh --anchors TODO.md` mediu 76 âncoras, com zero fora do alvo. A suíte e a sonda de F1 usaram fixtures locais com serviços externos simulados.

A primeira caminhada de QA, em `3f255ace62f6b5fee1c2c2d9b76ebd327cec6097`, registrou as observações abaixo. Os Checks e os sensores de suíte foram executados novamente no SHA avaliado neste fechamento.

| Check e commit técnico | Jornada e observação |
|---|---|
| I1 · `68b5b41a` · #472 | `bash tests/check-autonomy.sh` exerce `sdd run`, `sdd retry` e fase forçada. Os handoffs bloqueados de TICKET, QA, REVIEW e PR dos fixtures produziram rc 3, zero sessões e uma escalada da fase correta por invocação. Um TL;DR de 21 linhas expôs o caso F1. |
| I2 · `5f4359b5` · #479 e #485 | `bash tests/check-hat.sh` validou o fork de `setsid -f nohup` em shell sem job control, os redirecionamentos e a recuperação da edição rastreada e do arquivo novo por stash identificado. Em uma retomada no fixture, `sdd run 20260101-fixture` parou com rc 3 e zero sessões. Após registrar a decisão e commitar a linha como `pending`, `sdd run 20260101-fixture --max-phases 1` retornou 0 com uma chamada ao harness simulado. |
| I3 · `f697d3f7` · #480 e #484 | `bash tests/check-hat.sh` conferiu `sdd run --help` e `sdd retry --help`. `bash tests/check-dry-run.sh` observou `LEFTOVER-COST` logo depois de `LEFTOVER`, subtotal de US$ 12,40 antes e depois e campos de custo desconhecido em `?`. A árvore suja com streams fechados ou já tratados ficou sem aviso adicional. |
| I4 · `c0575ee4` · #483 | `bash tests/check-autonomy.sh` executou `sdd run 20260101-fixture --phase PR` com publicação simulada. Na primeira tentativa e no retry, o aviso saiu depois de `ok gate PR` e antes da pendência de PLAN. A sonda contou uma e duas chamadas ao harness, respectivamente, e ambos os comandos retornaram 2 pela pendência de PLAN. |
| I5 · `b356335d` · #487 | `bash tests/check-gates.sh`, bloco 3c, verificou `sdd approve` com JIRA simulado. A base configurada ficou sem aviso de risco. No checkout lateral o aviso citou as duas branches e o destino do plano antes de `[y/N]`. A recusa preservou a árvore e a aprovação manteve o destino previsto. |
| I6 · `3ae3bafe` · #503 | `bash tests/check-preflight.sh` comparou refs locais. O atraso somente no TODO saiu como informação. No intervalo misto, o alerta informou um commit em caminhos de comportamento. |
| I7 · `537f1d57` · #508 | `bash tests/check-hat.sh` validou o censo nos três estados. Na repetição direta de `sdd census 20260102-fixture-census`, os três retornaram 0 e mostraram o boot bill. No principal sem pasta, apareceram o caminho local e a instrução para repetir no checkout da execução. Com a pasta vazia saiu só o relatório de boot. No checkout ligado, EXEC mostrou 1 sessão, 2 turns e 0 denials e REVIEW mostrou 1 sessão, 3 turns e 1 denial. |

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Oito Checks verdes e F1 em `done`, vinculada à correção `7a2bd771`. |
| `30-handoff-qa.md` | Reprodução original e reteste offline de F1. |

O registro `docs/qa/bugs/` tinha zero bugs abertos vinculados a F1.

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

**Reteste.** Em `0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3`, o comando de reprodução acima imprimiu `1 1 1 1 1 1`. Com 20 ou 21 linhas, cada relance retornou 3, nomeou `30-handoff-qa.md` uma vez no aviso `BLOCKED in QA` e registrou exatamente um evento `QA / handoff-blocked`. As seis chamadas abriram zero sessões, fizeram zero chamadas ao harness e preservaram HEAD. O Check de F1 combinou a saída 0 do sensor com a sonda e imprimiu `0 1 1 1 1 1 1`.

## Boot da próxima fase

REVIEW lê `00-missao.md`, `01-plano.md`, `checkpoint.md` e a seção F1 deste handoff. Da raiz, rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md`. Confira `0 1 1 1 1 1 1` em F1 e confronte a correção `7a2bd771` com os seis relances do fixture. O SHA avaliado está em `qa_tested_head`.

## Pendências / Decisions for a Human

Nenhuma decisão de QA.

## Riscos e não-feitos

- As jornadas usaram serviços simulados. Publicação e reconciliação do espelho pertencem aos atos posteriores do plano.
- Os três testes opcionais de Codex nativo ficaram `skipped` na configuração padrão da suíte.
- O sandbox recusou o `rm -rf` do clone descartável `.sdd-tmpguard-qa-close.oP8oQL`. O diretório ignorado ficou no checkout após o encerramento dos testes.

## Achados fora de escopo

Nenhum achado confirmado fora do escopo.
