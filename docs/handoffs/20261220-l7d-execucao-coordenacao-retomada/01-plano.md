---
missao: 20261220-l7d-execucao-coordenacao-retomada
data: 2026-12-20
---

# Plano — Execução, coordenação e retomada

## Contexto verificado (não re-descobrir)

Comandos locais partem da raiz do checkout da missão.

- `git branch --show-current` → `codex/l7d-execucao-coordenacao-retomada`. `git rev-parse HEAD origin/main main` → `2703f7fac307f27d73427fafb745ccc69161e73b`, o mesmo SHA, e `56a66441fbd52df327804c5d5066bb7a0bffa9f3`. A branch local `main` deste ambiente está atrás. A base técnica do PR é `main` no remoto. `git merge-base --is-ancestor 7183f2312ba546af2f76059d667a445cf79a3ffa origin/main && git merge-base --is-ancestor 2703f7fac307f27d73427fafb745ccc69161e73b origin/main` → rc 0. `git log -1 --format=%s` nos dois SHAs identifica os merges #624 e #625, respectivamente.
- `bash tests/check-todo.sh --count TODO.md` → `76`. `rg -n '^todo-findings ' tests/health-baseline.txt` → `26:todo-findings 76`.
- Evidência externa da fila. Checkout `/home/joruge/repos/sdd_agents`, HEAD `56a66441fbd52df327804c5d5066bb7a0bffa9f3`. A fila canônica é uma cópia de trabalho modificada. O SHA de HEAD sozinho não prova seu conteúdo. Nesse checkout, `git hash-object docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → `c1fb4449a3731821ea8683ceb13a052c7739cdbd`. `sed -n '321,333p' docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md | sha256sum` → `9fbe646ba59e0caa153fb2fca8ca3bd596043ca2ffa4a68b9611bef5791d55e8`. A seção `#### L7d` contém os nove títulos. O `delegation.md` desse checkout registra `lots: L7d`, validade até 20/12 às 23h59, US$ 60 por missão e US$ 500 por campanha. O worker revalida a delegação no ato.
- Espelho consultado no instantâneo do relay `S=/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l7d-20261220.UtWOIDD0/l7d-scope-open.json`. Para reproduzir da raiz da missão, definir também `Q=/home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `python3 -c 'import json,sys; from pathlib import Path; q=Path(sys.argv[1]).read_text().split("#### L7d —")[1].split("#### L7e")[0]; t=Path("TODO.md").read_text(); print([(x["number"],q.count("- [ ] "+x["title"]),t.count("- [ ] **"+x["title"]+"**")) for x in json.load(open(sys.argv[2]))])' "$Q" "$S"` → `(1,1)` para cada número da tabela abaixo, na ordem indicada. O instantâneo serve para identidade. A baixa exige nova consulta.

| Issue | Linha do título no TODO | Onde o comportamento se manifesta | Sensor vizinho |
|---|---:|---|---|
| #472 | 197 | `bin/sdd`, `derive_phase`, `cmd_run`, `cmd_retry`, `handoff_blocked_escalation` | `tests/check-autonomy.sh`, `blocked_shape` |
| #479 | 215 | `docs/failure-modes.md`, seção do incremento `blocked` | `tests/check-hat.sh`, provas de documentação |
| #480 | 224 | `bin/sdd`, `cmd_help`, parsers de `run` e `retry` | `tests/check-hat.sh`, ajuda, e `tests/check-autonomy.sh`, intervenção |
| #483 | 241 | `bin/sdd`, os dois `ok` do gate no laço de `cmd_run` | `tests/check-autonomy.sh`, primeira tentativa e retry |
| #484 | 249 | `bin/sdd`, `session_leftovers`, journal `LEFTOVER`, `mission_cost_usd`. A chave atual está em `config/schema.md` | `tests/check-dry-run.sh`, fixture `LB` |
| #485 | 258 | `docs/failure-modes.md`, processo desaparecido. A ajuda e `README.md` repetem a receita | `tests/check-hat.sh`, receita de detach, e `tests/check-coordination.sh`, isolamento de processos |
| #487 | 268 | `bin/sdd`, decisão imediatamente anterior à pergunta de `cmd_approve` | `tests/check-gates.sh`, bloco 3c |
| #503 | 314 | `bin/sdd`, `kit_stale_check`, `KIT_BEHAVIOR_PATHS` | `tests/check-preflight.sh`, `ks_kit` e `ks_say` |
| #508 | 357 | `bin/sdd`, `log_dir` e `cmd_census` | `tests/check-hat.sh`, `census_fixture` e `census_probes` |

Para reproduzir as linhas da tabela, `while IFS= read -r t; do rg -nF -- "- [ ] **$t**" TODO.md; done < <(jq -r '.[].title' "$S")` → linhas `197 215 224 241 249 258 268 314 357`. Para os pontos de intervenção, `rg -n '^(derive_phase|cmd_run|cmd_retry|handoff_blocked_escalation|cmd_approve|kit_stale_check|log_dir|cmd_census)\(\)|^readonly KIT_BEHAVIOR_PATHS=' bin/sdd` → `3279,11453,12210,11148,10908,7058,1173,12529,4977`, respectivamente. `rg -n 'found the suite red|detach it properly with' docs/failure-modes.md` → `161,881`. `rg -n '^\| .BUDGET_MISSION_USD.' config/schema.md` → `377`. A ajuda é única para todos os subcomandos. `bash bin/sdd run --help` não lista `--budget-override` na base.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor tests/health-baseline.txt:26
sdd:plan-anchor TODO.md:197
sdd:plan-anchor TODO.md:215
sdd:plan-anchor TODO.md:224
sdd:plan-anchor TODO.md:241
sdd:plan-anchor TODO.md:249
sdd:plan-anchor TODO.md:258
sdd:plan-anchor TODO.md:268
sdd:plan-anchor TODO.md:314
sdd:plan-anchor TODO.md:357
sdd:plan-anchor bin/sdd:3279
sdd:plan-anchor bin/sdd:11453
sdd:plan-anchor bin/sdd:12210
sdd:plan-anchor bin/sdd:11148
sdd:plan-anchor bin/sdd:10908
sdd:plan-anchor bin/sdd:7058
sdd:plan-anchor bin/sdd:1173
sdd:plan-anchor bin/sdd:12529
sdd:plan-anchor bin/sdd:4977
sdd:plan-anchor docs/failure-modes.md:161
sdd:plan-anchor docs/failure-modes.md:881
sdd:plan-anchor config/schema.md:377
<!-- /sdd:plan-anchors-v1 -->

## Arquitetura da mudança

Execução pelo `sdd run` do kit instalado, no worktree da missão, conforme `commands/sdd-worker.md`, seção *A mission of the kit*. Nos testes, invocar o `bin/sdd` do código sob teste por caminho absoluto dentro do alvo descartável. O primeiro comando usa a instalação estável para conduzir a missão. O segundo mede o candidato. Superfície do kit, comentários e asserções em inglês. Artefatos de missão, commits e corpo do PR em pt-BR.

Reutilizar o marcador do gate da fase, a função de escalada e os caminhos de comportamento já declarados. Preservar o journal como fonte do subtotal, os streams locais, o diretório Git próprio de cada worktree e os contratos dos handoffs antigos. `adr: none` decorre dessas escolhas. A QA percorre a CLI local. DOCS registra o resultado medido em `45-docs.md` e `KAIZEN_LOG.md`.

## Incrementos

Revisão Ponytail feita com o original `DietrichGebert/ponytail`, em `/home/joruge/.codex/skills/ponytail/SKILL.md`. Sete incrementos cobrem nove comportamentos. #479 e #485 compartilham o procedimento de recuperação que o operador lê quando uma execução para. #480 e #484 compartilham a decisão de orçamento na retomada. Cada par exige as duas provas. As demais mudanças têm decisões, entradas e controles diferentes. Não há motivo para criar um serviço de coordenação, migrar logs, calcular preços ou escrever outro parser de missão.

Em cada incremento, EXEC escreve primeiro a regressão no sensor indicado, observa a falha pelo motivo abaixo, corrige o produto e roda o Check. Registra resultados, arquivos e SHA por issue no `20-handoff-exec.md`. Reancorar no mesmo commit as referências existentes em TODO que a edição desloque, inclusive de itens vizinhos atingidos pelo deslocamento. Validar com `bash tests/check-todo.sh --anchors TODO.md`. Preservar caixas, títulos e a catraca técnica. Cada incremento pode ser revertido pelo seu commit, junto com sua regressão e referências correspondentes. O checkpoint muda para `done` por último.

### I1 — Recusar a retomada bloqueada antes da sessão (#472)

EXEC altera `bin/sdd`, `tests/check-autonomy.sh`, a descrição da família de portas em `CLAUDE.md` e a seção do handoff bloqueado em `docs/failure-modes.md`. Começar por `blocked_shape`: hoje o fixture grava `blocked` no disco antes de `run` e espera uma sessão. Montar pares independentes para `run` e `retry`, primeiro com TICKET e JIRA ligado, depois com QA, última REVIEW e PR, com gates anteriores válidos. Registrar número de invocações ao stub, linhas de sessão, única escalada, fase, motivo e rc. Um handoff bloqueado preexistente custa zero sessões. Um handoff que a sessão acabou de bloquear custa uma. Uma falha ordinária segue o fluxo anterior. Para REVIEW, usar r9 bloqueada/r10 corrente e inverter os status. Para PR, manter o caso legado sem chave `status:`. O Check de admissão usa TICKET real como caso mínimo, com os dois comandos. Base esperada: chega ao stub. Verde: oito propriedades verdadeiras.

A porta fica antes da admissão, intervenção e sessão, depois de identificar a fase certa. Não usar o valor global deixado por outra fase ou outra volta. No caminho forçado, avaliar a fase efetivamente selecionada, sem derivar outra para lhe atribuir o bloqueio. Preservar a projeção sem sessão de `--dry-run`, o tratamento do carimbo de PR, o bloqueio do incremento EXEC e as duas portas pós-sessão. O sensor deve distinguir também a recuperação depois da decisão humana. Nas missões legadas vale o leitor atual de cada gate.

### I2 — Ensinar a retomar um incremento parado ou interrompido (#479, #485)

EXEC atualiza as duas seções pertinentes de `docs/failure-modes.md`, a receita equivalente em `bin/sdd` e a referência em `README.md`. Em `tests/check-hat.sh`, atualizar o sensor que exige literalmente a receita antiga. Para #479, distinguir a suíte anterior vermelha da sessão que parou num critério do plano. Descrever a evidência nas notas, a decisão do dono no `01-plano.md` aprovado, o retorno do incremento a `pending`, o commit e `sdd run`. Cobrir notas separadas e checkpoint legado. Para #485, preferir foreground quando possível. No lançamento destacado sob shell sem job control, ensinar `setsid -f nohup`, redirecionamentos e identificação do processo efetivo, com leitura do término da própria execução. A saída do launcher não encerra o runner. Um corte de energia ou do cgroup inteiro exige recuperação mesmo com `-f`.

Para trabalho parcial: consultar `git status` e `git diff`, distinguir o trabalho nomeado no boot, preservar alterações próprias e alheias. Se for preciso separar o trabalho, usar `git stash -u` deliberadamente e identificar o stash antes do relance. Sensor durável exercita a receita publicada em shell local sem job control, com um filho inócuo que grava PID, PPID e SID em diretório temporário e termina. Verificar o fork por PID distinto do launcher e a retomada de alteração rastreada e arquivo novo do fixture. Não sinalizar processos encontrados por nome. O Check compara as seções certas e a receita da CLI. Base: faltam o procedimento da decisão e `-f`.

### I3 — Tornar visível o que o teto permite e o que ficou sem custo (#480, #484)

EXEC altera `cmd_help`, o ramo que já escreve `LEFTOVER` em `bin/sdd`, `config/schema.md`, `tests/check-hat.sh` e `tests/check-dry-run.sh`. A ajuda de `run` e de `retry` mostra o flag e explica que a intervenção é anotada quando o teto é levantado e a sessão é admitida. Indicar a restrição existente para sessões Codex/delegadas. Preservar os dois parsers e os testes de `tests/check-autonomy.sh` para o momento da nota. No fixture `LB`, um stream sem fechamento no journal deve produzir, junto de `LEFTOVER`, aviso de que o subtotal pode excluir o gasto da sessão interrompida. Preservar campos do registro para leitores antigos, acrescentando a orientação em linha própria se necessário. Árvore apenas suja, stream já contabilizado e stream ainda pertencente ao dono não justificam esse diagnóstico. Não fabricar `cost_usd=`, sessão, ledger ou valor para `?`. A linha do schema de `BUDGET_MISSION_USD` deve explicar o limite do subtotal. Sensor durável verifica que o mesmo journal com custo conhecido e `?` fornece o mesmo subtotal antes e depois do aviso. Base: os parsers já existem, mas a ajuda e o diagnóstico de gasto órfão faltam.

### I4 — Aguardar o fim da conferência após o PR (#483)

EXEC altera os dois ramos de sucesso de PR no laço em `bin/sdd`, `docs/failure-modes.md` e `tests/check-autonomy.sh`. Depois do `ok` pertinente, escrever uma linha que mencione a conferência dos gates e mande aguardar a saída do runner antes de editar ou remover o worktree. Manter a derivação. Na saída imediata por `--max-phases`, respeitar a ordem real do retorno. Um limite ou falha que encerra a execução não deve anunciar uma futura conferência. O Check força PR com `gh` local que só confirma o head após uma ou duas chamadas ao publisher. A volta encontra PLAN pendente de propósito. Exigir o aviso entre `ok gate PR` e o diagnóstico de PLAN nas duas variantes. Um atalho que saia `0` no gate de PR reprova. Base: os dois caminhos rederivam e nenhum dá a orientação.

### I5 — Avisar antes de aprovar fora da base de corte da TICKET (#487)

EXEC altera a decisão anterior ao prompt em `cmd_approve` e o bloco 3c de `tests/check-gates.sh`. JIRA ligado, fluxo em que a TICKET cortará a branch, campo vazio ou placeholder: na base configurada, silêncio sobre risco da branch. Fora dela, aviso antes de `[y/N]`, nomeando base, checkout corrente e o risco de a TICKET não levar o plano. A aprovação continua consultiva, a resposta `n` não muda o Git e `y` mantém o destino e os artefatos do contrato atual. Reutilizar `mission_branch_declared` e o predicado de TICKET quando aplicável. Não inverter o helper global das outras portas. Cobrir ainda `JIRA_ENABLED=false`, branch real com troca anunciada, branch já atribuída, base com nome diferente de `main` e exigência de branch real no Codex. O fixture 3c existente precisa ligar JIRA explicitamente para medir esta política. Base: o aviso genérico sai na base e o checkout lateral fica sem a orientação.

### I6 — Contar os commits que alteram o comportamento do kit (#503)

EXEC altera `kit_stale_check` em `bin/sdd`, `tests/check-preflight.sh` e a descrição do aviso em `docs/failure-modes.md`. Usar a ref de destino já resolvida pelo kit e `KIT_BEHAVIOR_PATHS`. No intervalo com atraso, contar os commits que tocam a lista. Atraso somente de TODO/catraca gera `dim`. No intervalo misto, `warn` cita a contagem comportamental. Um commit que toca dois caminhos conta uma vez. Preservar chamada única por processo, ausência de fetch e os ramos existentes para checkout ligado, HEAD destacado, branch lateral e `--dry-run`. Ajustar o fixture `ks_kit` que hoje espera alerta por dois commits vazios. O Check constrói a ref de acompanhamento localmente, com um commit de TODO e outro de `bin/`. Base: `warn` tanto no primeiro como no segundo mundo e contagem total de dois no segundo.

### I7 — Explicar a ausência dos logs no checkout consultado (#508)

EXEC altera `cmd_census` em `bin/sdd`, a orientação do censo na documentação da CLI e `census_probes` em `tests/check-hat.sh`. Usar o `dir` devolvido por `log_dir`. Pasta ausente: identificar o caminho exato e orientar a executar o mesmo censo no checkout da execução, mantendo cabeçalho, boot bill e `rc=0`. Diretório existente mas vazio tem significado próprio. Quando houver streams locais, o resumo existente permanece. O Check cria um repo e um worktree ligado, guarda o stream somente no ligado e consulta ambos. O sensor durável usa `census_fixture` para comparar também sessões, turns e denials do formato existente. Não mudar `log_dir`, `e2e_red_history` ou a finalidade do `git-common-dir`. Base: o censo no principal termina `0`, sem orientar o operador.

### Sonda reproduzível usada nas sete células

O bloco é insumo de aceite disponível ao materializar o plano. Assim os Checks executam o produto da base antes de existir o diff de testes. As asserções duráveis ficam nos sensores indicados acima. Rodar com Bash, Python 3, Git, jq, uuidgen e GNU userland. Todo Git mutável abaixo pertence ao diretório temporário. Não há remoto de rede ou harness real. Uma exceção, timeout, stdout vazio ou ausência de testemunha significa fixture inválido: corrigir a sonda e repetir o readback antes do aceite. O esperado é a linha inteira de cada célula. Nos resultados binários `1` significa propriedade satisfeita.

```python
# BEGIN L7D
import json, os, re, subprocess, sys, tempfile
from pathlib import Path
from tempfile import TemporaryDirectory

