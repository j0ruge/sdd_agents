---
missao: 20261221-l8a-os-reincidentes
fase: EXEC
status: done
sessao: 01a2a3e7-9034-7130-b91c-c495a23ce68d
data: 2026-12-23 14:57
gate: "`SDD_MUTATION_FIXTURE_ROOT=$checkout bash tests/run-all.sh` → rc 0 em 23 etapas, 155 sondas do worker, 3 casos nativos do Codex pulados por exigirem opt-in e 1040 âncoras válidas no catálogo. A suíte rodou numa cópia de `9bca4f44` com diff idêntico ao do conserto `f2eefe97e4002a58e92c43e3258aeefd89ead46d`. `$checkout` aponta para o checkout da missão, fora de `/tmp`. No checkout, o comando da célula R5 em `checkpoint.md` produziu `1 1`. `bash tests/check-todo.sh --anchors TODO.md` conferiu 69 âncoras."
---

# Handoff — EXEC — Os reincidentes

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O R5 faz o `pr-ready` preservar a checklist DOCS quando exemplos têm delimitadores recuados quatro espaços.
Os três cenários do PR simulado #412 retornaram `ready` com o SHA publicado. O Check imprimiu `1 1`.
A QA retoma pelas variantes de abertura e fechamento da REVIEW r3. A #533 segue aberta pelas lacunas na prova original.

## Estado do repo

- **Branch** `codex/l8a-os-reincidentes`, sem upstream configurado.
- **Commit do conserto** `f2eefe97` — fix(worker): preserva a checklist após exemplos de código recuados.
- **Árvore durante a suíte** cópia isolada de `9bca4f44` com o diff do R5, conferido com `git diff --binary`. O checkout da missão forneceu o diretório de fixtures porque `/var/tmp` é somente leitura no sandbox.
- **Suíte** `SDD_MUTATION_FIXTURE_ROOT=$checkout bash tests/run-all.sh` → rc 0 em 23 etapas, 155 sondas do worker, 3 casos nativos do Codex pulados por exigirem opt-in e 1040 âncoras válidas no catálogo.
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

### Retorno da REVIEW r1 — R1 e R2

- R1 · `89f5f7a5` — No PR simulado #412, o worker devolve `not-ready docs` com o caminho
  do relatório para o arquivo vazio e para o que contém só o cabeçalho. A jornada com todos
  os trechos aplicados, o controle só com `n/a` e o histórico legado continuam verdes.
- R2 · `d5761ae1` — O verificador passou a exigir o título exato da #533 uma vez na seção
  aberta do TODO e procurava `RESOLVED by` no corpo por busca textual. Em cópia isolada, a retirada e a marca
  de resolução saíram de rc 0 para rc 1. Também foram recusados caixa marcada, título duplicado,
  título fora da seção aberta e seção sem marcador. O controle com resolução só no vizinho
  retornou rc 0, assim como o inventário real de 50 casos e 12 controles.

### Retorno da REVIEW r2 — R3 e R4

- R3 · `4c9f4089` — O `pr-ready` devolve `not-ready docs` quando a checklist publicada contém
  `✗` ou `pend`, inclusive ao lado de propostas aplicadas. Com todos os trechos aplicados e a
  checklist regular, retorna o SHA publicado exato. O Check imprimiu `1 1`.
- R4 · `877409a1` — O verificador usa `tests/check-todo.sh --resolved` para identificar uma
  resolução válida em prosa no corpo do item com o título exato da #533. A citação em código
  no item real saiu de rc 1 para rc 0. Em cópia isolada, a retirada do item e a marca em prosa
  deram rc 1, inclusive com uma citação em código no mesmo item. O Check imprimiu `1` e as
  13 sabotagens do diff foram detectadas.

### Retorno da QA — F2

- `ed8b6cf8` — O leitor compartilhado da checklist reaproveita a detecção de cercas do runner
  ao buscar o cabeçalho. O recorte de `tests/check-worker.sh` retornou rc 1 sobre `55d746a9`
  com a nova sonda e rc 0 com a correção. A sonda exige o SHA publicado com a aplicação
  completa e confirma a recusa de um trecho divergente, de um status pendente real e de um
  relatório que só contém o exemplo cercado. O Check do F2 imprimiu `1 1`.
