---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
data: 2026-12-28
---

# Plano — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## Contexto verificado (não re-descobrir)

### Árvore da missão

- `pwd` → `/home/joruge/repos/sdd_agents-l7f`. `git rev-parse HEAD` → `a426be0783fcdd1e2314e6bea6b7ef03116c5978`. `git branch --show-current` → `feat/20261228-l7f-install-e-marca-aplicada-da-docs`. `git --no-optional-locks status --short` → vazio.
- `grep -nE '^(TEST_CMD|DEFAULT_BRANCH|JIRA_ENABLED|OUTPUT_LANG|ADR_CHECK)=' .sdd/config.sh` → base `main`, suíte `tests/run-all.sh`, ADR `block`, Jira desligado e `pt-BR`. O contrato local do kit prevalece sobre a base geral dos repositórios JRC.
- `bash --version | head -1` → `GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)`. `jq --version` → `jq-1.7`. `git --version` → `git version 2.43.0`.
- `sed -n '122,146p' TODO.md` → os títulos integrais de `TODO.md:122`, `TODO.md:130` e `TODO.md:139` transcritos na tabela de fechamento abaixo, com o incidente da DOCS e os dois do install. `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → `ok    anchors: 38 measured, 0 off target`. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → vazio, rc 0.
- `head -12 agents/sdd-executor.md` → `writes: ""`. `head -12 agents/sdd-docs.md` → inclui o diretório da missão, `KAIZEN_LOG.md`, `docs/**`, `config/schema.md`, `config/starter.conf`, `templates/**`, `agents/**` e `.claude/agents/**`. `head -12 agents/sdd-publisher.md` → grava no diretório da missão. A fonte do publisher e da skill é trabalho do EXEC deste lote. O perfil da campanha é Codex.

### Instalação e busca existentes

- `grep -nE '^(plugin_install_paths|skill_findable|skill_read_entry|phase_skills_wanted|phase_skills_check|node_gate_scripts|node_test_cmd|cmd_install|read_extra_dir_ok)\(' bin/sdd` → `read_extra_dir_ok` em `bin/sdd:6616`, `plugin_install_paths` em `bin/sdd:7019`, `skill_findable` em `bin/sdd:7078`, `skill_read_entry` em `bin/sdd:7148`, `phase_skills_wanted` em `bin/sdd:7173`, `phase_skills_check` em `bin/sdd:7283`, `node_gate_scripts` em `bin/sdd:7360`, `node_test_cmd` em `bin/sdd:7390` e `cmd_install` em `bin/sdd:7700`.
- `sed -n '7359,7367p;7390,7396p' bin/sdd` → `NODE_GATE_SCRIPTS=(lint typecheck build)` e inclusão final incondicional de `npm test` em `bin/sdd:7395`. `sed -n '7372,7415p' bin/sdd` → `node_manifest_unread` distingue ausência de jq e JSON ilegível e `node_scripts_outside_test_cmd` reutiliza a lista dos três scripts auxiliares.
- `sed -n '7716,7719p;7753,7759p;7774,7790p;8608,8611p' bin/sdd` → o ramo de preservação começa em `bin/sdd:7716`, o sentinela inicial `TODO` está em `bin/sdd:7753`, o instalador protege as substituições com `sed_replacement` e o preflight acusa `TEST_CMD not configured` em `bin/sdd:8609`.
- `grep -nE '^(TEST_CMD|E2E_CMD|APP_URL|READ_EXTRA|PHASE_ENGINE|JIRA_ENABLED)=' config/starter.conf` → `TEST_CMD="<TEST_CMD>"`, interface vazia, `READ_EXTRA=""` em `config/starter.conf:61`, engine com padrão Claude e Jira desligado. `sed -n '61,68p;195p' config/schema.md` → `config/schema.md:61` promete `npm test` ao fim da cadeia e `config/schema.md:195` descreve a chave vazia, a gramática e a busca.
- `sed -n '7078,7096p;7129,7159p;7173,7181p;7283,7320p' bin/sdd` → `skill_findable` publica diretório e motivo de instalação quebrada, `read_rules_cover` inclui o repo, `skill_read_entry` devolve o pai do plugin sem versão e escreve `$HOME` literalmente. `phase_skills_wanted` inclui REVIEW sempre, TICKET com Jira e as duas skills de QA com interface. `phase_skills_check` usa um laço, resolve o link e distingue falta de cobertura, ausência e instalação quebrada.
- `sed -n '8746,8759p' bin/sdd` → em `bin/sdd:8746` o ramo Codex consulta `codex_skill_file`. Em `bin/sdd:8758` o outro ramo chama `phase_skills_check preflight`. Preservar essa fronteira.
- `sed -n '82,100p;213,225p' docs/adr/0019-the-session-reads-what-the-boot-names.md` → em `docs/adr/0019-the-session-reads-what-the-boot-names.md:84` a chave começa vazia e em `docs/adr/0019-the-session-reads-what-the-boot-names.md:98` a autorização cabe ao alvo. A ADR recusa abrir todas as skills e todo o cache por padrão.
- `grep -nE '^(node_target|rx_skill|rx_run)\(' tests/check-preflight.sh` → `rx_run` em `tests/check-preflight.sh:1908`, `rx_skill` em `tests/check-preflight.sh:1927`, `node_target` em `tests/check-preflight.sh:2893`. `sed -n '2711,2728p;2898,2910p;2993,3008p;3025,3029p' tests/check-preflight.sh` → a fixture de dois manifestos usa `{}` e espera `npm test`, a de teste isolado declara `test`, e a sem jq ainda espera o valor antigo.
- `sed -n '4380,4412p' tests/check-mutation.sh` → já existem `mut_PRE_node_install_bare`, `mut_PRE_node_outside_blind`, `mut_PRE_node_sed_unescaped` e os controles de manifesto ilegível. `grep -n 'phase_skills_check()' tests/check-mutation.sh` → há mutantes que localizam diretamente o corpo da busca compartilhada. Preservar suas âncoras funcionais.

### DOCS e skill

- `sed -n '95,97p;114,120p' agents/sdd-publisher.md` → `agents/sdd-publisher.md:95` manda montar o corpo a partir de `pr-body.md`, e `agents/sdd-publisher.md:117` exige o documento e o símbolo na mesma linha. `sed -n '52,62p' templates/pr-body.md` → `templates/pr-body.md:57` contém a linha efetiva de aplicação e o modelo manda conservar a proposta.
- `sed -n '95p;115p' agents/sdd-docs.md` → `agents/sdd-docs.md:95` separa `Status` e `Evidence` e exige commit para uma aplicação. `sed -n '2670,2672p' bin/sdd` → `bin/sdd:2670` compara a célula inteira com `✅`. `sed -n '728,748p' docs/pipeline.md` → `docs/pipeline.md:728` abre a explicação de `⛔` e a seção já exige retenção da proposta no PR.
- `git ls-files -s agents/sdd-publisher.md .claude/agents/sdd-publisher.md` → ambos os caminhos rastreados no blob `963d27174ffc1951fc61aeb0bf6f4110b6226b8a`.
- `grep -nE '^(description:|## Status of a standalone mission)' skills/sdd-worker/SKILL.md` → `skills/sdd-worker/SKILL.md:3` descreve campanhas e `skills/sdd-worker/SKILL.md:9` já contém a consulta avulsa. `head -5 skills/sdd-worker/CHANGELOG.md` → última entrada em `skills/sdd-worker/CHANGELOG.md:3`, `2026-12-22`.
- `sed -n '137,143p;703,712p;931,934p;1018,1020p' commands/sdd-worker.md` → `commands/sdd-worker.md:137` trata o estado do PR, `commands/sdd-worker.md:140` exige o sim antes do close, `commands/sdd-worker.md:710` trata a resposta sem reabrir, `commands/sdd-worker.md:931` limita a união à linha F6 e `commands/sdd-worker.md:1018` mantém o diário fora do checkout guardado durante o run.
- `grep -c 'install uses declared Node gates and seeds preflight reads' tests/check-preflight.sh` → `0`. O Check de I2 executado na raiz em Bash imprimiu `0 0 0`. `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l7f/tests/check-checkpoint.sh --check /dev/stdin`, recebendo a tabela deste checkpoint → `ok    stdin: 2 row(s), 1 under the anchor rule, none blind`, rc 0. A validação de forma não equivale ao `--red` dos arquivos da missão.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor TODO.md:122
sdd:plan-anchor TODO.md:130
sdd:plan-anchor TODO.md:139
sdd:plan-anchor bin/sdd:6616
sdd:plan-anchor bin/sdd:7019
sdd:plan-anchor bin/sdd:7078
sdd:plan-anchor bin/sdd:7148
sdd:plan-anchor bin/sdd:7173
sdd:plan-anchor bin/sdd:7283
sdd:plan-anchor bin/sdd:7360
sdd:plan-anchor bin/sdd:7390
sdd:plan-anchor bin/sdd:7395
sdd:plan-anchor bin/sdd:7700
sdd:plan-anchor bin/sdd:7716
sdd:plan-anchor bin/sdd:7753
sdd:plan-anchor bin/sdd:8609
sdd:plan-anchor config/starter.conf:61
sdd:plan-anchor config/schema.md:61
sdd:plan-anchor config/schema.md:195
sdd:plan-anchor bin/sdd:8746
sdd:plan-anchor bin/sdd:8758
sdd:plan-anchor docs/adr/0019-the-session-reads-what-the-boot-names.md:84
sdd:plan-anchor docs/adr/0019-the-session-reads-what-the-boot-names.md:98
sdd:plan-anchor tests/check-preflight.sh:1908
sdd:plan-anchor tests/check-preflight.sh:1927
sdd:plan-anchor tests/check-preflight.sh:2893
sdd:plan-anchor agents/sdd-publisher.md:95
sdd:plan-anchor agents/sdd-publisher.md:117
sdd:plan-anchor templates/pr-body.md:57
sdd:plan-anchor agents/sdd-docs.md:95
sdd:plan-anchor bin/sdd:2670
sdd:plan-anchor docs/pipeline.md:728
sdd:plan-anchor skills/sdd-worker/SKILL.md:3
sdd:plan-anchor skills/sdd-worker/SKILL.md:9
sdd:plan-anchor skills/sdd-worker/CHANGELOG.md:3
sdd:plan-anchor commands/sdd-worker.md:137
sdd:plan-anchor commands/sdd-worker.md:140
sdd:plan-anchor commands/sdd-worker.md:710
sdd:plan-anchor commands/sdd-worker.md:931
sdd:plan-anchor commands/sdd-worker.md:1018
<!-- /sdd:plan-anchors-v1 -->

### Evidência externa — somente leitura

- Fila canônica em `/home/joruge/repos/sdd_agents`. `git -C /home/joruge/repos/sdd_agents rev-parse HEAD` → `7f39963e486128dfed10ffd94f204516bcc83dfc`. Definir `f=/home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `sha256sum "$f"` → `241136e5065d94f78a0937019bd98bb4f1c8951a2891af3805665d7d0b42fd54`. `git -C /home/joruge/repos/sdd_agents diff --quiet HEAD -- docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → rc 1. A seção atual é conteúdo da árvore de trabalho. `git -C /home/joruge/repos/sdd_agents show 7f39963e486128dfed10ffd94f204516bcc83dfc:docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md | grep -c '^#### L7f '` → `0`.
- `sed -n '351,358p' "$f"` → união de L7f e L7g em 28/12 e três títulos. `sed -n '/^#### L7f /,/^### L8a /s/^- \[ \] //p' "$f" | while IFS= read -r t; do grep -Fn -- "- [ ] **$t**" TODO.md; done` → três correspondências locais, nas linhas 122, 130 e 139. O dono mantém as duas linhas da tabela de delegação até a próxima assinatura. Usar apenas `lot: L7f` nesta missão. Teto `full` informado pelo tópico.
- Alvo histórico em `/home/joruge/repos/expiry_guardian`. Definir `a=/home/joruge/repos/expiry_guardian` e `h=c23647c2cf606003a22fad385c8cf7528964e276`. `git -C "$a" ls-tree --name-only "$h" -- bun.lock package.json` → `bun.lock` e `package.json`. `git -C "$a" show "$h:package.json" | jq -c '.scripts|keys'` → `["build","build:dev","dev","format","lint","preview"]`. Confirma Bun, lint e build sem test. O erro de preflight de novembro é o incidente reportado no TODO.
- Alvo atual em `770d53185a482db4a923ed1090078580d1dd28b6`. `git -C "$a" show 770d53185a482db4a923ed1090078580d1dd28b6:package.json | jq -c '.scripts|keys'` → `["knip","lint","release:bump","test:arch","test:size"]`. `git -C "$a" diff --quiet HEAD -- package.json` → rc 0. Em Bash, na raiz do kit, `REPO_ROOT=/home/joruge/repos/expiry_guardian; source <(sed -n '7359,7367p;7390,7396p' bin/sdd); node_test_cmd` → `npm run lint && npm test`. A reprodução executou somente as definições do kit, sem instalar ou rodar scripts do alvo. O `bun.lock` atual está em `legacy/`, cujo manifesto já tem `test`. A fixture de regressão deve reproduzir o caso histórico.

## Arquitetura da mudança

São consertos pontuais no instalador e no texto de instrução. O ponto de integração continua sendo `.sdd/config.sh`. O projeto conserva a decisão final sobre o arquivo. Manter a detecção por manifesto e os leitores existentes. A única mudança de decisão registrada é a autorização inicial de leitura externa.

### ADR proposta — autorização inicial de READ_EXTRA

O grill escolheu a opção ativa. A ADR 0019 §2 dizia que o alvo declarava os diretórios e a chave começava vazia. A alteração passa a permitir ao `sdd install` declarar, uma única vez na criação da configuração, as entradas precisas, válidas e necessárias que a busca do preflight resolver para as fases habilitadas. A instalação mostra o que declarou e sinaliza o que ficou pendente. A ausência da chave continua tendo valor padrão vazio no carregamento.

A decisão mantém a validação positiva, o tratamento de symlinks, a restrição à leitura, a identidade do plugin, o isolamento da sonda dos templates e a possibilidade de o projeto editar o arquivo. Uma execução posterior nunca descobre e concede novas permissões em silêncio. Ficam recusadas a abertura de todo o cache, a autorização dinâmica durante o run e a sugestão exclusivamente comentada. Esta última manteria o trabalho manual que originou o item.

O relay ou responsável autorizado pelo planejamento aloca a ADR antes da aprovação, na árvore desta missão, com `sdd adr new --slug seed-read-extra-on-install --spec docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/00-missao.md`. Usar o caminho devolvido, sem escolher um número. Completar o corpo em inglês, conforme a superfície do kit e a forma da ADR 0040, com contexto, decisão, alternativas, consequências e referência à alteração parcial da ADR 0019 §2. Manter `proposed` até a aprovação. Conferir `sdd adr check --mission 20261228-l7f-install-e-marca-aplicada-da-docs --phase plan`. O campo `adr: TBD` deste rascunho não pode sobreviver ao aceite sob `ADR_CHECK=block`.

### Ambiente e sequência

Na raiz desta worktree, usar Bash e definir `m=docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs` e `kit=/home/joruge/.wt/sdd-runtime-l7f`. A árvore editável é a da missão. O runtime fornece os instrumentos de aceite. Os testes funcionais do install exercitam o `bin/sdd` desta árvore. Não editar a cópia do runtime, o checkout da campanha ou o projeto-alvo.

Antes de editar, conferir a branch, alterações alheias e presença de credenciais. Reproduzir os fixtures em temporários fora de worktrees. Um sensor ou suíte por vez, em `nice -n 10`, sem disparar outro enquanto o anterior estiver vivo. O `tests/run-all.sh` é o `TEST_CMD`. Usar o paralelismo interno normal do kit se a máquina comportar. Não executar `sdd health`, catálogo completo ou rodada completa de mutação durante L7f. Se uma âncora de mutante precisar de adaptação, medir somente o slug afetado com `nice -n 10 bash tests/check-mutation.sh --only <slug> check-preflight.sh`, com controle íntegro verde e sabotagem detectada. Seguir o sandbox de teste do Codex quando aplicável.

No aceite, depois da materialização, o relay roda em sequência `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check "$m/checkpoint.md"`, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md"` e `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --risks "$m"`. Exigir rc 0 nos três, dois IDs vermelhos e nenhuma falha de infraestrutura. Registrar a saída real no critério d. Conferir a versão final das âncoras e obter a leitura independente de I1 antes de fechar c. Esta sessão somente leitura não executou a suíte de fixtures nem materializou os arquivos.

## Incrementos

A tabela executável vive em `checkpoint.md`. A revisão conjunta com o [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido em `/home/joruge/.codex/skills/ponytail/SKILL.md`, manteve os dois incrementos pedidos. I1 compartilha o ramo de criação da configuração e os fixtures de preflight. I2 compartilha uma revisão textual do diff. Foram retirados do desenho um segundo caminho de descoberta, um novo sensor de prosa, um Check por frase, um novo verbo e qualquer migração de configuração.

### Fechamento dos itens da campanha

| Título exato no TODO.md | Incremento |
|---|---|
| O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test` | I1 |
| O `sdd install` deixa vazio o `READ_EXTRA` que o `sdd preflight` pede logo em seguida | I1 |
| O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo | I2 |

EXEC commita primeiro o conserto, com mensagem em português explicando o motivo. A seguir insere `RESOLVED by <SHA-do-conserto>` no corpo dos itens correspondentes, antes da proveniência e sem linha extra, preserva os títulos e commita o recibo. Respeitar os limites de `templates/todo.pt-BR.md`. O Commit no checkpoint identifica o conserto. Registrar no `20-handoff-exec.md` o título exato, ID, SHA do conserto, SHA do recibo e resultado do Check. Atualizar o checkpoint por último.

Conferir com `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` e `nice -n 10 bash tests/check-todo.sh --anchors TODO.md`. A prova de fechamento usa a receita `Check for closing a TODO item` do `agents/sdd-planner.md` do runtime, com `TODO.md`, os dois SHAs do handoff, o título exato e o Check funcional do incremento convertido em verificação de saída e rc. Exigir `resolved` e rc 0 por item. Conferir o snapshot do recibo com `git show <recibo>:TODO.md`, o marcador no item correto e a ancestralidade conserto → recibo → HEAD. Uma remoção sem recibo, hash desconhecido ou de outra história, marcador no vizinho e reabertura sem marcador invalidam o fechamento. A limpeza posterior conserva a prova pelo recibo. Não apagar itens nem reduzir a catraca neste lote.

### I1 — Gerar TEST_CMD e READ_EXTRA na primeira instalação

**O quê:** fazer o install produzir um comando executável com os scripts declarados e semear as autorizações iniciais decididas no grill.

**Onde:** EXEC em `bin/sdd`, `tests/check-preflight.sh`, `config/starter.conf`, `config/schema.md` e `TODO.md`. Ajustar `tests/check-mutation.sh` somente se a alteração invalidar uma sabotagem já existente. EXEC entrega a proposta protegida em `docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/anatomy-proposal.md`. DOCS incorpora a proposta em `45-docs.md` e registra o resultado em `KAIZEN_LOG.md`. Não editar `.claude/rules/` diretamente.

**Como (TDD):**

1. Começar por `tests/check-preflight.sh`. Reutilizar `node_target`, as árvores descartáveis de `RXF`, o registro de plugins e as asserções existentes. Criar uma asserção agrupada com a descrição exata `install uses declared Node gates and seeds preflight reads`. O sucesso dessa asserção exige os dois resultados principais da configuração gerada. Os controles adicionais também precisam passar para o sensor devolver rc 0. Executar `nice -n 10 bash tests/check-preflight.sh` antes do conserto e registrar o vermelho comportamental, distinto da ausência inicial da asserção.
2. Montar o caso histórico com `bun.lock` e scripts `lint`, `build`, `dev`, sem `test`. Esperar exatamente `bun run lint && bun run build`. Incluir o caso com `bun.lockb` e `test` para provar `bun run test`, sem chamar o test runner nativo de Bun por engano. Cobrir `pnpm-lock.yaml` e `yarn.lock` com scripts presentes, npm sem esses lockfiles, apenas `test`, a cadeia inteira e um manifesto com apenas scripts alheios ao gate. Não instalar gerenciadores nem rodar scripts reais dos projetos.
3. Preservar a ordem `lint`, `typecheck`, `build`, `test`. Em `node_test_cmd`, selecionar uma vez o gerenciador pelo primeiro lockfile reconhecido na ordem indicada pelo tópico, Bun (`bun.lock` ou `bun.lockb`), pnpm, Yarn e por fim npm. Usar invocação explícita do script em Bun, os comandos do gerenciador em pnpm e Yarn, e conservar `npm run <script>` e `npm test` para npm. Juntar somente termos presentes com ` && `. Não emitir separador inicial ou final. Testar `scripts.test` pela chave exata e por valor de script utilizável. `test:arch` não equivale a `test`. Manter a lista auxiliar de `node_gate_scripts` compartilhada com o aviso do preflight, sem introduzir uma nova obrigação para configurações manuais.
4. Quando nenhum termo for utilizável, escrever `TODO` e dizer ao responsável que configure `TEST_CMD`. Quando `node_manifest_unread` indicar jq ausente ou JSON ilegível, conservar o diagnóstico específico e deixar `TODO`, pois não há prova dos scripts. Corrigir o aviso atual que promete um `npm test` inventado. Verificar que o preflight acusa a pendência pelo ramo de configuração ausente. Preservar a precedência de `package.json` sobre outro manifesto. Ajustar a fixture multi para declarar explicitamente `test` se continuar esperando `npm test`, mantendo o controle separado para o manifesto sem scripts. Atualizar o caso sem jq e a asserção de manifesto inválido sem afrouxar o teste que diferencia falha real de scaffold ausente.
5. No ramo de criação de `cmd_install`, usar o mesmo percurso de `phase_skills_check` para coletar as entradas. Acrescentar a modalidade de instalação ao ponto de decisão já existente. Reutilizar `phase_skills_wanted`, `skill_findable`, `plugin_install_paths`, `read_rules_cover` e `skill_read_entry`. Não executar `cmd_preflight`, iniciar sessão, analisar o texto dos avisos nem duplicar a busca. Inicializar os dados das fases a partir dos valores efetivos do starter novo, evitando variáveis indefinidas sob `set -u`. O starter desliga Jira e interface. O ramo Codex que usa `codex_skill_file` não deve receber concessões inventadas do cache Claude.
6. Coletar somente entradas necessárias, únicas e de leitura, com a gramática existente `read_extra_dir_ok` aplicada ao caminho absoluto antes da escrita. Preservar o `$HOME` literal produzido por `skill_read_entry`, o pai do plugin sem versão e o tratamento de links e alvos. Nenhum caminho inválido, fragmento de shell ou diretório genérico entra na configuração. Usar `sed_replacement` na substituição do valor do starter. A função que publica o resultado no shell chamador é chamada diretamente, para não perder o estado em subshell. Mostrar as entradas gravadas. Manter aviso com a causa para skill ausente, instalação quebrada ou destino que a gramática não permite. Não anunciar como pendente uma entrada coberta pela configuração que acabou de ser gerada.
7. Provar o diferencial com um HOME fictício fora do repo, contendo registro de `codereview` e uma cópia antiga concorrente. A entrada gravada deve coincidir com a recomendação do preflight no controle sem cobertura. No alvo novo, o preflight deixa de pedir a entrada e continua encontrando a skill. Conferir também ausência, instalação quebrada sem substituição indevida pelo cache, caminho recusado e configuração pré-existente. Comparar a configuração preservada byte a byte após nova instalação, inclusive com `--force`. As vozes `preflight` e `run`, seus avisos e suas recusas continuam funcionando. Aproveitar os controles existentes para esses ramos.
8. Atualizar somente as explicações do starter e do schema que descrevem os dois valores gerados. Manter o restante da configuração e o fluxo de outros manifestos. Preparar em `anatomy-proposal.md` a redação exata da atualização de `§2` da anatomia sobre a autorização inicial, com o destino `.claude/rules/anatomia-do-agente.md`, localização e linha anterior única para cada trecho. A pessoa autorizada pode aplicar pelo PR. DOCS leva a proposta para a seção marcada de `45-docs.md`. Registrar como aplicada somente depois da conferência no commit real.
9. Depois de modificar `bin/sdd`, reancorar no mesmo incremento os itens atingidos pelo deslocamento. Conferir em especial `npm test` do item resolvido, `READ_EXTRA` no starter, `PHASE_ENGINE`, `_pf_dirty_msg`, `KIT_THIRD_PARTY_SKILLS`, `approval_check_changes` e `close_return_home`. Trocar a referência do item de Node pelo símbolo estável `node_test_cmd` se a linha antiga deixar de identificar o conserto. Medir novamente as posições após o diff. Preservar os outros textos e títulos.
10. Rodar em sequência `bash -n bin/sdd`, `nice -n 10 bash tests/check-preflight.sh`, os controles de TODO e a suíte do kit. Confirmar o valor gravado na configuração, os diagnósticos corretos e as permissões realmente concedidas. Em caso de mutante novo ou ajustado, aplicar somente a prova dirigida descrita acima.

**Check:** célula I1 de `checkpoint.md`. Esperado `0 1`, sensor íntegro verde e uma única aprovação da asserção agrupada. A linha nova não existe no HEAD de planejamento. Medir o resultado integral com o `--red` do relay antes da aprovação e o vermelho das fixtures antes de editar a lógica.

**Sensor durável:** `tests/check-preflight.sh` já integra `tests/run-all.sh`. Conservar os testes de leitura e validação existentes. Não criar uma suíte paralela.

**Reversível por:** reverter os commits do incremento e seus recibos. A reversão do instalador não reescreve arquivos de projetos já instalados. Registrar esse limite na ADR e na documentação.

### I2 — Orientar a aplicação da DOCS no PR e atualizar a skill do worker

**O quê:** corrigir a instrução de aplicação e os dois textos autorizados do worker, sem lógica nova.

**Onde:** EXEC em `templates/pr-body.md`, `agents/sdd-publisher.md`, `docs/pipeline.md`, `skills/sdd-worker/SKILL.md`, `skills/sdd-worker/CHANGELOG.md` e `TODO.md`. O espelho `.claude/agents/sdd-publisher.md` só é sincronizado pela instalação autorizada do kit desta worktree. DOCS confere a documentação entregue e registra a prova em `45-docs.md`.

**Como (TDD):**

1. Reexecutar a célula I2 no disco deixado por I1. Ela deve continuar vermelha. A linha de base é o SHA completo do checkout de planejamento, anterior a ambos os incrementos. I1 mantém os cinco destinos de I2 intactos. Conferir visualmente o trecho do modelo que ainda termina após a instrução de aplicar.
2. Em `templates/pr-body.md`, completar a própria linha `- [ ] ⛔` com a instrução de que, depois de aplicar e commitar os trechos, a pessoa troca o `Status` da linha correspondente de `45-docs.md` por `✅` e registra o hash do commit em `Evidence`. Conservar o documento junto do símbolo no corpo do PR e preservar os trechos citados após a aplicação. A instrução não manda escrever texto extra na célula de status.
3. Em inglês, atualizar o exemplo da mesma linha em `agents/sdd-publisher.md` e a explicação da DOCS em `docs/pipeline.md`. Manter a regra de retenção da proposta e a prova independente do merge delegado. Não modificar `docs_checklist_rows`, `gate_DOCS`, `gate_PR`, o worker ou seus parsers.
4. Em `skills/sdd-worker/SKILL.md`, alterar somente `description` para anunciar também a consulta de status de uma missão avulsa. Conservar as capacidades de campanha e o procedimento existente. Em `skills/sdd-worker/CHANGELOG.md`, adicionar uma entrada datada de 2026-12-28, em inglês, resumindo a L7e. Cobrir o estado real do PR no fim do run e a necessidade de `pr-ready` para declarar prontidão, o sim explícito do dono antes de `sdd close`, a união exclusiva da linha F6 quando preserva fatos e pendências de ambos os lados, o registro fora do checkout guardado durante a corrida com reconciliação posterior e a resposta verificada ao único achado de bot já fechado sem reabrir o thread. Manter a exigência de conserto confirmado e do autor autenticado. Não alterar `commands/sdd-worker.md`.
5. Conferir diferenças dos agentes antes da sincronização. Usar `./bin/sdd install --force` desta worktree para adotar a fonte gravável do publisher e conferir `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md`. Nunca usar `cp` ou edição direta no espelho. Não incorporar divergências alheias. Se o harness impedir a instalação autorizada, registrar o bloqueio com o comando e o diagnóstico, sem dar o incremento por concluído.
6. Revisar o diff dos cinco arquivos em conjunto e o espelho. Simular a leitura de uma proposta aplicada no checklist já existente, com `✅` sozinho em `Status` e um commit em `Evidence`. Confirmar que o exemplo mantém o nome do documento e a proposta no PR. A inspeção semântica é responsabilidade de EXEC e REVIEW. A célula só comprova a entrega nos destinos e a igualdade do espelho. Não adicionar testes de prosa nem uma regra por frase.
7. Preservar o título do item da DOCS e atualizar as referências de direção ao publisher e ao pipeline quando necessário. Revalidar as âncoras depois de I1 e I2. Registrar o recibo do conserto, verificar `git diff --check` e executar a suíte em `nice` antes da conclusão.

**Check:** célula I2 de `checkpoint.md`. Antes do trabalho, `0 0 0`. Esperado `0 5 0`, representando sucesso do diff, cinco fontes modificadas e espelho idêntico. Nenhum conteúdo em Markdown é interpretado pelo Check.

**Sensor durável:** manter os gates e sensores atuais do checklist, do idioma e das cópias instaladas. A verificação semântica da instrução e da nota histórica é leitura do diff. A experiência da L7e demonstrou o custo de tentar transformar essa prosa em gramática executável. Não acrescentar sensor para esse texto.

**Reversível por:** reverter o conserto textual e o recibo correspondente e sincronizar o publisher pela mesma instalação autorizada. I1 permanece válido.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Um projeto sem teste recebe aprovação aparente ou perde um gate declarado | média | Construir a cadeia apenas com scripts declarados, manter a ordem e usar a pendência explícita quando não houver comando verificável. Conservar a causa de manifesto ilegível. | I1 |
| Uma entrada descoberta concede leitura ampla ou torna a configuração impossível de carregar | média | Restringir às fases habilitadas, à instalação correta e à gramática existente. Preservar o arquivo anterior e avisar sobre entradas recusadas. | I1 |
| A instalação e o preflight divergem depois de uma atualização de plugin | média | Manter uma única busca, a identidade do plugin e o diretório sem versão. A configuração existente permanece sob controle do projeto. | I1 |
| Uma instrução de aplicação ambígua provoca outra sessão DOCS ou remove a prova do PR | média | Aplicar a mesma orientação nos três destinos e revisar o exemplo completo, mantendo o hash na evidência e a proposta no PR. | I2 |
| Mudanças meramente formais passam pelo Check dos documentos | baixa | A REVIEW lê o diff dos cinco destinos e confere os cinco fatos da L7e no roteiro. O Check estrutural tem esse limite declarado. | I2 |

## Verificação end-to-end

1. Para I1, executar a instalação real do kit em fixtures descartáveis e inspecionar `.sdd/config.sh`. O caso histórico de Bun produz `bun run lint && bun run build`. Sem scripts produz `TODO` com aviso e a recusa de configuração no preflight. Com plugin resolvido, o caminho gravado coincide com a recomendação anterior e o aviso de falta de cobertura desaparece. A configuração prévia continua idêntica em nova instalação.
2. Para I2, ler a orientação que uma pessoa recebe em `templates/pr-body.md` e compará-la com o publisher e o pipeline. Conferir a separação de `Status` e `Evidence`, a proposta mantida, a descrição da skill e a entrada da L7e. Confirmar a igualdade da fonte e do espelho e a ausência de mudanças nos gates.
3. Com os incrementos concluídos e a árvore limpa, rodar `nice -n 10 bash tests/run-all.sh` e exigir rc 0. Depois, no mesmo commit, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$m/checkpoint.md"`, exigindo os dois Checks verdes. Rodar `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` e `nice -n 10 bash tests/check-todo.sh --resolved TODO.md`. Conferir os três títulos, commits e recibos. Registrar os resultados no handoff da EXEC.
4. Manter a rota normal de QA para a interface de linha de comando. Na DOCS, registrar o antes/depois medido em novo bloco `## ` de `KAIZEN_LOG.md`, citando `20261228-l7f-install-e-marca-aplicada-da-docs` por inteiro em linha nova. Levar a proposta protegida de anatomia ao checklist e ao PR, com trechos e localizações exatos. Manter a responsabilidade de aplicação com a pessoa autorizada. Não declarar aplicação sem o commit correspondente.
5. A campanha conserva a regra de uma suíte por vez e posterga a mutação completa até a rodada final. O worker revalida as permissões e os demais gates da campanha. O lote não inclui publicação ou merge pelo planner.
