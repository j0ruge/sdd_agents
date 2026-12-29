# Extrato de aceite — L7e

Aprovado pelo worker sob a delegação `full` assinada pelo dono. Este é o resumo que ele leria.

**O que muda**

1. **Conversa sem resposta não libera o merge.** Se outra conta, como o robô de revisão, encerrar um comentário do PR sem resposta do autor, o `pr-ready` recusa e diz qual é. O worker pode responder sozinho no comentário de um robô quando o conserto está provado. Comentário de pessoa fica para o autor.
2. **Textos do worker.** O defeito pequeno de comportamento entra na leva da rodada, sem abrir rodada própria. O conflito na linha F6 da gaveta do kit é resolvido pelo worker quando dá para manter os dois lados. O diário não é escrito na árvore em que uma corrida está viva. O fim da corrida manda conferir o `pr-ready`, em vez de dizer que só falta o merge.

**Escolha do grill:** o formato do registro de cada achado não muda, e o worker confirma o conserto antes de responder "Fixed in". Opção recomendada, respondida pelo worker.

**Fora do lote:** os outros cinco achados do rascunho de 22/12, que já saíram da fila.

**Provas:** dois Checks vermelhos na base, leitura independente APTO, nenhuma ADR nova.
