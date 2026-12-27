# Extrato de aceite do L9c

A delegação `full` da campanha, assinada em 2026-12-26, autoriza três incrementos sobre `f9fd4a05`.
O objetivo é que os Checks e os estouros custem menos espera, com menos código, sem afrouxar prova.

1. Os Checks leem o que a suíte verde do mesmo commit imprimiu. Commit diferente, árvore suja, suíte vermelha ou
   saída ausente: o sensor roda de novo. Parte do protótipo de 110 linhas.
2. KISS e YAGNI nos chapéus de planner, executor, QA e revisor, e a mesma regra de entrada do `TODO.md` nos sete
   lugares que a citam.
3. Um passo da suíte que estoura o tempo repete só ele, uma vez, com aviso na saída. Dentro de mutante, nada muda.

## Decisões do grill

As duas respostas são a opção recomendada (2 de 2), dadas pela delegação e sem o dono na sala. O corpo do PR
as lista para o aceite dele.

1. KISS e YAGNI só nos quatro chapéus pedidos. Nos outros três lugares muda apenas a regra de entrada.
2. O passo que precisou de repetição não é reaproveitado pelos Checks. Os outros passos são.

## O que toca regra do dono

- Os Checks deixam de ser uma segunda execução independente quando a suíte verde é do mesmo commit (ADR 0039). O
  dono autorizou em 2026-12-24.
- Achado que não atinge projeto real é ignorado, menos falha de segurança, perda de dado e gate que aprova o que
  não mediu. As três exceções foram propostas pelo worker em 2026-12-25 e o dono pode vetá-las.
- O worker cortou do rascunho um script de recibo e dois arquivos de registro, usados só para marcar dois itens do
  `TODO.md` como resolvidos. Eles seguem o ciclo normal, como na L9a.
