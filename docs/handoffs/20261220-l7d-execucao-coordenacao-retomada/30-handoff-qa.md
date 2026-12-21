---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: QA
status: done
sessao: 01a296e2-c8db-7241-95fa-2b97df2125cd
data: 2026-12-21 02:03
gate: Em 3f255ace62f6b5fee1c2c2d9b76ebd327cec6097, bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md retornou 0 com I1–I7 verdes. bash tests/run-all.sh retornou 0 em 23 etapas, com 1040 âncoras de mutação válidas. bash tests/check-autonomy.sh mediu zero sessões e rc 3 nos relances bloqueados dos fixtures e o aviso de PR antes da nova derivação na primeira tentativa e no retry. bash tests/check-hat.sh comprovou o lançamento destacado, a recuperação por stash, a ajuda do teto e o censo com caminho e orientação apenas na ausência da pasta. bash tests/check-dry-run.sh confirmou o aviso de custo órfão com o subtotal preservado em US$ 12,40. bash tests/check-gates.sh confirmou o aviso de branch antes da aprovação lateral. bash tests/check-preflight.sh contou um commit comportamental no intervalo misto. A reprodução F1 abaixo contou 2, 1 e 2 sessões em QA bloqueada com TL;DR de 21 linhas.
qa_tested_head: 3f255ace62f6b5fee1c2c2d9b76ebd327cec6097
---

# Handoff — QA — Execução, coordenação e retomada

## TL;DR

Percorri sete jornadas de terminal, cobrindo os nove achados da L7d. Os sete Checks de EXEC passaram.
Encontrei um defeito em #472 e abri `F1` para o executor. O limite do TL;DR pode ocultar um handoff de QA já bloqueado.
O ciclo gerou zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch:** `codex/l7d-execucao-coordenacao-retomada`.
- **Último commit avaliado:** `3f255ace62f6b5fee1c2c2d9b76ebd327cec6097` (`docs(exec): registra o reteste do gate da L7d`).
- **Working tree:** limpa na partida. A suíte rodou em um clone descartável na mesma revisão.
- **Suíte:** `bash tests/run-all.sh` → rc 0, 23 etapas verdes e 1040 âncoras de mutação válidas.
- **E2E:** a configuração usa a CLI local, com `E2E_CMD` vazio e sem `APP_URL`.

## O que foi feito

Os comandos abaixo rodaram em `3f255ace62f6b5fee1c2c2d9b76ebd327cec6097`. Os scripts de teste criaram repositórios descartáveis, com JIRA, `gh`, harness e custos simulados.

- `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md` → rc 0 e sete Checks verdes.
- `bash tests/check-todo.sh --anchors TODO.md` → rc 0, 76 âncoras medidas e zero fora do alvo.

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
| `checkpoint.md` | Sete incrementos técnicos retestados e F1 em `pending`. |
| `30-handoff-qa.md` | Evidência da jornada offline e reprodução de F1. |

O registro `docs/qa/bugs/` não contém bug aberto vinculado a um F concluído desta missão.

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

**Observado.** A saída da sonda foi `0 0 0 1 1 1`. As seis chamadas retornaram 3. Com 21 linhas, a validação do TL;DR produziu estes resultados.

| Comando | Chamadas ao harness e sessões no ledger | Escalada no ledger | Git |
|---|---:|---|---|
| `sdd run 20260101-fixture` | 2 | `QA / no-progress` | HEAD preservado |
| `sdd retry 20260101-fixture` | 1 | `QA / retry-gate-red` | Commit de intervenção |
| `sdd run 20260101-fixture --phase QA` | 2 | `QA / no-progress` | Commit de intervenção |

No controle de 20 linhas, as três chamadas registraram zero sessões e uma única escalada `QA / handoff-blocked` cada. O terminal identificou `30-handoff-qa.md` e o HEAD ficou preservado.

**Esperado.** Com 21 ou 20 linhas, os três comandos retornam 3, identificam o handoff de QA no terminal, registram um único `handoff-blocked` de QA, preservam HEAD e abrem zero sessões. A saída esperada é `1 1 1 1 1 1`.

**Ponto para EXEC.** `gate_QA` chama `handoff_tldr_ok` em `bin/sdd:1984` antes de ler `status`. Na recusa de formato, retorna com `GATE_HANDOFF_BLOCKED=0`. Dar precedência ao bloqueio explícito tanto na derivação quanto na consulta da fase forçada. Preservar a recusa de TL;DR acima do limite para os handoffs que seguem para validação. Acrescentar a regressão na família de handoffs bloqueados em `tests/check-autonomy.sh`.

**Reteste.** Pendente de EXEC.

## Boot da próxima fase

Com F1 em `pending`, EXEC começa pela reprodução acima. Depois do commit da correção, QA repete a jornada de terminal e o Check com `bash tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md`. REVIEW deve ler `00-missao.md`, `01-plano.md`, `checkpoint.md` e este handoff atualizado com o SHA do reteste.

## Pendências / Decisions for a Human

Nenhuma decisão de QA.

## Riscos e não-feitos

- F1 ainda admite sessões sobre um handoff cujo bloqueio explícito ficou encoberto pela recusa de formato.
- As jornadas mediram coordenação, mensagens e contabilidade local com serviços simulados. A publicação e a reconciliação do espelho pertencem aos atos posteriores do plano.
- O sandbox recusou a remoção do clone descartável `.sdd-tmpguard-qa.fLIWP2`. O clone ficou no checkout como diretório ignorado, com a execução da suíte já encerrada.

## Achados fora de escopo

Nenhum achado confirmado fora do escopo.
