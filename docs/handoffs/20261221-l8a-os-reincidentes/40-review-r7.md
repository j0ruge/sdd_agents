---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 7
status: done
sessao: 01a2a9e2-f1e3-72c2-bf92-bc52613f6d26
data: "2026-12-24 18:25"
gate: "Em 7c0dec214de11fa8f6b27bb50827e515438e6b31, a suíte configurada `tests/run-all.sh` executou com `SDD_MUTATION_FIXTURE_ROOT=\"$PWD\"`, rc 0 e `suite green` em 23 etapas. O replay independente dos 24 Checks em `done` deu rc 0, incluindo R10 em `1 1`. A árvore estava limpa durante a medição. Documentation e Overall ficam em B pelo roteiro de QA que ainda encaminha o F7 retirado."
reviewed_head: 7c0dec214de11fa8f6b27bb50827e515438e6b31
---

# Review — rodada r7 — Os reincidentes


## TL;DR

O reteste do R10 e os 24 Checks passaram. A suíte passou em 23 etapas. Os seis critérios técnicos ficam em A. Documentation e Overall ficam em B pelo boot desatualizado da QA. O F7 segue como limite aceito e a rodada termina sem incremento novo.

## Nota da rodada

O comando `bin/sdd review-base 20261221-l8a-os-reincidentes` apontou para
`base=ef335a895a088a04f91f547086eec81257711d53`. A revisão aplicou esse argumento da skill `codereview`
ao delta até `7c0dec214de11fa8f6b27bb50827e515438e6b31`. O intervalo de primeiro pai não contém merges.

| Commit listado no boot | Efeito no escopo |
|---|---|
| `a5336370` | Registrou a r6, abriu R10 e cadastrou o roteiro de EXEC desatualizado. |
| `cca25948` | Fechou a célula R10 e marcou a resolução do roteiro. O conserto e as sondas estão em `f12c243d`. |
| `9a4ae711` | Registrou a revalidação da QA, a reprodução do F7 e a divergência da sonda de HUP. |
| `7c0dec21` | Retirou F7, adiou os registros para o pós-merge e restaurou a catraca e o arquivo de achados ao conteúdo avaliado pela QA. |

A árvore da QA em `cca25948` e o HEAD revisado têm os mesmos blobs de código e das suítes.
O diff entre esses SHAs lista só o handoff de QA, o checkpoint e o diário de execução.

### Medições

`SDD_MUTATION_FIXTURE_ROOT="$PWD" /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` retornou rc 0 em `7c0dec214de11fa8f6b27bb50827e515438e6b31`.
A suíte `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` executou de forma independente
no mesmo HEAD, com rc 0 em 23 etapas. A sonda de HUP passou. O bloco de Codex registrou
três casos em skip e o catálogo confirmou a aplicação e a sintaxe dos 1.068 mutantes.
Saídas em `/tmp/sdd-l8a-review-r7.SGxmFm/checks.log` e `/tmp/sdd-l8a-review-r7.SGxmFm/suite.log`.

Cada Check abaixo foi executado nesta rodada. O checkpoint não declarou insumos para reúso
entre rodadas. O sensor pode compartilhar a saída de uma mesma sonda dentro deste replay.
`bash tests/check-checkpoint.sh --risks docs/handoffs/20261221-l8a-os-reincidentes` retornou rc 0.

| Check | Propriedade conferida para a mitigação do plano |
|---|---|
| I1 | A asserção de caminho literal exige a rodada correta com checkout vizinho concorrente. |
| I2 | O inventário discrimina procedência e lacunas por caso e mantém a issue #533 aberta. |
| I3 | A asserção de navegação resolve os links ativos para as seções do guia. |
| I4 | Os controles exercitam os merges de terceiro nas duas ordens e exigem o SHA de junção no briefing. |
| I5 | A fixture distingue identidade, aviso completo e corpo misto nos verbos do worker. |
| I6 | Os controles de local errado, trecho parcial e alteração só no disco distinguem o blob publicado. O caso completo exige o SHA esperado. |
| I7 | As duas asserções executam o comando renderizado e conferem os destinos de PR, entrada do awk e missão. |
| I8 | Os controles de retirada sem resolução e de SHA em outra branch exigem vínculo histórico e ancestralidade. |
| F1, R1, R2, R3, R4, F2, R5, R6, F3, R7, F4, R8, R9, F5, F6, R10 | O replay abaixo traz o resultado individual das sondas de retomada e dos casos de checklist. |

