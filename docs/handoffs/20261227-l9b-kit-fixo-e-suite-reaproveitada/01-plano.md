---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
data: 2026-12-27
---

# Plano — Kit fixo por corrida e suíte reaproveitada

> A primeira sessão implementa o reúso nos gates internos. A segunda seleciona o kit das corridas de projeto. Cada uma começa pelo teste vermelho, mede o comportamento anterior e entrega uma mudança reversível.

## Contexto verificado (não re-descobrir)

### Base local

- Na raiz `/home/joruge/repos/sdd_agents-l9b`, `git rev-parse HEAD` → `ec4771bf99d52bd94c9163cde916f42686664bd7`. `git branch --show-current` → `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`. `git --no-optional-locks status --porcelain` → vazio durante PLAN, antes dos artefatos.
- `git --version` → `git version 2.43.0`. `git rev-parse --git-common-dir` → `/home/joruge/repos/sdd_agents/.git`.
- `rg -n '^(DEFAULT_BRANCH|TEST_CMD|E2E_CMD|ADR_CHECK|JIRA_ENABLED|OUTPUT_LANG)=' .sdd/config.sh` → `3:DEFAULT_BRANCH="main"`, `6:TEST_CMD="tests/run-all.sh"`, `7:E2E_CMD=""`, `32:ADR_CHECK="block"`, `71:JIRA_ENABLED=false`, `77:OUTPUT_LANG="pt-BR"`. A base deste kit é `main`.
- `.sdd/config.sh:6` — `git grep -nF 'TEST_CMD=' HEAD -- .sdd/config.sh` → `HEAD:.sdd/config.sh:6:TEST_CMD="tests/run-all.sh"`.

### Runner e sensores

As linhas a seguir são da base de PLAN. Depois de I1, procurar os símbolos novamente antes de editar I2.

- `git grep -n -E '^(green_suite_note|git_common_dir_abs|run_check_cmd|clean_head|kit_template_rules|kit_stale_check|coordination_enter|kit_guard_check|nowork_world|kitguard_world)\(\)' HEAD -- bin/sdd tests/check-autonomy.sh` → `bin/sdd:1022` `run_check_cmd`, `bin/sdd:1174` `clean_head`, `bin/sdd:1186` `green_suite_note`, `bin/sdd:4568` `git_common_dir_abs`, `bin/sdd:5447` `kit_guard_check`, `bin/sdd:6517` `kit_template_rules`, `bin/sdd:7142` `kit_stale_check`, `bin/sdd:14544` `coordination_enter`, `tests/check-autonomy.sh:5925` `kitguard_world` e `tests/check-autonomy.sh:7838` `nowork_world`.
- `git grep -nF 'GREEN_SUITE_HEAD="" clean_before=' HEAD -- bin/sdd` → `bin/sdd:1075`, limpa o verde anterior antes do `TEST_CMD`. `git grep -nF 'GREEN_SUITE_HEAD="$clean_before"' HEAD -- bin/sdd` → `bin/sdd:1084`, publica HEAD e log com rc zero e base limpa. `sed -n '1171,1194p' bin/sdd` → status com `--porcelain --untracked-files=all --ignore-submodules=none` e nota somente quando o HEAD limpo é exatamente o medido.
- `git grep -n 'gate-.*-test"; then' HEAD -- bin/sdd` → `bin/sdd:1856` `gate-exec-test`, `bin/sdd:2214` `gate-qa-test`, `bin/sdd:2499` `gate-review-test`. `git grep -nF 'gate-qa-e2e"; then' HEAD -- bin/sdd` → `bin/sdd:2224`, chamada separada de `E2E_CMD`. `sed -n '2224,2242p' bin/sdd` → com E2E vermelho, `app_probe` pode armar `GATE_APP_DOWN=1`.
- `git grep -n '^ *invalidate_checks$' HEAD -- bin/sdd` → `bin/sdd:6914`. `sed -n '1169p;3355,3366p' bin/sdd` → `invalidate_checks` esvazia `_CHECK_RC` e `_CHECK_LOG` e `derive_phase` chama os gates no shell atual. A prova de `GREEN_SUITE_HEAD` é distinta dessa memória de consultas.
- `git grep -nF 'coordination_enter "$@"' HEAD -- bin/sdd` → `bin/sdd:14644`. `sed -n '14623,14650p' bin/sdd` → a ajuda é tratada antes. `sed -n '14544,14599p' bin/sdd` → `run`, `retry` e `close` entram como `pipeline`, e o coordenador chama de novo `$SDD_HOME/bin/sdd`.
- `sed -n '59,69p' bin/sdd` → `_resolve_self` resolve symlinks e publica `SDD_HOME` somente leitura. `sed -n '14165,14180p' bin/sdd` → o próprio `cmd_kaizen` reconhece worktrees irmãos pela identidade comum. `sed -n '7131,7155p' bin/sdd` → `kit_stale_check` fala no principal em branch, silencia no destacado e em `--dry-run`.
- `git grep -n '^ *kit_guard_check "' HEAD -- bin/sdd` → `bin/sdd:11969`, `bin/sdd:12120`, `bin/sdd:12397` e `bin/sdd:15113`, primeira sessão, repetição interna, `retry` e `close`. Manter as quatro portas e a ordem em relação ao ledger.
- `sed -n '5058,5107p' bin/sdd` → `kit_sha` vem do HEAD curto, `kit_dirty` da árvore do kit, `kit_rev` do último commit de primeiro pai sobre `bin agents templates config` e `kit_rev_dirty` desses caminhos. Sem Git, o aviso é único e os valores ficam nulos. `sed -n '4554,4561p' bin/sdd` → `AUTONOMY_RUNNER_SHA` é obtido ao carregar o processo.
- `git grep -nF 'cmd+=(--agent' HEAD -- bin/sdd` → `bin/sdd:6685`. `sed -n '6639,6658p;3658,3663p;6515,6520p' bin/sdd` → Claude depende do agente em `.claude/agents/`, Codex lê o corpo em `$SDD_HOME/agents/` e as regras dos templates saem de `$SDD_HOME/templates`. `sed -n '15082,15102p' bin/sdd` → CLOSE usa o comando `/ticket close` e as permissões do chapéu, sem passar `--agent`.
- `git grep -nF 'verified_head:' HEAD -- agents/sdd-publisher.md` → entre as ocorrências, `agents/sdd-publisher.md:156` exige o SHA completo medido no passo 2. `sed -n '3195,3216p' bin/sdd` → `gate_PR` confere ancestralidade e usa `--no-renames` para enxergar os dois lados de uma mudança de nome. `git grep -nF '(eval "$TEST_CMD")' HEAD -- bin/sdd-worker` → `bin/sdd-worker:1689`, execução inteira no snapshot de `review-ci`.
- `git grep -n 'check-autonomy.sh' HEAD -- tests/run-all.sh` → `tests/run-all.sh:479`, passo `autonomy ledger`. `sed -n '7838,7855p;8009,8045p' tests/check-autonomy.sh` → fixture com contador externo `*.testruns`, missão com handoff e sonda de prompt em corrida real. `sed -n '5906,5927p;5979,6005p' tests/check-autonomy.sh` → `FAKEKIT`, `PLAINKIT`, `kitguard_stub` e contador de sessões já existem.
- `sed -n '112,117p;283,290p' TODO.md` → itens abertos **O guia de entrada do kit acumula detalhes de operação** e **A campanha do próprio kit para os `sdd run` dos alvos a cada linha do journal**. O segundo descreve precisamente o benefício de I2. O primeiro permanece aberto.
- `rg -n '^writes:' agents/sdd-{executor,docs,reviewer,qa}.md` → EXEC com `writes: ""`, DOCS inclui `README.md`, `KAIZEN_LOG.md` e `docs/**`, REVIEW escreve na missão e QA na missão, evidência de QA e E2E. `.claude/rules/` requer proposta por ser destino protegido.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor .sdd/config.sh:6
sdd:plan-anchor bin/sdd:1022
sdd:plan-anchor bin/sdd:1075
sdd:plan-anchor bin/sdd:1084
sdd:plan-anchor bin/sdd:1174
sdd:plan-anchor bin/sdd:1186
sdd:plan-anchor bin/sdd:1856
sdd:plan-anchor bin/sdd:2214
sdd:plan-anchor bin/sdd:2224
sdd:plan-anchor bin/sdd:2499
sdd:plan-anchor bin/sdd:4568
sdd:plan-anchor bin/sdd:5447
sdd:plan-anchor bin/sdd:6517
sdd:plan-anchor bin/sdd:6685
sdd:plan-anchor bin/sdd:6914
sdd:plan-anchor bin/sdd:7142
sdd:plan-anchor bin/sdd:11969
sdd:plan-anchor bin/sdd:12120
sdd:plan-anchor bin/sdd:12397
sdd:plan-anchor bin/sdd:14544
sdd:plan-anchor bin/sdd:14644
sdd:plan-anchor bin/sdd:15113
sdd:plan-anchor bin/sdd-worker:1689
sdd:plan-anchor agents/sdd-publisher.md:156
sdd:plan-anchor tests/check-autonomy.sh:5925
sdd:plan-anchor tests/check-autonomy.sh:7838
sdd:plan-anchor tests/run-all.sh:479
<!-- /sdd:plan-anchors-v1 -->

