---
missao: 20261221-l8a-os-reincidentes
fase: EXEC
status: done
sessao: 01a29f30-2fba-7053-a721-ab080b8a1a4a
data: 2026-12-22 18:05
gate: `tests/run-all.sh` em `dbac33da` → rc 0 em 23 etapas, com 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in. `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` → rc 0, nove Checks verdes em `dbac33da` com a célula do F1 atualizada.
---

# Handoff — EXEC — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O F1 corrige o `pr-ready` com propostas preservadas em checklists de status mistos.
A suíte e os nove Checks passaram. A QA retoma pela reprodução do F1 no PR simulado.
A #533 segue aberta pelas lacunas da execução original.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado
- **Commit testado** `dbac33da`
- **Working tree durante os Checks** apenas a célula do F1 e o horário do checkpoint estavam atualizados sobre o commit testado
- **Suíte** `tests/run-all.sh` → rc 0 em 23 etapas, com 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in
- **E2E** `E2E_CMD` vazio. As jornadas do kit usam repositórios e PRs simulados.

## O que foi feito

- I1 (#545) · `47ae0d69` — O runner escolhe a última rodada no checkout literal, inclusive com colchetes.
- I2 (#533) · `24f1523f` — O handoff da R8 aponta para os 50 casos e 12 registros de controle. A issue segue aberta.
- I3 (#534) · `01d30f06` — O manual aponta para o guia do worker e conserva os destinos de navegação.
- I4 (#553) · `2b2d1743` — Merges da base oficial preservam o delta com as junções no briefing. Origem alheia ou incerta exige rodada integral.
- I5 (#554) · `c97aeab9` — O aviso de cota do Copilot dispensa disposição nas duas leituras do worker.
- I6 (#555) · `dec93431` — O worker confere todos os trechos propostos pela DOCS no HEAD publicado.
- I7 (#567 e L7e) · `b2b7cafb` — Duas provas independentes para os argumentos de PR e awk e para o lançamento de `sdd run`. A L7e usa o mesmo conserto.
- I8 (#618) · `bb7fceb1` — O Check do planner confere o fechamento antes e depois da retirada do TODO.

### Retorno da QA — F1

- `6e3cdbf9` — O `pr-ready` segue até a comparação dos trechos dos documentos ⛔ quando o relatório conserva blocos de documentos ✅. No reteste do EXEC, o cenário aplicado deu `ready <sha>` e o cenário pendente identificou o trecho de `operations.md` que divergia no local publicado. A suíte também recusou a proposta com caminho fora da checklist.
- `dbac33da` — Restaura a base da fixture entre o F1 e as provas de integração e de CI. A interferência apareceu na primeira reexecução dos Checks e deixou de ocorrer no recorte com as sondas subsequentes.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Comando e saída esperada de cada prova funcional. |
| [record-I2.md](record-I2.md) | Inventário da R8 e lacunas discriminadas por caso e controle. |
| [Guia do worker](../../worker.md) | Operação da campanha e do worker. |
| [Receita do planner](../../../agents/sdd-planner.md#check-for-closing-a-todo-item) | Verificação do título, do histórico e da prova funcional. |

Os registros abaixo preservam o vínculo entre o título, o conserto e o Check. Na receita do
planner, use o commit do registro como `record` e o comando da célula indicada do checkpoint,
com asserção sobre a saída esperada, como `functional_check`. O I7 tem duas asserções na mesma célula.
A conferência do vínculo histórico aceitou os oito títulos com os itens presentes e após sua
retirada simulada em cópia do TODO. Os Checks do checkpoint mediram as provas funcionais.

| Check | Título exato no TODO | Conserto | Commit do registro |
|---|---|---|---|
| I1 | A busca da rodada falha com colchetes no caminho do checkout | `47ae0d69` | `ff92799d` |
| I3 | O manual do pipeline acumula o guia completo do worker | `01d30f06` | `fa4cbbd1` |
| I4 | O `sdd review-base` pede rodada inteira depois de um merge da base, e o dono quer só o delta | `2b2d1743` | `96f0402e` |
| I5 | O `review-findings` lê o "sem cota" do Copilot como achado, e o `pr-ready` espera uma disposição | `c97aeab9` | `d113a85d` |
| I6 | O `pr-ready` responde `ready` com linhas `⛔` do `45-docs.md` ainda sem aplicar | `dec93431` | `d6041edd` |
| I7 | O `/sdd-worker` chamado com argumento entrega o trecho do `sdd run` com o `$1` trocado | `b2b7cafb` | `62a3669c` |
| I7 | O argumento do `/sdd-worker` reescreve os `$N` dos blocos bash | `b2b7cafb` | `62a3669c` |
| I8 | Um Check que lê um item do `TODO.md` fica vermelho depois do pós-merge | `bb7fceb1` | `50c27ae3` |

## Boot da próxima fase

Na volta da QA, comece pelo [F1 do handoff de QA](30-handoff-qa.md#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) e repita o bloco de reprodução do PR simulado #412. Confira `ready <sha>` com o trecho aplicado e `not-ready docs` com a divergência no trecho pendente. A célula F1 do [checkpoint](checkpoint.md) exige as duas asserções de `bash tests/check-worker.sh`.

Leia [00-missao.md](00-missao.md), [01-plano.md](01-plano.md) e
[checkpoint.md](checkpoint.md) nesta ordem. Na raiz do kit, com Bash, Git, Python 3 e jq,
rode `tests/run-all.sh` e
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`.

Use os cenários em `tests/check-gates.sh` e `tests/check-worker.sh` para percorrer `review-base`,
`review-briefing`, `review-findings`, `pr-ready` e a renderização de `/sdd-worker` em checkout e PR
simulados. Confira a seleção da rodada no diretório literal, a junção de merges oficiais, a recusa
para merge alheio, o aviso de cota e a aplicação parcial da DOCS. Para I7, confira as duas provas
e leve à L7e o SHA compartilhado. Para I8, rode
`python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup`.
O teste usa um repositório Git temporário, sem serviço externo. Para I2, confira o inventário e
mantenha a distinção entre resultados resumidos e saídas originais.

## Pendências / Decisions for a Human

- O operador da rodada final de mutação recebe as lacunas da #533 em
  [record-I2.md](record-I2.md#pendências-para-a-rodada-final-de-mutação). M01–M50 e C01–C05/C07–C11
  ainda carecem de comando completo, SHA executado, rc e saída. C06 e C12 têm o comando relatado
  e ainda carecem de SHA executado, rc e saída. Toda nova execução precisa de procedência própria.
- Depois da integração, o operador decide a retirada dos itens com prova, ajusta a catraca e
  sincroniza o espelho conforme a campanha.

## Riscos e não-feitos

- A receita de I8 exige o conserto e o registro como ancestrais de HEAD. Fluxos com squash
  precisam de prova de integração adequada ao seu histórico.
- A DOCS recebe a proposta de adequação de `.claude/rules/anatomia-do-agente.md` para as mudanças
  de revisão e fechamento, assim como o registro no `KAIZEN_LOG.md`.

## Achados fora de escopo

Sem novos achados fora de escopo no I8 e no F1.
