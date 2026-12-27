---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
data: 2026-12-26
---

# Plano — Menos código e menos repetição

> A tabela executável fica em `checkpoint.md`. Este plano reúne a base observada, o desenho, as sondas, a sequência dos commits e as provas que a sessão seguinte precisa.

## Contexto verificado (não re-descobrir)

### Base local

- `pwd` → `/home/joruge/repos/sdd_agents-l9c`. `git branch --show-current` → `plan/l9c-provisorio`. `git rev-parse HEAD` → `f9fd4a050b0e4a238a6f4b895e5fa56293fd19bb`. `GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all` → saída vazia durante o planejamento.
- `grep -nE '^(DEFAULT_BRANCH|TEST_CMD|ADR_CHECK|JIRA_ENABLED|OUTPUT_LANG)=' .sdd/config.sh` → `3:DEFAULT_BRANCH="main"`, `6:TEST_CMD="tests/run-all.sh"`, `32:ADR_CHECK="block"`, `71:JIRA_ENABLED=false`, `77:OUTPUT_LANG="pt-BR"`. A base do kit é `main`. O trabalho desta missão permanece na branch informada pelo relay.
- `git --version` → `git version 2.43.0`. `bash --version | head -1` → `GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)`. `timeout --version | head -1` → `timeout (GNU coreutils) 9.4`. `python3 --version` → `Python 3.12.3`. `command -v shellcheck` → `/home/joruge/.local/bin/shellcheck`.
- `grep -n '^writes:' agents/sdd-{executor,qa,reviewer,docs}.md` → EXEC `writes: ""`, QA tem a missão, QA e E2E, REVIEW tem a missão, DOCS inclui `docs/**`, `KAIZEN_LOG.md`, `templates/**`, `agents/**` e `.claude/agents/**`. O harness canônico da campanha é Codex. O EXEC pode entregar fontes, testes e registros. Em `.claude/agents/` vale exclusivamente a instalação documentada.
- `git grep -n -e 'rc 0 em 446 s' -- docs/handoffs/20261224-l9a*/40-review-r9.md` → `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r9.md:7` registra suíte em 480 s e dez Checks em 446 s, e a linha 25 confirma `--green` com `--review`. `grep -cE '^\| [IFR][0-9]+ \|' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md` → `10`. A r10 confirma os dez Checks verdes, sem tempo próprio de Checks na linha do gate. Não usar seus 455 s de suíte como tempo de replay.
- `git grep -n -e 'Let the Checks' -e 'QA and REVIEW still repeat' -- docs/adr/0038*` → `docs/adr/0038-the-gate-suite-answers-review-and-checks.md:55` recusa o leitor do log agregado e a linha 80 registra que os sensores continuam sendo repetidos. `sed -n '238,245p' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/00-missao.md` → decisão 11, 11 consertos em 7 h, reversão por R8.

### Superfície que realmente muda

