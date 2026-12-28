---
missao: 20261228-l8b-runner-sensores-e-chapeus
data: 2026-12-28
---

# Plano — Runner, sensores e chapéus

> **Teste de autocontenção:** uma sessão nova com os três artefatos, o checkout e o contrato de `sdd-executor` fornecido pelo kit consegue começar em `anchor_scan`, reproduzir a falha de I1 e executar seu Check. A sessão independente ainda deve confirmar isso sobre o rascunho materializado. Não pressupor memória da conversa.

## Contexto verificado (não re-descobrir)

- Raiz de trabalho `/home/joruge/repos/sdd_agents-l8b`. `git branch --show-current` → `feat/20261228-l8b-runner-sensores-e-chapeus`. `git rev-parse HEAD main` → `0f34864a4459f77820ad8522a71ef50a549890d2` nas duas linhas. `git --no-optional-locks status --short` e `git diff --name-only main -- bin tests agents templates TODO.md` → sem saída. A releitura nesta árvore corresponde à `main` local.
- `grep -E '^(TEST_CMD|DEFAULT_BRANCH|JIRA_ENABLED|OUTPUT_LANG|ADR_CHECK)=' .sdd/config.sh` → `tests/run-all.sh`, `main`, `false`, `pt-BR` e `block`, respectivamente. `git --version`, `bash --version`, `jq --version` e `python3 --version` → Git 2.43.0, Bash 5.2.21, jq 1.7 e Python 3.12.3.
- `sed -n '62,75p;82,92p;122,156p;169,204p;227,233p' TODO.md` → os treze títulos e incidentes da tabela de dimensionamento. `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → `35 measured, 0 off target`. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → sem registros, rc 0.
- `sed -n '3167p;3264p;3414p;3437p' tests/check-todo.sh` → `tests/check-todo.sh:3167` abre `anchor_scan`, `tests/check-todo.sh:3264` contém a projeção que já trabalha com objetos Git, `tests/check-todo.sh:3414` inicia o baseline e `tests/check-todo.sh:3437` atribui `ANCHOR_BASE_OVERRIDE` ao topo da árvore atual. A cópia histórica do TODO acaba lendo os alvos presentes.
- `sed -n '201p;258p;521p;1118p' tests/check-checkpoint.sh` → `tests/check-checkpoint.sh:201` descreve a restrição, `tests/check-checkpoint.sh:258` abre os limites da marca, `tests/check-checkpoint.sh:521` e `tests/check-checkpoint.sh:1118` situam a detecção de mesclas e o tratamento das capturas. O cabeçalho omite cor e repetição de IDs.
- `sed -n '664p;1049p;1892p;1894p;6766p;6943p' bin/sdd` → `bin/sdd:664` lê linhas do checkpoint, `bin/sdd:1049` seleciona loopback para o comando de teste, `bin/sdd:1892` devolve pendências antes de `bin/sdd:1894` executar a suíte, `bin/sdd:6766` restringe a permissão da sessão à QA e `bin/sdd:6943` escreve no pipeline a fase executada com agente, sessão, rc e log.
- `sed -n '8189p;8695p;8708,8714p;8846p;8876p;8943p' bin/sdd` → `bin/sdd:8189` abre o preflight. `bin/sdd:8695` roda o comando, `bin/sdd:8708` publica o verde real e `bin/sdd:8709` separa o manifesto inexistente. `bin/sdd:8846` limita o bloco a Claude, `bin/sdd:8876` reprova cópia divergente e `bin/sdd:8943` reprova a árvore suja.
- `sed -n '4443p;4460p;9980p;10031p;12139p;12243p' bin/sdd` → `bin/sdd:4443` orienta a resolver sobras antes da edição, `bin/sdd:4460` injeta os avisos no boot, `bin/sdd:9980` e `bin/sdd:10031` situam `session_leftovers` e a lista limitada; `bin/sdd:12139` e `bin/sdd:12243` situam a reavaliação pós-sessão e o retry condicionado ao progresso. A repetição imediata de sessão não é garantida em toda falha.
- `sed -n '343,359p' commands/sdd-worker.md` → `commands/sdd-worker.md:353` exige a linha de verde no lançamento Codex do kit. `sed -n '1592,1603p;1633,1643p' bin/sdd-worker` → `bin/sdd-worker:1593` situa `ci_clean_head`, que reprova checkout sujo na validação de revisão. `sed -n '698,709p' tests/check-codex-runner.sh` → `tests/check-codex-runner.sh:704` cobre a recusa de preflight sujo.
- `sed -n '10311p;10791p;11067p;11185,11186p;11283,11290p;11313,11316p' bin/sdd` → `bin/sdd:10311` chama `adr_check_link` uma vez, `bin/sdd:10791` permite o stub `Spec` com TBD sem `--spec`, `bin/sdd:11067` abre o inventário singular e `bin/sdd:11284` repete a guarda depois do aceite. `sed -n '247p;274,276p' bin/sdd-plan-anchors.py` → `bin/sdd-plan-anchors.py:247` recebe uma tripla interna e `bin/sdd-plan-anchors.py:275` a consome como única.
- `sed -n '15089p;15107p;15121p;15164p;15215p' bin/sdd` → `bin/sdd:15089` abre `close_return_home`, `bin/sdd:15107` retorna na falha do checkout antes da listagem em `bin/sdd:15121`, `bin/sdd:15164` abre o leitor de resoluções e `bin/sdd:15215` resolve a missão antes da atualização da base.
- `sed -n '9057p;9225p;15732,15734p;15769p;15777p' bin/sdd` → `bin/sdd:9057` contém `KIT_THIRD_PARTY_SKILLS`, `bin/sdd:9225` situa o health e `bin/sdd:15733` restringe `fix_places_note` a REVIEW e QA. `bin/sdd:15769` aplica o limiar de dois IDs distintos e `bin/sdd:15777` pede explicação no relatório. `sed -n '8012,8022p' tests/check-autonomy.sh` → `tests/check-autonomy.sh:8017` conserva uma expectativa que exclui o EXEC.
- `sed -n '358,370p' README.md` → `README.md:358` inicia a lista de uso de terceiros, com sete grupos de projetos. `sed -n '296,301p' config/schema.md` → `config/schema.md:299` distingue o comando do runner das permissões das sessões. `git log -1 --format=%ct --grep='^chore(deps): conferir versões de terceiros$'` → sem registro de conferência com esse assunto.
- `sed -n '359p' agents/sdd-planner.md`, `sed -n '128p' agents/sdd-executor.md` e `sed -n '139p' agents/sdd-qa.md` → `agents/sdd-planner.md:359` restringe a leitura aos três arquivos, `agents/sdd-executor.md:128` exemplifica a sabotagem e `agents/sdd-qa.md:139` usa o esperado não executável. `grep -n 'Before a third fix' agents/sdd-*.md` → a orientação já existe no planner, executor, reviewer e QA.
- `sed -n '270,292p;318,326p' bin/sdd-plan-codex` → `bin/sdd-plan-codex:270` recompõe as decisões a partir dos recibos do relay e `bin/sdd-plan-codex:318` situa o prompt da leitura independente. A correção da primeira resposta e a decisão final de loopback também estão fora da seção recomposta.
- `git show --stat --oneline cf1f794b` e `sed -n '404,424p' tests/check-codex-runner.sh` → já há a infraestrutura de loopback dos comandos do runner. `git log -1 --oneline -S 'fix_places_note' main -- bin/sdd` → `c67c3b67` introduziu a função. A leitura das implementações e dos respectivos probes não encontrou um commit com teste que já resolvesse integralmente qualquer dos treze itens. Permanecem os treze, com o aceite de loopback revisto pelo dono.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor tests/check-todo.sh:3167
sdd:plan-anchor tests/check-todo.sh:3264
sdd:plan-anchor tests/check-todo.sh:3414
sdd:plan-anchor tests/check-todo.sh:3437
sdd:plan-anchor tests/check-checkpoint.sh:201
sdd:plan-anchor tests/check-checkpoint.sh:258
sdd:plan-anchor tests/check-checkpoint.sh:521
sdd:plan-anchor tests/check-checkpoint.sh:1118
sdd:plan-anchor bin/sdd:664
sdd:plan-anchor bin/sdd:1049
sdd:plan-anchor bin/sdd:1892
sdd:plan-anchor bin/sdd:1894
sdd:plan-anchor bin/sdd:6766
sdd:plan-anchor bin/sdd:6943
sdd:plan-anchor bin/sdd:8189
sdd:plan-anchor bin/sdd:8695
sdd:plan-anchor bin/sdd:8708
sdd:plan-anchor bin/sdd:8709
sdd:plan-anchor bin/sdd:8846
sdd:plan-anchor bin/sdd:8876
sdd:plan-anchor bin/sdd:8943
sdd:plan-anchor bin/sdd:4443
sdd:plan-anchor bin/sdd:4460
sdd:plan-anchor bin/sdd:9980
sdd:plan-anchor bin/sdd:10031
sdd:plan-anchor bin/sdd:12139
sdd:plan-anchor bin/sdd:12243
sdd:plan-anchor commands/sdd-worker.md:353
sdd:plan-anchor bin/sdd-worker:1593
sdd:plan-anchor tests/check-codex-runner.sh:704
sdd:plan-anchor bin/sdd:10311
sdd:plan-anchor bin/sdd:10791
sdd:plan-anchor bin/sdd:11067
sdd:plan-anchor bin/sdd:11284
sdd:plan-anchor bin/sdd-plan-anchors.py:247
sdd:plan-anchor bin/sdd-plan-anchors.py:275
sdd:plan-anchor bin/sdd:15089
sdd:plan-anchor bin/sdd:15107
sdd:plan-anchor bin/sdd:15121
sdd:plan-anchor bin/sdd:15164
sdd:plan-anchor bin/sdd:15215
sdd:plan-anchor bin/sdd:9057
sdd:plan-anchor bin/sdd:9225
sdd:plan-anchor bin/sdd:15733
sdd:plan-anchor bin/sdd:15769
sdd:plan-anchor bin/sdd:15777
sdd:plan-anchor tests/check-autonomy.sh:8017
sdd:plan-anchor README.md:358
sdd:plan-anchor config/schema.md:299
sdd:plan-anchor agents/sdd-planner.md:359
sdd:plan-anchor agents/sdd-executor.md:128
sdd:plan-anchor agents/sdd-qa.md:139
sdd:plan-anchor bin/sdd-plan-codex:270
sdd:plan-anchor bin/sdd-plan-codex:318
<!-- /sdd:plan-anchors-v1 -->

### Evidência externa e protótipos descartáveis

- Fila efetiva em `f=/home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `git -C /home/joruge/repos/sdd_agents rev-parse HEAD` → `0f34864a4459f77820ad8522a71ef50a549890d2`. `sha256sum "$f"` → `3460c598239c8a9707e812b0ab76af89a54ef255ec87aad2ecfc42773e2a97ab`. A seção existe no arquivo canônico em disco. `git -C /home/joruge/repos/sdd_agents show HEAD:docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md | grep -c '^#### L8b '` → `0`. A fila fornecida pelo dono é a versão em disco.
- Da raiz da missão, `sed -n '/^#### L8b /,/^#### L8e /s/^- \[ \] //p' "$f" | while IFS= read -r t; do grep -Fn -- "- [ ] **$t**" TODO.md | cut -d: -f1; done` → `82 190 176 227 149 69 169 183 131 140 122 199 62`, um resultado por título, na ordem canônica. Esses números identificam os itens apenas na base do planejamento.
- Runtime `kit=/home/joruge/.wt/sdd-runtime-l8b`. `git -C "$kit" rev-parse HEAD` → `0f34864a4459f77820ad8522a71ef50a549890d2`. Foram lidos o chapéu registrado e os três templates desse runtime. O `--check /dev/stdin` do runtime, alimentado com a tabela integral do checkpoint, imprimiu `ok    stdin: 6 row(s), 6 under the anchor rule, none blind`, rc 0. `grep -Fc` dos oito nomes novos nos respectivos sensores → zero para cada um. Essa medição preliminar não substitui `--red`.
- Histórico do `expiry_guardian`, `a=/home/joruge/repos/expiry_guardian`, `git -C "$a" rev-parse HEAD` → `770d53185a482db4a923ed1090078580d1dd28b6`. Para `h=40540f8690d47dd66c83fb731b52a979e6ffa934` e depois `h=9d6090725bed81503045aa1a47333c6c466d0891`, `git -C "$a" ls-tree "$h" -- docs/local-dev.md` → blobs regulares `89c5555f0660b600782c81693fdab41b0c663276` e `41804f338af24eb923e4711ee992fb351fff61a3`. `git -C "$a" cat-file blob "$h:docs/local-dev.md" | grep -nE '^## API do Guardian|read-validity.test.mjs'` → linhas 460 e 124 na primeira árvore, 531 e 195 na segunda. A leitura por objeto distingue os dois deslocamentos de 71 linhas sem checkout. `git -C "$a" merge-base --is-ancestor 9d6090725bed81503045aa1a47333c6c466d0891 HEAD` → rc 0.
- No mesmo checkout, `git -C "$a" show "$h":packages/frontend/DESIGN.md | grep -nF 'oito jornadas'` com `h=332b7bee7283b0c3ac4ba1905c7b3dbb53953edf` → linha 969; com `h=b9043fbb0a98a6f67aa5bb3f3735856cb15079cc` → ausente. `git -C "$a" show b20d48e4b9e7688706fa7e0814ddc5f9cff4c0d0:TODO.md | grep -A6 'Recontar as jornadas'` → o item passou a apontar o texto substituto na linha 954 e conservou `RESOLVED by b9043fb`. A solução editorial já funcionou nesse caso real.
- `git -C "$a" show "$h":docs/adr/0018-representante-e-destinatarios-da-regua.md | head -4`, com `h=772755648f4d91983c6102320f3d79d967083baa` e `h=33916cfbf13010eebcced350463f2284b5dc0de9` → o ADR 0018 passou de proposed a accepted em outro commit. Seu `Spec` nomeava `01-plano.md`. Esse caminho é controle negativo para a validação da missão, cujo vínculo correto é `00-missao.md`.
- Protótipo do descarte, sem arquivo, usando a tabela mínima por `nice -n 10 bash tests/check-checkpoint.sh --check /dev/stdin`. Célula com `o=$(bash tests/check-a.sh 2>&1); lint >/dev/null 2>&1; e=$?; a=$(grep -c '^  ok    alpha' <<< "$o"); b=$(grep -c . <<< "$l"); echo "$a $b"` → `1 of 2 pattern(s) anchored`, rc 1. Com `2>/dev/null` → rc 0. Com `2>&1 >/dev/null` → rc 1. A ordem dos redirecionamentos importa.
- Protótipo do gate em Bash, em memória. Carregar `source <(sed -n '663,736p;750,756p;1776,1928p' bin/sdd)` em subshell descartável, fornecer uma linha F1 por `checkpoint_rows` no separador do runner, SHA de HEAD, handoff de `docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs`, vínculos e resumo válidos, e substituir `run_check_cmd` por um contador com rc controlado. Variar `git status` entre vazio e `?? src/x.cs.uid`. Resultado observado com `pending`, `doing` ou `blocked` → rc 1 sem chamada de suíte. Com `done` e suíte vermelha → rc 1. Com `done`, suíte verde e árvore suja → rc 0. A última combinação prova o limite de `gate_EXEC`. A leitura do boot e de `ci_clean_head` fundamenta a saída autônoma de I3.
- O planejamento ocorreu sem gravar no checkout. Nenhuma suíte integral, simulação de push, mudança de worktree, execução real de `approve`, `close`, `health` ou instalação foi feita nesta fase. Os cenários que exigem escrita ficam nos repositórios descartáveis dos sensores durante EXEC.