root = Path.cwd()
sdd = root / 'bin/sdd'
case = sys.argv[1]
mission = '20260101-fixture'
manual = (root / 'docs/failure-modes.md').read_text()
def section(heading):
    return manual.split('\n## ' + heading + '\n', 1)[1].split('\n## ', 1)[0]
def bits(*values):
    print(' '.join(str(int(bool(v))) for v in values))
with TemporaryDirectory(prefix='sdd-l7d-') as scratch:
    box = Path(scratch)
    repo, stubs, state = [box / x for x in ('repo', 'stubs', 'state')]
    for p in (repo, stubs, state, box/'home', box/'skills', box/'tmp'): p.mkdir()
    env = dict(PATH=f'{stubs}:/usr/bin:/bin', HOME=str(box/'home'), TMPDIR=str(box/'tmp'), LC_ALL='C', GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null', SDD_STATE_DIR=str(state), SDD_SKILLS_ROOT=str(box/'skills'), NO_COLOR='1', CALLS=str(box/'calls'))
    calls = box/'calls'
    calls.touch()
    def stub(name, body):
        path = stubs/name
        path.write_text('#!/bin/sh\n' + body + '\n')
        path.chmod(0o755)
    for name in ('claude','codex','gh','acli','jira','curl','wget','agent-browser'):
        stub(name, 'exit 97')
    stub('claude', 'if [ "$1" = -p ]; then echo session >> "$CALLS"; fi\nexit 0')
    def call(*args, cwd=repo, answer='', check=True):
        result = subprocess.run(args, cwd=cwd, env=env, input=answer, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=60)
        if check and result.returncode: raise RuntimeError((args,result.returncode,result.stdout[-1500:]))
        return result
    def git(*args): return call('git',*args).stdout.strip()
    def save():
        git('add','-A'); git('commit','-qm','fixture')
    git('init','-q','-b','main'); git('config','user.name','Fixture'); git('config','user.email','fixture@example.com')
    (repo/'tracked').write_text('initial\n'); save()
    call(sdd,'install')
    cfg = repo/'.sdd/config.sh'
    cfg.write_text('PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nHANDOFF_DIR=docs/handoffs\nTEST_CMD=true\nOUTPUT_LANG=pt-BR\nJIRA_ENABLED=false\nPHASE_ENGINE=claude\nADR_CHECK=off\nON_ESCALATION_CMD=\n')
    hand = repo/'docs/handoffs'/mission
    hand.mkdir(parents=True,exist_ok=True)
    spec = hand/'00-missao.md'
    def intent(approval='auto', branch='main'):
        spec.write_text(f'---\nmissao: {mission}\naprovacao: {approval}\nbranch: {branch}\nversao: 1.0.0\nadr: none\n---\n')
    intent()
    (hand/'01-plano.md').write_text('## Riscos e não-feitos\n\nSem riscos.\n')
    (hand/'checkpoint.md').write_text('| ID | Incremento | Check (comando → esperado) | Status | Commit |\n|---|---|---|---|---|\n| I1 | Slice | `echo ok` → `ok` | pending | — |\n')
    logdir=repo/'.sdd/logs'/mission
    save()
    if case == 'I1':
        cfg.write_text(cfg.read_text().replace('JIRA_ENABLED=false','JIRA_ENABLED=true'))
        intent(branch='<branch>'); (hand/'10-ticket.md').write_text('---\nfase: TICKET\nstatus: blocked\n---\n'); save()
        assert call(sdd,'phase',mission).stdout.strip().endswith('TICKET')
        result=[]
        for verb in ('run','retry'):
            calls.write_text(''); ledger=state/'autonomy-log.jsonl'; ledger.write_text('')
            p=call(sdd,verb,mission,check=False)
            rows=[json.loads(line) for line in ledger.read_text().splitlines()]
            assert calls.read_text() or 'BLOCKED in TICKET' in p.stdout, p.stdout
            result.extend((p.returncode==3, not calls.read_text() and not any(x.get('event')=='session' for x in rows), [x.get('phase') for x in rows if x.get('kind')=='handoff-blocked' and x.get('event')=='blocked']==['TICKET'], 'BLOCKED in TICKET' in p.stdout and '10-ticket.md' in p.stdout))
        bits(*result)
    elif case == 'I2':
        blocked=section('A `blocked` increment'); lost=section('The `sdd run` process itself disappeared'); helptext=call(sdd,'run','--help').stdout
        bits(all(s in blocked for s in ('01-plano.md','pending','commit','sdd run')) and bool(re.search('decision|decide',blocked,re.I)), 'setsid -f nohup' in lost and 'setsid -f nohup sdd run' in helptext, all(s in lost for s in ('git status','git diff','git stash -u')))
    elif case == 'I3':
        logs=[]
        for verb in ('run','retry'):
            helptext=call(sdd,verb,'--help').stdout
            logs.append(bool(re.search(r'--budget-override[^\n]*intervention',helptext,re.I)) and bool(re.search(r'sdd '+verb+r'[^\n]*--budget-override',helptext)))
        logdir.mkdir(parents=True,exist_ok=True); (logdir/'EXEC-20260101-000000-abcd1234.stream.jsonl').touch()
        p=call(sdd,'run',mission,'--max-phases','1'); journal=(logdir/'pipeline.log').read_text(); assert 'LEFTOVER  EXEC  streams=1' in journal and calls.read_text(), (journal,p.stdout)
        budget=next(s for s in (root/'config/schema.md').read_text().splitlines() if s.startswith('| `BUDGET_MISSION_USD`'))
        bits(*logs, bool(re.search(r'LEFTOVER[^\n]*(?:unrecorded|unknown|may exclude)|LEFTOVER[^\n]*\n[^\n]*(?:unrecorded cost|may exclude)',journal,re.I)), bool(re.search('orphan|interrupted session|session.*killed',budget,re.I)))
    elif case == 'I4':
        intent(''); (hand/'50-pr.md').write_text('---\npr_url: https://example.invalid/pr/1\n---\n'); save()
        result=[]
        for threshold in (1,2):
            calls.write_text(''); stub('gh', f'[ "$(wc -l < "$CALLS")" -ge {threshold} ] || exit 1\nprintf "%s\\n" https://example.invalid/pr/1 OPEN "$(git rev-parse HEAD)"')
            p=call(sdd,'run',mission,'--phase','PR',check=False); out=p.stdout
            passed=re.search(r'\bok +gate PR(?: \(on the retry\))?:',out); final=out.find('the PLAN phase is not headless',passed.end() if passed else 0)
            assert passed and final>passed.end() and p.returncode==2 and len(calls.read_text().splitlines())==threshold, out
            msg=out[passed.end():final]; result.append(bool(re.search(r'wait[^\n]*exit[^\n]*worktree',msg,re.I)))
        bits(*result,bool(re.search(r'wait[^\n]*exit[^\n]*worktree',manual,re.I)))
    elif case == 'I5':
        cfg.write_text(cfg.read_text().replace('JIRA_ENABLED=false','JIRA_ENABLED=true')); intent('','<branch>'); spec.write_text(spec.read_text().replace('adr: none','risk_links: v1\nadr: none')); save()
        a=call(sdd,'approve',mission,answer='n\n',check=False).stdout; git('switch','-qc','side'); b=call(sdd,'approve',mission,answer='n\n',check=False).stdout
        ask='approve this plan?'; assert ask in a and ask in b and git('branch','--show-current')=='side', (a,b)
        bits('you are on the base branch' not in a and not re.search(r'warn[^\n]*TICKET',a), bool(re.search(r'warn[^\n]*side[^\n]*main[^\n]*TICKET|warn[^\n]*TICKET[^\n]*main[^\n]*side|warn[^\n]*TICKET[^\n]*side[^\n]*main',b.split(ask)[0],re.I)))
    elif case == 'I6':
        bindir=repo/'bin'; bindir.mkdir(exist_ok=True); probe=bindir/'probe'; source=sdd.read_text().splitlines(); assert source[-1]=='{ main "$@"; exit $?; }'; probe.write_text('\n'.join(source[:-1])+ '\nkit_stale_check\n'); save(); base=git('rev-parse','HEAD')
        (repo/'TODO.md').write_text('finding\n'); save(); docs=git('rev-parse','HEAD'); (bindir/'example').touch(); save(); mixed=git('rev-parse','HEAD'); git('reset','--hard',base)
        def stale(commit):
            git('update-ref','refs/remotes/origin/main',commit); return call('bash',probe).stdout
        a=stale(docs); b=stale(mixed); assert git('rev-list','--count','HEAD..origin/main')=='2'
        bits(bool(a.strip()) and 'warn' not in a and 'origin/main' in a, bool(re.search(r'warn[^\n]*\b1\b[^\n]*origin/main',b)))
    elif case == 'I7':
        linked=box/'linked'; git('worktree','add','-qb','linked',str(linked)); other=linked/'.sdd/logs'/mission; other.mkdir(parents=True,exist_ok=True); (other/'EXEC-20260101-000000-abcd1234.stream.jsonl').write_text('{}\n'); assert not logdir.exists()
        a=call(sdd,'census',mission); b=call(sdd,'census',mission,cwd=linked); logdir.mkdir(parents=True); c=call(sdd,'census',mission)
        def advice(out): return bool(re.search(r'(?:worktree|checkout)[^\n]*(?:ran|executed|execution)|(?:ran|executed)[^\n]*(?:worktree|checkout)',out,re.I))
        assert 'boot bill' in a.stdout and re.search(r'EXEC +sessions',b.stdout), (a.stdout,b.stdout)
        bits(str(logdir) in a.stdout and advice(a.stdout), not advice(b.stdout), not advice(c.stdout))
    else: raise ValueError(case)
# END L7D
```

O Check fixa termos ingleses para o operador, sem impor a frase inteira. Em I3, mostrar exemplos `sdd run … --budget-override` e `sdd retry … --budget-override` e a palavra `intervention` na descrição do flag. Em I4, usar a mesma instrução curta no guia e no terminal, por exemplo `Wait for the runner to exit before editing or removing the worktree.` Em I5, por exemplo, `TICKET cuts from main; approving on side can leave the plan behind`, interpolando as branches reais. Para I6, uma falha de leitura da ref não autoriza contar zero. O teste registra a advertência em saída combinada e o CI confere `dim` em stdout e `warn` em stderr separadamente.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Marcador herdado de outro gate impedir sessão legítima | média | Comparar fase derivada, fase forçada, recusa ordinária e handoff novo na mesma família de fixtures. | I1 |
| Confundir o launcher com o dono ou perder alterações parciais | média | Lançar somente filho descartável e conferir parentesco, arquivo novo e diff preservado. | I2 |
| Contar gasto desconhecido como valor medido | média | Comparar journal e subtotal com stream órfão, fechado e árvore apenas suja. | I3 |
| Anunciar término antes de examinar um artefato anterior | média | Tornar PLAN pendente na volta após ambos os caminhos de PR. | I4 |
| Alterar onde o fluxo JIRA aprova o plano | média | Comparar base e lateral, `y` e `n`, branch efetiva, pais do commit e conteúdo da missão. | I5 |
| Confundir atraso de conteúdo com runner desatualizado | média | Construir refs locais com diferenças conhecidas e conferir as contagens. | I6 |
| Perder visibilidade de logs legados | baixa | Consultar a mesma missão no principal e no ligado e comparar o resumo com o fixture anterior. | I7 |

## Verificação end-to-end

1. O relay materializa os três arquivos. Na raiz, definir `D=docs/handoffs/20261220-l7d-execucao-coordenacao-retomada`. Rodar `bash tests/check-checkpoint.sh --check "$D/checkpoint.md"`, `bash tests/check-checkpoint.sh --risks "$D"` e `bash tests/check-checkpoint.sh --red "$D/checkpoint.md"`. Esperar rc 0 em cada instrumento, sete linhas vermelhas e stdout binário não vazio em cada célula. Conferir a testemunha e a diferença contratual descritas acima. Falha de instalação, stderr de Python, comando ausente ou quantidade incorreta de chamadas invalida a prova. Registrar a saída real por ID. O planner não mediu esses rc neste ambiente somente leitura. O relay obtém o readback independente da versão exata, inclusive a receita de I1, e confere as âncoras antes de apresentar o aceite.
2. Depois dos incrementos, os mesmos sete comandos devem imprimir integralmente os valores da tabela. Executar `bash tests/check-checkpoint.sh --green "$D/checkpoint.md"`, `bash tests/check-todo.sh --anchors TODO.md` e `bash tests/run-all.sh`. Guardar SHA e rc de cada instrumento. QA percorre apenas os alvos locais descartáveis, com JIRA, `gh`, harness e custos simulados. Nenhum teste interrompe, sinaliza, destrava ou remove um checkout real. REVIEW mede os Checks de novo, sem cache de insumos para as provas de coordenação. Para o próprio kit, a campanha trata `rc=2` com PR aberto e somente carimbo ausente conforme *A mission of the kit*; outras causas mantêm a parada.
3. PR técnico contra `main`: apresentar mapeamento issue → incremento → commit → sensor/prova, sem palavras de fechamento automático de issues. Registrar no corpo dos nove itens `RESOLVED by <SHA técnico>` segundo `templates/todo.pt-BR.md`, depois que existir o SHA que os resolve. Manter os nove títulos e a catraca de entrada durante o PR técnico. Conferir o contador efetivo antes de publicar.
4. Após o merge técnico, o operador autorizado atualiza a ref remota, lê o PR e seu `mergeCommit`, verifica `git merge-base --is-ancestor <merge-técnico> origin/main` e confere em `git show <merge-técnico>:<caminho>` a presença de cada correção e de sua prova. Em squash, conferir conteúdo integrado e associar cada SHA de origem ao merge real. Sem evidência individual, adiar a baixa correspondente. Fazer PR de limpeza separado, removendo somente os nove itens comprovados. Medir contagem antes/depois com `bash tests/check-todo.sh --count TODO.md` e ajustar `todo-findings` ao resultado real. Se a base seguir em 76, exigir 67; com movimento concorrente, reconciliar os títulos e provar delta de nove. Validar âncoras e CI da limpeza. Confirmar também o merge da limpeza na base. Só então reler número, título e estado de cada issue do espelho, vincular correção, prova e limpeza e confirmar individualmente o estado final. Registrar o handoff de L7d no diário canônico. O checkpoint termina antes desses atos.