O delta preserva as asserções vinculadas a I1–I8. As mudanças nos dois sensores de jornada
se concentram nas fixtures da checklist. A r6 registra a leitura das asserções fora dessas
fixtures. [Riscos do plano](01-plano.md#riscos-e-não-feitos) · [Medições da r6](40-review-r6.md#nota-da-rodada)

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R7","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F4","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R8","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R9","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F5","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F6","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R10","head":"7c0dec214de11fa8f6b27bb50827e515438e6b31","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos examinados | Ocorrências | Erros |
|---|---:|---:|---:|
| PASS | 14 | 0 | 0 |

Regex e Gitleaks examinaram 620 linhas adicionadas. O diário reservado ficou fora da varredura.

### Código, cobertura e símbolos

O leitor remove a classificação de parágrafos e cercas. Normaliza prefixos e usa o
mesmo separador de campos na validação marcada e na busca geral. A validação da tabela marcada continua
a exigir cabeçalho, separador, largura e linhas de dados. Os estados `M`, `N`, `P`, `B` e `C`
preservam a interface entre o runner e o worker. A leitura do worker permanece vinculada ao
blob publicado. [Leitor](../../../bin/sdd#L2540)

Os oito casos do R10 em cada suíte exigem fase e diagnóstico, ou rc, diagnóstico e SHA publicado.
As asserções de R8, R9, F5 e F6 preservam as recusas por forma inválida e duplicidade de marca.
`split_row` e `separator` têm duas chamadas cada. Os cinco mutantes novos aparecem no catálogo.
A busca das grafias antigas ficou vazia na superfície revisada. [Sondas de DOCS](../../../tests/check-gates.sh#L3859) · [Sondas do worker](../../../tests/check-worker.sh#L2321) · [Catálogo](../../../tests/check-mutation.sh#L8282)

A sonda `bin/sdd _docs-proof-input proposals` emitiu uma linha por área concluída em fixtures de
60, 600 e 6.000 linhas, em cerca de 37, 39 e 125 ms, respectivamente. O caso de 6.000 linhas
mede o custo de acumular a saída de status concluídos.

### Sincronização da documentação

`cmp agents/sdd-docs.md .claude/agents/sdd-docs.md` retornou rc 0. As instruções e os dois
manuais passam a descrever a leitura de exemplos pendentes. Pela comparação com o checkpoint,
as instruções operacionais restantes estão no achado 1. O sensor de âncoras mediu 80, com zero
desvios, e `bash tests/check-todo.sh --count TODO.md` devolveu 80, o número da catraca.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O leitor usa a mesma divisão de campos para validar a tabela marcada e inspecionar todos os status. |
| Type Safety | A | O resultado mantém os registros esperados pelo runner e pelo worker, com validação da largura da tabela marcada. |
| Error Handling | A | O R10 expõe a pendência nas fronteiras que a r6 reproduziu e conserva as recusas por formato inválido e duplicidade. |
| Security | A | O worker mantém a prova no blob publicado e a pré-varredura do delta retornou zero ocorrências. |
| Performance | A | A leitura usa uma passagem da marca e uma do awk. A sonda processou 6.000 linhas em cerca de 125 ms. |
| Test Coverage | A | Os 24 Checks passaram e os oito casos de R10 em cada suíte medem recusas e o controle válido. |
| Documentation | B | O boot da QA ainda aponta para a execução de F7 depois de sua retirada do checkpoint. |
| **Overall** | **B** | O reteste encerra os achados da r6. O roteiro de QA ainda precisa refletir a decisão sobre F7. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O handoff de QA manda executar o F7, retirado do checkpoint em `7c0dec21`. Defeito de prosa. | [Boot](30-handoff-qa.md#L1002) e [índice](30-handoff-qa.md#L80) |
| 2 | LOW | O caso do F7 emite pendências espúrias quando duas tabelas completas aparecem em itens consecutivos. Limite aceito pelo dono. | [Leitor](../../../bin/sdd#L2588) |

### Reteste de R10, F7 e duplicidade

As duas jornadas usaram a preparação do F4, as entradas de R10 e F7 da QA e os
controles da r6. `bash /tmp/sdd-l8a-review-r7.SGxmFm/replay-runner.sh` executou
`bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS`.
`L8A_QA_ROOT="$PWD" bash /tmp/sdd-l8a-review-r7.SGxmFm/replay-worker.sh` publicou
os mesmos relatórios via `docs_world` e executou `bin/sdd-worker pr-ready "$MD" 412`
com `gh` simulado. Ambos os roteiros retornaram rc 0.

| Entrada | Fase | Resultado de `pr-ready` | SHA publicado simulado |
|---|---|---|---|
| Linha temática antes da lista | `DOCS` | rc 1, `pend` | `38f2bcd6d50b05695f9125a8009646f1e3724449` |
| Título Setext antes da lista | `DOCS` | rc 1, `pend` | `795062fff86ff9ce3dccd7ae4f74f31b4be8be10` |
| Comentário HTML antes da lista | `DOCS` | rc 1, `pend` | `b632dfb664cbdbcee1ef39c5f94b2225f09cda48` |
| Item vazio após Setext, com cerca sem fechamento | `DOCS` | rc 1, `pend` | `db00f71f351ae0461d8527f11fb271f271a54075` |
| Linha em branco entre linha temática e lista | `DOCS` | rc 1, `pend` | `b862ca628897c5a20b9651a9c146c4d040f664bd` |
| Marca única no exemplo | `DOCS` | rc 1, `pend` | `27a10926bbc60edd0db13a906c935242d06f2267` |
| Exemplo pendente e checklist concluída | `DOCS` | rc 1, `pend` | `9a804e132ef7bb9d4bc2d83d1912355eac44287d` |
| Exemplo e checklist concluídos | `PR` | rc 0, `ready` | `4336b18a9507eca3e8cc4d9f089211eaefd289bc` |
| F7, itens consecutivos completos | `DOCS` | rc 1, `Status` espúrio | `dd587e704067ce2c53cb9115da46639319a6e2db` |
| F7, itens completos separados por linha em branco | `PR` | rc 0, `ready` | `da99e32f13abfa41d2e3303d4748fdaa2fed6035` |
| F7, segundo item com pendência real | `DOCS` | rc 1, `Status` primeiro, três pendências | `9d249c3af77eb95aa96d1f20ef484a01a7715f7c` |
| Duas marcas, uma em código recuado | `DOCS` | rc 1, marca duplicada | `9f5da2506db4abc951bf7f0707973b4ff463df9c` |
| Uma marca sobre a checklist concluída | `PR` | rc 0, `ready` | `b4102b90e72d26081516433aae06e33013a309d8` |

O F7 com itens completos emitiu duas pendências, correspondentes ao cabeçalho e ao
separador do segundo item. Com `pend` na segunda tabela, a pendência real continuou
contada. O caso está fora dos 132 relatórios medidos conforme a decisão registrada pelo dono.
O defeito é uma recusa a mais e a decisão preserva Error Handling e Test Coverage.
[Reprodução da QA](30-handoff-qa.md#f7--duas-tabelas-completas-em-itens-consecutivos-bloqueiam-a-docs)

Para repetir o achado 1, compare `git show 7c0dec21 -- docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`
com o boot da QA. O commit retira a linha `F7` enquanto o handoff ainda manda executar
o Check e registra `pending`. O checkpoint atual tem 24 linhas `done`.

## Incrementos de conserto (R<n>)

Nenhum.

## O que virou incremento

- **R10**, achado 1 da r6, fechado por `f12c243d`. A célula retornou `1 1` e as jornadas
  repetiram as recusas por `pend` e a aprovação com tabelas completas.
- O achado 2 da r6 também foi encerrado em `f12c243d`. O handoff de EXEC agora pede
  a recusa de duas marcas. Os dois verbos recusaram duas linhas com a marca e aceitaram o
  controle com uma única marca. [Roteiro atualizado](20-handoff-exec.md#L283)

## O que foi refutado

- A cerca após a linha temática, o título Setext ou o comentário HTML ainda esconde a
  pendência. Com a mesma matriz e `bin/sdd _docs-proof-input proposals`, a cópia de `ef335a895a088a04f91f547086eec81257711d53`
  devolveu saída vazia nessas três entradas e `N|` no item vazio. O HEAD revisado devolveu
  `P|pend` nas quatro e manteve `DOCS` nos verbos públicos.
- A falsa pendência do F7 faz o leitor perder o status pendente do segundo exemplo. Com
  `pend` nesse exemplo, a contagem subiu de duas para três e o worker continuou recusando o
  SHA publicado. Com os itens completos separados, houve `PR` e `ready`.

## Achados fora de escopo

O worker recebe os registros abaixo para a limpeza pós-merge, conforme a orientação da missão.

- **F7, recusa de tabelas completas em itens consecutivos.** Reproduções e SHAs na matriz acima.
  O registro pós-merge aponta para o leitor e a reprodução da QA. [Leitor](../../../bin/sdd#L2588)
- **A sonda de HUP pode acusar processos após a saída.** Na QA, a primeira suíte terminou
  em rc 1 com três processos restantes, e a execução sob o coordenador passou. O registro que
  foi removido antes desta rodada está no commit `9a4ae711`. [Evidência da QA](30-handoff-qa.md#achados-fora-de-escopo)
- **O boot de QA da L8a ainda encaminha o F7 ao EXEC.** Atualizar o boot e a indicação de
  `pending` para apontar à decisão do dono e ao registro de pós-merge. [Boot e índice da QA](30-handoff-qa.md#boot-da-próxima-fase)

## Pendências / Decisions for a Human

Nenhuma.

## Boot da próxima fase

A DOCS pode começar pelo [checkpoint](checkpoint.md) e pelo [resultado do R10](#o-que-virou-incremento).
Ao escrever `45-docs.md`, use uma marca única e uma tabela fechada com `Status`. A #533
permanece aberta pelas lacunas do [inventário](record-I2.md). A decisão de `7c0dec21`
prevalece sobre o roteiro de F7 do handoff de QA.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Atualizar o roteiro de QA na limpeza pós-merge.

**Deferred (form)**

- A âncora do F3 no arquivo de achados indica a linha 480. A asserção está na 489, dentro
  da janela do sensor. [Asserção do F3](30-handoff-qa.md#L489)
- A âncora do cadastro do F1 indica a linha 197. A menção está na 206 e a consulta da
  revalidação está nas linhas 48–49. [Menção e consulta](30-handoff-qa.md#L206) · [Resultado](30-handoff-qa.md#L48)
- A âncora do guia do worker indica a linha 2179. O link está na 2188, dentro da
  janela do sensor. [Link do guia](../../../docs/pipeline.md#L2188)

**Outside scope (tracker)**

- F7 e a sonda de HUP seguem para o registro pós-merge. Os dois verificadores cortaram zero itens.

_Custo da revisão: skill `codereview` 2.30.6 da cópia versionada solicitada em `/home/joruge/.codex/skill-versions/codereview/2.30.6/SKILL.md`. O checkout local do marketplace em `13b6e72` traz a 2.30.7 e a referência publicada ficou sem verificação. Dois agentes por arquivo, dois verificadores e uma varredura em `gpt-6.1-terra`. Os agentes por arquivo leram quatro arquivos completos. As contagens informadas pelos agentes variaram de 3 a 14 chamadas. O verificador sinalizou a catraca e as evidências da r6 como dados consumidos pelo gate. A rodada conferiu a contagem da catraca e os 23 registros históricos da r6._
