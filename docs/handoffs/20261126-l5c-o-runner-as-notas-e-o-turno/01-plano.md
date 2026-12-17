---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
data: 2026-11-26
---

# Plano — O runner, as notas, o plano e o turno

## Contexto verificado (não re-descobrir)

Medições da revisão de 30/11/2026, na raiz `/home/joruge/.wt/sdd_agents-l5c-plan`. As referências Git abaixo são as disponíveis localmente naquela medição.

- `git branch --show-current` → `fix/l5c-o-runner-as-notas-e-o-turno`. `git rev-parse --short HEAD` e `git rev-parse --short origin/main` → `8419a3ec`. `git rev-list --left-right --count HEAD...origin/main` → `0 0`. A referência local `main` ainda aponta para `d25e7619`. `git --no-optional-locks status --porcelain=v1 --untracked-files=all` → apenas os três rascunhos desta missão, todos `??`. Revisar os arquivos já existentes na materialização.
- `git show -s --format='%h %p %s' d69b7e1b 8419a3ec` → merge do #529, pais `d25e7619 377ac2fe`, e merge do #531, pais `d69b7e1b 02471e82`. `git merge-base --is-ancestor cfed016 HEAD`, repetido para `f7b8071` e `d69b7e1b` → rc 0 em cada caso. A condição de espera pelo L5b está satisfeita.
- `git show 74992009 -- tests/health-baseline.txt` → `todo-findings 86` passou a `todo-findings 66` no pós-merge do L5b. `bash tests/check-todo.sh --count TODO.md` → `66`. `rg -n '^todo-findings ' tests/health-baseline.txt` → `26:todo-findings 66`. `bash tests/check-todo.sh --anchors TODO.md` → `66 measured, 0 off target`. Esses resultados substituem a contagem histórica de 77 como referência operacional.
- `rg -n '^\| I[789] ' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint.md` → linhas 16–18, respectivamente `done f7b8071`, `done 6ed4ddc`, `done 2d81fe7`. `git show --stat --oneline f7b8071` → testes do worker, catálogo de mutação e TODO. `rg -n 'A sonda falhou com as rodadas fora do commit' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` → linha 59, Check 0 antes e 1 depois, com árvore limpa e motivos distintos. É o resultado registrado na execução do L5b. Esta revisão conferiu o registro, o diff e a ancestralidade; a suíte completa do worker não foi reexecutada.
- `rg -n '^grade_is\(\)|land grade|crit_is after|grade and ancestry failures have distinct witnesses' tests/check-worker.sh` → `grade_is` em 2309, `land grade` em 2311, caso `after` em 5719 e asserção agregada em 5739. O caso `after` põe o critério depois de outro heading. O L5c precisa exercitar a primeira linha fora da tabela **ainda na mesma seção**. Preservar os fixtures do worker que já verificam critério ausente, recuo e causa distinta de `dirty`.
- `rg -n '^round_(grades|unjustified|missing)\(\)' bin/sdd-worker` → linhas 1461, 1512 e 1531. A leitura estática localiza a fronteira compartilhada nos três leitores. A prova de paridade usa documentação nominal e o fixture integrado.
- `rg -n '^gate_REVIEW\(|rows\+\+|if \(rows == 0\)' bin/sdd` → `gate_REVIEW` em 2176, incremento de `rows` em 2304 e `NO-TABLE` em 2317. `sed -n '55,66p' templates/review.md` → sete critérios nomeados e `Overall`. `sed -n '1440,1460p' bin/sdd-worker` → `REVIEW_CRITERIA` com os mesmos nomes. O runner ainda precisa conferir a identidade dos critérios presentes. A passagem pelo gate público pertence ao teste de I1.
- `rg -n '^red_one\(|^  --red\)' tests/check-checkpoint.sh` → linhas 1669 e 3631. `git show -s --format='%h %s' 5565a41 995c4ad` → os esperados de I1 e I9 precisaram acompanhar os R9 e R10 de uma missão anterior. `rg -n 'rc 0 indevidos com sensor em rc 7' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` → os registros de R30 documentam o falso verde de contar uma marca após falha do produtor. Os Checks revisados medem rc e contagem na mesma saída.
- `rg -n 'suite green|Conflict with the base' agents/sdd-publisher.md` → linhas 32 e 48. O passo 2 mede o HEAD, e o passo de push trata o conflito textual. `rg -n '^anchor_base\(' tests/check-todo.sh` → linha 3038. O sensor resolve âncoras pelo checkout do arquivo recebido. Para um TODO em subdiretório, uma cópia isolada só do arquivo é insuficiente.
- `rg -n '^cmd_approve\(|^  ensure_mission_branch$|adr_accept "\$REPO_ROOT/\$adr_value"|git add -- "\$\{paths\[@\]\}"' bin/sdd` → entrada em 10288, troca de branch em 10412, aceite do ADR em 10447 e add dos caminhos em 10452. `rg -n '^## Riscos e não-feitos|Risco \| Probabilidade' templates/plano.md` → linhas 42 e 44, tabela de texto livre. `rg -n 'tests/check-checkpoint.sh' bin/sdd-plan-codex` → linha 256, verificação do checkpoint antes de materializar.
- `rg -n '^  turn_rule=|^\$turn_rule' bin/sdd` → definição em 3888 e interpolações em 3962 e 4030. `sed -n '83,93p' docs/handoffs/20261117-l1-a-prosa-do-chapeu/45-docs.md` → procedimento de timeout e conclusão no mesmo turno. `rg -n 'Invoke .*Skill\(grilling\)' agents/sdd-planner.md` → linha 42. `rg -n '^phase_skills_check\(|^cmd_preflight\(' bin/sdd` → linhas 6646 e 7469.
- `rg -n '^(DEFAULT_BRANCH|TEST_CMD|ADR_CHECK|REVIEW_MAX_ITER|JIRA_ENABLED|OUTPUT_LANG)=' .sdd/config.sh` → `main`, `tests/run-all.sh`, `block`, `0`, `false`, `pt-BR`. Em `agents/`, `bin/`, `tests/` e documentação da superfície, seguir a convenção inglesa do kit. Artefatos da missão e mensagens de commit usam PT-BR.

