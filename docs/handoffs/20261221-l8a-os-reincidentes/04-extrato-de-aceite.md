# Extrato de aceite do L8a

A delegação `full` da campanha autoriza oito incrementos, um por achado
reincidente: #533, #534, #545, #553, #554, #555, #567 e #618. A base técnica é
`3a439c4a`, e o TODO de entrada registra 67 achados.

## Decisões do grill

As quatro respostas são a opção recomendada, dada pela delegação e sem o dono
na sala. O corpo do PR as lista para o aceite dele.

- O `pr-ready` bloqueia o merge enquanto houver proposta `⛔` da DOCS sem prova
  de aplicação no head do PR. Isto muda o costume do `dotp-remake`, onde o dono
  mandou aplicar as propostas depois do merge.
- Cada trecho proposto é conferido no local indicado. Se a redação aprovada
  mudar, a proposta muda junto.
- A revisão depois de um merge lê só o delta quando todos os merges vierem da
  base oficial. Nos outros casos ela é inteira. A ADR 0037 registra a mudança.
- A #533 só fecha com a prova de todos os casos. O lote pode terminar com sete
  dos oito itens fechados.

## Sobreposição com a L7e

O I7 conserta também o item do `sdd run` com o `$1` trocado, que está na fila da
L7e, com uma prova separada para cada título.

## Depois do merge

A retirada dos itens, a catraca e o espelho ficam para o pós-merge.
