---
missao: 20261216-l6i-preserva-achados-qa
fase: EXEC
status: done
data: 2026-12-16 11:12
gate: "I1 passou com a receita de arquivo preservado, a reabertura de QA e o item completo no PR."
---

# Handoff EXEC · L6i

O commit `f66e06987f1cf32d4ed24cf7df715a395e3546ca` muda a recuperação do handoff refutado e as instruções
de publicação. O arquivo rastreado fica na missão, em `29-qa-refutada-<sha>.md`,
e a QA recebe o caminho `30-handoff-qa.md` para a próxima prova.

## Evidências

| Controle | Antes | Depois |
|---|---|---|
| Conteúdo do handoff bloqueado | Arquivo removido. | Blob arquivado idêntico, inclusive o achado sem `kit:`. |
| QA após a recuperação | `QA` pela falta do `30`. Novo handoff leva a `REVIEW`. | `QA:plan` na fixture com interface e `REVIEW` depois da nova prova. |
| PR com item omitido | `DONE`. | `PR`, zero de um marcador exigido. |
| PR com item completo | O achado não estava na árvore. | `DONE` e as duas continuações iguais ao arquivo. |
| PR com uma continuação cortada | A comparação não tinha o item original. | O comparador acusa a perda, com a contagem do gate em uma ocorrência. |

O RED funcional executou a antiga operação. A fixture perdeu o arquivo
e avançou a `DONE` com o achado omitido. O GREEN executou a nova
operação e conferiu o blob, a nova QA e o texto entregue ao PR.
`tests/check-gates.sh` confirmou o Check I1. O código do runner usa
os mesmos leitores nas duas versões.

[QA](30-handoff-qa.md) · [Issue #396](https://github.com/j0ruge/sdd_agents/issues/396)


## Prova da receita publicada

O sensor agora compara o bloco de recuperação inteiro, com o SHA,
a origem e o destino do movimento. Em `260eed021457f76be3fb9c52ea3a44c131afcd1f`, trocar a origem
por um arquivo alheio preservando os demais trechos aciona
`unknown QA recovery recipe`. O comando publicado passa a prova
de arquivo, fases e texto no PR.


## Correções da revisão pública

Em `c6c5d20b8e3420791f18d06eebe2b1d89d31ff61` o arquivo histórico ficou fora da seleção do boot e do
censo. O publisher continua a ler suas ocorrências de `- kit:`.
Antes da correção, o boot selecionava o `29` e mostrava seu resumo
histórico. No reteste selecionou o `20-handoff-exec.md`. Os dois
espelhos foram sincronizados por `sdd install --force` e conferidos
com `cmp` pelo Check R1.