### Evidência externa ao checkout

- Fila canônica em `/home/joruge/repos/sdd_agents`, `git -C /home/joruge/repos/sdd_agents rev-parse HEAD` → `7f39963e486128dfed10ffd94f204516bcc83dfc`. Defina `q=docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `git -C /home/joruge/repos/sdd_agents ls-files -m "$q"` → o próprio caminho. `git -C /home/joruge/repos/sdd_agents hash-object "$q"` → `1dcc6787f2b49f4f1ff75fa73c3c761a7cb66fc2`. `git -C /home/joruge/repos/sdd_agents show HEAD:"$q" | grep -c '^#### L9b'` → `0`. A fonte autorizada pelo dono é o arquivo de trabalho. `sed -n '24,33p;68,71p;376,384p;453,462p' "/home/joruge/repos/sdd_agents/$q"` → Ponytail, mutação adiada, L9b com teto `plan`, o achado do journal em L8b e o recorte anterior de L9b. Preservar o arquivo e aplicar as decisões posteriores do dono.
- Kit registrado `kit=/home/joruge/.wt/sdd-runtime-l9b`. `git -C "$kit" rev-parse HEAD --git-common-dir` → `ec4771bf99d52bd94c9163cde916f42686664bd7` e `/home/joruge/repos/sdd_agents/.git`. `git -C "$kit" symbolic-ref -q HEAD` → sem branch. `du -sh "$kit"` → `22M`. É um precedente local de cópia destacada, com o mesmo clone do alvo desta missão.
- L9c em `l=/home/joruge/repos/sdd_agents-l9c`, `git -C "$l" rev-parse HEAD` → `83cc0e4bc76343f8f020ad8b95391cfc3c19e1a1`. `git -C "$l" merge-base --is-ancestor 83cc0e4bc76343f8f020ad8b95391cfc3c19e1a1 ec4771bf99d52bd94c9163cde916f42686664bd7` → rc 0. `git -C "$l" show 83cc0e4bc76343f8f020ad8b95391cfc3c19e1a1:.sdd/config.sh | grep ^TEST_CMD` → `TEST_CMD="tests/run-all.sh"`.
- Na raiz de L9c, `m=20261226-l9c-menos-codigo-e-menos-repeticao` e `find ".sdd/logs/$m" -name 'gate-*-test-*.log' -printf '%f\n' | cut -d- -f2 | sort | uniq -c` → `9 exec`, `8 qa`, `1 review`. `rg -c 'suite green' .sdd/logs/$m/gate-*-test-*.log | wc -l` → `18`. São logs locais, fora do commit. A reprodução abaixo usa o reflog desse worktree, horário local e mtime dos logs. Resultado observado em 27/12, `18 9 4065`.

```bash
cd /home/joruge/repos/sdd_agents-l9c
m=20261226-l9c-menos-codigo-e-menos-repeticao
python3 -B -c 'import datetime as d,pathlib as p,sys,subprocess as s
m=sys.argv[1]
a=sorted(p.Path(".sdd/logs",m).glob("gate-*-test-*.log"),key=lambda f:f.name.split("-test-")[1])
t=lambda f:d.datetime.strptime(f.name.split("-test-")[1][:15],"%Y%m%d-%H%M%S")
h=lambda f:s.check_output(["git","rev-parse","HEAD@{"+str(t(f))+" -0300}"],text=True).strip()
b=[f for g,f in zip(a,a[1:]) if not f.name.startswith("gate-exec-") and h(g)!=h(f) and not s.call(["git","diff","--quiet","--no-renames",h(g),h(f),"--",".",":(exclude,literal)docs/handoffs/"+m+"/"])]
print(len(a),len(b),sum(int(f.stat().st_mtime-t(f).timestamp()) for f in b))' "$m"
```

- Controle do diff, ainda em L9c. `git diff --quiet --no-renames ce27fffd2bc0eb6924271f97be300d207deda97e 29ebf417be5fe2ed2a4a9a87eb5b7c742bfa6c1d -- . ':(exclude,literal)docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/'` → rc 0. Trocando as pontas por `29ebf417be5fe2ed2a4a9a87eb5b7c742bfa6c1d` e `520c2cd454f9e69f4769279bbbffcd1e97f9dbc0` → rc 1. O histórico não demonstra que todas as árvores estavam limpas a cada instante. Tratar os nove casos como candidatos, sem conceder prova histórica às corridas novas.
- Ledger local não versionado, `~/.sdd/autonomy-log.jsonl`. `jq -sc '[.[]|select(.ts[0:7]=="2026-12" and .kind=="kit-touched")]|[length,(map(.project)|unique),(map(select(.gate_why|test("kit_before=([0-9a-f]+)[^ ]* kit_after=\\1[|]")))|length),(map(.ts)|max)]' ~/.sdd/autonomy-log.jsonl` → `[21,["expiry_guardian"],20,"2026-12-16T00:24:48-03:00"]`. `jq -sc '[.[]|select(.ts[0:10]>="2026-12-17" and .ts[0:10]<="2026-12-21" and .event=="session")]|group_by(.project)|map([.[0].project,length,(map(select(.kit_dirty))|length)])' ~/.sdd/autonomy-log.jsonl` → entre os grupos, `["expiry_guardian",85,82]`.
- Instalações observadas, sem atribuir seus symlinks a um commit. `for p in ~/repos/*/.claude/agents/sdd-executor.md; do if test "$(readlink "$p")" = /home/joruge/repos/sdd_agents/agents/sdd-executor.md; then echo "$p"; fi; done | wc -l` → `10`. O executor do `expiry_guardian` é um arquivo regular. O indicador mede links do executor, não a quantidade de links de todos os chapéus.
- Projeto irmão `/home/joruge/repos/expiry_guardian`, `git -C /home/joruge/repos/expiry_guardian rev-parse HEAD` → `770d53185a482db4a923ed1090078580d1dd28b6`. `git -C /home/joruge/repos/expiry_guardian show 770d53185a482db4a923ed1090078580d1dd28b6:.sdd/config.sh | grep ^TEST_CMD` → `TEST_CMD="bash infra/gate/gate.sh"`. O contrato da suíte pertence ao projeto. A decisão 1 mantém esse caminho sem reúso entre commits.
- Validação parcial do rascunho. As duas linhas exatas do checkpoint fornecidas por stdin a `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9b/tests/check-checkpoint.sh --check /dev/stdin` → `ok    stdin: 2 row(s), 2 under the anchor rule, none blind`, rc 0. Com `SDD_TEST_JOBS=1` e `--red /dev/stdin` → `stdin is not inside a git work tree`, rc 95. Os dois textos de aprovação pesquisados com `git grep -cF` em `HEAD -- tests/check-autonomy.sh` não foram encontrados, rc 1. Isso ainda não é a medição vermelha do Check completo.

## Arquitetura da mudança

### Decisão proposta para a ADR

Reservar uma ADR curta com o slug `pin-project-kit-and-reuse-mission-only-gate-suite`. O contrato de prova dos gates alterará a decisão 4 da ADR 0038 e a consequência que a ADR 0039 preservou. A instalação fixa esclarece a interação com as ADRs 0014, 0019 e 0031. A decisão é de confiança sobre o código executado e a evidência aceita pelo runner.

**Contexto.** Nove medições candidatas a reúso custaram cerca de 4.065 s na L9c. Vinte das 21 interrupções de dezembro ocorreram sem mudança de SHA do kit. Um conjunto de instalações ainda carrega agentes por links para o checkout de origem.

**Decisão.** Uma prova verde dos gates pode atravessar commits exclusivamente de registros da missão no mesmo processo de corrida do kit. A prova conserva seu SHA real. A suíte do publisher, o E2E, a verificação do app e o `review-ci` permanecem independentes. Cada invocação real de projeto usa um worktree destacado do kit no HEAD escolhido antes da admissão, com leitura de agentes ligados conferida contra essa versão. Instalação sem Git conserva o caminho atual. A guarda continua protegendo a cópia efetivamente executada e o juiz conserva o eixo de comportamento da ADR 0014.

**Alternativas descartadas.** Cache persistente entre corridas exigiria uma invalidação nova. Ignorar toda a documentação permitiria aceitar alteração de produto. Rodar sobre a origem suja após erro da cópia quebraria a garantia de versão. Fixar por missão inteira impediria o próximo comando de adotar uma correção sem um estado adicional. Reescrever links do projeto criaria alterações locais desnecessárias. Remoção automática exigiria conhecer todas as corridas que ainda usam cada cópia.

**Limites.** Uma mudança de forma na pasta da missão detectada por `tests/check-checkpoint.sh` pode aparecer apenas na próxima suíte completa. O dono aceitou esse atraso. A limpeza segue o que o Git informa, inclusive o limite de arquivos ignorados já declarado na ADR 0038. A comparação do agente ligado é uma verificação antes da abertura da sessão, sem promessa de tornar o sistema de arquivos externo imutável.

O relay autorizado deve executar `sdd adr new --slug pin-project-kit-and-reuse-mission-only-gate-suite --spec docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/00-missao.md`, escrever o corpo conforme o padrão vigente de `docs/adr/`, manter `proposed` e conferir `sdd adr check --mission 20261227-l9b-kit-fixo-e-suite-reaproveitada --phase plan`. O relay alocou a ADR 0040 em 27/12/2026 e escreveu o corpo.

### Referências e distância

- [Git worktree](https://git-scm.com/docs/git-worktree) e [Git diff](https://git-scm.com/docs/git-diff), consulta em 27/12/2026 aos manuais locais do Git 2.43.0. `zgrep -n 'detach' /usr/share/man/man1/git-worktree.1.gz` confirma a criação destacada e o manual descreve `worktree remove`. `zgrep -n 'quiet' /usr/share/man/man1/git-diff.1.gz` confirma a comparação por status. O kit já usa Git e possui resolução de identidade. Falta selecionar a cópia e delimitar o diff dos gates.
- [CompozyOS, gate.sh](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate.sh#L218-L276), [gate_runtime.sh](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate_runtime.sh#L61-L102) e [spec_conductor/AGENT.md](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/extensions/spec-cycle/agents/spec_conductor/AGENT.md#L21-L73), commit de 24/12/2026. **Adaptar** as ideias de prova vinculada ao conteúdo e separação do checkout em edição. O kit precisa apenas de Bash, Git e das provas existentes. Não copiar o motor de execução ou importar dependências. Consultei o estudo local `docs/superpowers/specs/2026-12-24-a-direcao-do-compozyos.md` e o relatório do worker `compozyos-relatorio-20261224.md`. A consulta direta à versão atual falhou com `curl: (6) Could not resolve host` nos hosts da API e do conteúdo bruto. O relay reconferiu a `main` em `dfacee8c215cfb791b1bc372b4d351330667fb5f`, de 27/12/2026: `gate_runtime.sh` é idêntico, e `gate.sh` e `AGENT.md` mudaram desde então. A ideia adaptada é a do commit estudado, e este plano não copia código. A comparação externa acima é limitada ao estudo de 24/12.
- [ADR 0038](../../adr/0038-the-gate-suite-answers-review-and-checks.md), 24/12/2026, [ADR 0039](../../adr/0039-reuse-green-suite-sensor-output.md), 26/12/2026, e [F11](../../superpowers/specs/2026-09-23-a-gaveta-do-kit.md#f11--vários-kits-ao-mesmo-tempo). A nota verde e o reúso da saída de sensores já funcionam no mesmo HEAD. A F11 já tem o precedente manual da cópia destacada. Faltam o reúso restrito entre commits e a seleção automática em projetos.
- `expiry_guardian`, commit e comando acima, consulta de 27/12/2026. A incidência medida é real nesse projeto e o seu agente instalado é uma cópia regular. As instalações com symlink devem receber uma proteção adicional. O alcance do reúso dos gates permanece no próprio kit.

### Operação comum

Trabalhar na raiz do worktree da missão em Bash. Definir `m=docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada` e `kit=/home/joruge/.wt/sdd-runtime-l9b`. O runner instalado conduz a missão. As sondas de desenvolvimento precisam exercitar o `bin/sdd` desta branch. Não instalar dependências. Conferir que nenhuma edição ou evidência contém credencial. Superfície do kit em inglês, commits e artefatos em português.

Uma suíte real por vez, `nice -n 10 bash tests/run-all.sh`, com o pool interno habitual. Não disputar a máquina com outra suíte ou replay pesado. Usar `nice -n 10` também nos sensores. Medir duração com `SECONDS` e guardar rc, contadores e resultados na evidência de execução. Manter `TMPDIR`, `TEMP` e `TMP` fora de qualquer worktree. Fixtures em diretório temporário privado, Git e ledger isolados, CLI dos provedores, `gh` e Jira simulados. Nenhuma publicação ou sessão paga pelos testes.

Espera entre processos usa sinal de prontidão, prazo com folga de pelo menos 60 s para barreiras locais e diagnóstico em timeout. A barreira de 10 s da L9c não serve de referência. Limpar processos e temporários próprios mesmo no erro. Não executar `sdd health`, catálogo completo, `--full` ou `--with-mutation` neste lote. Para mutante novo, somente `nice -n 10 bash tests/check-mutation.sh --only <slug> check-autonomy.sh`. Conferir as âncoras dos mutantes afetados com a etapa barata já presente na suíte.

Antes de cada commit, `bash -n bin/sdd`, `shellcheck -S warning` nos scripts tocados e `git diff --check`. Verificar `bash tests/check-todo.sh --anchors TODO.md` no estado daquele incremento. I1 reancora os itens de `bin/sdd` abaixo de `run_check_cmd` que saírem da tolerância, inclusive `docs_checklist_rows`, `kit_guard_check`, `_pf_dirty_msg`, `approval_check_changes` e `close_return_home` quando apontados pelo sensor. I2 repete a medição sobre I1, em especial os itens de `run_phase`, instalação, preflight, aprovação, `cmd_run` e fechamento. Procurar os símbolos e conferir o texto de cada item antes de trocar a linha. Preservar o item do guia de entrada, issue #665.

O problema do journal em `TODO.md` também aparece na fila futura L8b. I2 deve produzir a prova funcional e o SHA da correção para esse item exato. Registrar a sobreposição no handoff para o worker reconhecer o trabalho quando chegar a L8b. Não reescrever a fila nem apagar o item durante este lote. Se o fluxo de registro da campanha aplicar o marcador `RESOLVED by`, conservar o título, o SHA do conserto e o commit do marcador na evidência, com a prova de ancestralidade e a verificação funcional da receita de fechamento do planner. A limpeza permanece pós-merge.

A documentação de anatomia fica em `.claude/rules/anatomia-do-agente.md`, destino protegido. EXEC prepara somente os parágrafos modificados em `docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/anatomy-proposal.md`, seções 3 e 4 em I1 e 2, 6 e 7 em I2 conforme o comportamento entregue. Os controles documentais devem ler a proposta. DOCS leva os trechos a `45-docs.md` para aplicação pelo dono ou mantenedor autorizado no PR. Não editar o destino protegido em sessão headless. Não encurtar nem reorganizar a regra.

## Incrementos

A tabela executável vive em `checkpoint.md`. Revisão de tamanho feita com o original [Ponytail de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido em `/home/joruge/.codex/skills/ponytail/SKILL.md`, e com `kaizen-software`. Mantidos dois incrementos. Cada intervenção tem uma causa, uma reprodução e uma prova funcional. Reutilizar `tests/check-autonomy.sh` evita criar sensor, pisos e fila adicionais. O protótipo de I2 e a medição pertencem à sessão da mudança. Não há prova medida de que precisem de um terceiro incremento.

### I1 — Reusar a suíte verde nos gates da mesma corrida do kit

**O quê:** depois de uma sessão que só registrou o andamento da missão, aproveitar a última suíte verde verdadeira daquele processo. A memória dura até o processo acabar ou uma execução real substituir a prova.

**Onde:** EXEC em `bin/sdd`, `tests/check-autonomy.sh`, `tests/check-mutation.sh` se as âncoras de mutação forem atingidas, `TODO.md` apenas para reancorar e `anatomy-proposal.md` na missão. DOCS alinha `docs/pipeline.md`, a descrição de reúso em `README.md` quando aplicável e `KAIZEN_LOG.md`. Preservar `agents/sdd-publisher.md`, o algoritmo de `gate_PR`, `bin/sdd-worker`, `tests/pool.sh` e a captura de sensores da L9c.

**Como (TDD):**

1. Começar no bloco de `green_note` e `nowork_world` de `tests/check-autonomy.sh`. Montar um kit Git descartável com a versão da branch, uma missão em worktree irmão e um `TEST_CMD` barato que registra por execução o HEAD e um contador fora da árvore. O kit e o alvo devem compartilhar o `git-common-dir`. Um projeto com o mesmo nome e `.sdd/config.sh` equivalente, em outro clone, é o controle negativo. Usar stub de sessão que cria os handoffs e commits reais apenas na missão, com os formatos que as fixtures atuais já produzem.
2. Fazer o caminho real `run` alcançar EXEC, QA e REVIEW, com árvore limpa e commits diferentes entre as consultas. Medir as chamadas reais do comando por gate, os logs e as mensagens. A nova asserção deve falhar na base porque o comando volta a ser executado após `invalidate_checks`. Guardar o valor observado. Comparar a jornada final com a base sob os mesmos stubs. Meta de três medições para uma na sequência controlada e dois avisos de reúso. Não contar como execução a leitura da memória da mesma avaliação.
3. Aplicar a menor mudança em `run_check_cmd`. Preservar a memória `_CHECK_RC` de consultas da mesma avaliação e a invalidação no fim da sessão. Usar o rótulo explícito dos três gates de `TEST_CMD` para distinguir a finalidade do comando, inclusive quando `E2E_CMD` contém o mesmo texto. Não permitir que E2E consuma ou produza o resultado do teste comum por colisão na chave. Preservar o perfil de execução do Codex e a diferenciação de host.
4. Reconhecer missão do kit pela identidade Git comum não vazia do alvo e de `SDD_HOME`, usando `git_common_dir_abs`, inclusive quando a missão está num worktree ligado e o runner em outro. Exigir execução de corrida real, missão resolvida e mesmo comando e contexto de execução da prova. Não ligar a otimização em projeto, `--dry-run`, preflight, boot avulso, `status`, `why`, `review-suite`, publisher ou `review-ci`.
5. Só uma execução efetiva de `TEST_CMD` com rc 0 e o mesmo HEAD limpo antes e depois pode originar a prova. Antes de testar de novo, invalidar o verde anterior. Consultar `clean_head` novamente na decisão de reúso. Exigir SHA de origem válido, commit atual descendente e diferença não vazia exclusivamente em `$HANDOFF_DIR/$(mission_id "$MISSION")/`. Usar diff Git literal, `--no-renames` e exclusão só dessa pasta, como no controle medido. Distinguir diferença de erro. Git inconclusivo, árvore suja, entrada no índice, arquivo solto, submódulo alterado, log indisponível ou contexto diferente levam à execução normal. Não usar o filtro mais amplo de registros que decide se QA reabre.
6. Conservar o SHA e o log da última suíte executada. No acerto, publicar o sucesso da consulta com log e tag coerentes, anunciar em stderr ou no journal o gate atual, o SHA medido e o HEAD atendido. Não criar log de execução fictícia nem promover o novo SHA a origem. A próxima comparação continua partindo do commit verdadeiramente medido. Preservar a semântica da nota `green_suite_note` e da captura de sensores que exigem igualdade de HEAD. A nota jamais pode afirmar que a suíte rodou no commit documental quando só houve reaproveitamento. Medir também se a sessão seguinte executou outra suíte e informar esse custo separadamente.
7. Controles obrigatórios com testemunha de chamada real e resultado: outro projeto, outra corrida sobre o mesmo checkout, mudança fora da missão, pasta de outra missão ou de prefixo semelhante, alteração mista, rename de fora para dentro e inverso, histórico divergente, falha de Git, alteração rastreada ou solta, mudança durante a suíte, configuração de execução trocada e sequência verde, vermelho, novo commit documental. Incluir o caso de dois commits documentais sucessivos e confirmar que o segundo continua citando a origem real.
8. No mesmo cenário elegível, executar E2E com resultado próprio, incluindo texto igual ao `TEST_CMD`, e provocar falha com app indisponível. Exigir a chamada de E2E, o log correto, a razão `app-down` e a parada existente. Exercitar o publisher com `verified_head` efetivamente medido e a recusa de conteúdo externo. Conferir a suíte final com a fixture de `review-ci` em `tests/check-worker.sh`, usando o `gh` simulado. Não publicar status real. A captura da L9c permanece utilizável somente no próprio HEAD. Deixar expresso o risco aceito de forma no checkpoint.
9. Emitir uma única aprovação `kit gates reuse only a clean mission delta in one run` quando o conjunto funcional passar. Confirmar a proposta da anatomia com o trecho da regra de validade e seus limites. Não imprimir a aprovação na falha. Se for preciso tocar nos padrões dos mutantes `BOOT_green_suite_red_counts`, `BOOT_green_suite_dirty_before` ou `BOOT_green_suite_uncompared`, provar que a sabotagem ainda altera o ramo pretendido.

**Check:** célula I1 do checkpoint, resultado inteiro `0 1`. Antes de aprovar, o relay registra a saída de `--red` da linha. Ao iniciar EXEC, demonstrar também o vermelho funcional depois de escrever a sonda e antes da implementação.

**Sensor durável:** `tests/check-autonomy.sh`, já executado por `tests/run-all.sh`. Usar `tests/check-gates.sh`, `tests/check-codex-runner.sh` e `tests/check-worker.sh` como controles de integração das fronteiras existentes. A marca do checkpoint depende do teste funcional com contadores e dos controles negativos.

**Reversível por:** reverter a decisão de reaproveitamento e suas sondas e textos, mantendo a memória original das consultas e a captura da L9c. A reversão volta a executar cada suíte após a sessão. Não há arquivo persistido a migrar.

### I2 — Fixar o kit de projetos em run, retry e close

**O quê:** selecionar automaticamente um worktree destacado do kit por clone e commit, antes de adquirir a posse do checkout do projeto. Cada invocação começa com a versão atual disponível na origem. Editar o checkout principal deixa de interromper a corrida, salvo a divergência de agente ligado que será carregado.

**Onde:** EXEC em `bin/sdd` e `tests/check-autonomy.sh`, com ajustes pontuais se demonstrados nas fixtures de `tests/check-preflight.sh`, `tests/check-coordination.sh`, `tests/check-codex-runner.sh`, `tests/check-gates.sh` e `tests/check-mutation.sh`. Reancorar `TODO.md` quando necessário e completar `anatomy-proposal.md` na missão. DOCS em `README.md`, `docs/pipeline.md`, `docs/failure-modes.md`, seção F11 e linha de índice de `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`, e `KAIZEN_LOG.md`. Nenhuma edição no projeto-alvo ou no checkout principal real.

**Como (TDD):**

1. Antes de alterar o runner da branch, fazer um protótipo descartável no espaço da fixture, a partir de `FAKEKIT`, `PLAINKIT`, `kitguard_world`, `kitguard_stub` e `kitguard_dirty_stub`. Copiar a versão efetivamente em teste para um kit Git temporário com runner, coordenador, agentes, templates e configuração commitados. Usar dois projetos Git temporários diferentes, um agente regular e um agente ligado ao kit de origem. Isolar `HOME`, ledger, caminhos de cache e stubs. Reproduzir com o runner atual a alteração do journal já sujo durante a sessão e guardar `rc`, parada, SHA, sessões e tempo. Repetir a mesma jornada com o protótipo de `git worktree add --detach` e `exec`.
2. Provar no protótipo o ponto de troca em `main`, depois da ajuda e antes de `coordination_enter`. O processo que chama o coordenador e o filho sob a trava devem encontrar a mesma cópia. Preservar diretório atual do projeto, stdin, argumentos, ambiente delegado, limites, sinais e rc. Conferir no stub o caminho real do runner, templates e agentes lidos. Fazer duas chamadas simultâneas para projetos distintos no mesmo SHA. Conferir uma cópia íntegra e duas admissões independentes. No mesmo checkout de projeto permanece a recusa `CHECKOUT-BUSY` com rc 75. Medir esses resultados antes de transpor o desenho para a branch. Se a troca perder a coordenação ou abrir sessão com uma cópia parcial, parar e corrigir o desenho nesse protótipo.
3. Acionar a seleção somente em `run`, `retry` e `close` reais de projeto. `--help`, `run --dry-run` e comandos auxiliares mantêm o comportamento atual. Usar o caminho físico do kit e confirmar que a raiz Git é dele, para não confundir uma instalação copiada dentro de outro repositório com um clone. Comparar os `git-common-dir` do kit e do projeto pelo helper existente. Missão do próprio kit, inclusive em worktrees irmãos, mantém o caminho atual. Uma invocação iniciada por uma cópia destacada válida não cria outra. Confirmar o caso manual das L8a, L9a e L9c e a reentrada do coordenador, sem depender apenas de uma variável de ambiente que o chamador possa forjar.
4. Executar `kit_stale_check` na origem aplicável antes da troca para preservar seu aviso de branch ou atraso sem duplicação. Resolver uma única vez o HEAD completo da origem. Proposta de armazenamento, a confirmar no aceite: `$HOME/.cache/sdd/kits/<identidade-do-clone>/<sha-completo>`, com identidade estável derivada do caminho físico de `git_common_dir_abs`, por exemplo `sha256sum` desse caminho. Separar clones e manter permissões privadas. O diretório escolhido deve satisfazer a gramática já usada por `read_extra_dir_ok`. Não criar configuração nova. Se o ambiente não permitir o caminho, falhar com motivo e orientação de correção.
5. Serializar somente a preparação concorrente daquela cópia. Reutilizar `flock` já empregado pelo kit em um arquivo privado por destino, conferir novamente após adquirir a trava e soltá-la antes do `exec`. Criar por `git -C "$SDD_HOME" worktree add --detach "$dir" "$sha"`. Verificar na criação e no reaproveitamento que o destino é o worktree esperado, do mesmo clone, com HEAD destacado no SHA completo, árvore e índice limpos, sem arquivos soltos, `bin/sdd` executável e regras válidas de leitura dos templates. Não executar destino redirecionado por symlink, incompleto ou de origem alheia. Não corrigir à força, apagar ou sobrescrever uma cópia inválida. Se o protótipo demonstrar uma forma menor de serialização com as mesmas garantias, documentar a comparação na evidência.
6. Emitir uma linha curta em inglês informando o SHA, o caminho da cópia e que alterações não commitadas da origem foram ignoradas. Fazer `exec` do `bin/sdd` dessa cópia com os argumentos originais. O `SDD_HOME` é resolvido pelo arquivo. Preservar o comportamento sem Git, com aviso e campos nulos, sem transformar erro de leitura de um clone conhecido em autorização para executar a origem. A falha de preparação Git impede a sessão e informa o caminho e a ação segura.
7. Antes de cada sessão Claude com `--agent`, incluindo retry interno e `sdd retry`, conferir o agente efetivamente selecionado. Quando `.claude/agents/<agente>.md` estiver ligado, comparar seu conteúdo com `$SDD_HOME/agents/<agente>.md` da versão escolhida. Link quebrado, leitura impossível ou diferença impedem a abertura e nomeiam o agente e a correção. Preservar os agentes regulares do projeto, os passos por skill, a leitura direta do Codex e o fluxo real do CLOSE. Não reescrever links e não ampliar permissões. Nos dez projetos observados, atualizar ou editar o agente ligado ainda para a próxima sessão que o usar. Outras mudanças no kit principal deixam de parar a corrida fixada.
8. Testar `run`, `retry` e `close` separadamente. Para CLOSE, cobrir o ramo sem Jira e a sessão com `acli`, `gh` e Claude simulados. Provar que uma atualização da origem no meio do run não muda a cópia, mas uma chamada posterior seleciona o novo SHA. Alterar a própria cópia durante a sessão deve continuar passando pela guarda existente e produzir a parada aplicável. Adaptar os antigos regimes de `kit-touched` para que a sabotagem atinja o kit realmente executado. Manter o controle de fast-forward documental da ADR 0031 no caminho onde ainda se aplica. Garantir que as fixtures não usem acidentalmente uma versão antiga da branch ao testar código não commitado.
9. No ledger privado, comparar `kit_sha` e `runner_sha` com `git -C "$dir" rev-parse --short HEAD`, e `kit_rev` com a abreviação do último `git -C "$dir" log -1 --first-parent --format=%H HEAD -- bin agents templates config`. Confirmar `kit_dirty=false` e `kit_rev_dirty=false` na cópia limpa, identidade do projeto preservada e série do juiz inalterada para dois SHAs com a mesma revisão de comportamento. Um commit que altere comportamento deve abrir a janela correspondente. Não migrar ledger nem mudar o leitor. Verificar aviso de origem atrasada uma única vez e que a regra `Read` permite os templates da cópia, sem conceder escrita nem leitura ampla da origem.
10. Emitir uma única aprovação `project runs pin one clean kit and guard linked agents` dependendo das asserções funcionais. Conferir o conteúdo proposto para a anatomia. Documentar localização, aproximadamente 20 MB por cópia, inspeção e remoção manual. Exemplo para o operador, apenas após confirmar que nenhuma corrida usa a cópia: `git -C <kit-principal> worktree list --porcelain`, `git -C <cópia> status --porcelain --untracked-files=all` e `git -C <kit-principal> worktree remove <cópia>`. Não usar `--force`, remoção recursiva ou coleta automática.

**Check:** célula I2 do checkpoint, resultado inteiro `0 1`. Observar o vermelho na base e repeti-lo no estado deixado por I1. O teste funcional deve acusar a interrupção pela origem ou o uso da origem editável antes de implementar a troca.

**Sensor durável:** `tests/check-autonomy.sh` com kits Git e projetos descartáveis, contadores, leitura dos artefatos e corrida simultânea controlada. As fixtures de coordenação, instalação, preflight, gates e Codex integram a suíte. O teste precisa distinguir alteração da origem, divergência do agente ligado e alteração da cópia ativa.

**Reversível por:** reverter a seleção automática de versão, a conferência de agente ligado específica da cópia, as fixtures e os textos correspondentes. Preservar I1. As cópias já existentes ficam para remoção manual quando desocupadas.

### Quando parar de consertar

Decisão do dono de 25/12/2026, repetida na L9c: caso que só acontece provocado à mão, e que não atinge nenhum projeto real, vira limite registrado, sem conserto e sem item no `TODO.md`. Continuam exigindo conserto a falha de segurança, a perda de dado e o gate que aprova o que não mediu. No terceiro conserto da mesma parte, parar e redesenhar.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Um commit documental esconder alteração externa, rename, trabalho solto ou vermelho anterior | média | Comparar desde a última execução verdadeira, exigir origem limpa e ancestral e executar a suíte diante de qualquer dúvida. O diff histórico restrito respondeu rc 0 e o controle misto respondeu rc 1. Os demais casos ficam abertos até a prova funcional. | I1 |
| A nota verde atribuir ao HEAD novo uma suíte que ocorreu no anterior | média | Conservar SHA e log de origem e manter a exigência de igualdade da nota destinada aos agentes. Medir o custo residual das sessões. | I1 |
| E2E com comando idêntico, app caído, publisher ou suíte final receberem um verde indevido | alta | Distinguir a finalidade do comando e manter independentes as provas exigidas pelo publisher e pelo worker. Bloquear a entrega se o controle negativo não alcançar a execução real. | I1 |
| Erro de forma em checkpoint ficar temporariamente sem detecção | média | Risco aceito pelo dono. Manter a próxima execução integral e o `review-ci` obrigatório no HEAD publicado. | I1 |
| A troca de processo repetir a seleção, consumir duas admissões ou perder a autorização delegada | média | Validar a identidade da cópia e a reentrada do filho no protótipo antes de editar a branch. Preservar o rc 75 da disputa real. | I2 |
| Duas corridas observarem uma cópia incompleta ou executar destino sujo, errado ou de outro clone | média | Serializar a preparação, revalidar o destino e impedir a sessão na falha. Prova concorrente pendente do protótipo descartável. | I2 |
| A origem continuar chegando ao Claude pelo link do agente ou as regras de leitura deixarem os templates inacessíveis | alta | Conferir o conteúdo do agente ligado antes de cada abertura e validar caminhos das regras da cópia. Interromper com orientação sem modificar o projeto. | I2 |
| A mudança ocultar alteração da cópia ativa, silenciar o aviso de atraso ou alterar a janela do juiz | média | Conservar a guarda nas quatro portas, emitir o aviso na origem e comparar os registros com commits e caminhos reais da fixture. | I2 |
| Testes passarem contra o commit anterior do kit ou uma barreira curta produzir falso vermelho | média | Criar o kit Git descartável a partir dos arquivos sob teste, provar a versão alcançada e esperar prontidão com prazo folgado e diagnóstico. | I2 |
| Cópias antigas consumirem disco | baixa | Informar caminho e tamanho, listar worktrees e remover manualmente apenas as cópias limpas e sem uso. | I2 |

## Verificação end-to-end

### Aceite do plano pelo relay

Com os três arquivos materializados, usar o kit registrado e a raiz desta branch. A máquina do planejador era somente leitura. A execução do protótipo ainda está pendente e deve preceder a alteração definitiva de I2. A aprovação depende da alocação da ADR, da leitura independente, da confirmação do dono e das provas abaixo.

```bash
m=docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada
kit=/home/joruge/.wt/sdd-runtime-l9b
nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check "$m/checkpoint.md"
nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md" --list
SDD_TEST_JOBS=1 nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md"
nice -n 10 bash "$kit/tests/check-checkpoint.sh" --risks "$m"
```

Exigir duas linhas válidas, duas vermelhas pelo motivo esperado e rc 0 em cada comando. No HEAD sem as novas asserções, o resultado esperado de cada célula como controle anterior é `0 0` se o sensor existente estiver verde. Registrar as saídas reais e reavaliar qualquer rc diferente de zero. O `--red` ainda não comprovou esses valores. Registrar a leitura independente e conferir a versão final das âncoras antes de apresentar para aprovação.

### Entrega dos dois incrementos

1. EXEC registra evidência de cada antes/depois nas notas da missão, com duração, execuções reais, reaproveitamentos, SHA e rc. Grava `20-handoff-exec.md` pelo fluxo normal. Atualiza o checkpoint por último, depois do commit de cada incremento, com o hash curto nu.
2. QA repete a jornada do kit com registros exclusivos da missão, conteúdo externo e suíte vermelha. Repete as jornadas de projeto com alteração da origem, agente ligado divergente, cópia adulterada e disputa de preparação. Confirmar três medições para uma na jornada elegível, zero reaproveitamentos externos e uma cópia íntegra compartilhada por duas corridas independentes. Separar a medição dos gates daquela dos comandos executados pelos agentes.
3. Rodar em sequência, sem segunda suíte simultânea, `nice -n 10 bash tests/run-all.sh` e `nice -n 10 bash tests/check-checkpoint.sh --green "$m/checkpoint.md"`. Exigir suíte verde, todos os Checks concluídos verdes e ausência de processo da fixture após o teste. REVIEW confirma os controles do publisher e do `review-ci` simulado e verifica que o resultado da L9c não foi promovido a outro commit.
4. DOCS registra as medidas em `KAIZEN_LOG.md`, atualiza o procedimento de operação e F11, leva a proposta da anatomia a `45-docs.md` e explicita no PR a exceção dos agentes ligados. A aprovação de texto que reabre QA segue o comportamento atual.
5. No ato autorizado de revisão do PR, o worker executa `nice -n 10 sdd-worker review-ci <pasta-da-missão> <pr>` no HEAD publicado, após as revisões. Confirmar `local/ci success` no mesmo SHA. Se o HEAD avançar, a prova final anterior não basta. A mutação completa espera o fechamento da campanha. O merge depende da autorização explícita do dono.