- `grep -nE '^(run|beside|steps_done|steps_beside|step_timeout)\(\)' tests/run-all.sh` → `tests/run-all.sh:110` `run`, `tests/run-all.sh:183` `beside`, `tests/run-all.sh:196` `steps_done`, `216` `steps_beside`, `266` `step_timeout`. `grep -nF 'cat "$at.log"' tests/run-all.sh` → `201`. O passo paralelo já tem arquivos `.log` e `.rc` próprios e diretório `.state`. O despacho atual escolhe o caminho paralelo ou serial depois de `pool_init`.
- `grep -nE '^(red_same_repo|red_asks|red_wave|red_beside)\(\)' tests/check-checkpoint.sh` → `2236`, `tests/check-checkpoint.sh:2257`, `2268`, `tests/check-checkpoint.sh:2294`, respectivamente. `sed -n '2312,2338p' tests/check-checkpoint.sh` → `if [ "$mode" != green ]; then continue; fi`, coleta por `red_asks`, recuo em árvore suja e construção de `jobs`. `sed -n '2442,2446p' tests/check-checkpoint.sh` → `SDD_TEST_JOBS=1` desvia de `red_beside`.
- `grep -cF 'pool_kept' tests/{pool,run-all,check-checkpoint}.sh` → `0`, `0`, `0`. `grep -nE '^pool_init\(|^pool_child\(|export SDD_TEST_JOBS=1' tests/pool.sh` → `tests/pool.sh:22` `pool_init`, `89` `pool_child`, `91` `export SDD_TEST_JOBS=1`. O filho recebe um slot. Fixtures internas paralelas precisam declarar seus próprios slots.
- `grep -nE '^(timeout_world|timeout_run|pool_run|timeout_mutant_run)\(\)' tests/check-health.sh` → `tests/check-health.sh:1890`, `1896`, `tests/check-health.sh:2053`, `tests/check-health.sh:2528`. `grep -nE '^FAILFAST=|^EARLY_124_FILE=|^POOL=' tests/check-health.sh` → `1720`, `1887`, `2015`. Já existem stubs que registram chamadas, um prazo reduzido a 1 s, um sensor que sai cedo com 124 e comparação serial/paralela.
- `grep -nF 'if [ "$limit" != 0 ]' tests/run-all.sh` → `tests/run-all.sh:152`, teste de 124 ou 137. `sed -n '152,155p' tests/run-all.sh` → compara `SECONDS - started` a `limit`, imprime `timed out after` e incrementa `fails`. `timeout --help | grep -E '124|137|foreground'` → `--foreground`, `124` por prazo, `137` por KILL.
- Controle isolado do código atual, sem arquivos de fixture. `bash -c 'set -uo pipefail; unset SDD_MUTANT; source <(sed -n "/^run() {/,/^}/p" tests/run-all.sh); LIST_ONLY=0; PASS=all; fails=0; step_timeout(){ echo 1; }; run sample bash -c "echo attempt; exec sleep 2"; echo "fails=$fails"'` → uma linha `attempt`, `sample timed out after 1 s`, `fails=1`. `nice -n 10 bash -c 'source <(sed -n "/^run() {/,/^}/p" tests/run-all.sh); LIST_ONLY=0; PASS=all; fails=0; step_timeout(){ echo 1; }; SDD_MUTANT=1; run sample bash -c "echo attempt; exec sleep 2"'; echo "rc=$?"` → uma linha `attempt`, `inconclusive (rc 124)`, `rc=124`.
- `git grep -n 'Os Checks repetem os sensores\|A regra de entrada do' -- TODO.md` → `TODO.md:75` e `TODO.md:132`, dois títulos ainda abertos. `sed -n '75,80p;132,138p' TODO.md` → sete pontos de admissão e a âncora `red_beside` do reúso. `grep -nE 'tests/(check-health|check-checkpoint|run-all|pool)\.sh|agents/sdd-|commands/sdd-plan' TODO.md` também encontra referências a `--findings-baseline`, `DECLARED LIMITS of the pass mark`, `left outside the clean captures`, `green AND re-walk`, `reading **only**`, `may_be_absent` e ao executor. Preservar os símbolos e reancorar os que se deslocarem.
- `git grep -n -e 'goes to .* (principle 5)' -e 'Record it in the repo' -e 'Findings outside the mission' -e 'Real finding outside scope' -e 'record the split proposal' -e 'consumer$' -e 'Findings in .* go in their own commit' -- agents/sdd-{executor,qa,reviewer,docs,planner,kaizen}.md commands/sdd-plan.md` → `agents/sdd-planner.md:144`, `agents/sdd-executor.md:176`, `agents/sdd-qa.md:271`, `agents/sdd-reviewer.md:180`, `agents/sdd-docs.md:39`, `agents/sdd-kaizen.md:221`, `commands/sdd-plan.md:489`. São os pontos de partida para conferir as instruções correlatas de cada arquivo.
- `git grep -n -e 'general: the simplest. YAGNI.' -e 'Seen once and worked around' -e 'test_resolved_todo_after_cleanup' -- agents/sdd-executor.md templates/todo.md tests/test_planner_contract.py` → `agents/sdd-executor.md:115`, `templates/todo.md:37`, `tests/test_planner_contract.py:142`. O teste existente extrai a receita executável do planner. `grep -n '^executor_agent_probes()' tests/check-hat.sh` → `tests/check-hat.sh:257`. `grep -nE 'run .*check-(health|hat)\.sh' tests/run-all.sh` → passos nas linhas 460 e 472.
- `grep -cF 'surface: green suite reuse passes one hit and four fallbacks' tests/check-health.sh`, `grep -cF 'hat: four roles apply KISS and seven entry points filter findings' tests/check-hat.sh` e `grep -cF 'surface: only a real timeout retries once outside mutants and skips reuse' tests/check-health.sh` → `0`, `0`, `0`. Esta é a ausência inicial das asserções. O vermelho comportamental vem antes da implementação de cada fatia.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r9.md:7
sdd:plan-anchor docs/adr/0038-the-gate-suite-answers-review-and-checks.md:55
sdd:plan-anchor tests/run-all.sh:110
sdd:plan-anchor tests/run-all.sh:152
sdd:plan-anchor tests/run-all.sh:183
sdd:plan-anchor tests/run-all.sh:196
sdd:plan-anchor tests/check-checkpoint.sh:2257
sdd:plan-anchor tests/check-checkpoint.sh:2294
sdd:plan-anchor tests/pool.sh:22
sdd:plan-anchor tests/check-health.sh:1890
sdd:plan-anchor tests/check-health.sh:2053
sdd:plan-anchor tests/check-health.sh:2528
sdd:plan-anchor TODO.md:75
sdd:plan-anchor TODO.md:132
sdd:plan-anchor agents/sdd-planner.md:144
sdd:plan-anchor agents/sdd-executor.md:115
sdd:plan-anchor agents/sdd-executor.md:176
sdd:plan-anchor agents/sdd-qa.md:271
sdd:plan-anchor agents/sdd-reviewer.md:180
sdd:plan-anchor agents/sdd-docs.md:39
sdd:plan-anchor agents/sdd-kaizen.md:221
sdd:plan-anchor commands/sdd-plan.md:489
sdd:plan-anchor templates/todo.md:37
sdd:plan-anchor tests/test_planner_contract.py:142
sdd:plan-anchor tests/check-hat.sh:257
<!-- /sdd:plan-anchors-v1 -->

