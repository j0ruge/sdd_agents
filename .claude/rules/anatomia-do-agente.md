# A anatomia do agente — sete componentes, o que o kit faz e o que declara como dívida

> Rule deste repositório, carregada em toda sessão que trabalha **no kit**. Nasceu em 2026-09-03
> da auditoria [`docs/superpowers/specs/2026-09-03-anatomia-do-agente.md`](../../docs/superpowers/specs/2026-09-03-anatomia-do-agente.md),
> depois de a missão `20260902-o-rascunho-legado-fala-cru` custar US$ 174 com **76% num laço de
> revisão sem nenhum achado funcional**. Um sistema de agente tem sete componentes; sem eles o
> pipeline é uma máquina de gastar tokens.
>
> Cada seção diz a **regra** (uma frase, verificável), **onde mora hoje** (âncora em função ou
> arquivo — nunca só número de linha, que envelhece) e a **dívida declarada**. A régua é a D15 do
> `CLAUDE.md`: dívida escrita é limite, dívida calada é fail-open. Quem **fecha** uma dívida apaga a
> linha aqui no mesmo commit; quem **abre** uma nova a escreve aqui, não no `TODO.md` — o `TODO.md`
> recebe o achado, esta rule recebe o limite.

## 1. System prompt — caráter e restrições

**Regra.** O agente descreve **o que produzir e onde**. Restrição que vale para toda fase mora em
`boot_prompt()` do `bin/sdd`, uma definição só, nunca copiada em N agentes (é a regra do enum do
`CLAUDE.md`: uma definição por programa). O que o agente **não pode fazer** é fronteira de
ferramenta ou de gate, não frase de prompt — frase é lembrete, gate é regra.

**Onde mora hoje.** Sete chapéus em `agents/*.md`, carregados por `--agent` em `run_phase()`;
`boot_prompt()` injeta fase, missão, `OUTPUT_LANG`, ordem de leitura e tarefa; `phase_extra()`
acrescenta restrição só para REVIEW e QA.
Desde `20261117-o-worker-orquestrador` ([ADR 0022](../../docs/adr/0022-the-worker-is-a-session-orchestrator.md))
há um prompt fora dos chapéus: `commands/sdd-worker.md`, o laço de uma sessão **interativa** que
orquestra uma campanha. Ele segue a mesma régua: os juízos que decidem um ato (a delegação vale, o
ato cabe no nível, o PR está pronto neste sha) não são frase do comando, são verbos do
`bin/sdd-worker`, que respondem por artefato, com sensor (`tests/check-worker.sh`) e mutantes
`mut_WORKER_*`.

**Dívida declarada.** "O revisor não toca código" e "o publisher não mergeia" são frases; o
runner avisava (`REVIEW-EDITED-CODE`); desde `20260903-a-fronteira-do-chapeu` ele **para** (`hat-crossed`). A regra "nunca encerre o turno com trabalho em
background" vivia só no `sdd-reviewer.md` e custou duas sessões do publisher em 2026-09-02 —
fechada movendo-a para `boot_prompt()` (L3 da auditoria). Desde #234 o `turn_rule` diz também, a
toda fase, que o processo posto em background (`nohup … &`) entra na família do pipeline — o `sdd
run` não termina e o checkout segue preso até ele morrer — e que a sessão nunca para nem reinicia
processo que não começou (o app sob teste é do humano): medido no `sales_quote`, uma sessão de QA
matou o backend do humano e o relançou com `nohup`, e o `sdd run` ficou vivo até o servidor morrer.
Desde `20261012-a-rota-da-qa` o `turn_rule` diz também que todo carimbo de hora que a fase escreve
(`data:`, `atualizado:`, nota) sai de `date` rodado no mesmo lote de comandos: no L4 do `sales_quote`
o `10-ticket.md` dizia 12:10 para uma sessão às 17:03, e o `45-docs.md` 18:10 para uma às 18:02.
O `turn_rule` também orienta todas as fases, inclusive KAIZEN, sobre o teto da chamada Bash
e como recolher PID, saída e código de saída no mesmo turno. Para remoção autorizada, manda
verificar o caminho resolvido e passá-lo literalmente numa chamada separada das operações Git.
As permissões continuam a cargo do harness.

## 2. Ferramentas — capacidades, não todas as possíveis

**Regra.** Cada chapéu declara o mínimo que o **gate da sua fase** exige, e o runner passa
`--allowedTools` **por fase**. Revisor lê e escreve três artefatos; publisher empurra e abre PR;
só o executor edita código. Ferramenta a mais é superfície de erro que nenhum gate mede.

Em `sdd run`, `sdd retry` e `sdd close` reais de projeto, o executável,
os agentes lidos pelo runner e os templates vêm do commit escolhido ao
iniciar a chamada. Na preparação da cópia, o runner anuncia o SHA e o
caminho e informa que as alterações locais da origem foram ignoradas.
Instalações sem Git mantêm o aviso e registram `kit_sha` nulo.