**Disposição dos nove achados.** Para localizar as linhas da tabela abaixo na base medida, `rg -n 'leitores da tabela|falta um critério|estende a família|PR sem conflito|fora da pasta da missão|Mitigação de risco do plano|teto da chamada|alvo é um|duas skills' TODO.md` → linhas `78, 87, 129, 138, 303, 310, 317, 325, 333`. A coluna de disposição indica o que resta entregar.

| Achado | Linha do TODO em `8419a3ec` | Prova herdada e trabalho restante |
|---|---:|---|
| Leitura além da tabela | 138 | I1 encerra as três leituras do worker e a do runner na mesma fronteira. |
| REVIEW aceita critério ausente | 87 | `f7b8071` protege o diagnóstico do worker. I1 completa o runner e prova paridade. |
| Check `done` diverge após R | 78 | I2 relê os Checks no HEAD da rodada e atribui a correção ao executor. |
| TODO inválido em mescla limpa | 129 | I3 mede a árvore. I4 aplica o resultado antes do push. Só o conjunto fecha o achado. |
| Aprovação omite alterações externas | 303 | I5 recusa antes de escrever e identifica os caminhos. |
| Mitigação perde a ligação com a entrega | 310 | I6 valida o vínculo no aceite e a suficiência na REVIEW. |
| Teto de Bash ausente do turno | 317 | I7 entrega a orientação a cada fase, com asserção própria. |
| Remoção com alvo calculado no turno | 333 | I7 entrega a segunda orientação, com asserção independente. |
| Skills do planner dependem da instalação | 325 | I8 cobre as formas separada, combinada, parcial e ausente. |

## Arquitetura da mudança