### Evidência externa ao checkout

- Fila canônica em `/home/joruge/repos/sdd_agents`, HEAD observado `7f39963e486128dfed10ffd94f204516bcc83dfc`. Defina `q=docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `git -C /home/joruge/repos/sdd_agents ls-files --modified -- "$q"` → o próprio caminho. `git -C /home/joruge/repos/sdd_agents show 7f39963e486128dfed10ffd94f204516bcc83dfc:"$q" | grep -c '^#### L9c'` → `0`. A fonte autorizada é o arquivo de trabalho indicado pelo dono, com modificações locais. `sha256sum "/home/joruge/repos/sdd_agents/$q"` → `157541924d349fc667435bceea3b78b8ca7080739c1d8a8ee768b436c2b7cfbd`. `sed -n '439,452p' "/home/joruge/repos/sdd_agents/$q"` → os três itens de L9c, antes de L9b. `sed -n '1,34p' "/home/joruge/repos/sdd_agents/$q"` → Codex, Ponytail e catálogo completo adiado. Não restaurar nem editar essa fila.
- Protótipo descartável do worker. `p=/home/joruge/repos/sdd_agents/.git/sdd-worker-headless/20261117-zerar-as-issues/i3-novo-prototipo.patch`. `wc -l "$p"` → `110`. `sha256sum "$p"` → `212679a52639bed9f4c93a76fd88cec380fa500978eab7f147a4711319dd01cb`. `git apply --check "$p"; echo $?` → `0` na base local `f9fd4a050b0e4a238a6f4b895e5fa56293fd19bb`. Arquivo avulso, sem commit próprio. A primeira linha cita `61bb3dd2`. A compatibilidade com a base atual foi medida pelo comando. O protótipo altera somente `tests/check-checkpoint.sh`, `tests/pool.sh` e `tests/run-all.sh`.
- Kit registrado em `/home/joruge/.wt/sdd-runtime-l9c`. `git -C /home/joruge/.wt/sdd-runtime-l9c rev-parse HEAD` → `f9fd4a050b0e4a238a6f4b895e5fa56293fd19bb`. `git -C /home/joruge/.wt/sdd-runtime-l9c rev-parse --git-common-dir` e `git rev-parse --git-common-dir` → `/home/joruge/repos/sdd_agents/.git` nos dois. Durante PLAN, as três linhas do checkpoint enviadas por stdin a `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --check /dev/stdin` → `ok    stdin: 3 row(s), 3 under the anchor rule, none blind`, rc 0. Esta medida não cobre arquivos materializados, `--red` ou `--risks`.

## Arquitetura da mudança

### Decisão proposta para a ADR

O reúso introduz uma decisão de confiança entre duas execuções independentes. A ADR 0038 documentou os motivos para retirar o leitor do log e registrou a repetição dos sensores como consequência. Propor uma ADR curta que atualize essa consequência e preserve a rejeição do leitor agregado, a validade da nota verde e a obrigação de cada gate executar sua suíte. A ADR 0029 continua regendo a evidência delta.

**Contexto.** A r9 da L9a gastou 446 s na segunda medição. A solução revertida precisou de onze consertos. O protótipo aproveita a saída individual que o passo paralelo já separa e o reconhecimento de comandos que `red_asks` já faz.

**Decisão.** Somente no kit, aceitar no replay verde a saída individual de um sensor sem argumentos, com streams mesclados como na suíte, pertencente à última suíte completa verde do mesmo checkout limpo e mesmo HEAD. Guardar em diretório temporário privado por usuário e checkout, invalidar a prova anterior antes de iniciar outra suíte normal e publicar `head` por último. Sem saída íntegra, comprovação de limpeza ou identidade, executar o sensor. Excluir o passo que precisou de repetição mesmo quando a segunda tentativa passou. Continuar avaliando a expressão da célula e seu resultado completo. A saída temporária é descartável e nunca determina fase.

**Alternativas e limites.** Recortar log agregado ou ampliar a interpretação de shell repete a superfície de falhas da L9a. Reexecutar tudo mantém o custo. Guardar resultados entre commits, criar serviço ou banco e mudar o protocolo da REVIEW excedem o lote. A limpeza é a que o Git consegue informar, com os limites de arquivos ignorados já registrados na ADR 0038. O ganho depende de saídas elegíveis, do caminho paralelo e da disponibilidade do diretório privado. A operação desta campanha usa uma suíte por vez.

Alocada e escrita em `docs/adr/0039-reuse-green-suite-sensor-output.md`, em `proposed` até o aceite.

### Referências e distância

- [GNU Coreutils, timeout](https://www.gnu.org/software/coreutils/manual/html_node/timeout-invocation.html), consulta local em 2026-12-26, versão 9.4. A ajuda confirma os códigos 124 e 137. O kit já verifica também o relógio. Falta repetir uma vez só o passo que realmente excedeu o prazo.
- [Git, status](https://git-scm.com/docs/git-status), consulta local em 2026-12-26, versão 2.43.0. `git status -h` confirma `--porcelain`, `--untracked-files` e `--ignore-submodules`. O protótipo verifica a limpeza nas pontas. Uma falha da consulta precisa impedir o reúso tanto na publicação quanto na leitura.
- [CompozyOS, gate.sh](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate.sh#L218-L276) e [gate_runtime.sh](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate_runtime.sh#L61-L102), estudo do kit de 2026-12-24 em `docs/superpowers/specs/2026-12-24-a-direcao-do-compozyos.md`. **Adaptar** a ideia já aprovada de aproveitar trabalho comprovado. O lote usa a identidade do checkout e commit e a saída já separada. O estudo foi consultado em 2026-12-26. O relay conferiu em 2026-12-26 a revisão atual, `d6178d32852577870f0466a80117895e4b83b326`: `gate_runtime.sh` tem o mesmo blob (`92e4dcca`), e `gate.sh` mudou só na lista de arquivos (saiu `knip.json`). A ideia usada segue igual. Nenhum código externo será incorporado.
- [Precedente do kit, ADR 0038](../../adr/0038-the-gate-suite-answers-review-and-checks.md), 2026-12-24, e [revisão 9 da L9a](../20261224-l9a-menos-voltas-e-menos-espera/40-review-r9.md), 2026-12-25. A nota verde já evita uma segunda suíte pelo revisor. O compartilhamento em `red_beside` já evita duplicação dentro de uma leva. Falta a passagem segura da saída individual entre essas duas chamadas. O descarte seletivo após retry mantém essa passagem pequena.

### Operação comum aos três incrementos

Trabalhar na raiz com Bash, sem instalação de dependências. Para os comandos abaixo, `m=docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao` e `kit=/home/joruge/.wt/sdd-runtime-l9c`. O sensor sob desenvolvimento é o deste checkout. No aceite do plano usar o do kit registrado. Deixar `TMPDIR`, `TEMP` e `TMP` fora de worktrees. Antes de qualquer edição, conferir que os arquivos e evidências não contêm credenciais. Não registrar valores de ambiente sensíveis.

Uma suíte real por vez, sempre `nice -n 10 bash tests/run-all.sh`. Não iniciar outra enquanto houver suíte ou replay pesado desta operação em curso. Manter o pool interno normal, sem forçar paralelismo quando faltarem recursos. A execução serial é um controle e uma condição de recuo. Para medições usar `/usr/bin/time -f '%e s'` se disponível ou `SECONDS` no Bash, anotando rc separadamente. Recolher a saída, o processo e o rc no mesmo turno. Não deixar filhos vivos. Usar os testes funcionais do incremento antes da suíte de integração. Não rodar `sdd health`, `--full`, `--with-mutation` ou o catálogo completo. Não há gate novo no escopo. Se uma alteração exigir mutante novo, provar apenas `nice -n 10 bash tests/check-mutation.sh --only <slug> <sensor.sh>` antes do commit.

O EXEC registra antes, depois, duração, comandos, SHA, controles sabotados e resultado real nas notas da missão e no handoff final. Confirmar com `git diff --check` e `bash tests/check-todo.sh --anchors TODO.md` após mudanças que movam símbolos. Repetir a leitura dos itens abertos na árvore deixada pela fatia anterior. Reancorar no próprio commit quando editar o símbolo designado ou deslocá-lo mais de dez linhas. Preservar títulos e `RECURRED`. A presença de `RESOLVED by` mantém o item e sua âncora até a limpeza autorizada. Não baixar `tests/health-baseline.txt` ao marcar resolução.

### Fechamento dos dois itens do TODO.md

I1 e I2 resolvem um item aberto cada: **Os Checks repetem os sensores que a suíte do gate acabou de rodar no mesmo commit** e **A regra de entrada do `TODO.md` ficou pela metade nos chapéus**. Depois do commit do conserto, um segundo commit põe `RESOLVED by <SHA-do-conserto>` no corpo do item, como a L9a fez. A limpeza pós-merge apaga o item pelo ciclo normal. O Check mede o comportamento, e não o texto do `TODO.md`: sem script de recibo e sem arquivo de registro nesta missão (corte do worker na revisão de tamanho, sob a regra KISS do dono).

## Incrementos

A tabela executável vive em `checkpoint.md`. A revisão conjunta com [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), original instalado em `/home/joruge/.codex/skills/ponytail/SKILL.md`, manteve três fatias. A prova do protótipo fica com o reúso, a admissão dos sete pontos fica com os quatro chapéus e a exclusão do passo repetido fica com o retry. Foram descartados um incremento de infraestrutura, um parser adicional, uma nova tabela de prazos e uma rodada de mutação completa. Não há medida que justifique quebrar uma das três entregas ou transferi-la ao operador.

### I1 — Reusar a saída elegível da suíte verde

**O quê:** partir do protótipo fornecido e demonstrar o ganho com o mesmo veredito. A saída que o sensor imprimiu alimenta a expressão original do Check. O Check continua sendo avaliado.

**Onde:** EXEC em `tests/run-all.sh`, `tests/pool.sh`, `tests/check-checkpoint.sh`, `tests/check-health.sh` e `TODO.md`. DOCS em `docs/pipeline.md`, seção do replay verde, e `KAIZEN_LOG.md`. Os arquivos de execução da missão seguem o contrato normal do executor.

**Como (TDD):**

1. Começar em `tests/check-health.sh`, no bloco `POOL` que copia `FAILFAST` e usa `pool_run`. Fora de mutante, criar um checkout Git temporário a partir da fixture, mantendo os logs de contagem e os slots fora da árvore medida. Usar o `run-all.sh` real da cópia, os stubs de sensores já existentes e o `check-checkpoint.sh` real com seus arquivos de apoio no mesmo repositório da fixture. Se necessário, usar um worktree ligado para o leitor real, pois `red_same_repo` confere o diretório Git comum. Não substituir o próprio leitor pelo stub que ele deve medir. Não disparar uma suíte real dentro da sonda.
2. Criar e commitar na fixture um checkpoint válido com pelo menos duas linhas `done` e células que começam pela forma `o=$(bash tests/check-<nome>.sh 2>&1); …`. Usar saída determinística de stdout e stderr, com um marcador aprovado ancorado e uma testemunha de invocações fora do checkout. Usar slots exclusivos e `SDD_TEST_JOBS=3` na fixture. Executar a suíte de stubs e o `--green` reais. No HEAD anterior, o controle positivo tem uma chamada adicional do sensor. Exigir zero chamadas adicionais e o mesmo veredito. Esta é a falha comportamental inicial.
3. Construir quatro controles independentes, restaurando o mundo verde antes de cada sabotagem. **Commit diferente** faz um commit novo sem mudar o sensor. **Árvore suja** introduz uma mudança real visível ao Git sem mudar HEAD. **Suíte vermelha** começa com uma prova verde válida, depois faz outro passo falhar no mesmo HEAD limpo. **Saída ausente** remove só a saída individual de um sensor após a suíte verde, preservando o marcador e a saída vizinha. Conferir que cada sabotagem ocorreu e que o contador sobe exatamente uma vez no replay do sensor afetado. Fazer o sensor chamado de novo emitir uma testemunha diferente ou falhar de propósito para provar que o resultado efetivo chega à célula. O controle vermelho precisa invalidar também uma prova verde antiga. Conferir que o log do sensor vizinho não responde pelo ausente.
4. Ler `p=/home/joruge/repos/sdd_agents/.git/sdd-worker-headless/20261117-zerar-as-issues/i3-novo-prototipo.patch`, conferir o SHA-256 acima e executar `git apply --check "$p"`. Se a base continuar compatível, aplicar com `git apply "$p"` depois do vermelho. Se as linhas tiverem mudado, transportar apenas os mesmos hunks para as três funções de destino, sem recuperar commits da L9a.
5. Preservar a forma pequena. `pool_kept` resolve o diretório privado temporário por usuário e raiz do checkout. `beside` identifica exclusivamente a chamada direta de sensor sem argumentos. `steps_done` separa a saída do arquivo individual do passo, sem interpretar o log da suíte inteira. Só publicar `head` após todos os passos verdes e HEAD limpo igual no início e fim. Invalidar a prova anterior inclusive quando a nova suíte normal for serial ou acabar vermelha. Não publicar em `--list` ou mutante. Se a gravação da saída falhar, não deixar arquivo parcial elegível. Falha de Git, caminho inválido, falta de acesso, ausência do marcador ou da saída não devem produzir falso verde.
6. Em `red_beside`, conservar `red_asks`, a gramática e as duas ondas existentes. Somente o job já reconhecido de `--green` na forma mesclada e com saída elegível pode ler o resultado guardado. Manter o anúncio `answered by the green suite of this commit` e a execução normal nas demais formas. Confirmar acesso ao arquivo antes da leitura e manter o recuo quando não for possível aproveitar a prova. Não modificar `red_wave`, a lógica delta ou os contratos de `--red`. O caminho serial explícito mantém o comportamento documentado. Não refatorar função compartilhada.
7. Rodar `nice -n 10 bash tests/check-health.sh`, `nice -n 10 bash tests/check-checkpoint.sh` e conferir os controles um de cada vez. A marca `surface: green suite reuse passes one hit and four fallbacks` só pode sair pelo `pass` depois das cinco verificações. Anotar o vetor de chamadas adicionais do controle e das quatro sabotagens, esperado `0 1 1 1 1` após a mudança. Antes do patch deve falhar pelo controle elegível. Provar também que uma célula com expectativa intencionalmente errada continua vermelha mesmo com resposta guardada.
8. Medir a leva real conforme a verificação final, em checkout limpo. Marcar o item de I1 como resolvido. Se os Checks divergirem ou o ganho não aparecer, parar e apresentar as observações.

**Check:** célula I1 do checkpoint. A marca ainda não existe na base. O Check usa o rc do `check-health.sh` e uma ocorrência exata da aprovação. Esperado `0 1`.

**Sensor durável:** `tests/check-health.sh` exercita produtor e leitor reais sobre sensores baratos e contados. O `TEST_CMD` já o executa.

**Reversível por:** reverter os hunks de publicação e leitura, as respectivas sondas e a resolução registrada. Se I3 já existir, retirar somente sua dependência da elegibilidade, preservando a repetição. Sem consumidor, o diretório temporário pode ser descartado pelo mecanismo normal do sistema.

### I2 — Simplificar os quatro chapéus e alinhar os sete pontos de entrada

**O quê:** colocar as escolhas de KISS e YAGNI onde os quatro papéis tomam decisões e fechar a regra de admissão em todas as sete fontes identificadas. Reaproveitar as instruções vigentes sobre reincidência, limites e encaminhamento.

**Onde:** EXEC em `agents/sdd-planner.md`, `agents/sdd-executor.md`, `agents/sdd-qa.md`, `agents/sdd-reviewer.md`, `agents/sdd-docs.md`, `agents/sdd-kaizen.md`, `commands/sdd-plan.md`, `tests/check-hat.sh` e `TODO.md`. Usar `templates/todo.md` e `templates/todo.pt-BR.md` como fonte da regra comum, ajustando somente o parágrafo de admissão nos dois idiomas se necessário para uma referência única e coerente. Espelhos de `agents/` exclusivamente pela instalação do kit. DOCS alinha o princípio 5 em `CLAUDE.md` e registra a medição no `KAIZEN_LOG.md`.

**Como (TDD):**

1. Ler conjuntamente os sete pontos do contexto e suas instruções finais. Em `tests/check-hat.sh`, junto das sondas de prosa dos agentes, acrescentar um controle que leia o corpo pertinente de cada fonte. Medir por arquivo os quatro papéis com as decisões completas e os sete pontos com a admissão completa ou referência inequívoca à regra comum. Registrar a contagem inicial antes da edição. O texto atual do executor já contém YAGNI. Uma busca isolada pela sigla não pode satisfazer a sonda.
2. Na fonte de cada um dos quatro papéis, substituir ou completar o trecho existente com poucas linhas em inglês. Procurar no kit uma solução ou sonda que já sirva. Um risco ainda não demonstrado pede primeiro um protótipo descartável. Escolher a menor mudança que resolve, sem mexer em função compartilhada para generalizar. Ao chegar ao terceiro conserto da mesma parte, interromper os remendos e redesenhar com a evidência dos dois anteriores. O planner delimita, o executor prova, QA e REVIEW conferem e devolvem o redesenho pelo caminho que já possuem. Preservar o aviso de recorrência da L9a e o dever de cada papel. Nada de inserir o mesmo parágrafo longo quatro vezes.
3. Usar uma regra curta de admissão. Ignorar achado sem impacto em projeto real, exceto falha de segurança, perda de dado ou gate que aprova o que não mediu. Esses três casos entram desde a primeira ocorrência. Para os demais achados admissíveis, manter a regra existente do incômodo isolado, contornado, sem parada nem veredito errado. Procurar a primeira ocorrência nas notas da campanha ou no handoff da missão quando não houver campanha. Na volta, registrar com `RECURRED` desde a entrada ou acrescentar a reincidência ao equivalente aberto. Preservar os casos já previstos de passo escrito que fará outro projeto pagar novamente, as decisões que só o humano reabre e as rotas de achado `kit:`. Não inventar uma exceção adicional para um caso sem projeto real.
4. Corrigir instruções absolutas conflitantes, inclusive o resumo final do executor. Em DOCS, kaizen e `commands/sdd-plan.md`, limitar a edição à aplicação da admissão. Uma referência curta à fonte comum deve dizer quando consultá-la e onde buscar a primeira ocorrência. Confirmar as instruções de quem não está no checkout do kit usando a localização de templates já adotada pelo papel. Não alterar gates, formulários ou o ciclo de vida do TODO.
5. Sabotar em cópias um papel sem a orientação para o terceiro conserto e um ponto sem a admissão, depois retirar uma exceção da regra comum. Cada caso deve derrubar a asserção correspondente. Conferir um achado sem consumidor ignorado, os três casos excepcionais, o incidente contornado e sua recorrência. Contar cobertura por papel distinto, sem somar citações repetidas. A marca `hat: four roles apply KISS and seven entry points filter findings` requer 4/4 e 7/7 e os controles corretos.
6. Rodar `./bin/sdd install` para inspecionar o delta e `./bin/sdd install --force` no worktree para sincronizar os espelhos pela fonte autorizada. Conferir somente as diferenças esperadas. Não editar nem copiar manualmente em `.claude/`. Rodar `nice -n 10 bash tests/check-hat.sh`, `nice -n 10 bash tests/check-templates.sh` se o parágrafo comum mudou e `nice -n 10 bash tests/check-lang.sh`. Reancorar `TODO_FILE` no executor e os símbolos do planner/QA se movidos. Marcar o item de I2 como resolvido. Registrar cobertura antes e depois e `git diff --stat` das sete fontes.

**Check:** célula I2 do checkpoint, com o rc do sensor e uma aprovação funcional exata. Esperado `0 1`.

**Sensor durável:** `tests/check-hat.sh` já está na suíte e mede a presença das decisões no local onde cada papel as lê. A leitura de QA valida sentido, exemplos e ausência de instruções contraditórias. A sonda de texto sozinha não prova comportamento futuro de um agente.

**Reversível por:** reverter os commits de I2, incluindo o marcador e a evidência correspondente, e sincronizar novamente os espelhos pela instalação. Preservar a resolução de I1.

### I3 — Repetir uma vez só o passo que excedeu o prazo

**O quê:** conceder uma segunda tentativa ao passo em estouro real fora do mutante. A segunda tentativa decide o resultado do passo. A primeira permanece visível. O passo repetido perde a elegibilidade de I1 nessa suíte.

**Onde:** EXEC em `tests/run-all.sh` e `tests/check-health.sh`, com eventual reancoragem de referências que essas edições deslocarem em `TODO.md`. DOCS em `docs/failure-modes.md`, seção `A suite step timed out after N s`, `docs/pipeline.md` na explicação de reúso e `KAIZEN_LOG.md`.

**Como (TDD):**

1. Partir da árvore após I1 e I2. Estender `timeout_world`, `timeout_run`, os stubs `FAILFAST`, `pool_run` e o controle `timeout_mutant_run` apenas onde necessário. Fazer um stub exceder 1 s só na primeira chamada usando a contagem externa. Exigir duas chamadas e rc 0 se a segunda passar. O código atual dá uma chamada e rc 1 da suíte. No mundo de estouro persistente, manter o controle de prazo e exigir exatamente duas chamadas. Registrar também as chamadas de um passo vizinho.
2. No `run()` de `tests/run-all.sh`, preservar o despacho, a lista e o censo de prazos. Repetir localmente a invocação temporizada no máximo uma vez, com os mesmos argumentos, prazo e slot. Reiniciar `started` e `rc` para cada tentativa. Manter o predicado existente de prazo positivo, código 124 ou 137 e tempo transcorrido suficiente. Não duplicar a função, sua tabela ou a invocação especial do testemunho de mutação. Não alterar `timeout --foreground --kill-after=10` nem o controle de Ctrl-C.
3. Só fora de `SDD_MUTANT`, no primeiro estouro real, escrever uma linha legível em inglês com nome do passo, prazo e repetição `2/2`. Não somar uma falha definitiva pela primeira tentativa. Na segunda, sucesso deixa o passo verde, nova expiração ou falha comum deixa uma única falha final. Nenhuma terceira tentativa. O passo sem prazo próprio, o prazo ausente, o vermelho comum e o 124 precoce continuam suas rotas. Em mutante manter a primeira expiração como rc 124 inconclusivo e a parada já implementada.
4. Marcar na área temporária individual de I1 que o passo repetiu, ou retirar apenas sua identificação de saída elegível, no momento da repetição. `steps_done` não deve publicar a mistura das duas tentativas para esse sensor. A saída humana mantém as duas. O `head` de uma suíte recuperada pode validar os outros sensores. Não apagar as provas vizinhas nem criar um segundo formato de captura.
5. No controle integrado, fazer o primeiro turno imprimir uma testemunha enganosa antes de expirar e o segundo passar. Após a suíte verde, chamar `--green` com o sensor repetido e outro intacto. Exigir uma nova chamada do repetido, nenhuma do vizinho e nenhuma aprovação causada pela testemunha parcial. Repetir com o mesmo passo vermelho sem expiração e provar que a suíte vermelha não deixa prova utilizável.
6. Medir a matriz abaixo pelos contadores de chamadas, mensagem e código real. Conservar as sondas de equivalência da saída serial/paralela e de interrupção. A marca `surface: only a real timeout retries once outside mutants and skips reuse` só é aprovada se a matriz e a exclusão seletiva funcionarem. Rodar `nice -n 10 bash tests/check-health.sh` e conferir a célula I3. Não disparar um catálogo real para testar o ambiente de mutante.

| Mundo isolado | Chamadas do passo | Avisos de repetição | Resultado |
|---|---|---|---|
| Verde inicial | 1 | 0 | rc 0 |
| Prazo e depois verde | 2 | 1 | rc 0, sensor repetido fora do reúso |
| Dois estouros | 2 | 1 | rc 1, falha nomeada uma vez no veredito |
| Prazo e depois vermelho comum | 2 | 1 | rc 1 |
| Vermelho comum ou 124 antes do prazo | 1 | 0 | rc 1 |
| Mutante com estouro real | 1 | 0 | rc 124 inconclusivo |
| Mutante com 124 precoce | 1 | 0 | rc 1 pela falha comum |

**Check:** célula I3 do checkpoint. Esperado `0 1`. Antes, nenhuma ocorrência da aprovação e uma tentativa na reprodução do prazo. Depois, registrar a matriz e os segundos observados na fixture de recuperação.

**Sensor durável:** `tests/check-health.sh`, usando os mesmos instrumentos de prazo, pool e mutante da suíte. A sonda de I1 continua obrigatória depois deste incremento.

**Reversível por:** reverter apenas a repetição local, a exclusão do passo repetido e seus controles e textos. A publicação de I1 permanece funcional para uma execução por passo.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Prova antiga, incompleta ou de outro checkout aprovar uma célula | média | Manter o job original em toda dúvida, invalidar a publicação anterior e publicar a identidade por último. O patch aplicou com rc 0, mas a validade comportamental permanece aberta até a prova diferencial. | I1 |
| A economia não aparecer no uso real ou mudar o veredito | média | Parear as levas no mesmo SHA e interromper a adoção se os resultados divergirem ou não houver ganho. A r9 registrou 446 s para a leva anterior. | I1 |
| Orientações conflitantes continuarem criando achados | média | Conferir os sete pontos, manter uma regra comum. A revisão semântica dos textos permanece obrigatória. | I2 |
| Uma falha legítima ganhar nova tentativa ou um mutante lento parecer pego | média | Manter o predicado de prazo e o caminho do mutante. A chamada isolada com prazo de 1 s deu uma tentativa e rc 124 no mutante. Comparar o mesmo caso após a mudança. | I3 |
| A primeira tentativa deixar saída parcial que o Check aceite | média | Descartar somente a elegibilidade do passo repetido. Preservar os dois registros para leitura humana e a elegibilidade do vizinho. A prova de integração ainda está pendente. | I3 |

## Verificação end-to-end

### Aceite do plano pelo relay

Na raiz, usar `m=docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao` e `kit=/home/joruge/.wt/sdd-runtime-l9c`. Depois da materialização, inspecionar as células e executar em sequência `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check "$m/checkpoint.md"`, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md"` e `bash "$kit/tests/check-checkpoint.sh" --risks "$m"`. Esperar rc 0 nos três, três linhas pendentes vermelhas e todos os vínculos válidos. Copiar as três linhas reais `is red at HEAD` e os códigos para a evidência de PLAN. Um erro ambiental sozinho não vale como vermelho comportamental. Não atribuir ao planejamento em leitura uma execução que depende desse diretório.

