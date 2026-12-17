# Aceite do plano L7c

Base `56a66441fbd52df327804c5d5066bb7a0bffa9f3`. Oito issues abertas da fila assinada, #481, #486, #488, #496, #499, #500, #523 e #524.

## Decisões delegadas

1. Registrar a instalação em commit próprio, com a autoria das mudanças conferida no índice.
2. Parar a primeira EXEC quando uma âncora sair da linha aprovada e indicar como corrigir.
3. Exigir leitura independente da versão entregue, com prova de que o primeiro incremento pode começar.
4. Contar a marca inválida em `M` e interromper o grill na devolução em que a marca aparece.
5. Guardar a referência de retomada localmente por checkout e missão. Mostrar ao dono a missão, o estado e o comando de retomada.
6. Consultar a posse do checkout antes de delegar e interromper quando a resposta for inconclusiva.
7. Medir um ID duplicado em um artefato alheio com as demais condições satisfeitas. O Check deve esperar o registro correto.
8. Registrar a referência Git usada nos novos aceites. O runner aplica o contrato vigente no aceite existente.

As oito respostas recomendadas foram conferidas com os recibos do relay e constam no registro do grill.

## Provas do aceite

- A base da branch foi conferida por `git rev-parse HEAD`. `git merge-base --is-ancestor 56a66441fbd52df327804c5d5066bb7a0bffa9f3 refs/heads/main` retornou 0 no checkout principal.
- O hash da fila assinada foi `c1fb4449a3731821ea8683ceb13a052c7739cdbd`. A consulta aos símbolos de `agents/sdd-planner.md` confirmou as linhas 116, 212 e 252. `cmp agents/sdd-planner.md .claude/agents/sdd-planner.md` retornou 0.
- A leitura independente deu **APTO** para I1. Identificou o leitor D22, o teste `PlannerContractTest.test_answer_marks` e a asserção sobre marcas inválidas. Foram conferidos os hashes dos três rascunhos antes de registrar o parecer. O plano e o checkpoint mantiveram os hashes abaixo.
- `tests/check-checkpoint.sh --check` aprovou oito linhas. `--red` mediu oito Checks vermelhos com `1` onde se espera `0`. Essa medida é anterior à criação dos testes. EXEC deve observar a falha do fixture pelo defeito descrito antes de implementar cada correção. `--risks-required` retornou 0.
- A ADR 0036 foi vinculada à missão e passou em `sdd adr check --mission 20261217-l7c-contrato-do-planner --phase plan`.

| Artefato avaliado | SHA-256 |
|---|---|
| `00-missao.md` antes de registrar o parecer | `3fad15fe0d34c0cbf1942b22dbdd794999b190cf6f222d3ef6b333eaf4b5c8c8` |
| `01-plano.md` | `76e21f4f0f59c8bcb80b2aa795bd8aaaffdc5b78a9e4786fef9318698b034fa7` |
| `checkpoint.md` | `5004d97f8e18ac87182075325bbf4c9474af6ef1b082ef28756a0112a03eb223` |