**Pré-condições.** Usar a branch declarada e a fila da campanha `20261117-zerar-as-issues`. Se o HEAD mudar antes do aceite, repetir a comparação de refs, a prova do I7 do L5b, a leitura dos nove itens, a contagem, as âncoras e os Checks afetados. A operação da campanha cabe ao orquestrador existente, com delegação, orçamento e gates revalidados entre atos. O executor entra pelo `sdd run` regular depois da aprovação.

**ADR proposto — Evidência da rodada e da mescla.** Complementar as ADRs 0023, 0024 e 0025. A REVIEW lê as células confiadas à missão e pede a execução dos Checks `done` no HEAD da rodada. Consultas como `status` e `why` continuam derivando o estado sem executar essas células. O publisher mede o TODO na árvore resultante de dois commits e torna esse par identificável. A prova perde validade quando muda um dos commits relevantes. O grill aceitou o custo de uma releitura por rodada e de uma projeção antes do push. Reexecutar a cada incremento repetiria suítes; atribuir o frescor da base ao `pr-ready` ampliaria o contrato do worker. No aceite, o relay usa `bin/sdd adr new --slug review-checks-and-projected-merge --spec docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/00-missao.md`, completa contexto, decisão, alternativas e consequências, e roda `bin/sdd adr check --mission 20261126-l5c-o-runner-as-notas-e-o-turno --phase plan`. O número vem do alocador.

**Convenção de prova.** Cada comando completo está na linha de mesmo ID do checkpoint. Seu stdout contém o rc da suíte seguido da contagem de cada asserção nominal. Uma marca de grupo só pode ser emitida depois que todos os seus casos passaram. Em TDD, acrescentar primeiro o caso que falha pelo motivo descrito, conferir o diagnóstico e só então corrigir o comportamento. Em gate novo ou endurecido, acrescentar mutante dirigido ao ramo e provar que ele alterou o trecho pretendido. Atualizar a documentação do contrato no mesmo incremento. Para um chapéu alterado, conferir o diff do espelho e sincronizar pelo mecanismo `sdd install --force` do kit.

## Incrementos

