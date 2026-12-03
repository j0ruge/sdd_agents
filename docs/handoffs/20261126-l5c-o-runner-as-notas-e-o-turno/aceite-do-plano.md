# Aceite delegado — L5c

**Objetivo.** Corrigir os nove itens da L5c sem carregar trabalho já provado na L5b.

**Arquitetura.** O Bash do kit valida a tabela de notas, repete os Checks concluídos durante REVIEW, prova o TODO na árvore projetada, prende essa prova ao push e mantém os contratos do planner e do turno. A projeção é um incremento distinto da sua aplicação no publisher.

**Stack.** Bash, Git, GitHub CLI, Markdown e sensores do kit. O plano foi revalidado pelo relay Astra. EXEC usa Sol medium. QA e REVIEW usam Sol xhigh.

**Base.** 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0, mesma árvore da main confirmada após o PR #531. O trabalho vive no checkout fix/l5c-o-runner-as-notas-e-o-turno. O ADR 0028 passa no vínculo nos dois sentidos.

**Escopo e tamanho.** Nove itens e oito incrementos. O rascunho anterior tinha sete. Notas e regras de turno ficam agrupadas nas suas provas compartilhadas. A medida da árvore e a checagem pré-push têm provas diferentes e dependência explícita. A #467 permanece na L7e pela ordem assinada.

## Decisões

Os seis aceites existentes são a opção recomendada em cada recibo. A íntegra está em 00-missao.md e os seis IDs constam no diário da campanha. A revalidação não abriu outra pergunta.

## Incrementos e prova

Os oito caminhos, dependências e passos estão em 01-plano.md. Os oito comandos e resultados esperados constam de checkpoint.md. A leitura independente confirmou a autocontenção do primeiro incremento. As verificações da preparação passaram e a estrutura está ancorada.

~~~text
ok    checkpoint.md: I1 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I2 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I3 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I4 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I5 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I6 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: I7 is red at HEAD (prints '0 0 0', wants '0 1 1')
  ok    checkpoint.md: I8 is red at HEAD (prints '0 0', wants '0 1')
  ok    checkpoint.md: 8 pending Check(s), every one red at HEAD
~~~

O aceite não autoriza o merge nem dispensa preflight, execução, evidência de revisão ou recibo. A execução e os atos de publicação continuam sob grants próprios.