## Arquitetura da mudança

A base permanece `main`. Executar na raiz da branch declarada, com `id=20261228-l8b-runner-sensores-e-chapeus`, `m=docs/handoffs/$id` e `kit=/home/joruge/.wt/sdd-runtime-l8b`. Não definir `SDD_TEST_JOBS`: a suíte já reparte o trabalho sozinha, e a corrida em série só aumenta o tempo. Usar `nice -n 10` na invocação externa de cada sensor, leitor ou suíte. Uma execução por vez. Os comandos das células conservam a forma canônica para o leitor poder compartilhar a medição. Usar Bash, Git, Python e as ferramentas já presentes. Não há dependência de Docker nesta missão.

O EXEC altera as fontes, os probes existentes e os contratos diretamente afetados. A superfície operacional do kit, inclusive mensagens, testes, agentes e documentação geral, permanece em inglês. Artefatos da missão, commits e templates em português seguem as regras do projeto. A DOCS assume a conferência final de drift e o registro K8. A REVIEW verifica as relações entre os artefatos e reproduz os controles negativos.

### Nota de dimensionamento — Ponytail original

Aplicado o [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido em `/home/joruge/.codex/skills/ponytail/SKILL.md`. Cada linha registra a necessidade, o que já existe, o menor ajuste e o corte. Os títulos são também as chaves literais dos recibos, na ordem da fila.

| Item | Incremento | Necessidade, reuso, menor mudança e corte |
|---|---|---|
| O EXEC Codex não consegue repetir o TEST_CMD que usa loopback | I6 | Precisa distinguir a recusa de socket. O gate já oferece loopback. Basta orientar o EXEC e declarar o limite. Cortados repetição, protocolo, permissão e suíte extra. |
| O `sdd preflight` trava o relançamento de uma missão que já rodou fases | I3 | Os dois relançamentos são reais. Reusar branch, missão, pipeline, checkpoint, log e sobras. Condicionar dois veredictos e o lançamento do worker. Cortados nova confirmação, flag, estado e inferência da causa pelo rc. |
| O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão | I4 | Um caso exigiu três commits. O alocador sem spec e o validador já existem. Iterar os caminhos no vínculo e no aceite. Cortados `--append`, mudança do alocador e novo campo. |
| O `sdd close` não lista as resoluções quando a base mora noutro worktree | I5 | Houve lista ausente. Já existem fetch limitado, leitor e duas provas. Consultar o objeto da base quando a volta não for possível. Cortados checkout forçado, escrita em outro worktree e novo parser. |
| Campanha em Codex acumula cópias de agente defasadas sem aviso | I3 | Seis cópias ficaram atrás. Reusar o `cmp` existente e variar a gravidade por engine. Cortados instalação automática e instalação obrigatória de Claude no Codex. |
| Ninguém confere de tempos em tempos se o que usamos de terceiros tem versão nova | I6 | Pedido direto do dono. Reusar o health, o inventário e o histórico Git da conferência. Só calcular o vencimento e avisar. Cortados daemon, cache, API, atualização e bloqueio. |
| O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora | I1 | O próprio projeto resolveu reapontando. Tornar esse passo obrigatório no ciclo de vida, no commit do conserto. Cortadas exceção por marcador e leitura do pai de cada hash. |
| O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo | I1 | Dois deslocamentos escaparam. Reusar o leitor e objetos Git para a cópia histórica. Cortados worktree auxiliar, extração integral e alteração da tolerância. |
| O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca | I2 | A medição pode aprovar casos repetidos. Declarar os limites e orientar `NO_COLOR=1` e IDs distintos. Cortados parser de Vitest e tentativa de adivinhar o nome de um caso. |
| Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê | I2 | O falso positivo foi reproduzido. Reconhecer somente o descarte seguro na ordem medida. Cortados parser geral de shell e relaxamento de outras mesclas. |
| O teste de autocontenção lê "só os três arquivos", e a sessão nova acusa o que o kit já garante | I6 | Já houve três falsos bloqueios. Fornecer o contrato vigente do executor e descrever as garantias do boot no teste. Cortados quarto artefato de plano e teste de prosa. |
| A nota de sabotagem de um `R<n>` de segredo repete o literal que ele tirou | I6 | É segurança e a nota já reprovou o scanner. Usar descrição sem literal no chapéu e ensaiar com dado sintético. Cortados scanner novo e cópia de segredo na evidência. |
| O exemplo de F no chapéu de QA passa no lint e falha ao executar o Check | I6 | O exemplo atual não executa. Trocar a célula e exercitá-la no leitor real. Cortados lint editorial e novo mecanismo de QA. |
| Pedido adicional do dono em 2026-12-28 — simplificar e refazer depois de dois consertos no mesmo lugar | I6 | O contador e a lista já existem. Incluir EXEC e mudar as instruções dos chapéus. Cortados novo contador, classificação de código, tipo de incremento, terceira rodada de remendo e parada humana. |

Estimativa de linhas de produção novas ou alteradas, fora testes e registros de missão, incluindo as orientações curtas que fazem parte do comportamento. I1 cerca de 35, I2 cerca de 22, I3 cerca de 55, I4 cerca de 58, I5 cerca de 55 e I6 cerca de 55. O corte do protocolo de loopback liberou a separação do aceite e do fechamento. Se uma fatia ultrapassar cerca de 60 linhas, voltar à função existente e retirar generalização antes de prosseguir. Não distribuir infraestrutura entre fatias para contornar o limite.

### Decisão proposta para o ADR

Há duas alterações específicas de decisão registrada. A 0008 descreve um par spec–ADR e a 0025 §3 condiciona a listagem ao retorno à base. A retomada, o aviso de dependências, a orientação do loopback e os demais ajustes conservam as decisões existentes.

O relay deve alocar uma única decisão para o contrato de aceite e fechamento desta missão, usando `sdd adr new --slug mission-approval-and-close --spec "$m/00-missao.md"` antes da leitura final. Enquanto não houver número reservado, `adr: TBD`. Preservar status proposed e preencher o corpo em inglês, conforme `CLAUDE.md`, no formato dos ADRs recentes. Conferir com `sdd adr check --mission "$id" --phase plan`.

**Contexto proposto.** Um plano com dois ADRs precisou de três commits no `expiry_guardian`. Um fechamento no `dotp-remake` deixou de listar resoluções porque o checkout principal detinha a base. Os dois casos dependem de evidência que o kit já registra.

**Decisão proposta.** Emenda à 0008 somente quanto à cardinalidade de uma missão. O campo `adr:` admite um ou mais caminhos explícitos separados por vírgula na mesma linha. Cada ADR continua ligado a uma única spec, com a mesma validação de nome, namespace, existência e retorno. O `--spec` continua recusando a sobrescrita. O aceite valida e inclui exclusivamente a missão e os ADRs declarados, em um único commit. Emenda à 0025 §3 para permitir a listagem a partir da base recém-obtida e identificada por OID quando a base local não puder ser usada. Permanecem as duas provas da §2 e a proibição de apagar itens. A consulta não autoriza mudar outro worktree.

**Alternativas descartadas.** Novo verbo de append, commits manuais de aceite, aceitação de todo o diretório de ADRs, checkout forçado e confiar em uma referência remota antiga. Todas ampliam a superfície de operação ou dispensam uma prova que já existe.

### Regras comuns de execução

1. Antes de cada fatia, medir o estado deixado pelas anteriores. Ler os símbolos apontados nos itens abertos e localizar no arquivo atual com `grep -nF`. Atualizar no próprio commit as âncoras alteradas, apagadas ou deslocadas mais de dez linhas. Rodar `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` e exigir zero fora do alvo. Os números da fila são referências da base, sem promessa de estabilidade.
2. Escrever primeiro o probe de comportamento. Executar a célula integral e observar a falha pelo comportamento antigo. Cada resultado `ok` novo só pode ser emitido depois de todas as asserções do grupo passarem. Preservar rc e quantidade de resultados na célula. Não emitir sucesso por presença de texto. Usar as fixtures descartáveis, os stubs e as convenções do sensor existente. Provar que o controle negativo falha mesmo quando as demais condições passam.
3. Reproduzir em fixture descartável, antes da alteração de produção, os caminhos de risco que exigiam escrita e não puderam ser executados no planejamento. Usar apenas repositórios de teste e remotos locais. Se a hipótese depender de ampliar o protocolo ou o escopo, cortar a hipótese e manter a recusa segura. Gravar a observação em `checkpoint-notas.md`.
4. Para scripts alterados, executar `bash -n` e o ShellCheck do kit com severidade de warning. Preservar `set -euo pipefail` e a última linha do runner. Usar `tests/check-mutation.sh --anchors` para a integridade das âncoras de mutação. Se houver mutante novo indispensável, provar apenas o mutante pelo `--only` documentado do catálogo. A rodada completa pertence ao fim da campanha.
5. Atualizar o contrato afetado em `docs/pipeline.md`, nos templates e chapéus pertinentes no mesmo commit. Para fonte `agents/*.md`, inspecionar `./bin/sdd install` e sincronizar exclusivamente pela rota documentada `./bin/sdd install --force` quando a instalação estiver autorizada para o checkout. Confirmar a igualdade com `cmp -s` e inventariar o diff. Nunca copiar ou editar diretamente `.claude/agents/`. Não adotar mudança local alheia.
6. O destino protegido `.claude/rules/anatomia-do-agente.md` recebe proposta literal do EXEC em `$m/anatomy-proposal.md`, no commit em que a seção for afetada, especialmente verificação, contexto e sandbox. Vincular a proposta ao comportamento medido pelo Check da fatia. DOCS incorpora a proposta em `45-docs.md` para aplicação no PR por quem tem a autoridade de publicação. Não atribuir ao EXEC edição direta do destino protegido.
7. A evidência do incremento pertence a `20-handoff-exec.md` e às notas, pelos mecanismos que o runner já usa. Depois do commit funcional e do recibo, atualizar a tabela por último, com SHA nu do conserto funcional. Não depender de um novo formato de estado. O executor do `sdd run` continua dono do handoff.

### Recibos dos treze itens

A tabela de dimensionamento define o título literal e o I responsável. No mesmo conjunto de commits de cada I, registrar em `20-handoff-exec.md` o título, SHA do conserto, SHA do recibo e Check funcional. O pedido extra não ganha marcador de TODO. O recibo é o commit posterior que acrescenta `RESOLVED by <sha-do-conserto>` ao item exato de `TODO.md`, dentro do teto de oito linhas e dos demais limites do arquivo. Reapontar primeiro o símbolo substituído. Não retirar o item nesta missão.

Usar a receita `Check for closing a TODO item` do `agents/sdd-planner.md` do runtime. Para cada título, `todo_file=TODO.md`, `title` igual à primeira coluna sem os asteriscos externos, `fix` e `record` obtidos da evidência nominal da EXEC, `todo_sensor=$kit/tests/check-todo.sh` e `functional_check` como array Bash que executa o Check funcional do I e exige a saída esperada e rc correto. Reusar a medição por I ao conferir vários recibos do mesmo conserto. A receita exige exatamente `resolved`, rc 0, SHA único de commit, ancestralidade do conserto ao recibo e do recibo ao HEAD, leitura de `git show <recibo>:TODO.md` e do TODO atual pelo `--resolved`. Conferir um único marcador no título certo. O Check das células mede o comportamento que sustenta cada recibo. A verificação de fechamento também é obrigatória no handoff.

Provar em cópia descartável a recusa de remoção sem recibo, marcador no vizinho, SHA inexistente, conserto de outra história e reabertura sem resolução. Depois da remoção autorizada simulada, a prova deve sobreviver no recibo. O controle pós-integração continua seguindo as provas da ADR 0025. Não transformar o sumiço do título em sinal de sucesso.

## Incrementos

A tabela executável está no `checkpoint.md`. Os rótulos novos são contratos dos probes de comportamento. Os números esperados contam simultaneamente retorno do sensor e uma única aprovação do grupo. Cada fatia é reversível pelos próprios commits, preservados os recibos e a coerência do TODO.

### I1 — Medir a âncora na árvore certa

**O quê.** Corrigir o baseline sem dispensar a validação dos itens resolvidos. Aproximadamente 35 linhas de produção.

**Onde.** EXEC em `tests/check-todo.sh`, funções `anchor_scan`, `baseline_file` e o trecho já existente de leitura de objetos da projeção. Atualizar `templates/todo.md`, `templates/todo.pt-BR.md` e a descrição do ciclo, além das âncoras dos dois itens originalmente em 169 e 183.

**Como (TDD).** Começar pelo self-test de `tests/check-todo.sh`. Abrir um grupo `rule_begin`/`rule_end` com nome `anchors use the relevant tree` e piso correspondente aos probes realmente adicionados. Num repositório temporário, commitar uma base com item válido e símbolo na linha indicada. Deslocar o símbolo mais de dez linhas sem alterar o TODO. Antes do conserto, `--anchors` detecta o erro e `--baseline` o chama de herdado. O esperado é uma violação nova. Repetir com exclusão do arquivo, símbolo removido e âncora já inválida na base. Esta última continua herdada. Exercitar ref inválida e arquivo fora da raiz sem permitir leitura externa.

Fixar a ref em um commit do repositório do TODO. Para a passagem histórica de `anchor_scan`, obter somente os arquivos designados nessa árvore, com a leitura de blob já usada na projeção. Conservar o caminho de leitura da árvore de trabalho para a passagem corrente. Evitar filtros de checkout, efeitos colaterais e resolução de link para fora da árvore. Tratar arquivo ausente como alvo ausente, erro do instrumento como erro de leitura e restaurar o contexto no retorno. Não extrair o repositório inteiro. Preservar a tolerância de dez linhas, chaves de herança e leitura de múltiplos spans.

Para o item resolvido, adotar a segunda solução expressamente prevista no TODO. Quando o conserto apaga o símbolo, a mesma alteração reaponta a âncora para o texto ou símbolo substituto que permite conferir o resultado. O marcador entra no recibo seguinte. Exercitar o item com o símbolo apagado ainda apontado, que deve falhar, e depois com o substituto correto e o marcador, que deve passar. O marcador isolado nunca dispensa uma âncora válida. Documentar o limite em ambos os templates.

**Check.** I1 do checkpoint, `tests/check-todo.sh`, saída `0 1`. O grupo deve depender de todos os cenários acima e do resultado real de `--baseline`.

**Sensor durável.** Self-test no sensor de TODO já executado por `tests/run-all.sh`. A decisão editorial é demonstrada com um item de fixture válido, sem grep sobre instruções.

**Reversível por.** Reverter os commits de I1 e respectivos recibos em ordem inversa. Preservar as âncoras que continuarem corretas após a reversão.

### I2 — Distinguir descarte de mescla

**O quê.** Retirar o falso positivo demonstrado e declarar precisamente o que a marca `✓` mede. Aproximadamente 22 linhas de produção.

**Onde.** EXEC em `tests/check-checkpoint.sh`, junto a `r2_merges`, `r2_captures` e `DECLARED LIMITS of the pass mark`, e na orientação curta de Check em `agents/sdd-planner.md`. Reapontar os itens originalmente em 131 e 140, além do item 122 e da âncora de `may_be_absent` se a edição do planner os deslocar.

**Como (TDD).** Reproduzir a célula descartável do contexto. O grupo `null discard keeps real merges guarded` deve falhar primeiro no descarte de stdout seguido de duplicação de stderr. Manter verdes os controles de captura limpa e descarte simples. Exigir reprovação da ordem inversa, de uma mescla efetiva fora das capturas, de `2>/dev/null 2>&1` e de uma saída mesclada lida sem âncora. Não esconder uma segunda mescla efetiva na mesma célula. Usar a distinção já feita pelo leitor para conteúdo citado e operadores de shell. Emitir o `pass` do grupo somente quando o conjunto passou.

Reconhecer apenas o redirecionamento adjacente, ordenado, de stdout para `/dev/null` seguido de stderr para esse stdout, em posição de operador. Preservar o modo estrito para tudo que não se prova descarte. Evitar uma substituição global de texto.

No cabeçalho, declarar que a regra reconhece linhas iniciadas pela marca U+2713. Uma linha não prova um caso distinto, um nome de grupo pode conter o ID e a cor pode preceder a marca. No planner, orientar `NO_COLOR=1` e seleção do ID no nome final do caso, no padrão ` > <id> — `, com deduplicação por `sort -u` mediante herestring. Ensaiar uma saída com seis linhas e IDs repetidos, outra com o ID apenas no grupo e outra com escape ANSI. A contagem de casos deve refletir os IDs distintos. Nenhum parser de Vitest novo.

**Check.** I2 do checkpoint, `tests/check-checkpoint.sh`, saída `0 1`.

**Sensor durável.** Probes reais do leitor para descarte e mescla. A orientação sobre o significado de cada caso é uma limitação declarada do instrumento, exercitada em amostra, sem teste que fixe a redação.

**Reversível por.** Reverter I2 e seu recibo, restaurando o comportamento conservador anterior do leitor.

### I3 — Retomar pela evidência da missão e avisar sobre cópias

**O quê.** Distinguir relançamento de lançamento inicial e preservar toda a autorização vigente. Aproximadamente 55 linhas de produção.

**Onde.** EXEC em `bin/sdd`, `cmd_preflight`, `frontmatter`, `checkpoint_rows`, `log_dir` e bloco de comparação de agentes. Alterar o bloco executável e o roteiro de troca em `commands/sdd-worker.md`. Probes em `tests/check-preflight.sh` e `tests/check-worker.sh`, com ajuste dos controles de `tests/check-codex-runner.sh` somente onde a fixture representar uma retomada real. Conferir as âncoras de 149 e 190 e todas as posteriores atingidas em `bin/sdd`, inclusive 69, 176 e 227. Em `commands/sdd-worker.md`, localizar de novo as âncoras dos itens de worker, inclusive as originalmente em 162, 205, 210, 215, 243, 250 e 258, sem corrigir esses outros achados.

**Como (TDD).** Construir a matriz nas fixtures existentes. O primeiro vermelho é o relançamento da branch da missão que já tem fase rodada e F1 `pending`, com `TEST_CMD` retornando 1. Antes da mudança, o preflight e o bloco do worker o recusam. Reproduzir com R2 `doing` e com a árvore de 36 caminhos não rastreados. A comprovação da fase vem de uma entrada real de execução no `pipeline.log` da própria missão, no formato produzido por `run_phase`, incluindo fase, agente, sessão e rc. Arquivo vazio, evento de preparação, aprovação, dry-run, log de outra missão ou branch divergente não bastam.

Ler a branch atual e procurar uma correspondência inequívoca no `branch` de `00-missao.md` sob o `HANDOFF_DIR` configurado. Verificar identidade e diretório da missão. Reusar a leitura de checkpoint com seu separador e o formato existente de log. Sem evidência inequívoca, conservar a rota inicial. Não gravar estado. Evitar que a seleção de missão para essa consulta altere a identidade das demais verificações do preflight.

| Estado medido | Resultado do preflight |
|---|---|
| Primeiro lançamento com suíte verde e árvore limpa | Continuar normalmente, com o verde que foi medido. |
| Primeiro lançamento com falha de suíte ou árvore suja | Reprovar. Preservar o tratamento preexistente de scaffold fora do caso do kit e sem transformá-lo em prova de verde. |
| Retomada com vermelho e F ou R válido por concluir | Avisar com missão, rc, caminho de `LAST_CHECK_LOG` e IDs exatos. Registrar a saída e continuar se as demais condições passarem. |
| Retomada com vermelho e apenas I pendente, F/R concluídos ou nenhuma pendência válida | Reprovar. |
| Retomada com sujeira, inclusive depois de um I bloqueado | Avisar com os caminhos medidos e a contagem. Continuar sem limpar, excluir, guardar ou commitar nada. Um bloqueio existente conserva sua semântica. |
| Erro de `git status`, autorização, orçamento, engine, configuração ou outra condição obrigatória | Conservar a recusa, mesmo na presença de F/R. |

Reconhecer IDs por `^[FR][0-9]+$` em linhas efetivas da tabela com trabalho por concluir. `pending` e `doing` permitem trabalho. Uma linha `blocked` continua submetida ao impedimento normal do runner e não autoriza o preflight a inventar um desbloqueio. O aviso descreve somente o que foi medido. Não escrever que a falha é esperada. Preservar a mensagem `TEST_CMD ran green` exclusivamente para rc 0 do teste. O worker registra o diagnóstico no diário existente da execução.

No bloco `run`, conservar o rc obrigatório, hash de configuração, engine, `next`, grant, orçamento e missão. No kit sob Codex, aceitar o verde real ou o aviso preciso de retomada vermelha que nomeia a mesma missão selecionada e seus F/R. Rejeitar aviso de outra missão, mensagem incompleta, saída de scaffold, ausência da linha e preflight com rc diferente de zero. O teste deve executar o bloco de lançamento com stubs e medir se houve chamada do runner. Ler prosa do comando não é prova. O caso sujo com suíte verde já apresenta o verde real.

**Conferência dos gates.** O `gate_EXEC` bloqueia enquanto há trabalho pendente e só depois executa `TEST_CMD`. Com duas falhas no mesmo rc, corrigir o F/R e manter a outra falha deve continuar impedindo a passagem. Com todos os incrementos concluídos, o vermelho sobre árvore suja também pode armar `GATE_EXEC_DIRTY`. O gate sozinho não rejeita árvore suja se o teste passar. A saída autônoma é conservar `session_leftovers` no boot e sua ordem de inspecionar `git status` e `git diff` e resolver as sobras antes de editar. Na campanha, `ci_clean_head` rejeita o checkout sujo na validação da revisão. Provar no cenário de ponta a ponta que a sobra não desaparece silenciosamente e que o trabalho só é apresentado pela rota de revisão limpa. Não introduzir confirmação, limpeza automática ou gate humano. Uma falha de ambiente sem F/R continua impedindo o relançamento.

Para as cópias, reutilizar o inventário do kit e `cmp -s`. Com Claude, conservar a recusa por ausência ou divergência. Com Codex, avisar somente quando uma cópia instalada difere da fonte. Ausência de cópias Claude não invalida o uso de Codex. Um aviso deve nomear a cópia e a rota de sincronização. O roteiro de troca de harness confere `harness`, `exec_model`, `allow_unknown_cost`, `PHASE_ENGINE`, reassinatura vigente e cópias antes do próximo lançamento. Não alterar automaticamente a delegação.

**Check.** I3 do checkpoint, `tests/check-preflight.sh` e `tests/check-worker.sh`, saída `0 1 0 1`. Os grupos são `resume checks phase evidence and agent copies` e `launch accepts only the selected resume`.

**Sensor durável.** Matriz nos dois sensores e preservação dos controles Codex de orçamento e primeiro lançamento. Desligar a condição de fase ou aceitar o aviso de outra missão deve tornar o grupo vermelho.

**Reversível por.** Reverter conjuntamente a condição e o consumidor do aviso, com seus testes e recibos. A rota inicial volta a reger todos os lançamentos.

### I4 — Validar e aprovar todos os ADRs declarados

**O quê.** Estender a lista explícita do campo existente e proteger todas as entradas no mesmo aceite. Aproximadamente 58 linhas de produção.

**Onde.** EXEC em `bin/sdd`, no leitor de ADR da missão, em `adr_check_link`, `approval_adr_path`, `approval_check_changes` e `cmd_approve`. Em `bin/sdd-plan-anchors.py`, repetir a opção interna existente para verificar cada linha de status. Probes em `tests/check-gates.sh` e `tests/check-adr.sh`. Contrato em `templates/missao.md`, `agents/sdd-planner.md` e `docs/pipeline.md`. Reancorar 176, os símbolos posteriores de `bin/sdd` e os do planner deslocados desde I2.

**Como (TDD).** Na fixture de aprovação, criar uma missão com primeiro ADR alocado por `sdd adr new --slug first --spec <caminho-do-00>`. Rodar o mesmo comando com segundo slug e `--spec` para provar que continua recusando. Rodar `sdd adr new --slug second` sem `--spec`. O código atual já cria o cabeçalho com `- **Spec**: TBD`. Preencher essa linha com o caminho relativo exato de `00-missao.md` e acrescentar o arquivo à linha `adr:` da missão. Não é preciso alterar o alocador.

A representação mínima é `adr: docs/adr/NNNN-first.md, docs/adr/MMMM-second.md`, com os números efetivamente alocados. O formato de caminho único e o literal `none` continuam válidos. `TBD` isolado continua sujeito ao gate atual. Validar uma lista uma vez para consumo pelos pontos existentes. Recusar membro vazio, repetição, mistura com sentinelas, entrada fora do namespace, caminho que escape, vínculo ausente, arquivo inexistente e referência a outra spec. O segundo vínculo apontando para `01-plano.md` é o controle negativo do caso real. Preservar os dialetos reconhecidos pelo leitor de `Spec` e a política `ADR_CHECK`.

No PLAN e no EXEC, aplicar a cada caminho a validação já existente. Em `approve`, verificar o conjunto inteiro antes de qualquer alteração e conservar os dois inventários com NUL, sem dobrar renames nem ampliar o escopo ao diretório dos ADRs. A lista permitida contém apenas a missão e cada arquivo explicitamente declarado e válido. Preservar a verificação de contenção e a proteção contra links indevidos. Se uma entrada falhar, nenhum status é aceito e nenhum commit de aprovação deve nascer. Aplicar também a proteção de âncora sobre a linha mutável de status de cada ADR, usando várias ocorrências da opção interna que já existe. Só depois aceitar os proposed elegíveis e incluir todos os caminhos no commit regular. Nenhuma opção pública nova.

Provar o caso válido com dois arquivos, o legado singular, `none`, um arquivo externo já staged, outro ainda não rastreado, entrada trocada entre os inventários, âncora na segunda linha de status e exclusão do segundo ADR depois do aceite. Verificar a árvore do commit por Git e os dois vínculos por comando. Conservar a recusa R21 do alocador em `tests/check-adr.sh`.

**Check.** I4 do checkpoint, `tests/check-gates.sh`, saída `0 1`, grupo `approval covers the declared ADR set`.

**Sensor durável.** O probe de aceite exercita o comando inteiro, o inventário e o gate. Os probes de ADR cobrem a ligação reversa e a ausência de sobrescrita.

**Reversível por.** Reverter os commits de I4 em conjunto. Antes de voltar o leitor singular em outro checkout, preservar missões que já tenham usado a lista. Não alterar retroativamente decisões aceitas.

### I5 — Listar resoluções com a base em outro worktree

**O quê.** Desvincular a consulta comprovada da possibilidade de trocar o checkout. Aproximadamente 55 linhas de produção.

**Onde.** EXEC em `bin/sdd`, `cmd_close`, `close_return_home`, `close_fast_forward_base` e `close_list_resolved`. Usar a fixture de fechamento com `CLOSE_REMOTE_DIR` em `tests/check-gates.sh`. Atualizar `docs/pipeline.md` e a âncora original 227 na posição deixada por I4.

**Como (TDD).** Antes de alterar o runner, reproduzir em remoto local, checkout principal e worktree de missão. Deixar a base no principal, o principal atrasado, a missão integrada no remoto e o item com marcador válido apenas na árvore integrada. Hoje a volta falha antes da lista e a consulta do principal pode falhar antes de buscar a missão. Medir HEAD, branch, índice e arquivos dos dois worktrees antes e depois. Ensaiar também o caminho normal já coberto pelo sensor.

Reusar a descoberta de remote e merge da configuração da base, sem dividir nomes de remote pelo caractere `/`. Obter a base por fetch limitado, sem prompt e sem usar uma referência antiga como evidência de atualização. Fixar o OID de commit que o fetch bem-sucedido trouxe para essa base. Quando a missão exata estiver ausente no checkout atrasado, consultar os artefatos necessários desse mesmo OID antes de desistir. Preservar a resolução normal de nomes e a recusa de ambiguidades. Ler arquivos regulares e caminhos contidos, sem realizar checkout de conteúdo remoto para execução.

Na impossibilidade de voltar por ocupação da base, manter o checkout atual e consultar o `TODO_FILE` do OID confirmado. Reusar `tests/check-todo.sh --resolved` sobre uma cópia temporária apenas desse blob regular, removida ao terminar. Parametrizar a prova de ancestralidade com a base que efetivamente forneceu os dados. Preservar a segunda prova de `MERGED` e `headRefOid` do próprio PR, o tratamento de múltiplos hashes, SHA ambíguo e a verificação JIRA existente. Nunca publicar lista a partir de fetch falho, blob ilegível ou prova incompleta. Dizer a limitação e conservar o fechamento seguro.

Sem `--force`, sem `git reset`, sem mudança na árvore alheia, sem exclusão do TODO e sem inventar outra prova. No caminho normal, manter a volta e o fast-forward seguro já existentes. Não usar material de uma missão diferente para salvar um lookup que falhou.

**Check.** I5 do checkpoint, `tests/check-gates.sh`, saída `0 1`, grupo `close reads the fetched base across worktrees`. O probe exige lista com o título correto, ausência dos itens sem prova e preservação do estado dos checkouts no caminho alternativo. Controle com fetch recusado não pode aproveitar uma ref remota antiga.

**Sensor durável.** Probes de fechamento em repositórios locais com stubs de `gh` e JIRA. Nenhuma rede externa ou fechamento real.

**Reversível por.** Reverter o fallback e o recibo. A consulta volta à limitação do checkout atual, sem migração de dados.

### I6 — Simplificar consertos repetidos, alinhar chapéus e lembrar versões

**O quê.** Aproveitar o aviso de reincidência para orientar as três fases, corrigir os textos operacionais e acrescentar o lembrete periódico. Aproximadamente 55 linhas de produção.

**Onde.** EXEC em `bin/sdd`, `fix_places_note` e `cmd_health`, em `agents/sdd-planner.md`, `agents/sdd-executor.md`, `agents/sdd-reviewer.md`, `agents/sdd-qa.md`, `templates/plano.md`, `commands/sdd-plan.md`, no prompt de leitura independente de `bin/sdd-plan-codex` e em `config/schema.md`. Documentar a conferência junto ao inventário de uso do `README.md` e o comportamento operacional em `docs/pipeline.md`. Probes em `tests/check-autonomy.sh` e `tests/check-health.sh`. Conferir as âncoras originais 69, 82, 122, 199 e 62 e quaisquer âncoras deslocadas nos mesmos arquivos, inclusive o item do planner originalmente próximo de 280.

**Como (TDD).** Primeiro, na fixture que já produz duas correções com IDs distintos no mesmo caminho e cabeçalho de hunk, provar que hoje o EXEC não recebe a lista. Alterar a expectativa de exclusão existente. Testar pelo boot das três fases que a mesma localização e os mesmos IDs chegam a REVIEW, QA e EXEC, com instruções apropriadas à ação de cada fase. Uma ocorrência só, repetição do mesmo ID, fix ainda pendente, local distinto, teste, documento e handoff não devem criar a reincidência. Preservar ordenação, limite de cinco lugares e a natureza aproximada dos cabeçalhos de hunk.

Com dois consertos concluídos no lugar, REVIEW e QA deixam de pedir outro remendo. Diante de novo defeito ali, abrem um único F ou R intitulado `simplificar e refazer <parte>`, reunindo a evidência das duas tentativas e os testes a conservar. Se a linha dessa simplificação já estiver aberta, não duplicá-la. O EXEC recebe a mesma lista e a ordem de retirar os remendos, recuperar o caso que faltou e escrever a versão mais simples que passa nos mesmos testes. A lista sozinha não cria trabalho em uma parte saudável. Usar o fluxo normal de checkpoint, sem parada ou confirmação. Alinhar a frase sobre o terceiro conserto nos quatro chapéus, conservando o sentido de parar de remendar e redesenhar com as duas tentativas. Não criar um classificador de código nem novos testes que leiam a prosa dos chapéus.

**Loopback.** Aplicar a resposta final B. No EXEC Codex, com `CODEX_TEST_LOOPBACK=on`, a falha demonstravelmente limitada a socket local negado pelo sandbox deve ser registrada com os nomes dos testes em `checkpoint-notas.md`. O EXEC prossegue com o restante da suíte e do incremento, sem consertar a limitação, sem marcar `blocked` por ela e sem declarar verde o que não passou. Falha de aplicação, asserção, timeout inexplicado, rede diferente ou causa incerta continua sob responsabilidade do EXEC. Desligada a opção, nada muda. Não alterar o adapter, `run_check_cmd`, o gate ou as permissões de sessão. Em `config/schema.md`, junto à chave, declarar que uma regressão de socket pode tornar-se visível somente depois do último incremento, quando o gate executa o `TEST_CMD` com loopback. O caso de referência é de quatro testes entre 18.810. Exercitar o cenário com a fixture de loopback existente e conferir ausência de nova chamada por incremento.

**Autocontenção.** O §5 do planner, o template e os prompts de leitura independente devem entregar ao leitor o contrato do executor do mesmo kit que fornece os templates e informar o que `approve`, TICKET e o boot já garantem. Na versão Codex, fornecer o chapéu no contexto da leitura em modo somente leitura. Continuam três artefatos de plano. O leitor ainda deve encontrar nos arquivos da missão o início de I1, a mudança prevista, o Check e o esperado. Não presumir checkout, branch ou permissões inexistentes. Conferir o caso que antes confundia preparação de branch, escopo de escrita e formato da nota.

**Segredo.** Na orientação de sabotagem de R, descrever arquivo, natureza da mudança e resultado do scanner. Quando o literal é o objeto do scanner, não reproduzi-lo na nota, diff de evidência ou relatório. Ensaiar com marcador artificial inofensivo em fixture descartável e incluir a nota no escopo do scanner. Registrar somente a classe do dado e o resultado. O Check permanece capaz de detectar a reintrodução do marcador.

**Exemplo de QA.** Substituir o exemplo por uma célula com comando e esperado entre crases, por exemplo `bash tests/regression.sh && bash tests/journey.sh; echo $?` → `0`, adaptada aos comandos reais da jornada. Ensaiar a célula completa com os dois scripts descartáveis, pelos leitores `--check` e `--green`. Falha da regressão, falha da jornada e sucesso de ambas devem produzir veredictos distintos. A prova é a execução da célula e dispensa grep no Markdown.

**Conferência de terceiros.** Acrescentar um aviso curto no `cmd_health` com relógio de 30 dias. A referência de última conferência será o histórico Git do próprio kit, reaproveitando a convenção de commit existente com o assunto exato `chore(deps): conferir versões de terceiros` e a data de commit `%ct`. O corpo do commit de uma conferência real registra o resultado no fluxo documental vigente. O health não cria esse commit, não altera arquivo e não renova o prazo a cada chamada. Essa escolha de implementação dispensa um arquivo de estado e deve ser documentada junto ao inventário. Não há registro anterior encontrado na base. Na ausência de referência válida, inclusive instalação sem histórico, indicar que falta conferência comprovada. Uma data futura ou ilegível também não silencia o aviso. Antes de 30 dias completos, silêncio. A partir de 30 dias, avisar até nova conferência comprovada.

O aviso lista o que conferir nos grupos de uso dos Credits e nas skills instaladas citadas por `KIT_THIRD_PARTY_SKILLS`, sem duplicar nomes. Cobrir `qa-report`, `qa-execution`, `grilling`, `domain-modeling`, `grill-with-docs`, `superpowers`, `ponytail`, `agent-browser`, `markdown-it-py`, `ShellCheck` e os demais nomes da variável. Não confundir inspiração com dependência. O objetivo é lembrar a comparação, sem alegar que existe versão nova sem consulta. Reusar o inventário existente onde disponível e manter a indicação curta dos demais grupos. A atualização de cada componente é outra atividade, com leitura das mudanças, versão anterior preservada e verificações antes e depois.

Nos probes de health, usar `health_run_keep` e a suíte stub já existente. Simular 29 dias, exatamente 30, mais de 30, ausência de data e falha da leitura do Git. Verificar a lista, que nenhuma consulta de rede ou atualização foi iniciada pelo lembrete e que o rc anterior do health se conserva tanto com a linha verde quanto com outra linha vermelha. Não executar `sdd health` real dentro do próprio sensor.

**Check.** I6 do checkpoint, `tests/check-autonomy.sh` e `tests/check-health.sh`, saída `0 1 0 1`. Grupos `three hats share repeated fix locations` e `third party reminder only warns when due`.

**Sensor durável.** Probes sobre boot produzido pelo runner e comportamento temporal do health. Os demais ajustes são de instrução e exemplo. A evidência efêmera é a execução dos exemplos e a revisão do contexto efetivamente fornecido. Fixar redação em testes custou oito consertos na L7e e está excluído por decisão do dono.

**Reversível por.** Reverter I6 e seus recibos, com a sincronização autorizada dos chapéus correspondente. O health não terá criado estado a remover.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Uma árvore histórica ilegível mascara violação nova | média | Separar alvo ausente de falha de leitura e usar o mesmo OID para o TODO e seus alvos. Manter o risco aberto até a prova no repositório descartável. | I1 |
| Um marcador de resolução faz desaparecer uma âncora inválida | média | Exigir a nova âncora no conserto e conservar a verificação do item marcado. | I1 |
| A exceção de descarte esconde uma mescla real | média | Limitar ao redirecionamento seguro e conservar a recusa da ordem inversa reproduzida no planejamento. | I2 |
| A marca de aprovação conta repetições ou deixa de aparecer com cor | média | Exigir saída sem cor e IDs de casos distintos na elaboração do Check. A regra de linha conserva esse limite. | I2 |
| Um lançamento inicial é confundido com uma retomada | alta | Exigir identidade inequívoca, branch e registro de fase da própria missão. Preservar recusa quando a evidência faltar. | I3 |
| Uma segunda falha compartilha o rc do F ou R | alta | Conservar a reprovação após o fim das pendências. O protótipo confirmou a distinção entre trabalho pendente e suíte final vermelha. | I3 |
| A suíte verde deixa uma árvore suja passar pelo gate de EXEC | média | Resolver as sobras no boot e exigir a validação de checkout limpo na rota de revisão da campanha. A prova integrada permanece aberta. | I3 |
| Um aviso de outra missão ou uma cópia defasada gera lançamento indevido | média | Vincular o aviso à missão escolhida e manter as exigências do engine que efetivamente carrega a cópia. | I3 |
| O segundo ADR invalida o aceite após uma alteração parcial | alta | Validar o conjunto, os vínculos, as linhas mutáveis e os dois inventários antes de aceitar qualquer entrada. | I4 |
| A listagem atribui à integração conteúdo de uma base antiga | alta | Fixar o objeto obtido e recusar a consulta alternativa sem evidência fresca. Preservar todas as provas de integração. | I5 |
| A detecção de local repetido reúne hunks imprecisos | média | Tratar o nome como indicação e confirmar a parte nos dois commits antes de abrir uma única simplificação. | I6 |
| Uma regressão de socket só aparece no último incremento | média | Registrar os testes atingidos, manter a suíte final obrigatória e declarar explicitamente a janela na documentação da chave. | I6 |
| Uma nota de sabotagem recoloca o conteúdo removido | alta | Descrever a classe da mudança e conferir a evidência com dado sintético, sem copiar literais. | I6 |
| Uma instalação sem histórico não permite datar a conferência | média | Avisar que a referência não está comprovada, sem inventar data, renovar prazo ou transformar o aviso em falha. | I6 |

## Verificação end-to-end

1. O relay materializa os três rascunhos e o arquivo irmão de notas do layout vigente. Conferir a correção escrita da primeira resposta antes da leitura independente, pois `record_grill` recompõe a seção pelos recibos originais. Preservar o histórico e as decisões vigentes sem criar protocolo adicional. Alocar e preencher o ADR proposto. Executar em série `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check "$m/checkpoint.md"`, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md"` e `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --risks "$m"`. Esperar rc 0 dos três instrumentos, seis Checks vermelhos no HEAD e nenhum vínculo inválido. Registrar os resultados reais em PLAN-AUTO e obter APTO independente na versão final. Manter a aprovação vazia para o gate regular.
2. Em EXEC, começar I1 pela fixture de deslocamento histórico de `tests/check-todo.sh`. Executar na ordem I1–I6, um sensor por vez em nice. Antes de cada commit, exercitar o controle negativo, conferir o diff e revalidar as âncoras da árvore efetiva. Preservar os prazos e o orçamento existentes.
3. Em QA, relançar nas fixtures a missão nova, o F vermelho, o R vermelho, a sujeira de arquivos gerados e a falha adicional após a conclusão dos fixes. Verificar log, IDs, caminhos, ausência de limpeza automática e impedimento final da suíte vermelha. Exercitar a troca de engine, o aceite com dois ADRs, o fechamento com base ocupada, a reincidência no mesmo lugar e o vencimento da conferência. Confirmar o comportamento de loopback ligado e desligado sem rodada extra por incremento.
4. Com os seis incrementos concluídos e o checkout limpo, executar `nice -n 10 bash tests/run-all.sh` → rc 0 e `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$m/checkpoint.md"` → seis Checks verdes. Conferir novamente o resultado de `--risks`, `--anchors` e `--resolved`. Associar cada um dos treze títulos a conserto e recibo verificáveis, inclusive após simulação autorizada de limpeza. Não executar o catálogo integral de mutantes nesta missão.
5. REVIEW confere os comandos executados e a cobertura dos controles, com atenção ao aviso de retomada e à ausência de aceites parciais. DOCS registra no `KAIZEN_LOG.md` as medições, o custo evitado e os limites do loopback, confere a documentação e leva a proposta da rule protegida ao `45-docs.md`. O PR segue os gates usuais. A limpeza do TODO fica condicionada à integração comprovada.