- No bloco de reprodução do F2, `q-applied` e `q-applied-example` retornaram `ready <sha>`
  com rc 0. `q-empty`, `q-header`, `q-pend` e `q-cross` retornaram rc 1 com
  `not-ready docs`. `bash tests/check-todo.sh --anchors TODO.md` conferiu as 69 âncoras.

### Retorno da REVIEW r3 — R5

- `f2eefe97` — O leitor compartilhado aceita até três espaços antes de um delimitador de
  cerca. Com a sonda nova sobre `9bca4f44`, o recorte de `tests/check-worker.sh` retornou rc 1.
  A abertura com quatro espaços encobriu a checklist e o fechamento interno com quatro espaços
  expôs o `pend` ilustrativo. Com a correção, as duas variantes e o controle com cerca de três
  espaços passaram e devolveram o SHA publicado. A suíte manteve as recusas de pendência real
  e de aplicação incompleta. As 18 sabotagens do código e da sonda foram detectadas em cópia isolada.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Comando e saída esperada de cada prova funcional. |
| [record-I2.md](record-I2.md) | Inventário da R8 e lacunas discriminadas por caso e controle. |
| [check-r8-record.py](check-r8-record.py) | Prova do inventário e do estado aberto da #533 no TODO. |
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

Leia [00-missao.md](00-missao.md), [01-plano.md](01-plano.md) e
[checkpoint.md](checkpoint.md) nesta ordem. Na raiz do kit, com Bash, Git, Python 3 e jq,
rode `bash tests/run-all.sh` e
`bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`.

No PR simulado #412, repita as duas variantes do achado 1 de
[40-review-r3.md](40-review-r3.md#achados-da-rodada). Busque em `bash tests/check-worker.sh`
as duas marcas da célula R5. Os mundos `docs-indented-open`, `docs-indented-close` e
`docs-valid-indented-fence` exigem `ready <sha>` com o SHA publicado. As fixtures usam
`gh` simulado e criam o repositório temporário na própria sonda.

No mesmo PR simulado, repita o bloco do
[F2 do handoff de QA](30-handoff-qa.md#f2--pr-ready-lê-um-exemplo-cercado-como-checklist-da-docs).
O cenário `q-applied-example` deve retornar `ready <sha>` com o SHA publicado. Em
`tests/check-worker.sh`, confira também os diagnósticos quando a checklist real tem pendência,
quando falta um trecho e quando o relatório contém apenas o exemplo.

Repita o [F1 do handoff de QA](30-handoff-qa.md#f1--pr-ready-com-propostas-de-documentos-com-status-mistos)
e as sondas R1 e R3 em `tests/check-worker.sh`. Confira `ready <sha>` com todos os trechos
aplicados e `not-ready docs` com trecho pendente, relatório vazio, checklist só com cabeçalho
ou status pendente na checklist. Para R2 e R4, rode
`python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py`.
O rc 0 exige o inventário fiel e o título aberto sem resolução. Em cópia isolada, cite
`` `RESOLVED by 24f1523f` `` em código no corpo do item e confira rc 0. Repita com a marca
em prosa ou com o item retirado e confira rc 1 em cada caso.

Use os cenários em `tests/check-gates.sh` e `tests/check-worker.sh` para percorrer `review-base`,
`review-briefing`, `review-findings`, `pr-ready` e a renderização de `/sdd-worker` em checkout e PR
simulados. Confira a seleção da rodada no diretório literal, a junção de merges oficiais, a recusa
para merge alheio, o aviso de cota e a aplicação parcial da DOCS. Para I7, confira as duas provas
e leve à L7e o SHA compartilhado. Para I8, rode
`python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup`.
O teste usa um repositório Git temporário.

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

O R5 encerrou sem novos achados fora do escopo.

Os achados 3 e 4 da REVIEW r2 seguem na seção aberta do [TODO.md](../../../TODO.md).
