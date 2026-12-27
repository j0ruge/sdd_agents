---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: REVIEW
rodada: 3
status: done
sessao: 01a2b70e-7abe-7382-9e8e-3ced1606ef98
data: 2026-12-27 07:38
gate: `tests/run-all.sh` reaproveitada da abertura de REVIEW no HEAD limpo `cea4abdbc7221478440d0d2cad976fa2d8e1244c`, rc 0, `suite green` e 1.080 âncoras válidas, log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-qa-test-20261227-072357-4H9Bar.log`. Seis Checks verdes, rc 0. Reteste focal rc 0 em 57 s. Critérios estritos em A. Documentation e Overall em B pela condição de reúso ausente da proposta de anatomia.
reviewed_head: cea4abdbc7221478440d0d2cad976fa2d8e1244c
---

# Review — rodada r3 — Kit fixo por corrida e suíte reaproveitada

## TL;DR

Revisão DELTA de F2 e da documentação que sucede a r2. A instalação sem Git passou a medir os três gates mesmo dentro de um projeto.
Seis Checks verdes e reteste focal verde. Um achado documental segue ao backlog.
Overall **B**, Documentation **B** e critérios estritos em **A**. Nenhum incremento novo.

## Nota da rodada

Apliquei `codereview base=7201d0571ef14ca2bcb554052601efd36ec629a9` até `cea4abdbc7221478440d0d2cad976fa2d8e1244c` com o fluxo Bash da skill. Analisei os hunks de `bin/sdd` e `tests/check-autonomy.sh`, os registros de EXEC, QA, r2, DOCS e checkpoint, além de `CLAUDE.md`, `README.md`, `KAIZEN_LOG.md`, `TODO.md`, `docs/failure-modes.md`, `docs/pipeline.md` e F11. Dois verificadores conferiram as unidades do manual e os trechos operacionais da proposta. O classificador de escopo indexou o arquivo de notas, excluído da leitura direta do diff, das reproduções e da varredura de segredos.

Dos oito commits listados no boot, `1210b722` registra a r2, `d7dfbadf` atualiza os manuais, `f97cccaf` entrega a DOCS, `587f5036` corrige a receita focal e abre F2, `3fcc650d` vincula a resolução da receita ao item aberto, `43ee0328` contém a correção funcional e a sonda de F2, `a3c23279` fecha a célula e `cea4abdb` registra o reteste. R1 e R2 já estavam fechados e foram medidos novamente. F2 trata a identificação do kit para o reúso dos gates em `run_check_cmd`. F1 e R1 tratam a classificação do checkout destacado antes da admissão em `kit_pin_project`, cobrindo a cópia manual vinculada e a origem principal destacada, respectivamente.

`nice -n 10 /home/joruge/.wt/sdd-runtime-l9b/tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md --review 20261227-l9b-kit-fixo-e-suite-reaproveitada` devolveu rc 0 em `cea4abdbc7221478440d0d2cad976fa2d8e1244c`, com a árvore limpa. As seis células foram comparadas nesta rodada. Todas partiram da saída de `bash tests/check-autonomy.sh` da suíte de abertura no próprio HEAD. Sem declaração de insumos estáveis, a rodada omitiu `--verified-inputs` e nenhuma célula foi reaproveitada de uma REVIEW anterior. [Saída do leitor](/tmp/sdd-l9b-review.6eASS0bt/checks.log)

| Check | Esperado e observado | Medição |
|---|---|---|
| I1 | `0 1` | Comparado na r3 com a saída da suíte de abertura. Exige a marca da jornada e dos controles de reúso. |
| I2 | `0 1` | Comparado na r3 com a mesma saída. Exige a marca da fixação e dos agentes ligados. |
| F1 | `0 1 1` | Comparado na r3 com a mesma saída. Exige as marcas da cópia manual suja e da limpa. |
| R1 | `0 1 1` | Comparado na r3 com a mesma saída. Exige as marcas da cópia gerenciada e da edição da origem destacada. |
| R2 | `0 1 1` | Comparado na r3 com a mesma saída. Exige as marcas independentes de publicação e delegação. |
| F2 | `0 1 1` | Comparado na r3 com a mesma saída. Exige as marcas das instalações sem Git e do kit elegível. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I1","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I2","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"F1","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"R1","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"R2","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"F2","head":"cea4abdbc7221478440d0d2cad976fa2d8e1244c","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Riscos vinculados

| Mitigação no plano | Check | Propriedade medida |
|---|---|---|
| Alteração externa, renomeação, trabalho solto ou vermelho anterior | I1 | Os controles compararam as contagens após mudança externa ou mista, rename nas duas direções, histórico divergente, árvore suja, falhas de leitura Git, log ausente e suíte vermelha. |
| Nota verde atribuída ao SHA errado | I1 | O contador gravou o SHA original. Os dois avisos citaram esse SHA e cada HEAD atendido. A sessão de REVIEW mediu o próprio HEAD sem nota indevida. |
| Prova de E2E, publisher e worker | I1 e R2 | E2E terminou com falha própria e `app-down`. A fixture do publisher recusou alteração externa. O worker mediu uma vez o SHA publicado, distinto do SHA revisado pela sessão. |
| Detecção posterior da forma do checkpoint | I1 e R2 | O limite aceito no plano fica coberto pela suíte integral posterior. A fixture confirma que o `review-ci` volta a executar `TEST_CMD` no SHA publicado. |
| Admissão duplicada ou perda da delegação | I2 e R2 | A sonda de delegação exige posse do checkout, uma sessão por comando admitido e teto de US$ 40. A disputa pelo mesmo checkout devolveu rc 75. |
| Cópia incompleta, alterada ou de outro clone | I2, F1 e R1 | O controle concorrente reutilizou o SHA esperado. As sondas recusaram cópia inválida e distinguiram clone, cópia manual e origem destacada. |
| Agente ligado e regras de leitura | I2 | O stub conferiu o caminho dos templates e a fixture recusou agente ligado divergente ou quebrado antes da abertura. |
| Guarda, aviso de atraso e eixo do juiz | I2 e R1 | A origem em edição permitiu duas sessões. Alterar a cópia ativa acionou `KIT-TOUCHED`. A suíte de abertura confirmou as quatro portas da guarda e as variações de `kit_rev`. |
| Fixture contra versão antiga ou barreira curta | I2 | A sonda criou a origem com os arquivos sob teste, conferiu o SHA e usou sinal de prontidão com prazo explícito. |
| Espaço das cópias antigas | I2 e manual | A fixture identificou o caminho da cópia. A operação documenta inspeção e remoção manual de cópia limpa e sem uso. |

### Secrets Detection

**PASS** no escopo lido. O pré-scan `regex` e `gitleaks` analisou 14 arquivos e 649 linhas acrescentadas, com zero achados e zero erros.

### Zen Principles Summary

A condição nova fica junto da comparação de identidades Git que governa o reúso. A fixture reutiliza o mesmo contador externo para os dois leiautes de instalação. As asserções confrontam rc, três fases e SHA e rótulo de cada execução.

### Bug / Security / Performance / Types Summary

Em `bash /tmp/sdd-l9b-review.6eASS0bt/f2-before.sh`, usei a receita da QA com o `bin/sdd` de `3fcc650d` apenas na instalação descartável. O controle externo fez três execuções e zero reúsos. A instalação interna fez uma execução e dois reúsos, com os três gates verdes. O bloco devolveu rc 1 na comparação do contador. No HEAD revisado, `bash /tmp/sdd-l9b-review.6eASS0bt/f2.sh` devolveu rc 0, com três execuções, zero reúsos e três gates verdes em cada instalação. O Git ainda encontrou a raiz do projeto ao consultar a instalação interna. [Antes](/tmp/sdd-l9b-review.6eASS0bt/f2-before.log) · [Depois](/tmp/sdd-l9b-review.6eASS0bt/f2.log)

`bash -n bin/sdd`, `bash -n tests/check-autonomy.sh` e `shellcheck -S warning bin/sdd tests/check-autonomy.sh` retornaram rc 0. A condição nova mantém os caminhos entre aspas e o teste de identidade antes da leitura da prova.

### Test Coverage

O bloco literal de [reteste focal](30-handoff-qa.md#reteste-focal-de-fechamento), extraído para `/tmp/sdd-l9b-review.6eASS0bt/qa-focal.sh` e executado com `timeout -k 10 160 nice -n 10 bash`, devolveu rc 0 em 57 s no HEAD revisado. A jornada elegível manteve uma execução dos gates e dois reúsos. A sessão de REVIEW mediu o SHA `5d80eadc6d5e709f544159bb19dd876e95202a91`. O `review-ci` simulado mediu `9dd10432110cfeaf300d0e6769e4e1f328baaf26` com `local/ci success`. A instalação aninhada mediu EXEC, QA e REVIEW em três SHAs distintos. [Reteste focal](/tmp/sdd-l9b-review.6eASS0bt/qa-focal.log)

### Documentation Sync

O manual de gates inclui o marcador Git próprio e o diretório comum. A proposta de anatomia ainda descreve só a segunda verificação. O manual de recuperação, F11 e as medições de antes e depois seguem os cenários dos handoffs. A regra protegida continua pendente de aplicação pelo mantenedor, conforme a DOCS.

### Dead Code & Cleanup

O delta conserva as interfaces e os nomes das funções. As duas novas variantes aparecem no preparo da instalação e nas chamadas que condicionam a aprovação de F2. Nenhuma referência foi removida de modo a deixar código órfão no delta. Varredura restrita às adições do delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A porta de elegibilidade acrescenta o teste do marcador à comparação existente e a fixture reusa a mesma jornada. |
| Type Safety | A | A verificação mantém a separação dos caminhos e os dois scripts passaram na sintaxe e no ShellCheck. |
| Error Handling | A | As duas instalações simples executam cada gate e os dois marcadores inválidos foram recusados antes da sessão. |
| Security | A | A varredura do delta lido ficou limpa e a prova de admissão preservou as recusas de cópia e agente inválidos. |
| Performance | A | O kit elegível fez uma execução e dois reúsos. Cada instalação sem Git fez três execuções e zero reúsos. |
| Test Coverage | A | Os seis Checks passaram e a receita de F2 voltou a falhar no runner anterior pelo contador esperado. |
| Documentation | B | A proposta para a anatomia omite o requisito de marcador Git próprio que F2 verificou. |
| **Overall** | **B** | A correção funcional foi reproduzida e o achado remanescente está na proposta documental. |

## Achados da rodada

| # | Severidade | Critério | Achado | Onde |
|---|---|---|---|---|
| 1 | LOW | Documentation, comportamento | A proposta para a regra de anatomia omite o marcador Git próprio da instalação ao explicar o filtro de reúso. | [45-docs.md:117](45-docs.md#L117) |

O texto a ser aplicado ao PR contrapõe as identidades pelo diretório Git comum. Na instalação interna da reprodução, `git rev-parse --git-common-dir` da instalação e do projeto identificou o mesmo diretório nos dois runners. Ainda assim, o runner anterior reutilizou duas vezes e o atual executou os três gates. [bin/sdd:1064](../../../bin/sdd#L1064) explica a diferença. O [manual](../../../docs/pipeline.md#L149) explicita a condição. A aplicação literal da proposta à regra protegida deixaria essa instrução operacional incompleta. [Reprodução antes](/tmp/sdd-l9b-review.6eASS0bt/f2-before.log) · [Reprodução depois](/tmp/sdd-l9b-review.6eASS0bt/f2.log)

A nota **B** da r2 veio da perda do rodapé do reteste. A nota **B** da r3 vem desta descrição do filtro introduzido em F2. Os seis critérios estritos permanecem em **A** e a reprodução do defeito funcional de F2 mudou como esperado.

## Incrementos de conserto (R<n>)

Nenhum incremento novo. O achado desta rodada é da proposta documental e está no backlog.

## O que virou incremento

- **F2 da QA**, fechado por `43ee0328` e confirmado pelo Check F2 `0 1 1`. O vermelho e o verde focais distinguem a instalação interna. O teste exige o SHA e o rótulo de cada execução e as sessões com os SHAs do kit e do runner nulos.
- **R1 e R2 da r1**, fechados por `05a8119d` e `28fce735`. Os dois Checks repetiram `0 1 1`. A cópia gerenciada isolou a origem destacada e a prova de publicação e delegação respondeu novamente.
- **Achado documental da r2**, encerrado por `587f5036` e vinculado ao item aberto em `3fcc650d`. A receita agora redireciona a entrada da sonda de delegação e o bloco literal voltou a imprimir o rodapé, com rc 0 em 57 s.

## O que foi refutado

- **Um marcador vazio ou um link quebrado deixaria um projeto reutilizar a suíte.** A prova `bash /tmp/sdd-l9b-review.6eASS0bt/f2-marker.sh` confirmou que o Git pode encontrar o repositório pai nos dois casos. O `sdd run` recusou a raiz do kit com rc 1, zero execuções, zero reúsos e zero sessões em cada caso. [Controle de admissão](/tmp/sdd-l9b-review.6eASS0bt/f2-marker.log)
- **A ordem de grandeza dos 20 MB não teria evidência.** A soma do tamanho lógico dos blobs de `git ls-tree -rl HEAD` em `cea4abdbc7221478440d0d2cad976fa2d8e1244c` deu 19.875.071 bytes em 1.037 arquivos. O valor documentado é aproximado. A alocação efetiva depende do sistema de arquivos.
- **A F11 afirmaria uma redução sem evidência anterior.** O [handoff de EXEC](20-handoff-exec.md#boot-da-próxima-fase) registra uma sessão e uma parada em `cc108b6f`, contra duas sessões e zero paradas em `66d9ef91`, ambas com rc 3 por causas distintas. O reteste focal desta rodada confirmou duas sessões e zero paradas pela origem.
- **Os totais históricos do ledger seriam uma nova medição sem base.** Os mesmos 21 registros e 20 SHAs preservados já constavam na F11 da base da rodada e no [registro inicial da missão](00-missao.md#problema-gemba). O delta conserva a medida histórica.

## Achados fora de escopo

O achado documental foi registrado sob **A proposta de anatomia omite a exigência de Git próprio para reúso**. O contador do backlog estava em 44 com baseline 43 desde o registro da r2. A baseline acompanha a contagem medida com o novo item. [TODO.md](../../../TODO.md)

## Pendências / Decisions for a Human

A aplicação dos trechos à regra de anatomia protegida cabe ao mantenedor no PR. A integração continua dependendo da autorização do dono. [Handoff da DOCS](45-docs.md#pendências--decisions-for-a-human)

## Recommended Actions

### Must Fix (CRITICAL)

Nenhuma.

### Should Fix (HIGH)

Nenhuma.

### Consider Fixing (MEDIUM/LOW)

- Na proposta da seção 4 da anatomia, explicitar que a instalação precisa ter o próprio marcador Git antes da comparação de diretórios comuns. Conferir com os controles F2 e I1.

### Deferred (form)

Nenhum.

### Outside scope (tracker)

A redação anterior da regra protegida sobre a execução dos gates já está contemplada nos trechos da DOCS pendentes de aplicação.

_Custo da revisão com codereview 2.30.6 na fonte versionada indicada. Dois arquivos Bash conferidos na sessão principal, varredura inline e dois verificadores gpt-6.1-terra com 38 unidades e 3 a 19 chamadas declaradas. O registro do plugin indica 2.30.7. A comparação com a árvore publicada ficou incompleta porque a referência registrada estava indisponível no clone local._
