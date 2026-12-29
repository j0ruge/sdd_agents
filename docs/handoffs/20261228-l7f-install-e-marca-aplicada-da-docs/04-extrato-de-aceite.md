# Extrato de aceite — L7f

Aprovado pelo worker sob a delegação `full` assinada pelo dono. Este é o resumo que ele leria.

**O que muda**

1. **O `sdd install` grava um comando de teste que existe.** Ele usa só os scripts que o projeto declara e o gerenciador do lockfile (Bun, pnpm, Yarn ou npm). Sem nenhum script de verificação, grava `TODO`, avisa, e o preflight continua recusando.
2. **O `sdd install` preenche a leitura das skills.** Na primeira configuração, grava em `READ_EXTRA` as pastas que o preflight pediria, mostra o que liberou e avisa do que não achou. Só leitura. Configuração que já existe não muda.
3. **Textos.** O corpo do PR ensina a marcar `✅` com o hash do commit na proposta que o humano aplicou. A skill do worker anuncia a consulta de uma missão avulsa, e o histórico dela registra a L7e.

**Escolhas do grill, todas pela opção recomendada, respondidas pelo worker**

- Sem script de verificação, gravar `TODO`.
- Gravar as entradas de leitura já ativas. **Muda a ADR 0019 §2**, e está na ADR 0041 para o dono conferir.
- Orientar o `✅` no modelo do PR, no publisher e no pipeline.

**Provas:** dois Checks vermelhos na base e leitura independente APTO.
