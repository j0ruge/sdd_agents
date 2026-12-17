---
missao: 20261216-l6j-incremento-longo
data: 2026-12-16
---

# Plano — Respeitar a responsabilidade do operador antes de abrir EXEC

## Contexto verificado (não re-descobrir)

- `git branch --show-current` → `codex/l6j-incremento-longo`. `git rev-parse --short HEAD` → `2bdbc6b8`.
- `rg -n '^[|] L6[ij] ' /home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → linhas 60 e 61, L6i seguida de L6j, um item cada. A execução da L6j sucede o fechamento e o espelho da L6i. A ordem na fila não é prova de que o pós-merge ocorreu.
- `rg -n 'Um incremento que roda por quase 1 h' TODO.md` → `230`, item da #376. `cat /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6j-plan-input.md` → relato de I8 das 16:11 às 16:57; dez minutos é o caso motivador padrão, sujeito à configuração do harness.
- `rg -n '^disallowedTools:|^The .*first.*pending' agents/sdd-executor.md` → linha 7, `ScheduleWakeup, Monitor, Agent, ListAgents`, e linha 34, primeira `pending` de cima para baixo. `rg -n '^checkpoint_rows\(\)|^gate_EXEC\(\)|git merge-base --is-ancestor "\$commit"' bin/sdd` → 626, 1672 e 1717. O leitor já entrega ID, título, Check, Status e Commit na ordem da tabela. O gate verifica a célula `done`, o objeto Git e sua ancestralidade antes de publicar a contagem de pendentes.
- `rg -n 'run_phase "\$phase"' bin/sdd` → 11620, primeira sessão de `run`; 11754, retry interno; 12044, sessão de `retry`. `sed -n '11308,11316p;12010,12018p' bin/sdd` → `--phase` pode pular a derivação em `run`; `retry` deriva a fase. A invocação pública para testar a terceira porta é `sdd retry <missão>`.
- `rg -n 'gate state machine' tests/run-all.sh` → linha 375 chama `tests/check-gates.sh`. `rg -n '^# Jidoka:|^pass\(' tests/check-gates.sh` → linha 522 descreve a parada antes da sessão e linha de `pass()` mostra o formato de asserção. Esse fixture é a referência local para a prova.
- `rg '^(DEFAULT_BRANCH|OUTPUT_LANG|JIRA_ENABLED|ADR_CHECK|TEST_CMD)=' .sdd/config.sh` → `main`, `pt-BR`, `false`, `block` e `tests/run-all.sh`, respectivamente. A superfície do runner, dos agentes e dos testes usa inglês. Handoffs, templates e commits deste projeto usam português.

## Arquitetura da mudança

**Decisão proposta para ADR.** Persistir a responsabilidade do operador como prefixo literal `[operator]` seguido de espaço no início do título normalizado pelo leitor atual. A informação precisa sobreviver do PLAN à retomada por outro processo. Um campo fora da tabela exigiria associação pelo ID. Um novo Status misturaria responsável e andamento. Uma duração interpretada pelo runner dependeria de configurações da máquina que podem mudar. A escolha pertence ao planner, que documenta o comando, a duração nominal, a janela aplicável e o Check reproduzível. O relay aloca a ADR pelo fluxo `sdd adr new --slug operator-owned-increment --spec docs/handoffs/20261216-l6j-incremento-longo/00-missao.md` antes da aprovação e transporta esta decisão para o corpo. O escopo é a rodada necessária durante EXEC; atividades exclusivas de pós-merge seguem nas pendências humanas.

Percorrer as linhas já devolvidas por `checkpoint_rows`. Considerar a primeira `pending` ou `doing` em ordem física. Um marcador no meio do título ou na célula Check é texto comum. Se a primeira linha for comum, a execução segue a regra vigente. Se for do operador, uma única decisão de admissão de EXEC produz o motivo com ID, o caminho para o comando e a instrução de retomada. Usar o mecanismo de parada do runner antes de comprar sessão ou registrar uma sessão/intervenção fictícia. O CLI fala inglês. A derivação continua em EXEC enquanto há trabalho pendente.

Preservar a precedência de `blocked`, das células inválidas e das recusas já existentes. Aproveitar a leitura e a validação do `gate_EXEC`; qualquer dado publicado para orientar o despacho deve ser limpo a cada avaliação e só valer após validação. Cobrir a volta derivada, a volta forçada, o retry explícito e o ponto em que um retry interno poderia comprar outra sessão. A projeção `--dry-run` continua sem efeitos. Quando todas as linhas estiverem concluídas, o gate ainda exige os artefatos e a suíte de EXEC.

**Fechamento de uma linha do operador.** O operador segue o comando descrito no 01, executa um Check rápido sobre o resultado e escreve `record-<ID>.md` na pasta da missão com data, comando, rc, resultado observado e referência ao artefato. Commita o registro, atualiza e salva o checkpoint com `done` e o SHA alcançável do registro, e retoma com `sdd run <missão>`. O runner mantém a validação Git existente. A verificação do conteúdo do registro é responsabilidade do operador. O Check pode ser repetido pela REVIEW sem disparar a rodada longa.

## Incrementos

Revisão com a Ponytail original `DietrichGebert/ponytail`, lida em `~/.codex/skills/ponytail/SKILL.md`. Reunimos a declaração pelo planner, o despacho e a prova em I1: isolados, o marcador ficaria sem consumidor ou a guarda sem produtor. O checkpoint desta missão contém apenas trabalho curto do executor. A linha longa pertence ao fixture.

### I1 — Respeitar a vez do operador nas portas de EXEC

**O quê.** Entregar o contrato acima e uma regressão de terminal que observa a fronteira real de abertura de sessão. Sem dependências novas.

**Onde.** EXEC altera `bin/sdd`, as fontes `agents/sdd-planner.md` e `agents/sdd-executor.md` na seção de seleção, e `templates/checkpoint.md`. Sincroniza os espelhos pela instalação documentada `sdd install --force` no checkout da missão, conferindo o diff. Preservar integralmente o frontmatter de capacidades. O fluxo `/sdd-plan` já remete ao planner; manter a regra na fonte. EXEC cria `tests/check-operator-increment.sh`, registra-o em `tests/run-all.sh` e acrescenta a mutação focada em `tests/check-mutation.sh`. DOCS atualiza `docs/failure-modes.md` e `KAIZEN_LOG.md` com a saída observada. Registrar `RESOLVED by <sha>` no item existente de `TODO.md` após obter o commit da correção. Conferir as âncoras afetadas com `tests/check-todo.sh --anchors TODO.md`; manter a do item da #376 sobre `disallowedTools` e reancorar neste incremento as que a edição deslocar. A baixa definitiva cabe ao pós-merge.

**Como (TDD).** Primeiro, escrever o teste a partir do fixture da máquina de estados. Usar repositório Git e estado do runner temporários e isolados, configuração local do fixture com `TEST_CMD=true`, pager inerte e substituto do CLI que registra cada chamada de sessão, o incremento atendido e o rc. Separar sondas de versão das chamadas de sessão. Chamar o `bin/sdd` real e impor um timeout curto por invocação; timeout ou falha de preflight são falhas do teste. O stub nunca chama um modelo. Antes da correção, registrar no terminal a chamada indevida quando o operador está na vez. Só depois alterar o runner.

1. Preparar missão aprovada com três linhas `pending`: I1 comum, I2 `[operator] Rodar a bancada`, I3 comum. No plano do fixture declarar duração nominal de 45 min; usar `printf '%s\n' ok` como operação imediata e um Check que lê o resultado. Não aguardar a duração declarada. Controlar cada sessão permitida com o stub e, onde couber, usar `--max-phases 1`.
2. Executar `run` com I1 na vez. Observar exatamente uma chamada para I1, seu commit alcançável e I2/I3 intocados. Com I2 na vez, rodar separadamente `run <missão>`, `run <missão> --phase EXEC` e `retry <missão>`. Cada um devolve 3, informa I2, `01-plano.md` e `sdd run`, mantém os bytes da tabela e acrescenta zero chamadas de sessão. Repetir com I2 `doing`. Comparar a contagem antes e depois de cada porta e examinar a mensagem para distinguir outras causas de rc 3.
3. Simular o operador: executar o comando inerte, verificar a saída e commitar `record-I2.md` no fixture. Exercitar `done` sem SHA, SHA malformado, objeto ausente e commit existente fora da história. Nenhum libera I3; a razão deve identificar a evidência inválida, inclusive pela porta forçada. Restaurar `done` com o SHA do registro. Retomar `run` e observar exatamente uma chamada nova para I3. Inserir também duas linhas consecutivas de operador: após a primeira prova válida deve ser nomeada a segunda, com zero novas sessões.
4. Reusar as regressões de checkpoint sem marcação, `blocked`, célula malformada, suíte e handoff ausente. Conferir que uma palavra `operator` em outra posição não transfere responsabilidade. Registrar no handoff os comandos e a saída red/green, com rc e contagens por porta. A prova de QA é esta jornada de terminal.

**Check.** `bash tests/check-operator-increment.sh >/dev/null 2>&1; echo $?` → `0`. No HEAD de planejamento imprimiu `127`, pois o sensor ainda não existe. Essa medida distingue a entrega; a prova comportamental red é o teste novo executado contra o runner anterior, antes da edição de `bin/sdd`.

**Sensor durável.** O script focado executa os casos pela CLI, falha se qualquer asserção falhar e roda na suíte regular. Incluir mutação que retire a proteção da entrada de sessão e provar que o caso correspondente morre pela asserção correta com `tests/check-mutation.sh --only <slug-do-mutante> check-operator-increment.sh`. Se houver guardas independentes por porta, sabotar cada uma. Usar `tests/check-mutation.sh --anchors` para a regressão barata de âncoras.

**Reversível por.** Reverter os commits de I1 em conjunto. Antes de operar um kit anterior, o operador confere se há missão em voo com `[operator]`, pois aquele runner trataria o título como texto comum.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| I2 posterior impede I1 ou o runner salta de I2 para I3 | Média | Manter a ordem física e exigir o traço I1, espera em I2, I3. Prova comportamental pendente do fixture. | I1 |
| Uma porta abre sessão ou reutiliza decisão de uma volta anterior | Média | Proteger a admissão compartilhada, reavaliar na retomada e comparar o contador por entrada. Prova pendente em EXEC. | I1 |
| Um SHA ruim libera a próxima linha ou a espera mascara Jidoka | Média | Manter as recusas do gate antes da decisão sobre o responsável. Exercitar os dois motivos separadamente. | I1 |

## Verificação end-to-end

No aceite, a partir da raiz, usar `m=docs/handoffs/20261216-l6j-incremento-longo`, executar `tests/check-checkpoint.sh --check "$m/checkpoint.md"`, `tests/check-checkpoint.sh --red "$m/checkpoint.md"` e `tests/check-checkpoint.sh --risks "$m"`. Esperar rc 0 nos três e I1 vermelho. Em PLAN, a tabela em memória passou em `--check`, mas o descritor em `/proc` impediu que `--red` identificasse a worktree (rc 95). O relay valida os arquivos materializados e a ADR pelo gate normal.

Em EXEC e QA, executar `bash tests/check-operator-increment.sh` sem suprimir saída para guardar a prova. Exigir por porta o ID, o rc e a variação de chamadas, além da retomada real no Git temporário. Rodar `bash tests/check-gates.sh` e a suíte configurada `tests/run-all.sh` no fluxo regular, com rc 0. A REVIEW reconfere o Check no SHA revisado. O catálogo integral fica para o fechamento.