**Onde mora hoje.** `ALLOWED_TOOLS` e `PERMISSION_MODE` são chaves de config
(`config/starter.conf`), teto `acceptEdits`, `bypassPermissions` recusado por `load_config`;
`phase_hat()` é a única tabela passo → chapéu, `hat_disallowed()`/`hat_mcp()` montam as flags em
`run_phase()`, `HAT_DENY_BASE` é o que nenhuma fase usou, e `sdd census <missão>` mede o depois.
Desde `20261020-a-sessao-le-o-que-o-boot-manda` o `run_phase` soma ao `--allowedTools`, cada uma
como argumento próprio logo depois do valor, as regras só de leitura do `kit_read_rules` (ADR 0019
§1), feitas por uma definição só por diretório (`dir_read_rules`: a gramática, a regra e a do alvo
resolvido) — primeiro as dos templates (`kit_template_rules`), `Read(/$SDD_HOME/templates/**)`,
com duas barras na grafia literal: o boot manda toda fase partir dos templates do kit, e sob
`acceptEdits --allowedTools Bash` o harness nega o `Read` fora do repo do alvo (medido em 2.1.296 e
2.1.304). O `--add-dir` foi recusado porque libera também a escrita no kit. A ADR nomeia três
portas (`run_phase`, `cmd_close`, a sonda do `sdd preflight`); cada porta que recebe a regra tem o
seu probe — a do `run_phase` é o `tests/check-dry-run.sh`, bloco a bloco, com o mutante
`mut_RUN_templates_read_rule_dropped` (e o `mut_RUN_read_rules_templates_dropped`, quando o
`kit_read_rules` deixa de compor as dos templates); a do `cmd_close`, que não passa pelo
`run_phase` e lê a mesma função à mão, é o `tests/check-gates.sh` sobre o argv da sessão de fechamento, com o `mut_RUN_close_templates_read_rule_dropped`; a da sonda
dos templates do `sdd preflight` (§4), que recebe só o `kit_template_rules`, é o
`tests/check-preflight.sh`, que lê o argv dessa sessão, com o `mut_PRE_template_probe_rule_dropped`,
o `mut_PRE_template_probe_reads_settings`, o `mut_PRE_template_probe_allowlist_widened`, o
`mut_PRE_template_probe_reads_every_rule` e o `mut_PRE_template_probe_empty_unguarded` (a lista
vazia, que reprova sem abrir sessão). O caminho dos templates passa pela mesma gramática do
`READ_EXTRA` (`read_extra_dir_ok`; r3 #2 do Codex no #315): o harness lê a regra como padrão, e um kit
em `/opt/sdd*` daria leitura a `/opt/sdd-secret/templates/**`, com a sonda verde, porque ela prova que
a sessão lê, não que lê só o que devia. O kit cujo caminho a gramática recusa não ganha regra dos
templates em sessão nenhuma (falha fechada) e o `sdd preflight` reprova uma vez, nomeando o caminho,
sem abrir a sonda; o probe é o `tests/check-preflight.sh`, sobre uma cópia do kit num diretório com
`*` (o argv das sondas e a projeção das fases), com o `mut_RUN_kit_path_unchecked`, o
`mut_PRE_kit_path_unnamed` e o `mut_PRE_kit_path_probe_opened`. Desde o R8 (CodeRabbit no #315) as
três listas chegam ao `claude` por `${lista[@]+"${lista[@]}"}`, a guarda que o `probe_agent` já
tinha: a lista pode ser vazia (o kit recusado com o `READ_EXTRA` vazio), e o bash 4.0 a 4.3, que o
kit aceita, aborta na forma crua sob `set -u`. O probe é estático (`tests/check-dry-run.sh`), porque
nesta máquina só há bash 5.2 e o mundo da falha não se constrói; um mutante por porta e dois para
as regras da varredura (`mut_RUN_read_rules_bare_beside_guarded`, `mut_RUN_read_rules_list_unscanned`).
Depois da regra dos templates vêm as do **projeto** (ADR 0019 §2, alterada pela ADR 0041).
Ao criar `.sdd/config.sh`, o `sdd install` usa a busca do preflight para preencher `READ_EXTRA`
com as entradas válidas e necessárias para as fases Claude habilitadas. O install mostra os
diretórios autorizados e avisa sobre as pendências. A configuração fica sob controle do
projeto e reinstalações a preservam, inclusive com `--force`. Quando ausente, a chave vale vazio.
Os caminhos sob a home usam `$HOME` no arquivo rastreado e os demais ficam absolutos. Cada entrada
vira uma regra só de leitura, e a que é symlink
ganha também a regra do alvo resolvido, porque o harness confere os dois caminhos. A gramática mora
numa definição (`read_extra_each`), a guarda em outra (`read_extra_dir_ok`, positiva, no molde do
`hat_extra_path_ok`), e a recusa no `load_config`; o probe é o `tests/check-dry-run.sh` (as regras,
diferencial com e sem a chave) e o `tests/check-gates.sh` (cada recusa nomeando a entrada), com sete
mutantes `mut_RUN_read_extra_*` — três na regra, quatro na guarda. O `sdd preflight` avisa, sem
sessão e nunca com `_fail`, a entrada que não existe nesta máquina e a skill que ele acha
(`skill_findable`, que publica `SKILL_FOUND_DIR`) e que nenhuma regra das sessões cobre — o
diretório achado e o alvo do `readlink -f` dele, julgados pelas próprias linhas do `kit_read_rules`
(`read_rules_cover`) —, com a entrada a declarar (`skill_read_entry`: para plugin, o pai sem versão,
escrito `$HOME/…`); quando o diretório achado está coberto e só o alvo não, porque a gramática recusa
o nome do alvo, o aviso nomeia o alvo e o remédio (mover ou renomear), sem entrada a declarar, já que
nenhuma o alcança; a skill é procurada pela forma como a fase a chama (r7 do Codex no #315): as
simples (`ticket`, `qa-report`, `qa-execution`) nos diretórios de skills primeiro, e a
`codereview:codereview` da REVIEW nunca num diretório simples; skill de plugin é a cópia cujo
`installPath` o registro do harness (`installed_plugins.json`) grava sob a chave do próprio plugin
(`<plugin>@<marketplace>`; outro plugin que traz um `skills/<skill>` não conta, r3 #1 do Codex no
#315), lida por `plugin_install_paths`, o leitor que o `sdd health` divide com ele para a tabela de
notas; na forma com plugin, o registro que grava o plugin sem nenhuma instalação que tenha a skill é
instalação quebrada, avisada pelo nome (o registro, o `installPath` e o remédio, reinstalar o
plugin) e nunca trocada por uma cópia do cache, que só é varrido quando o registro não grava
instalação do plugin, e então só na árvore do próprio plugin
(`cache/<marketplace>/<plugin>/<versão>/skills/<skill>`; o `skills/<skill>` de outro plugin nunca
conta, r8 do Codex no #315); e o aviso sobre diretório sob o cache nomeia esse arquivo, porque o
cache pode ter mais de uma cópia; o probe é o `tests/check-preflight.sh`, com vinte e quatro
mutantes `mut_PRE_*`, e o `tests/check-health.sh` do lado da tabela.
Desde `20261121-l4-preflight-health-e-sensores` o mesmo juízo (`phase_skills_check`, uma
definição, duas vozes) é dito no lançamento do `sdd run` e do `sdd retry`, antes de qualquer gate
ou sessão. Lá, a instalação de plugin quebrada e a skill achada que nenhuma regra cobre **param**
com `die`, nomeando a entrada do `READ_EXTRA` (na `--dry-run`, só aviso). O aviso do preflight não
foi lido três vezes, e uma REVIEW custou US$ 5,61 com 3 de 5 agentes parados. A skill não achada e
o alvo que a gramática recusa seguem aviso, porque nenhuma entrada os conserta. A sonda do `Bash`
do preflight reprova (`_fail`) a skill que uma fase vai invocar e que o `.skills` da linha `init`
não lista: é a resposta do harness, e a busca em diretórios é convenção. A suíte do kit roda com o
`SDD_SKILLS_ROOT` vazio (`tests/isolate-git.sh`).

O planner se orienta pela lista da própria sessão: prefere o par `grilling` e `domain-modeling`,
usa `grill-with-docs` quando falta parte do par e recorre ao contrato escrito para o que faltar.
O preflight informa essas alternativas pelo `.skills` do probe Claude ou pelas raízes ativas do
Codex. Uma cópia apenas no cache não prova disponibilidade. O aviso é informativo e não reduz
as exigências das skills que as fases invocam.

**Dívida declarada.** Fechada em `20260903-a-fronteira-do-chapeu`: cada `agents/*.md` declara
`disallowedTools:`, `writes:` e `mcp:`, o runner passa `--disallowedTools` e `--strict-mcp-config`
por fase, e a linha `init` do stream prova no ledger (`mcp_seen`, `tools_leaked`). Medido antes:
0 negações em 43 sessões, 9 servidores MCP e 104 ferramentas em toda fase; depois, o executor vê
14. ⚠️ Reaberta e fechada de novo em 2026-09-06: o Claude Code 2.1.263 passou a **ler** o
`disallowedTools:` do arquivo do agente, como nomes, e as três regras `Bash(…)` que moravam ali
tiraram o Bash inteiro de toda fase (3 sessões de TICKET, US$ 3,39). As regras vivem em
`permissionsDeny:` (chave do kit), os nomes em `disallowedTools:`, `hat_disallowed` junta as duas na
flag, `tests/check-hat.sh` R3/R4 recusam a mistura, o `sdd preflight` dispara o chapéu do executor e
lê `Bash` na `init`, e a linha `session` do ledger carrega `harness:` para o bump deixar de ser
invisível. O que fica: `--setting-sources user,project,local` continua carregando as skills do
humano — medido, é 2% do prefixo e três fases dependem delas (`codereview`, `ticket`, `qa-*`); a
rota é a linha 2 do ADR 0007, não uma flag.
Desde `20261112-as-reincidentes-primeiro` o `sdd-planner` é o único chapéu sem o `Monitor` no
`disallowedTools:`: o § 1 dele proíbe devolver com tarefa viva em segundo plano, o harness bloqueia
o `sleep` em primeiro plano, e sem o `Monitor` sobrava a espera em laço (umas 60 chamadas em 19 min
na 3.6b do `dotp-remake`). Os outros sete continuam vetando. O probe (`tests/check-hat.sh`,
`planner_agent_probes`) prova o arquivo, não que um subagente consiga chamar o `Monitor` no harness:
isso pede sessão real, e o item D reabre se a próxima `/sdd-plan` medir que não.

Desde a ADR 0032, cada chapéu pode declarar nomes de servidores STDIO. O catálogo externo
fornecido pelo operador em `SDD_MCP_CONFIG` autoriza esses nomes. Claude recebe o recorte sob
`--strict-mcp-config`. O Codex aplica a mesma seleção na configuração da sessão e usa o evento
de chamada como testemunha de violações. O catálogo pode indicar, pelo nome, as variáveis
adicionais do ambiente que cada servidor recebe. A porta recusa nomes reservados que ela própria
suprime, como `CLAUDE_EFFORT`, antes de lançar a fase ou a retomada. Uma lista vazia
admite zero servidores.

## 3. Gestão de contexto — o que o agente sabe agora

**Regra.** A sessão lê o que o boot manda, e o boot manda **um orçamento**: as últimas N notas do
checkpoint, o último handoff, nunca as rodadas anteriores inteiras. Artefato que só cresce ganha
teto ou digest; sessão que relê a missão inteira paga a missão inteira de novo.

**Onde mora hoje.** Estado em disco (princípio 3 do `CLAUDE.md`); sessão nova por fase e por
incremento; `--fork-session` no retry. Desde `20260904-a-dieta-de-contexto` o `boot_prompt()`
**aplica o orçamento** em vez de apontar a missão inteira: nomeia `00-missao.md` e `01-plano.md`;
o `checkpoint.md` é só a tabela, e as notas moram em `checkpoint-notas.md` (append-only), das quais
o boot **inlina** as últimas `BOOT_NOTES_TAIL=10` (`boot_notes_tail`) e manda não abrir o arquivo;
**nomeia** o handoff mais recente (`mission_latest_handoff`, sobre a mesma `latest_matching` do gate
de REVIEW) e inlina só `## TL;DR` + a seção de boot (`handoff_boot_sections`); nomeia os templates
da fase (`phase_templates`). O boot e o censo usam o handoff ativo. O publisher lê os
arquivos `29-qa-refutada-*.md` ao reunir os achados da missão para o PR.
A leitura independente de PLAN recebe os três artefatos, o checkout e o contrato
do executor do mesmo kit dos templates. O boot de EXEC, REVIEW e QA lista os
lugares em que dois F/R distintos e concluídos tocaram o mesmo arquivo e cabeçalho
de hunk. Confirmado novo defeito, REVIEW ou QA reúne a evidência numa única
simplificação. O EXEC retira os remendos, cobre o caso ausente e preserva os testes.
Desde `20261119-l1b-a-rodada-delta` ([ADR 0023](../../docs/adr/0023-the-next-round-reviews-the-delta.md))
o orçamento vale também para o diff da REVIEW: da segunda rodada em diante o `phase_extra REVIEW`
(`review_delta_prompt`) escreve a linha do `review_base_line`, e a sessão invoca
`/codereview:codereview base=<sha>` sobre o `reviewed_head:` da rodada anterior, com essa rodada nomeada
como a lista dos achados abertos. Sem rodada anterior, com status Git inconclusivo, rodada fora
do commit ou `reviewed_head:` ausente ou inválido, o prompt pede rodada inteira e diz por quê.
Pela [ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), o delta exige o HEAD revisado
na cadeia de primeiro pai e que cada merge nela tenha dois pais, com o pai integrado no histórico
da base oficial configurada. Origem alheia ou incerta exige rodada inteira. O briefing fornece
`git show --remerge-diff <sha>` e uma linha `review-junction <sha-completo> <result>` por junção
elegível. A rodada lê cada junção e publica a linha com o resultado, inclusive `empty diff` quando
o diff estiver vazio. O argumento da skill impõe o delta (r7 do #414).
O mesmo juízo responde por `sdd review-base <missão>`, que o ato `review` do worker passa ao
subagente. A seleção roda sem a trava do checkout, com `GIT_OPTIONAL_LOCKS=0` no `git status` que
confere se a rodada está commitada. Para a prontidão, o worker consulta o mesmo juízo no intervalo
que termina no `reviewed_head:` da rodada publicada, usando a rodada anterior presente naquele
commit. A falta de resultado para uma junção ou a impossibilidade de ler a prova impede `ready`.
O boot delta exibe os SHAs do intervalo que o campo Commit dos `R<n>` concluídos
não cobre. O relatório usa esses commits para comparar o escopo e os achados que seguem
abertos, com a prova de cada correção.
A medida em dinheiro: r2/r1 de 0,36 no L2, contra 0,61 e 0,97 nos L1 e L1b, sem delta, e 1,0 a 1,5 na missão do worker (`KAIZEN_LOG.md`, 2026-11-21).
Desde `20260922-o-motivo-da-fase` o boot também diz **por que** a fase
foi aberta: a linha `Why this phase:` carrega o `GATE_WHY` que o `derive_phase` publicou (chamado,
nunca `$( )`), ou diz `forced from the CLI` quando o runner não derivou a fase — o executor da
`20260921-amep-backend-0-1-0` abriu sem linha `pending` e sem motivo, e fez commit no-op. Desde
`20261112-as-reincidentes-primeiro` logo abaixo dela vem, só quando há sobra, um bloco
(`session_leftovers`, a definição do `sdd status`): `Leftovers on disk before this session opened`
quando há stream que nenhuma linha do journal fechou e que não é mais velho que o último stream
fechado (a sessão seguinte, avisada no próprio boot, dá baixa nele ao fechar), `The tree was not
clean when this session opened` quando só há caminhos sujos (até dez), e nos dois a ordem de ler
`git status` e `git diff` antes de editar — o que é do trabalho da fase a sessão termina e commita,
`.bak` e mutante aplicado que não escreveu nunca — na 3.5c do `dotp-remake` a sessão morta na
sabotagem deixou o mutante aplicado para a seguinte; sem sobra, o prompt é byte a byte o de antes.
O TL;DR tem teto de 20 linhas (`handoff_tldr_ok`), cobrado pelos gates
de EXEC, QA e REVIEW — as três fases cujo chapéu **escreve** o arquivo, senão o gate giraria a
linha. Quem mede: `sdd census` (por arquivo; `boot bill` no último handoff **e no pior ponto**),
`sdd boot <missão> <FASE>` (o prompt, sem sessão), `cache_read` na linha do ledger e a linha
`context bill` do `sdd preflight`. Spec:
`docs/superpowers/specs/2026-09-04-a-dieta-de-contexto-design.md`.

**Dívida declarada.** Medido sobre o **mesmo conteúdo** de `20260901-o-revisor-so-acha` nos dois
layouts: `boot bill` no pior ponto **214 222 → 102 016 B** (−52,4%), contra o teto de 105 000 B
fixado antes de qualquer corte existir. O que sobra, por escrito e não calado: (1) a seção
`## Boot da próxima fase` (8 829 B, 112 linhas) virou o terceiro maior termo do boot e **não tem
teto** — o alvo fechou sem ele, capá-la é missão futura; (2) o `CLAUDE.md` do alvo (~73% do prefixo
fixo por turno; 50 180 B aqui) não é cortado **por decisão** — o kit não corta o livro de regras de
ninguém, só o mede; (3) missão começada antes do split **não migra**: as duas formas convivem, e o
writer e o leitor da `- intervention:` leem os dois mundos; (4) o dólar real por missão fica para a
**janela 4** — o "depois" desta rule é o instrumento e os probes, não a conta. ⚠️ Medido nesta
missão e válido além dela: `Edit` sem `Read` prévio **passa** em sessão interativa e é **recusado**
em `claude -p` headless, que é o regime de toda fase — intuição colhida interativamente não
transfere para a fase (US$ 0,045 para descobrir).

A EXEC, a QA e a REVIEW recebem no boot o SHA e o log da última execução de
`TEST_CMD` que passou com a árvore limpa, desde que o HEAD ainda seja o SHA
medido e `git status --porcelain --untracked-files=all --ignore-submodules=none`
retorne vazio. O revisor também pode obter esse aviso de `sdd-worker review-suite`
quando o Git ignora o diretório de logs. Cada sessão sem aviso válido executa
sua própria suíte integral. O Git omite arquivos ignorados nessa verificação.

A EXEC, a QA e a REVIEW recebem no boot até cinco lugares tocados por dois ou mais consertos concluídos.
O aviso lista os IDs por arquivo e pelo nome aproximado do cabeçalho de hunk do Git. A pasta da
missão, os arquivos Markdown e os caminhos reconhecidos como testes ficam fora. A QA e a REVIEW abrem
ou reutilizam um único F/R de simplificação, e a EXEC o executa. O aviso é consultivo e independe do
resultado dos gates.

## 4. Mecanismos de verificação — como checa o próprio trabalho

**Regra.** É o princípio 1: gate lê **artefato**, nunca rótulo — e **nota de revisão é rótulo**
que o próprio modelo escreve. O gate de REVIEW exige A em todo critério e tolera B só nos que
julgam prosa (`Documentation`, `Overall`), nomeados positivamente; achado de prosa vai para o
`TODO_FILE`, não compra rodada.

Em um `sdd run` real de uma missão do próprio kit, EXEC, QA e REVIEW podem usar
a última execução verde do mesmo processo. A instalação precisa ter o próprio
marcador `.git`, e o runner compara o diretório Git comum dela com o do checkout da missão. A execução que servirá de
prova precisa ter encerrado com rc 0 e com o mesmo HEAD limpo antes e depois.
O reaproveitamento exige o mesmo comando e perfil de execução, o log legível e
um HEAD limpo descendente com diferença não vazia restrita à pasta da missão.
O aviso do gate indica o SHA medido, o HEAD atendido e o log original. A
comparação seguinte continua partindo do SHA medido.

A próxima execução real de `TEST_CMD` invalida a prova anterior. Interpretação
inconclusiva do Git exige execução. E2E conserva resultado e log próprios, mesmo
com texto de comando idêntico. Projetos externos, outras chamadas, o publisher
e o `review-ci` continuam medindo seus respectivos comandos. A suíte integral
seguinte volta a conferir a forma dos arquivos de missão, inclusive o checkpoint.

**Onde mora hoje.** O componente mais forte do kit: `gate_<FASE>` por artefato (`TEST_CMD`, grep
no checkpoint, `git log`, `gh pr view`); Check por incremento; **dezessete** sensores em
`tests/run-all.sh` (o décimo sétimo é `check-worker.sh`, desde `20261117-o-worker-orquestrador`);
catálogo de mutação com carimbo no
`sdd health` (a chave lê `bin/ tests/ templates/ config/ agents/` — `agents/` desde a ADR 0015 §1,
porque o runner lê cada chapéu dali); guarda de kit em quatro portas. No piloto da
[ADR 0030](../../docs/adr/0030-reuse-proven-mutation-verdicts.md), `SDD_MUTATION_REUSE=1` habilita
o reúso comprovado quando o catálogo mede uma chave nova. Os controles continuam da rodada atual.
O health executa o catálogo integral por padrão, e `--full` força a execução de todos os mutantes.
Desde 2026-12-23 as etapas da suíte e os Checks do `--green`/`--red` de missão do kit rodam lado a lado,
sob um teto só por máquina (`tests/pool.sh`). A saída, a ordem e o rc são os da corrida em série
(asserção diferencial no `check-health.sh` e no `check-checkpoint.sh`), e com pouca memória ou disco
volta a um por vez, avisando. No `--green`, com a árvore sem mudança pendente, uma execução do sensor
responde a todos os Checks que começam por ele, na mesma chamada (`red_asks`; sim do dono em
2026-12-23): de 299 execuções pedidas nessa forma pelas missões do kit, 114 bastavam. O preço é ter
menos chances de ver um teste que falha só às vezes. Pasta que uma etapa cria na raiz do checkout tem de estar no
`.gitignore`: a guarda de kit de outra etapa a leria como edição do kit (`checkout_folders`, no
`check-health.sh`). Limite: Checks de repo-alvo seguem um por vez, porque podem dividir banco ou porta e
o kit não tem como saber.

No kit, o `--green` também pode aproveitar a saída individual da suíte verde do mesmo checkout
e commit limpos. A célula continua avaliando sua expressão. A elegibilidade e o recuo estão
no [manual da REVIEW](../../docs/pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose).

Desde `20260917-o-numero-do-adr-nao-e-prosa` o
`gate_PLAN` também cobra o `adr:` sob `ADR_CHECK=block`, e o comentário do gate **nomeia o dono do
artefato** — `sdd-planner`, com o humano na sala —, que é a segunda metade da régua do princípio 1.
É por isso que a recusa mora no PLAN e não no EXEC: nenhum agente do kit decide trade-off
arquitetural, então cobrar a decisão de uma fase sem humano seria o gate insatisfazível. O
próprio kit roda sob `block` desde `20261004-lote-4-a-catraca-zera` (§5).
Quando a missão declara vários ADRs em `adr:`, o `gate_PLAN` confere o vínculo de cada
arquivo com `00-missao.md` e o `gate_EXEC` volta a verificá-los. Antes de gravar o aceite,
`sdd approve` confere a lista inteira, verifica o escopo das mudanças antes e depois da
troca de branch e recusa âncoras nas linhas de status que vai atualizar. O mesmo commit
de aprovação registra os ADRs propostos como `accepted`.
Na ADR 0033, `gate_EXEC` identifica a primeira linha por concluir que tem o marcador `[operator]`
no título. A admissão para antes de abrir uma sessão quando chega a vez do operador.
A evidência de conclusão usa o commit alcançável que o gate já valida.
Se o gate da fase selecionada lê um handoff preexistente com `status: blocked`,
`sdd run` e `sdd retry` retornam 3 antes da admissão e registram um evento `handoff-blocked`.
O relance explícito de TICKET consulta o próprio handoff mesmo com `JIRA_ENABLED=false`.
Em QA, a leitura do bloqueio precede a conferência do limite do TL;DR.
Desde `20260925-o-sensor-le-o-que-a-ancora-diz`, `config_read_key` distingue erro de
sintaxe de erro de avaliação e `test_cmd_lists_only` reconhece o modo `--list`.

O preflight consulta a branch atual, a identidade da missão e o registro de uma sessão
de fase no `pipeline.log` da própria missão. Na retomada, uma falha do `TEST_CMD` com
F/R em `pending` ou `doing` gera aviso com missão, rc, IDs e caminho do log. Para a
árvore suja, o aviso informa a contagem e os caminhos que a próxima sessão recebe como
sobras. Depois dos consertos, o gate de EXEC exige a suíte verde. A revisão pela rota
do worker exige a árvore limpa. Para o primeiro lançamento, permanece a exceção
de manifesto ausente comprovado por `test_cmd_missing_manifest`.

O preflight exige cópias instaladas e iguais às fontes com Claude. No Codex, uma
cópia Claude instalada e divergente gera aviso de sincronização.

A âncora do `TODO.md` é medida pelo sensor da ADR 0011. Desde #232 a Âncora 3 do
`gate_QA` lê a decisão do bug `deferred` com `bug_decision_recorded`. A decisão fica
em uma seção singular `## Decis…`, fora de cerca e com data. Sem essa prova, o bug
conta como `agent`, barra e é nomeado no motivo.
Desde `20261004-lote-4-a-catraca-zera` o `tests/check-checkpoint.sh --red <checkpoint>` roda o Check
de cada linha `pending` a partir da raiz do repo e recusa o que já nasce verde, o mudo e o que
foge da forma `` `comando` → `esperado` ``. Ele **executa** texto escrito por modelo, então é
ferramenta do planner com o humano na sala, **nunca gate**: o runner não o chama, o `run-all.sh`
também não, e o `gate_PLAN` não poderia — ele é reavaliado a cada derivação, e o Check do I1
fica verde no instante em que o I1 fecha. Prova "não verde", não "vermelho pelo motivo certo".
Na regra 2 do `tests/check-checkpoint.sh`, `>/dev/null 2>&1` em posição de
operador e nessa ordem descarta os dois fluxos. Uma mescla efetiva na mesma
célula continua exigindo âncora. A marca `✓` reconhece linhas de aprovação.
Para contar casos distintos, usar `NO_COLOR=1`, extrair os IDs do nome final
de cada caso e deduplicá-los antes da contagem.

Para fechar um item do TODO, o Check liga o título exato ao hash do conserto e à prova funcional.
Com o item presente, exige a resolução no próprio item. Depois da retirada, exige o vínculo no
registro histórico e o conserto como ancestrais de HEAD. A ausência do título sozinha deixa o Check
vermelho. [Receita do planner](../../agents/sdd-planner.md#check-for-closing-a-todo-item).
Desde `20261012-a-rota-da-qa` (ADR 0018 §1) a sub-etapa da QA lê o `qa: skipped` literal do
frontmatter do `00-missao.md` e, com interface, vai direto ao `close`: o `sdd-qa` é o dono do
handoff que o gate exige, e o motivo do `skipped` diz o que o runner leu
(`30-handoff-qa.md declares status: skipped`), nunca uma propriedade do diff que ele não mediu.
Na mesma missão (ADR 0018 §2) o reteste ganhou rota: um `F<n>` feito depois do qual o relatório da
missão não foi reescrito devolve a sub-etapa ao `exec` (`qa_fix_ahead_of`, uma definição, dois
leitores; reescrito = bytes que nenhuma versão até o conserto teve, trazidos por um commit que não
é merge), e o `sdd-qa` deixa de chamar as skills `qa-*` pela ferramenta `Skill`.
O `gate_QA` cobra o frescor pela mesma `qa_fix_ahead_of`, nos dois caminhos: um
`30-handoff-qa.md` não reescrito depois do último `F<n>` feito reprova, nomeando o F.
Desde `20261215-l6d-qa-pos-review`, o handoff registra em `qa_tested_head` a árvore avaliada.

Depois de um `R<n>` concluído, a comparação com a árvore avaliada exclui a pasta de handoff
da missão, o `TODO_FILE` configurado, a catraca `tests/health-baseline.txt`, os arquivos de raiz
`README.md`, `CONTEXT.md` e `KAIZEN_LOG.md` e os arquivos `.md` diretamente em `docs/`.
Qualquer outro caminho, inclusive em subpastas de `docs/` ou recém-criado, reabre a QA quando
a evidência anterior fica defasada.
O relatório da jornada ativa e o handoff de fechamento têm
provas de frescor independentes. A comparação com a árvore atual inclui commits posteriores ao
último reteste. Com `qa: skipped` no plano ou sem interface, o `close`
reavalia o veredito. O `qa-execution` retesta a jornada ativa quando o relatório exige atualização.
E o `gate_DOCS` passou a ler o plano: sem o literal `kaizen_log: skipped` no frontmatter do
`00-missao.md` (a linha K8 do checklist é prosa), a branch tem de acrescentar ao `KAIZEN_LOG.md` uma
entrada — um bloco `## ` cujo título e uma linha que cita o id inteiro da missão são novos no diff
de cada merge-base (ADR 0018 §4); o dono é o `sdd-docs`.
Quando um scanner mede a remoção de um segredo, registrar arquivo, natureza da
mudança e resultado. Manter o literal fora da nota, do diff de evidência e do relatório.
Desde `20261020-a-sessao-le-o-que-o-boot-manda` (ADR 0019 §3) o `sdd preflight` abre uma segunda
sessão, a sonda dos templates: `--setting-sources ""`, cwd num `mktemp -d`, o env do harness limpo,
um `--allowedTools` só com as linhas do `kit_template_rules` (a regra dos templates e a do alvo
resolvido) — nunca o `ALLOWED_TOOLS`, onde um `Read` largo leria o template sozinho e deixaria a
sonda verde sobre uma regra vazia ou quebrada (P3 do Codex no #315), nem as regras do `READ_EXTRA`
que o `kit_read_rules` soma depois delas, onde uma entrada que cubra o kit (`$HOME`, com o
`SDD_HOME` abaixo, que a gramática aceita) faria o mesmo, e a sonda certificaria a regra dos
templates sabotada ou quebrada (P3 do Codex na r5 do #315, `mut_PRE_template_probe_reads_every_rule`);
as entradas seguem cobertas pelos avisos do preflight, que leem o `kit_read_rules` inteiro;
`kit_template_rules` sem linha nenhuma é `_fail` sem sessão, e o kit cujo caminho a gramática recusa
nem chega a ela: é nomeado uma vez, antes, sem sessão —, pedindo o `Read` de
`$SDD_HOME/templates/handoff.md`. O veredito lê o artefato do stream, nunca a resposta, e dá nome
uma vez ao desfecho do `Read`: um jq só imprime um de cinco desfechos, e um `case` despacha, com
default que reprova (P2 do Codex na r4 do #315 — a cadeia de antes definia os dois últimos braços
por eliminação, e o `Read` que voltava com erro caía no aviso de que a sessão não tentou). Em ordem
de precedência (`mut_PRE_template_outcome_error_over_denied`, `mut_PRE_template_outcome_error_over_read`):
o template no `permission_denials` (casado pelo caminho) é `_fail`; um `tool_result` sem `is_error`
para o `Read` dele é `ok`; um `tool_result` com `is_error`, sem negativa para o caminho, é `_fail`
com a 1ª linha do erro (template ausente ou ilegível, ou harness que reporta a recusa só no
`tool_result`; `mut_PRE_template_outcome_error_warned`); respondeu sem tentar o `Read` é `warn`;
sem init nem `result` que o jq leia é `_fail` nomeado com a 1ª linha do stderr da sessão — a CLI que
recusa uma flag desta sonda sai antes do init enquanto responde à do `Bash` (P2 do Codex na r2 do
#315) —, salvo quando a sonda do `Bash` também não respondeu: uma causa, uma falha, e a dos templates
só avisa (`mut_PRE_template_probe_silent_unnamed`, `mut_PRE_template_probe_dead_counted_twice`); e o
desfecho que o `case` não conhece é `_fail` (`mut_PRE_template_outcome_default_green`). O
isolamento é o ponto: com as settings do ambiente, um `additionalDirectories` ou um `Read(*)` lê o
template sem regra nenhuma, e a sonda ficaria verde
nesta máquina sobre uma regra que não faz nada. É também o sensor do dia em que o harness mudar a
sintaxe da regra. Custa uma sessão haiku por preflight: US$ 0,002 (US$ 0,00197 medidos em
2026-10-20 às 22:59, Claude Code 2.1.304, com a regra lendo o template) e uns 6 s (as sondas p5 e p6
do grill, 16:24).
Na L7c, `plan_readback_ready` exige o parecer para planos marcados com `plan_readback: v1`.
O recibo vincula a leitura ao rascunho e um veredito `LACUNA` substitui a aprovação da
mesma versão. No fluxo manual, o relay confere a origem do parecer na sessão de leitura.
O aceite também registra a versão Git usada para conferir as âncoras. A primeira EXEC
revalida as linhas no checkout e registra a inicialização antes de expô-la no stream.
As próximas execuções usam o início confirmado da própria missão e do próprio recibo.
O relay encerra o provedor e registra a tentativa antes de bloquear a EXEC se a prova de
inicialização não puder ser gravada. O aceite compara o conteúdo de linhas com LF ou CRLF.
Uma nova aprovação humana após corrigir a referência passa por `sdd approve --renew`.
Desde `20261119-l1b-a-rodada-delta` (ADR 0023) o `gate_REVIEW` lê o `reviewed_head:` da rodada
(`review_head_ok`): recusa a chave presente e errada (não é commit, o `HEAD` não a carrega, ou código
fora do `hat_writes REVIEW` mudou entre ela e o commit que **adicionou** a rodada), recusa também a
rodada cujo intervalo o `git diff` não consegue listar (falha fechada: rodada que o gate não lê não
passa), e aceita a rodada sem a chave, como as antigas.
Desde `20261121-l3-gates-do-fim-da-linha` ([ADR 0024](../../docs/adr/0024-the-end-of-line-gates-read-the-head-they-check.md),
que emenda a 0023) os gates do fim da linha leem o head que conferem. O `gate_REVIEW` reabre a fase
quando um commit da missão posterior ao da rodada, que não é merge, toca caminho fora do `writes:` da
REVIEW e da DOCS (`review_later_code_ok`), nomeando o commit e o caminho; a prosa da DOCS fica para o
L6b, e a resolução de um merge da base fica com o `sdd-worker pr-ready`. O `gate_PR` exige o
`headRefOid` do PR igual à ponta da missão (`mission_tip`: o `HEAD` no `branch:` declarado, senão a
ponta desse branch) e, com o `verified_head:` do `50-pr.md`, que só a pasta da missão mudou entre o sha
em que o publisher rodou a suíte e esse head; PR `MERGED` não é comparado. O K8 do `gate_DOCS` mede a
mesma `mission_tip`, e o branch apagado ou já na base dá intervalo vazio. O `status: blocked` do
`50-pr.md` e da rodada mais nova arma o `GATE_HANDOFF_BLOCKED` (rc 3, `handoff-blocked`); na rodada,
`blocked` é a que não pôde ser feita ou espera decisão humana. Um `TEST_CMD` que sai 126 ou 127 sem
ter começado tem motivo próprio (`test_cmd_red_why`), nunca "suíte vermelha". Cada leitura tem
asserção em `tests/check-gates.sh` e um mutante no catálogo (`mut_PR_head_unread`,
`mut_REVIEW_later_code_unread`, `mut_DOCS_k8_reads_head_off_branch`, entre os 28 que a missão
acrescentou: `git diff a0004df..86e16c0 -- tests/check-mutation.sh | grep -cE '^\+mut_[A-Za-z0-9_]+\(\)'`
→ 28).
Desde `20261117-o-worker-orquestrador` (ADR 0022 §5) o merge delegado também é gate por artefato,
fora do runner. `sdd-worker pr-ready` exige as provas no mesmo HEAD publicado e nomeia o primeiro
item que falha. A rodada mais nova exige A em todos os critérios. Pela
[ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), cada trecho para um documento
marcado com ⛔ na checklist da DOCS deve constar no local indicado do documento nesse HEAD.
Se a redação aprovada mudar, atualize a proposta. Conserve-a no corpo do PR depois de aplicar.
[Requisitos do merge delegado](../../docs/worker.md#pull-request-readiness).

O runner aceita o piso configurado para critérios de prosa. Quando `sdd run` e `sdd status`
chegam a `pipeline complete`, dizem o estado real do PR. Com o PR aberto, mandam consultar
`pr-ready` no HEAD publicado, e a rodada mais nova abaixo de A devolve a sessão ao ato `review`.
O `pr-ready` só conta como tratado o thread resolvido pela conta do autor do PR ou com resposta
dela depois do achado. Resolvido por outra conta sem essa resposta, ele recusa e nomeia o thread.

Desde `20261121-l4-preflight-health-e-sensores` o `sdd preflight` deixa de afirmar o que não
mediu. A sonda do `Bash` dá `ok` pelo `tool_result` de uma chamada `Bash` que carrega o marcador,
nunca pela resposta, e o stream que o `jq` não lê tem motivo próprio. O mesmo stream lista os hooks
que toda fase carrega (contagem, rc e bytes por evento) e avisa pelo nome o hook de rc diferente de
0 ou `outcome` diferente de `success`. A forma do `TODO_FILE` é medida pelo `check-todo.sh` do kit,
com ou sem o opt-in (nunca `_fail`), e o preâmbulo é comparado com cada revisão do template no git
do kit. A árvore suja sai com os caminhos, e o processo que o `TEST_CMD` deixou vivo sai pelo pid e
pelo executável (`SDD_CHECK_TAG`). Dois sensores ganharam regra: o `check-checkpoint.sh` recusa
`atualizado:` no futuro (regra 7) e o `check-todo.sh`, sob `--baseline`, o `PR #N` solto sem
commit que o cite (regra 8).

O `sdd preflight` confere se o Git anuncia `merge-tree --write-tree` e reprova se a opção
faltar. A sonda não projeta uma mescla. O publisher continua verificando o TODO do par exato
de base e missão antes de cada push, conforme a ADR 0028.

**Dívida declarada.** A nota de revisão continua sendo rótulo; o que L1 fechou foi que rótulo
sem sensor comprava rodada — hoje `gate_REVIEW` tolera `REVIEW_PROSE_MIN_GRADE` só nas linhas
de `REVIEW_PROSE_CRITERIA` (prosa) e exige A em todo o resto, nome desconhecido incluído. As
Âncoras 1 e 2 do `gate_QA` satisfeitas por relatório de **outra** missão: fechada em
`20260928-os-achados-da-janela` (ADR 0013) — o relatório é o que a branch da missão adicionou
(`mission_qa_report`), com recuo para a resposta de antes quando o range é vazio. O relatório que
outra missão pôs na ponta da base só conta com o checkpoint desta missão movido pelo commit que o
adicionou (ADR 0015 §3) e deixado num blob que a própria missão escreveu (ADR 0016 §1, #225).
Resíduo: outra missão que reescreve o checkpoint byte a byte igual a uma versão da branch passa.
As duas sondas pagas do `sdd preflight` (a do `Bash` e a dos templates) têm teto de custo
(`--max-budget-usd 1` cada) e nenhum de tempo: nada no runner encerra uma sessão de sonda que não
responde (ADR 0019, Consequences).

## 5. Memória — o que persiste entre sessões

**Regra.** O que persiste tem **rota e dono**: achado → `TODO.md` (catraca no `sdd health`);
pendência → seção com dono no handoff; achado `kit:` nascido em repo-alvo → triagem do
`sdd kaizen`; lição → sensor ou verbete do `CONTEXT.md`, nunca parágrafo novo no `CLAUDE.md`.
Memória sem rota é prosa que a próxima sessão paga para reler e não usa.

**Onde mora hoje.** Handoffs por missão, checkpoint, `TODO.md`, `KAIZEN_LOG.md`, `CONTEXT.md`,
`docs/adr/`, ledger de autonomia (`autonomy_log_path`), logs JSON por sessão em `.sdd/logs/`.
Desde `20261004-lote-4-a-catraca-zera` toda linha do ledger carrega `runner_sha`, o HEAD do kit no
lançamento do processo, ao lado do `kit_sha` lido do disco: numa missão cujos commits movem o
próprio kit, o segundo nomeia uma versão que o processo nunca rodou (22 de 35 `sdd run` do kit).
Na mesma missão a fase feita à mão ganhou rota (#153): a página completa do `sdd status`
(`status_unrecorded`) lista as fases de gate verde sem linha `session` nem `manual` desta missão no
ledger **desta máquina**, cada uma com o `sdd note-manual` que a grava — pergunta, não acusação, e
fora do `--no-gates`, que não sabe qual fase está feita. Desde #229 ela cala quando o ledger desta
máquina não tem **nenhuma linha `session`** da missão: é a forma de uma missão rodada em outro
computador, e a pergunta fazia o humano gravar como manual o que uma sessão rodou. Presença é
`session`, nunca "qualquer linha" — a `manual` que a dica manda gravar reabriria a pergunta para
toda outra fase. Limite declarado: missão feita inteira à mão nesta máquina também cala.
O `docs/adr/` deixou de ser memória **sem rota**. `sdd adr new` escolhe o número seguinte ao
maior arquivo regular de ADR visível no checkout, nos refs locais e de rastreamento remoto e no
disco dos demais worktrees. A saída indica a origem do máximo quando ela fica fora do checkout.
A trava exclusiva do diretório Git comum serializa as alocações entre worktrees, da leitura
do maior número até a declaração da spec ou a reversão da reserva. A criação exclusiva protege
o arquivo de destino. Com `--spec`, o comando escreve os dois lados do vínculo e preserva a
reserva se o vínculo já foi escrito quando o processo encerra. `sdd adr check` lê de volta
em dois escopos.
A rota do ADR é o `sdd-planner` com o humano, e o gate de PLAN é quem cobra. Desde
`20261004-lote-4-a-catraca-zera`
o próprio kit roda sob `ADR_CHECK=block`: as 14 missões anteriores ao mecanismo declaram `adr:`
(três apontam para a ADR de que nasceram — 0003, 0004 e 0006, que ganharam `Spec:` —, onze dizem
`none`), e o `sdd adr check` responde rc 0 sem nenhuma missão indecisa.
Desde `20261117-o-worker-orquestrador` (ADR 0022) a delegação de uma campanha tem rota e dono:
deixou de ser palavra dita numa sessão (que valia "nesta sessão" e, na 5a do `dotp-remake`, foi
marcada "usada e esgotada" à mão numa memória do agente) e é o `delegation.md` versionado no
repo-alvo, assinado pelo dono e relido antes de todo ato. O que a sessão orquestradora fez mora no
`journal.md` da campanha (uma linha por evento, append-only, hora de `date`), e a sessão nova
retoma por `sdd-worker level` e `next`, sem memória.

**Dívida declarada.** As ADRs 0001, 0002, 0005 e 0007 do kit seguem sem `Spec:` — nenhuma
nasceu de uma pasta de missão, e escrever a origem seria inventá-la; o limite está no comentário do
`ADR_CHECK` em `.sdd/config.sh`. O namespace local `specs/*/adr/` do repo-alvo não é alcançado por nenhum dos
dois escopos do `sdd adr check` — unificar ou declarar é decisão daquele repo, e o limite está
escrito no cabeçalho do `tests/check-adr.sh` e no `config/schema.md`. Árvore que não tem o formato
`<SPEC_DIR>/<dir>/spec.md` também não é varrida (o `docs/superpowers/` deste repo).
318 pendências em 82 handoffs sem instrumento (`CONTEXT.md`, verbete das
pendências); três achados `kit:` esperando transporte humano; `CLAUDE.md` em 491 linhas (já esteve
em 861). A memória do harness (`~/.claude/projects/…/memory`) não é do kit e ficou um dia
atrasada em 2026-09-03 — o que o kit precisa lembrar mora no kit.

## 6. Sandboxes — ambiente seguro para executar

**Regra.** A fase roda com o env do harness **limpo**, numa branch de missão, e a guarda de kit é
fronteira nas fases de alvo. Credencial real entra só na fase cujo gate a exige (QA no navegador,
PR no `gh`).

A cópia automática ocupa aproximadamente 20 MB por versão usada e fica em
`~/.cache/sdd/kits/<identidade-do-clone>/<sha-completo>`. O runner verifica
o vínculo Git com o clone, o HEAD destacado, a limpeza do índice e da árvore
e os caminhos dos templates. A regra de leitura aponta para os templates
da cópia. Permissões de escrita do chapéu continuam sendo as do projeto.
O checkout principal usa a cópia automática mesmo com o HEAD destacado.
Um worktree vinculado e destacado, escolhido manualmente, é usado no lugar.
Alterações locais detectadas pelo Git ou falha na leitura do estado desse
worktree impedem a admissão da corrida e geram um diagnóstico com seu caminho.
O Claude pode usar um agente regular do projeto. Para um agente instalado
por symlink, o runner confere o conteúdo antes de cada sessão com `--agent`,
inclusive no retry interno. Uma diferença ou falha de leitura impede a
abertura da sessão e indica o link a corrigir.

Para inspecionar as versões, use `git -C <kit-principal> worktree list --porcelain`
e `git -C <cópia> status --porcelain --untracked-files=all`. Depois de confirmar
que a cópia está limpa e sem corridas em uso, remova-a com
`git -C <kit-principal> worktree remove <cópia>`.

**Onde mora hoje.** `ensure_mission_branch`, com hashes crus `--no-filters` (sem normalização
de EOL ou clean filters) e igualdade byte a byte de `00-missao.md` e
`01-plano.md` antes e depois do checkout (progresso fica fora); `kit_guard_arm`/`kit_guard_check` em quatro portas
(`KIT-TOUCHED`, e desde a fronteira do chapéu uma parada; desde #233 a amostra compara também a
árvore suja do kit como o git guarda cada entrada (conteúdo, bit de execução, alvo do symlink) e a
entrada do índice de cada caminho sujo (modo e blob) — `kit_guard_tree`, com `GIT_OPTIONAL_LOCKS=0`;
desde #240 a árvore chega ao `awk` por arquivos e nunca pelo ambiente, o status e o índice
NUL-terminados (`hat_status_lines -z`), e o nome sai codificado como o `md5sum` o escapa; o
HEAD está no carimbo, então a guarda lê os três lugares onde o git guarda um caminho —, e o
motivo diz o que mudou: commits e caminhos). A [ADR 0031](../../docs/adr/0031-kit-guard-external-docs-fast-forward.md)
registra a exceção que avisa `KIT-DOCS-FF` em um fast-forward externo verificável de docs, TODO
e catraca, com árvore suja igual nas duas amostras. O `hat_guard_check` atua nos três sítios onde
o `review_scope_check` só avisava, lendo commits **e** árvore contra `writes:`; o catálogo de
mutação sabota **uma cópia** em `mktemp -d`. Desde #226 a suíte, o catálogo e todo
`tests/check-*.sh` carregam `tests/isolate-git.sh` — uma definição, lista de
`git rev-parse --local-env-vars` — antes do primeiro `git`; medido, sensor sozinho sob `GIT_DIR` de
uma isca: 12 de 16 a moviam em `89df2e5` (o `check-autonomy` trocava o `.git` inteiro por um gitfile
para um temporário apagado), 0 de 16 depois. O censo mora no `check-health.sh`
(`surface: every sensor sources …`). O env do harness é apagado por `run_phase()` antes do
`claude -p` (L5 da auditoria). Desde o PR #166 isso inclui o effort herdado: `CLAUDE_CODE_EFFORT_LEVEL`
e `CLAUDE_EFFORT` estão no `HARNESS_ENV_UNSET` e no `env -u` do `sdd close`, porque a primeira passa
por cima das settings. Os nomes suprimidos pela porta são reservados no `env_vars` do catálogo
MCP. O runner os recusa antes do lançamento. O nível da fase é do kit (`EFFORT_<FASE>` →
`--effort`, vazio = settings) e fica no `effort=` do `pipeline.log`, na linha da fase
e na do `CLOSE`, já que o stream não o traz. Desde `20260918-a-excecao-do-chapeu-e-o-genero-diferido` a fronteira
é constante do chapéu **mais** variável do projeto: `HAT_WRITES_EXTRA` (`hat_writes_extra_each`, a
única definição da gramática; `hat_extra_path_ok`, a guarda no molde do `adr_dir_ok`;
`hat_writes_extra_for`, somado por chapéu em `hat_writes`), validada no `load_config` e **nunca**
no ponto de uso — lá o `die` cairia num subshell e devolveria a lista vazia, que é a grafia de
"este chapéu escreve em qualquer lugar".
Desde `20260928-os-achados-da-janela` (ADR 0013) o `writes:` do `sdd-docs` não declara mais
`.claude/rules/**`: o `claude -p` headless recusa `Edit`/`Write` ali, e na SQ-145/SQ-146 a sessão
contornou pelo Bash com o caminho dentro do `writes:`. O contorno agora para a linha como
`hat-crossed`, e a regra que muda vira linha `⛔` com texto proposto, que o `gate_DOCS` lê por linha
e o PR leva ao humano — o `gate_PR` confere que o corpo do PR nomeia cada documento `⛔` numa linha
com `⛔`, pelo mesmo leitor da tabela (`docs_checklist_rows`).
Desde `20261004-lote-4-a-catraca-zera` o `cmd_run` relê o `.sdd/config.sh` no topo de cada volta
(`config_reload`): antes de re-sourçar, toda chave de `health_default_keys` volta à **foto do
ambiente** que `config_env_snapshot` tirou no lançamento — `unset` quando o ambiente não dizia nada —,
então chave apagada do arquivo volta ao default e chave exportada (`ON_ESCALATION_CMD=… sdd run`)
sobrevive à volta 2. Config que não carrega para a linha antes de a volta abrir sessão, com o `die`
do `load_config`. Re-exec do `bin/sdd` entre voltas foi recusado: o runner não revisado da missão
julgaria a própria REVIEW. Limites no comentário do `config_reload`: o que o `cmd_run` derivou antes
do laço (branch da missão, `MISSION_DIR`) fica com o valor do lançamento; edição feita durante a
sessão chega ao gate da volta **seguinte**; `sdd retry`, `sdd close` e `sdd kaizen` leem uma vez só.
Para Claude delegado, o runner confere o teto assinado no config recarregado e relê só o valor
efetivo do teto para decidir a tentativa na mesma volta. Codex mantém a guarda do arquivo inteiro
e não aplica edição na mesma invocação. O worker revalida uma redução de teto antes de reabrir.
Desde `20261020-a-sessao-le-o-que-o-boot-manda` (ADR 0019 §1 e §2) a permissão que o runner pede ao
harness para fora do repo do alvo é **só de leitura**: as regras do `kit_read_rules` nos templates do
kit e nos diretórios que o `READ_EXTRA` do projeto declara. Com a regra, um `Write` no mesmo
diretório continuou `DENIED` (medido em 2.1.296 e 2.1.304), e o `--add-dir`, que o liberaria, não é
passado. O `Bash` da fase continua escrevendo onde quiser — as regras não estreitam nada —, e quem
para a linha se o kit for escrito continua sendo a guarda de kit.

**Dívida declarada.** O `HAT_WRITES_EXTRA` **alarga** permissão e seu valor vira glob de shell no
`case` do `hat_path_allowed`, então toda frouxidão da guarda falha **aberta** — por isso ela é
literal-only, e por isso a passada de sabotagem é obrigatória antes do merge. Chapéu cujo `writes:`
é vazio (`sdd-executor`) já escreve em qualquer lugar: a entrada é aceita e **ignorada**, com aviso
do `sdd preflight` — estreitar viraria regressão, recusar viraria armadilha.
O `READ_EXTRA` também **alarga** permissão, só de leitura: o valor vira regra que o harness lê como
padrão de gitignore, então a guarda é literal-only e escrita positivamente, e a passada de
sabotagem foi feita antes do commit (notas da missão). O runner resolve só a entrada declarada:
um symlink **abaixo** dela continua negado, e o alvo resolvido cujo nome não é literal não ganha
regra — os dois saem como `DENIED` no journal. O mesmo vale para o próprio kit: instalado num
caminho que a gramática recusa (espaço, glob, `+`), ele não ganha a regra dos templates, as fases
leem `DENIED` e o `sdd preflight` reprova nomeando o caminho; o `load_config` não o recusa, porque
mataria todo comando do kit por uma leitura que só custa os templates.
A gramática segura o nome, não o alcance: uma entrada igual a `$HOME`, ou um symlink cujo alvo é a
home, passa e vira `Read(//home/<usuário>/**)`, e toda fase lê a home inteira — só leitura, e a
fase já tem `Bash`, então é higiene, não fronteira. O `readlink -f` roda na montagem do argv, uma
vez por sessão: um symlink redirecionado durante a sessão falha fechado, com o alvo novo negado e
nomeado pelo `DENIED` (ADR 0019, Consequences).
As fases rodam **no checkout do humano**, com `.env.idp`, Jira e push reais;
a guarda de kit **para a linha** desde `20260903-a-fronteira-do-chapeu` (`kind: kit-touched`), e o
chapéu que escreve fora de `writes:` também (`hat-crossed`) — as duas pela mesma porta,
`hat_crossed_escalation`, em seis sítios (desde
`20261121-l4-preflight-health-e-sensores` também a sessão do juiz do `sdd kaizen` e o retry dela,
só com a guarda do chapéu: o juiz roda no kit, e escrever nele é o trabalho dele). Desde `20260926-a-carona-antes-do-congelamento`
(issue #51, ADR 0012) a guarda do chapéu **atribui** o commit antes de culpar: toda sessão roda com
`GIT_REFLOG_ACTION=sdd:<passo>:<sid8>` (`session_git_label`, no `run_phase` e no `cmd_close`), e o
`hat_guard_check` lê a janela pelo reflog de `HEAD` — entrada com o rótulo exato é da sessão, sem ele
é alheia e para a linha como `foreign-commit`, com o commit nomeado e o remédio certo; sem reflog
que explique o movimento, o diff do intervalo de antes; a atribuição nunca alarga o diff líquido da
fase. Limites: um git que gravasse mensagem própria no lugar do rótulo trocaria o `kind`, nunca a
parada (nenhum comando medido no git 2.43 faz isso; o `rebase` grava `<rótulo> (pick): …`); sujeira **não commitada** de um escritor
concorrente continua atribuída ao chapéu; a guarda de kit não lê o rótulo. Sem container, e sem worktree
**no laço**: o `sdd run` roda no checkout do humano, e isolar a fase num `git worktree add` dentro do
`cmd_run` pede desenho próprio (Y2 do `CONTEXT.md`). A identidade do repo deixou de ser o obstáculo —
o ledger lê o `.git` comum desde `c514e36`, e worktree do mesmo repo é o mesmo repo. A exceção é a
**missão do próprio kit**, desde o lote 5 (#235, ADR 0016 §2): o `sdd` do PATH é o checkout
principal do kit, e uma missão do próprio kit lançada por ele o executa direto, sem cópia fixa
(ADR 0040): um `00-missao.md` não rastreado gravado ali durante uma fase para aquela corrida com
`KIT-TOUCHED`. A corrida de projeto usa a cópia fixa e não vê essa mudança. Por isso o `/sdd-plan` (passo 2 de *Before anything
else*) escreve a missão do kit num worktree ligado, e a sessão **interativa** a executa lá — nunca
um `sdd run` a partir do checkout principal; dentro dele `health`, `preflight` e `install` rodam
por `./bin/sdd`. Desde a ADR 0022 §7, sob o worker da campanha, a missão do kit roda também por
`sdd run` **no worktree ligado** dela, pelo `sdd` do PATH (o checkout principal, que a missão não
edita); a partir do checkout principal continua proibido. A primeira corrida medida,
`20261117-o-worker-orquestrador`, fez 24 sessões até a REVIEW r4 sem nenhuma `kit-touched`,
`hat-crossed`, `foreign-commit` nem `session-died`. Desde o lote 6 (#236, ADR 0017) o `sdd kaizen` obedece à mesma regra por recusa
do runner, não por frase: a corrida real morre antes da sessão no checkout para onde o `sdd` do PATH
resolve (`kit_checkout_targets_run`) e nomeia o `git worktree add`; a projeção avisa e segue. Medido: worktree sujo e com commit deixa o carimbo do principal em
`89df2e5|false`; o mesmo arquivo no principal, `|true`. É posse do checkout, não isolamento de
filesystem. ⚠️ Dentro de um worktree ligado, `git bisect run`, `git rebase --exec`, os hooks
`pre-commit`/`pre-push` e um alias `!` exportam `GIT_DIR` absoluto; a suíte, o catálogo e cada
sensor o limpam desde #226 (`tests/isolate-git.sh`).
⚠️ **Medido em 2026-09-03 18:45, vinte minutos depois de o L4 pousar:** uma segunda sessão
interativa do Claude Code, aberta em outro repo, rodou `sdd run --phase REVIEW --budget-override`
sobre a missão já mergeada do próprio kit — trocou a branch da árvore de trabalho **debaixo de um
`sdd health` em curso** (invalidando o carimbo), abriu uma sessão opus real (morta à mão aos 12
min) e commitou duas notas `intervention:` numa branch mergeada. A CLI é a porta do humano, e qualquer agente com shell entra por ela. A exclusão por
checkout acrescentada em 2026-09-18 agora recusa essa disputa com `CHECKOUT-BUSY`/75. A nota passou a dizer só o que o
runner sabe ("forçada pela CLI"), nunca "o humano".

**Posse desde 2026-09-18.** `coordination_enter` centraliza admissão antes de config/gates,
com `flock` por checkout físico; worktrees independentes não dividem lock. `health` protege a
árvore medida, `adr new --repo` admite o destino e usa sua config (parser único), e
`sdd-link-agents` entra pela mesma porta. `--spec` é canonicalizado fisicamente e deve ser
arquivo interno ao destino; `..` ou symlink para fora são recusados antes de config/reserva/escrita.
Aliases internos relativos e absolutos continuam aceitos; specs externos antes aceitos passam a
ser recusados, sem lock multi-raiz. O helper Python/Linux
`bin/sdd-coordination.py` é subreaper separado do PID público: morte do owner/worker, FDs
fechados, `setsid` e double-fork não liberam posse antes do reap completo. Auxiliar descendente
reentra por identidade de processo + ancestralidade + FD realmente travado; ambiente sozinho
não autoriza. Pipeline recursivo é recusado. `check-coordination.sh` mede concorrência,
ausência de efeitos, consultas, reentrada e recuperação com barreiras e CLIs isoladas.
Sinais cooperativos alcançam a família ativa, inclusive foreground, outras sessões e filhos
criados por threads; pidfds fixam a identidade após conferir starttime/ancestralidade. Linux
5.3+ com syscalls pidfd permitidas e Python 3.9+ são exigidos antes de config/sessão; não há
fallback para PID numérico reutilizável. A varredura seleciona destinatários, nunca libera
posse: só `ECHILD` prova reap completo. Handlers que ignoram o sinal por escolha não são garantidos.
O helper sobe com `python3 -I -S` (`COORDINATION_PYTHON`, uma definição para os quatro sítios):
o `PYTHONPATH` de quem chama não troca os módulos do processo que decide a posse. As mesmas flags
servem à sonda do remédio do `CHECKOUT-UNAVAILABLE`: `/usr/bin/python3` (ou `SDD_SYSTEM_PYTHON`) só
é oferecido depois de passar no próprio `capable` do helper, nunca por ser executável. O supervisor
acorda pelo pidfd do worker, não pelo tique de 10 ms. Desde #234 ele diz por quem espera: quando o
worker sai sozinho e sobra descendente vivo, imprime uma vez, 1 s depois, o pid e o executável de cada
um — o `comm` do kernel, nunca os argumentos nem o `argv[0]`, que quem chama escolhe e podem levar
credencial (`name_stragglers`, só leitura de `/proc`; quem libera o lock continua sendo o `ECHILD`). O hook
não nomeia: o prazo de 5 + 1 s já limita a família dele. O custo que sobra, ~30 ms do 2º Python do
worker em toda chamada coordenada, é limite declarado: não chega ao humano, e o conserto (provar o worker
por FD herdado, com ADR) mora na gaveta, F1 P1.

**Limite da posse.** Coordena entradas do kit, não edição externa nem daemon preexistente.
Matar o supervisor, adulterar arquivos/namespace do lock ou intervenção privilegiada derrota
essa coordenação. Descendente de longa duração conserva o lock até terminar — desde #234 nomeado no
stderr do supervisor, não mais em silêncio —; timeout não libera outro escritor. Não é isolamento de filesystem nem mudança do estado derivado da missão.

### O caminho Codex da campanha (#466)

O runner escolhe o harness uma vez por execução. O Codex recebe o prompt de boot, o contrato do
chapéu e os caminhos das skills resolvidas para a fase. O adaptador isola a configuração de usuário
e desativa MCP, conectores e hooks. A sessão usa o sandbox nativo e a guarda do runner mede as
escritas e os commits do mesmo checkout ao fim da fase. O preflight testa um comando dentro desse
sandbox. Uma falha ali impede o aceite da campanha naquele ambiente. A configuração
`CODEX_TEST_LOOPBACK=on` usa o perfil de `127.0.0.1` para `TEST_CMD` nos gates e no preflight.
Com a opção ligada, EXEC Codex registra os testes atingidos exclusivamente por
recusa de socket local do sandbox e prossegue. O gate executa a suíte com loopback
após a conclusão dos incrementos. Uma regressão de socket pode aparecer só nesse
ponto. Falhas de outras causas ou sem diagnóstico seguem as regras usuais.

Os turnos lançados pelo runner têm teto de 3 600 segundos por padrão. O projeto pode configurá-lo de 1 a 14 400 segundos
pela chave `CODEX_MAX_TURN_SECONDS` em `.sdd/config.sh`. O runner desconsidera a variável
homônima herdada do ambiente e passa o valor ao adaptador por `--max-turn-seconds`.
`SDD_CODEX_MAX_TURN_SECONDS` permite ao operador reduzir o teto em vigor. PLAN, preflight
e a sonda do sandbox conservam o comportamento anterior.

O retry usa o ID nativo que veio no stream. O grill usa outro registro, por missão e worktree,
na área de metadados do Git. Cada resposta referencia a pergunta pendente. O ledger guarda o uso,
a estimativa de API quando calculável e o custo faturado como desconhecido quando o harness não o
informa. A delegação assinada determina se o worker pode abrir a fase mesmo sem provar o teto USD.

## 7. Hooks — pontos de intervenção humana

**Regra.** Toda decisão de **abrir mais uma volta ou gastar mais** tem uma porta humana com
artefato: teto por missão, aviso no bloqueio, e a linha `- intervention:` escrita **pelo runner**
quando é ele quem recebe o comando pela CLI (`--phase`, `retry`, `--budget-override`), e **só onde
a porta compra a sessão** (#227, decisão 11a do lote 5) — dizendo o que ele sabe, nunca quem estava
na CLI. O humano que precisa vigiar um `tail -F` para saber que a
linha parou não tem hook — tem vigília.

**Admissão não é escalada.** `CHECKOUT-BUSY`/75 não abre sessão, não altera checkpoint,
não escreve ledger de missão e não chama hook. A recusa indica `sdd status --no-gates`, que expõe o proprietário e lê o disco sem disputar a trava.
O prazo do hook vale para toda a árvore: um subreaper local cancela também filhos em outra
sessão, com os mesmos 5 s + 1 s; o lock externo só sai depois do reap. Background do hook
não pode sobreviver indefinidamente. A semântica geral de órfãos da execução é preservada.

A troca para o kit escolhido ocorre antes de `coordination_enter`. O
`flock` da cópia protege sua preparação e é liberado antes da admissão no
checkout do projeto. Chamadas para projetos distintos podem usar a mesma
cópia. Uma disputa pelo mesmo checkout continua devolvendo
`CHECKOUT-BUSY` com rc 75, e alterar a cópia ativa aciona a guarda do kit.

**Onde mora hoje.** `aprovacao:` + `sdd approve` (gate PLAN); rc 2 sem sessão, que é passo humano
desenhado e não escalada (sem linha de ledger, sem hook): o PLAN e, desde
`20261004-lote-4-a-catraca-zera`, o carimbo de mutação quando o PR está aberto e só ele falta
(`GATE_PR_STAMP_WHY`, ADR 0015 §1) — o `sdd run` nomeia a ordem e o `./bin/sdd health`, e desde
#228 o carimbo **impossível** (`GATE_PR_STAMP_IMPOSSIBLE`) troca a ordem por "conserte o que o
motivo nomeia primeiro"; rc 3 em
`handoff_blocked_escalation`, `app_down_escalation`, `increment-blocked`, `dirty-tree`,
`no-progress`, `budget-exhausted`, e desde `20260922-o-motivo-da-fase` `no_work_escalation`
(`kind: "no-work"`) — para a linha **antes** da sessão, quando a célula do checkpoint
é ilegível ou o mesmo passo volta com o mesmo motivo; o journal ganhou a linha
`PHASE <X> reason="…"` por fase derivada, que é o que o humano no `tail -F` lê, e desde
`20261020-a-sessao-le-o-que-o-boot-manda` uma linha `DENIED <X> tool=… path=…` por chamada distinta
que o harness negou à sessão (`journal_denials`, logo depois do `hat_init_facts` no `run_phase` e no
`cmd_close`; o caminho sem espaço nem controle, nunca o comando); desde `20261112-as-reincidentes-primeiro`
a face completa do `sdd status` diz na stderr `running TEST_CMD (<cmd>) for the EXEC gate…` antes de
cada suíte que um gate vai rodar (`run_check_cmd`, ligado só pelo `cmd_status`), e a missão que não
existe nomeia o `--no-gates` — no `ui24_agent` 1 min 57 s calados foram lidos como travamento; na
mesma missão as duas faces do `sdd status` mostram a sobra de uma sessão que morreu com o runner
(`session_leftovers`, uma definição: o stream que nenhuma linha `log=` do journal cita, até uma
sessão posterior fechar, e até dez caminhos sujos; com outro dono no checkout, o `--no-gates` separa
o stream mais novo como em curso), e o journal ganhou a linha `LEFTOVER <X> streams=<n> dirty=<n>`
antes da sessão nova que abre sobre essa sobra (no `run_phase`, nunca no retry, que não leva o
bloco); `QA_MAX_ITER`/`REVIEW_MAX_ITER`; `--max-budget-usd` por
fase (`phase_budget_usd`).
O merge do PR é do humano, que pode delegá-lo numa campanha. Se a QA for a próxima fase e o app não responder, `sdd status` manda
restaurá-lo e distingue o handoff `done` em disco da e2e que não pôde revalidar.
Ao terminar a corrida, `sdd run` e `sdd status` indicam `sdd close` após o merge, com ou sem JIRA.
De volta à base limpa, o fechamento lista as resoluções comprovadas sem remover itens.
Se confirmou o PR como `MERGED` e a URL termina com o número do PR, também lista as linhas
versionadas que ainda o dão como aberto, fora dos handoffs, sem editar os arquivos.

No merge delegado, a sessão exige `ready <sha>` de `sdd-worker pr-ready` no HEAD publicado.
Durante o run, ela preserva os arquivos da campanha tanto no checkout do kit no PATH quanto no
checkout da missão. Se o diário estiver numa dessas árvores, guarda as linhas fora das duas e as
anexa depois que o processo termina, com os instantes, a ordem e os resultados originais.

Desde a auditoria: teto por missão
(`BUDGET_MISSION_USD`, com zero numérico desabilitando e todo valor positivo sendo aplicado),
`ON_ESCALATION_CMD` em todo rc 3 depois da tentativa de escrita durável, limitado a cinco segundos
mais um de encerramento forçado, e a linha `- intervention:` escrita pelo
runner (L2, L6 e L4) — desde o lote 5 logo acima do `before=` da porta que abre a sessão: a do
`--phase` consumida na 1ª volta (`cli_lap`), a do `retry` abaixo do teto, e a do `--budget-override`
publicada pelo `mission_budget_blown` (`BUDGET_OVERRIDE_NOTE`) e escrita por
`budget_override_note_write`; volta parada sem sessão não grava nota. Desde `20261004-lote-4-a-catraca-zera` (#153) a fase feita **à mão** também
tem porta: `sdd note-manual <missão> <FASE>` escreve a `- intervention:` pelo mesmo escritor e a
linha `event:"manual"` do ledger, que não gradua nada — antes dela, o PR publicado à mão de
`20260916-destino-frete-cif` não deixou linha nenhuma, e 0 de 4 missões escreveram a nota. Desde
#230 o `ok` dele diz o que o escritor **fez**, lido do `CHECKPOINT_NOTE` que o
`checkpoint_note_intervention` publica (`committed`, `uncommitted`, `failed`, `none`), e a linha
`manual` é gravada em todo caso — antes, o `ok` afirmava a nota mesmo quando ela não existia.
Desde `20261012-a-rota-da-qa` (ADR 0018 §3) a porta do PLAN mostra o que o humano aprova: sob o
`/sdd-plan` o planner deixa `aprovacao:` vazio (o `auto` só a pedido no grill), e o aceite mede de
novo (`--check`/`--red`), renderiza o plano e conta as respostas do grill, `N (recommended) of M`,
pelo leitor da D22 sobre as linhas `- answer:` das decisões — a escolha do humano passa a ser
medida, nunca escrita à mão.
Desde `20261121-l4-preflight-health-e-sensores` o `sdd run` e o `sdd retry` param **antes** da
sessão que será negada: a skill de uma fase que nenhuma regra de leitura cobre é `die` no
lançamento (rc 1, sem sessão, sem linha de ledger e sem hook, como o chapéu não instalado), com a
entrada do `READ_EXTRA` a declarar. Não é escalada, é a porta humana antes do gasto. Os avisos do
clone do kit fora da branch padrão ou atrás dela (`kit_stale_check`) e do worktree sem o espelho dos
chapéus (`sdd link-agents`) nomeiam o comando. O atraso nos caminhos de comportamento do kit gera um
aviso com a contagem desses commits. O atraso nos demais caminhos informa o total em stdout.
Desde `20261117-o-worker-orquestrador` (ADR 0022) a campanha tem a sua porta humana com artefato:
a assinatura da delegação (`sdd-worker delegate` mostra as seis chaves e o teto de cada lote,
pergunta, só `y` assina, e sai 66 sem escrever nada quando não lê resposta, o contrato do
`sdd approve`). A delegação tem fim (`expires:`), dois tetos em dólar e cinco níveis cumulativos
(`assisted` < `pr` < `plan` < `merge` < `full`); toda falha dela vale `assisted`, e acima de
`assisted` também vale o `ON_ESCALATION_CMD` vazio no `.sdd/config.sh` do checkout da campanha ou
de um worktree que guarda missão dela (o conjunto estreito: worktree sem missão da campanha não é
lido, e ler o arquivo seria executá-lo). As paradas do worker (sem recibo do Codex 60 min depois do pedido, nota abaixo de A depois de
3 rodadas, conflito no merge fora do `TODO.md` e da catraca, e os dois tetos) chamam o mesmo pager.
O worker conserva a saída e o rc do ato que decidiu parar, e leva a mesma linha ao diário e ao
pager. No `sdd run` com rc 3 ele não pagina de novo. O log da invocação distingue
`mission-ceiling` de `phase-ceiling`, sem mudar o `budget-exhausted` que o ledger registra nos
dois casos. Sem diagnóstico legível, o worker não atribui a parada a um teto.

**Dívida declarada.** "Pare depois desta fase" existe: `--phase X --max-phases 1` — a linha
anterior desta seção dizia que não existia, e estava errada (foi o comando do incidente das 18:45).
O que falta é o inverso: `--phase X` sem `--max-phases` segue em frente, e a DOCS emendou sozinha
depois da r4 em 2026-09-02.
Da delegação: a assinatura prova uma resposta no stdin, não uma pessoa (o limite do
`sdd approve`); o gasto da sessão orquestradora e dos subagentes fica fora dos dois tetos; sob
`full` o `sdd approve` grava `humano-…`, e a trilha é o diário da campanha; e num alvo cujo
`.sdd/config.sh` fixa o `BUDGET_MISSION_USD` acima do teto assinado, ou deixa o
`ON_ESCALATION_CMD` vazio, o worker só falha fechado, porque fazer a delegação valer ali pede
mexer na precedência de config do `bin/sdd`.