A referência externa está conferida e a ADR 0039, alocada. Validar as âncoras locais e fazer a leitura independente dos três arquivos finais. Se houver lacuna, corrigir e repetir a leitura. Manter a aprovação vazia para o fluxo regular. O executor começa pela sonda de I1 em `tests/check-health.sh` e tem o patch, os critérios de validade e a célula completa neste pacote.

### Prova da melhoria e da integração

1. Usar a árvore limpa do commit de medição. Registrar `git rev-parse HEAD`, `GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all`, carga, vagas efetivas e disponibilidade de disco. Aguardar a vez da única suíte. Não escrever logs no checkout durante o par de medições.
2. Após I1, para comparar as levas, usar `cp_l9a=docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`. Inspecionar previamente suas dez células. Com um commit limpo ainda sem saída publicada para esse SHA, medir `SECONDS=0; nice -n 10 bash tests/check-checkpoint.sh --green "$cp_l9a"; rc=$?; echo "rc=$rc seconds=$SECONDS"`. Registrar a leva fria. Se já houver prova elegível, usar um checkout temporário limpo e isolado do mesmo SHA para o par inteiro. Não apagar diretórios de terceiros.
3. No mesmo checkout e SHA, executar `SECONDS=0; nice -n 10 bash tests/run-all.sh; rc=$?; echo "rc=$rc seconds=$SECONDS"`. Exigir `suite green` e rc 0. Sem mudar a árvore, repetir exatamente o comando da leva fria. Guardar as duas saídas fora do checkout. Comparar por ID, valor esperado, observado e rc. Contar os sensores nomeados por `answered by the green suite of this commit`. Aceitar somente com os mesmos dez resultados, pelo menos um sensor evitado e menos segundos na leva quente. Registrar a referência de 446 s separadamente da comparação pareada. Uma máquina em recuo serial não demonstra o ganho do caminho paralelo. Não forçar vagas contra a proteção de recursos.
4. Ao fim de I3 conferir que a suíte no SHA integrado passa e que as sondas de I1 e I3 continuam verdes juntas. A sequência normal de gates pode fornecer a suíte completa quando for exatamente o mesmo SHA limpo. Não lançar uma suíte concorrente ou repetir uma já medida sem necessidade.
5. Com as três linhas `done`, rodar `nice -n 10 bash tests/check-checkpoint.sh --green "$m/checkpoint.md"` → três Checks verdes, com valor `0 1` em cada um. Conferir `bash tests/check-todo.sh --check TODO.md`, `bash tests/check-todo.sh --anchors TODO.md` e `bash tests/check-todo.sh --resolved TODO.md`. Os dois títulos desta missão devem apontar para os respectivos commits de conserto. Não fixar a contagem global de outros itens resolvidos.
6. A QA percorre a CLI em fixture para reúso e recuo, repetição e mutante, e revisa os sete textos com casos concretos. Anota os resultados e o SHA no handoff. A REVIEW confronta os vereditos. A DOCS atualiza a explicação do `--green` e do prazo, a regra de admissão e o `KAIZEN_LOG.md` com o ID da missão, as medidas e os arquivos efetivamente alterados. A documentação não deve prometer reúso universal ou recuperação de todo erro. O executor produz `20-handoff-exec.md` pelo fluxo normal de `sdd run`.
