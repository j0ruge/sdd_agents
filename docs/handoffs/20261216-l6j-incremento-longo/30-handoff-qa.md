---
missao: 20261216-l6j-incremento-longo
fase: QA
status: done
data: 2026-12-16 14:22
gate: "I1 mediu o retorno 3 sem abrir sessão nas três entradas de EXEC e a retomada após evidência Git válida."
qa_tested_head: 660fbc44add4a9a8ec8d0ef637cbb82e0ffbb829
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

[Handoff EXEC](20-handoff-exec.md)
