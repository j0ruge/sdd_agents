---
missao: 20261216-l6j-incremento-longo
fase: QA
status: done
data: 2026-12-16 14:22
gate: "I1 mediu o retorno 3 sem abrir sessão nas três entradas de EXEC e a retomada após evidência Git válida."
qa_tested_head: 17f26f5b097a25ddd2751f3343d59809f4d2bd8d
---

# Handoff QA · L6j

A jornada usou a CLI real e repositórios Git da fixture de terminal
`tests/check-operator-increment.sh`. O harness foi substituído por um
contador de aberturas. A duração no plano desta fixture é nominal.

1. O runner abriu uma sessão na fixture para I1. Quando I2 ficou na vez,
   retornou 3 com o ID e o caminho do plano. O ledger registrou
   `operator-increment`, e o contador permaneceu em uma sessão.
2. A entrada normal, EXEC forçado e `sdd retry` ao chegar diretamente a
   I2 retornaram 3 com zero sessões, tanto em `pending` quanto em `doing`.
   Cada caminho manteve o checkpoint.
3. O comando do operador na fixture produziu o registro e o Check
   esperado. Após o commit alcançável e a marcação de I2 como `done`,
   o runner abriu a sessão para I3.
4. As evidências Git inválidas foram recusadas. Um caso com dois
   incrementos do operador esperou por cada um na sua vez. Os casos
   `blocked` preservaram o motivo da parada.

A asserção do ledger falhou em uma cópia que manteve a espera
e omitiu só o registro. A mesma asserção passou com a escrita
do evento `blocked` e da categoria `operator-increment`.

## Contagem da sessão anterior

A revisão externa apontou a perda da contagem quando a sessão conclui I1
e a próxima linha é do operador. Ao reproduzir no head publicado, o
ledger registrou `3 null null` para pendentes antes, pendentes depois e
total. O leitor classificou uma sessão como `churned`.

Com a correção, o ledger registrou `3 2 3`. O leitor classificou uma
sessão como `advanced` e zero como `churned`. O teste confere o ledger
bruto antes de dar à sua cópia uma atribuição de kit comparável. Os
motivos das linhas `blocked` e da evidência inválida continuam cobertos.

## Limites e recuperação

A CLI informou a espera com `--max-phases 1` depois da sessão de I1.
Com o orçamento esgotado, as três entradas informaram a tarefa do
operador. Depois da conclusão de I2, o orçamento bloqueou a sessão
comum seguinte até a retomada com o orçamento padrão.

EXEC forçado com uma ADR ausente retornou 3 com o caminho da ADR
e zero sessões novas. Com o ledger indisponível no Codex, a espera
retornou 3, registrou o aviso e chamou o pager da fixture. O retry
de uma linha marcada `blocked` também retornou 3 e chamou o pager.

## Nova base da missão

O teste de terminal de execução e retomada passou em `ac35ad6e2fae293951f44b444b1f671e71436566`,
após a integração do PR #594. A projeção manteve 66 achados
e conferiu as âncoras. O gate da QA verifica a suíte nessa árvore.

## Aviso de ADR e conclusão por retry

Com `ADR_CHECK=warn` e o ledger indisponível, a fixture anterior
devolveu 1 antes de anunciar a espera. A CLI corrigida manteve o
aviso, devolveu 3, nomeou o incremento do operador e chamou o pager.

Um retry que concluiu I1 abriu uma única sessão e encontrou I2 do
operador. A fixture anterior escreveu `retry-gate-red` no ledger
e no pager. A correção escreveu `operator-increment` nos dois.

## Reteste após o PR #595

O teste de terminal passou em `17f26f5b097a25ddd2751f3343d59809f4d2bd8d`, que inclui a nova base e
os ajustes do pager no retry e com ADR. Os 66 achados mantiveram
âncoras válidas. O gate da QA verifica a suíte na árvore integrada.

[Handoff EXEC](20-handoff-exec.md)