**Revisão de tamanho com Ponytail.** Li o `SKILL.md` da instalação Codex indicada pelo planner, `/home/joruge/.codex/skills/ponytail/SKILL.md`. A comparação SHA-256 com a cópia do original `DietrichGebert/ponytail` disponível ao relay retornou `9badd22a32e19cb884e46dfa8d3aae82bb81dfa5484105b8b4f0262df823a509` para ambas. [Fonte original fixada](https://github.com/DietrichGebert/ponytail/blob/df9e89941d50419fd5bcf1de41e28097f1db49b2/skills/ponytail/SKILL.md). **Antes, sete incrementos. Depois, oito.** Mantive os achados de notas juntos porque dependem do mesmo fixture e da paridade entre os leitores. Mantive as duas regras de Bash no mesmo commit porque percorrem o mesmo prompt, mas cada uma ganhou sua própria asserção. Separei a medição da árvore projetada de seu uso pelo publisher: a primeira entrega tem fixture Git e resultado verificável próprios; a segunda prova a ordem e a parada na publicação. `--green`, approve, vínculo de riscos e descoberta de skills conservam incrementos próprios porque têm entradas, donos e critérios de aceite diferentes. O L5b já entregou o fixture limpo; não há incremento para recriá-lo.

### I1 — Delimitar e completar a tabela de notas

**Onde e primeiro vermelho.** Na raiz da branch, abrir `templates/review.md`, `gate_REVIEW` em `bin/sdd`, `round_grades`, `round_unjustified` e `round_missing` em `bin/sdd-worker`, `grade_is`/`crit_is` em `tests/check-worker.sh` e os casos de REVIEW em `tests/check-gates.sh`. Usar a rodada completa do template e o fixture integrado do L5b. Alimentar os dois consumidores com o mesmo conteúdo. O fixture integrado permanece intacto. Nos testes normais dos leitores, comparar a leitura da tabela completa com o template, a delimitação da seção e a presença dos critérios previstos. Conferir a paridade nos dois consumidores com os controles de sucesso já existentes. Não publicar uma sequência de reprodução de vulnerabilidade.

**Mudança.** Admitir a separação entre heading e início da tabela. Depois de iniciada, encerrar na primeira linha fora dela, inclusive linha em branco, prosa, novo heading ou EOF. O runner exige cada nome do template. Um nome repetido não satisfaz outro ausente. Preservar recuo, separador alinhado, marcação Markdown, pipe escapado, justificativa e piso de prosa configurado no runner. O worker conserva a exigência de A para merge. Cobrir também só `Overall`, ausência de cada nome e rodada completa. O motivo da falha precisa vir da avaliação da rodada.

**Check e reversão.** I1, `tests/check-worker.sh` → `0 1`. A marca agrega a comparação dos dois consumidores; os controles do gate permanecem em `tests/check-gates.sh`. Reverter os leitores e a prova diferencial juntos.

### I2 — Reler os Checks concluídos na REVIEW

**Onde e primeiro vermelho.** Em `tests/check-checkpoint.sh --selftest`, preparar I1 `done` cujo resultado se alterou depois de R e uma linha `pending` com testemunha. `--green <checkpoint>` deve nomear I1, esperado e obtido, com rc de falha. A testemunha de `pending` fica intocada. Acrescentar controle verde, saída vazia, linha ilegível e checkpoint localizado em repositório diferente do diretório de chamada.

**Mudança.** Reutilizar a leitura de linhas, o formato `comando → esperado`, a raiz Git do checkpoint e a normalização já usadas por `--red`. Validar a tabela antes de executar. Rodar somente `done`, por célula, e distinguir nenhuma linha medida de uma medida verde. Preservar a semântica documentada do Check e informar o rc observado no diagnóstico. Em `agents/sdd-reviewer.md`, antes da nota de toda rodada, inclusive delta, inspecionar as células e registrar SHA e resultado de `--green`. O revisor registra o achado. O executor corrige o produto ou demonstra no commit do R que a nova contagem continua cobrindo o caso anterior.

**Check e reversão.** I2, `tests/check-checkpoint.sh --selftest` → `0 1`. Cobrir o contrato do chapéu em `tests/check-templates.sh`. Reverter modo e consumidor no mesmo commit. Manter a varredura estática de checkpoints livre de execução de células.

### I3 — Medir âncoras e números na árvore de mescla

**Onde e primeiro vermelho.** Estender `tests/check-todo.sh` e seu selftest. Em repositório de fixture, construir duas pontas válidas cuja mescla textual limpa deixa uma âncora fora do alvo. A medição do par deve falhar identificando o item. No caso independente, a mescla cria dois títulos abertos com o mesmo número.

**Mudança.** Receber o par de commits e o caminho do `TODO_FILE`, projetar a árvore com `git merge-tree --write-tree` e conferir rc antes de consumir o OID. Resolver TODO e destinos das âncoras na mesma raiz projetada, inclusive para TODO em subdiretório. Reutilizar a gramática de itens abertos e títulos numerados do sensor. Exercitar backlog sem numeração, referências no corpo, seção decidida, árvore válida, conflito e medição indisponível. Executar o instrumento do kit conhecido; usar a projeção somente como dado. Preservar branch, índice e arquivos do checkout. Materializações temporárias ficam locais. A saída identifica os dois SHAs e a causa ou o resultado.

**Check e reversão.** I3, `tests/check-todo.sh --selftest` → `0 1`. A medição fica disponível para I4 e para o responsável pelo merge. O item do TODO continua aberto até I4 integrar o consumidor. Se for necessário desfazer I3 depois de I4, reverter primeiro o consumidor.

### I4 — Vincular o push à prova da mescla

**Onde e primeiro vermelho.** Em `agents/sdd-publisher.md`, `tests/check-templates.sh` e na documentação do fluxo de PR, conferir todos os caminhos de push do chapéu: publicação inicial, atualização de PR existente e envio do commit de registro. Começar pelo caso em que o medidor de I3 devolve falha. Na sequência efetivamente prescrita ao publisher, o resultado deve ser `status: blocked`, com o motivo e zero chamadas ao push. Usar remoto e comandos de fixture para verificar a ordem sem publicar externamente.

**Mudança.** Atualizar a ref da base, fixar os SHAs, chamar I3 e só prosseguir com medição positiva. Falha de fetch, conflito, leitura incompleta, âncora inválida ou número repetido identifica a causa no handoff. Conservar `verified_head` como SHA da suíte. Registrar em `50-pr.md` o par medido antes do registro e identificar no resultado do último pré-push o par efetivamente enviado, inclusive quando o único commit posterior contém o próprio handoff. Isso evita exigir que um arquivo contenha o SHA do commit que o criou. Quem fizer o merge repete a medição quando a base avançar.

**Check e reversão.** I4, `tests/check-templates.sh` → `0 1`. A asserção deve cobrir a ordem da sequência usada pelo chapéu, seu caminho de recusa e o controle com uma publicação autorizada em fixture. Reverter I4 deixa o medidor isolado utilizável. Registrar I3 e I4 na prova do achado, com `RESOLVED by` apontando para a entrega completa.

### I5 — Recusar aprovação com alterações externas

**Onde e primeiro vermelho.** Em `cmd_approve` e `tests/check-gates.sh`, preparar missão e ADR válidos, um arquivo externo staged e outro não rastreado. Com confirmação, exigir os dois caminhos no diagnóstico e comparar HEAD, índice, aprovação e status do ADR antes e depois. Repetir com stdin fechado para verificar a mesma recusa.

**Mudança.** Inventariar os estados do índice e do worktree antes de aprovar. Permitir apenas a pasta exata da missão e o ADR declarado e validado. Tratar exclusão, rename que atravessa o limite, diretório de nome parecido e caminhos com espaços ou quebra de linha. Arquivos ignorados seguem a política existente. Se o inventário falhar, parar com a causa. Preservar a idempotência do plano já aprovado, o comportamento de confirmação, a troca autorizada de branch e a validação do ADR. Conferir o checkout efetivo antes da escrita. No controle limpo, o commit contém exatamente os caminhos autorizados. Documentar em `docs/plan-only.md`.

**Check e reversão.** I5, `tests/check-gates.sh` → `0 1`. O mutante que elimina a recusa deve falhar pela alteração indevida observada. Reversão restrita à guarda e a seu contrato.

### I6 — Vincular cada mitigação ao checkpoint

**Onde e primeiro vermelho.** Em `templates/plano.md`, `templates/missao.md`, `agents/sdd-planner.md`, `agents/sdd-reviewer.md` e nas portas de aceite, usar plano novo com mitigação e ID inexistente. O PLAN-AUTO deve apontar a linha e o vínculo. Usar o plano aprovado do L5b como controle do formato legado.

**Mudança.** Identificar o novo formato na missão e exigir, para cada mitigação, ID exato de incremento com Check executável ou `adiado → <id-de-missão>` concreto. O comando e o esperado ficam na linha do checkpoint. Remover a coluna de vínculo de um plano que declara o formato novo deve reprovar. Aceitar declaração explícita de ausência de riscos. Aplicar a mesma validação no aceite regular e no relay Codex que materializa o plano; verificar `commands/sdd-plan.md`, `bin/sdd-plan-codex` e o caminho regular de PLAN/approve. A REVIEW lê a mitigação e confronta a propriedade prometida com a prova real. Um ID existente com prova insuficiente gera achado da rodada. O parser responde apenas pela integridade estrutural.

**Check e reversão.** I6, `tests/check-gates.sh` → `0 1`. Cobrir vínculo válido, prefixo indevido, destino vazio, adiamento válido e plano legado. Conferir também templates e rota Codex em seus sensores existentes. Reverter escritores e leitores do novo formato em conjunto.

### I7 — Entregar as duas regras no turno comum

**Onde e primeiro vermelho.** Em `boot_prompt` de `bin/sdd`, localizar `turn_rule` e seus dois pontos de interpolação. Em `tests/check-dry-run.sh`, verificar em cada bloco entregue, inclusive KAIZEN, a orientação de tempo e a orientação de remoção. Uma regra presente só num chapéu não satisfaz o teste comum.

**Mudança.** Adotar o procedimento documentado pelo L1 para o padrão de 120000 ms, o teto de 600000 ms e a conclusão no mesmo turno de um processo longo, com PID, saída e rc. Distinguir processo que terminou sem produzir resultado. Acrescentar a orientação de conferir o caminho resolvido antes de uma remoção autorizada e usar o alvo literal numa chamada separada de operações Git. Preservar as permissões do harness e o cuidado com processos de terceiros.

**Check e reversão.** I7, `tests/check-dry-run.sh` → `0 1 1`. Retirar só a orientação de timeout deve afetar a primeira asserção. Retirar só a orientação sobre o alvo deve afetar a segunda. Cada achado do TODO cita a respectiva prova e o SHA da entrega comum. Reverter o commit do `turn_rule`.

### I8 — Escolher a forma disponível do grill

**Onde e primeiro vermelho.** Em `agents/sdd-planner.md` e no fluxo de `cmd_preflight` de `bin/sdd`, usar um fixture que disponibiliza somente a forma combinada `grill-with-docs`. O preflight deve reconhecer a capacidade disponível e a orientação do planner deve permitir invocá-la. Cobrir ainda formas separadas, ambas, instalação parcial e nenhuma forma invocável.

**Mudança.** O planner consulta a lista da sessão. Usa `grilling` e `domain-modeling` quando oferecidas, ou a forma combinada listada. Quando falta parte da capacidade, conduz essa parte pelo contrato escrito de grill, vocabulário e ADR. O preflight usa a descoberta do harness aplicável, distingue instalação de simples presença em cache e emite aviso acionável quando faltar capacidade. Preservar as exigências das outras skills, inclusive a orientação Ponytail da campanha.

**Check e reversão.** I8, `tests/check-preflight.sh` → `0 1`. O teste do preflight e o contrato instalado do chapéu têm de concordar sobre as formas aceitas. Reverter a descoberta e a instrução juntas.

**Âncoras e registro por commit.** Em cada incremento, consultar os itens abertos que designam os símbolos tocados e medir o estado deixado pelo incremento anterior. I1 cuida de `round_grades` e `gate_REVIEW`; I2 de `red_one`; I3 do sensor do TODO; I4 do `status: blocked` do publisher; I5 de `cmd_approve`; I6 de `Riscos e não-feitos` e das âncoras do planner; I7 das duas entradas de `turn_rule`; I8 do §1 do planner e do preflight. Verificar também funções posteriores deslocadas. Rodar `bash tests/check-todo.sh --anchors TODO.md` e reancorar no commit que moveu o símbolo. Depois do commit da correção, registrar o SHA nu no checkpoint e o `RESOLVED by <hash>` dentro do corpo do item, preservando limite de linhas e data. A atualização do checkpoint é o último ato do incremento.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação e estado da prova no PLAN | Vínculo |
|---|---|---|---|
| O fixture acusa `dirty` antes de ler a nota | Alta | Usar o fixture que commita a rodada. `rg -n 'A sonda falhou com as rodadas fora do commit' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` → linha 59, controle registrado de 0 para 1. A paridade da nova fronteira permanece aberta. | I1 |
| Um R altera a família contada ou a suíte falha depois de imprimir a marca | Alta | Cada célula mede rc e contagem. O controle em memória com as mesmas marcas e rc 0/7 produziu `0 1`/`7 1`, ou `0 1 1`/`7 1 1` em I7. A prova de releitura real continua aberta até o fixture de `--green`. | I2 |
| O TODO é válido isoladamente, mas seus alvos mudam na mescla | Alta | `bash tests/check-todo.sh --anchors TODO.md` → `66 measured, 0 off target` no HEAD. A projeção de duas pontas ainda exige o fixture de I3. | I3 |
| A base avança após a medida ou um caminho de push omite a checagem | Média | Prender o resultado ao par de SHAs, confirmar o caminho efetivo e repetir sobre nova base. A prova de parada antes de cada push permanece aberta. | I4 |
| A aprovação modifica conteúdo externo ou o índice antes da recusa | Média | Comparar os artefatos antes e depois na invocação pública. Prova de recusa pendente do fixture. | I5 |
| Plano legado perde validade ou um ID válido encobre mitigação sem cobertura | Média | Preservar o controle legado e atribuir a suficiência ao revisor. Provas estrutural e semântica pendentes da entrega. | I6 |
| Só um ramo de boot recebe uma das regras | Média | Medir as duas orientações por ramo e conservar contagens independentes. Prova do prompt entregue pendente. | I7 |
| A skill consta no disco e não está disponível na sessão | Média | Diagnosticar a instalação no preflight e decidir a invocação pela lista da sessão. Prova das variantes pendente. | I8 |

## Verificação end-to-end

1. **Aceite.** Materializar a revisão e definir `cp=docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md`. No worktree da missão, `bash tests/check-checkpoint.sh --check "$cp"` deve aceitar as oito linhas. `bash tests/check-checkpoint.sh --red "$cp" --list` mostra o que será executado. A tentativa de listar o rascunho em memória recebeu rc 95 porque o descritor não pertence a um worktree. Repetir sobre o arquivo materializado. Seguir o procedimento de concorrência de `commands/sdd-plan.md` antes do `--red` integral. Para fechar o critério d, registrar o SHA, a saída real de cada ID e a linha final `8 pending Check(s), every one red at HEAD`. Um erro de preparação de suíte exige investigação antes de aceitar o vermelho.
2. **Autocontenção e ADR.** Uma sessão nova lê os três arquivos e identifica, sem o histórico do grill, o checkout, a base, os dois consumidores de I1, o fixture integrado, o primeiro vermelho, o motivo esperado e o comando do Check. Corrigir o plano se faltar algum elemento. Alocar e completar o ADR, validar o vínculo e só então encaminhar a aprovação regular. O relay prepara `checkpoint-notas.md` pelo template do kit quando materializar o layout separado da missão. Esse arquivo auxiliar fica fora das três chaves desta entrega.
3. **Execução.** Em cada incremento, observar o vermelho pelo motivo correto, o verde do caso, o rc da suíte e o hash da entrega. No final, `bash tests/run-all.sh` deve retornar 0. A QA exercita os caminhos públicos em repositórios descartáveis. A REVIEW inspeciona as células e roda `bash tests/check-checkpoint.sh --green "$cp"` antes de cada nota. DOCS registra o resultado no KAIZEN_LOG. Preservar os testes normais e as provas positivas. Não executar ou publicar exploits ou reproduções de vulnerabilidades. Não repetir a verificação operacional de `sdd health` enquanto houver issues abertas nem dispensar os gates, o preflight, a suíte ou o recibo.
4. **Publicação e pós-merge.** Conferir a disposição dos nove achados e a ancestralidade de cada SHA com `git merge-base --is-ancestor <sha> HEAD`, além do conteúdo do respectivo commit. O publisher registra os SHAs da mescla verificada. Após o merge, retirar só os itens com prova aceita pela ADR 0025: ancestralidade na base ou ancestralidade no head de PR cujo `headRefOid` esteja confirmado como `MERGED`. Medir de novo com `bash tests/check-todo.sh --count TODO.md` e ajustar a catraca no mesmo commit da limpeza. A contagem final depende do TODO vigente naquele momento.
