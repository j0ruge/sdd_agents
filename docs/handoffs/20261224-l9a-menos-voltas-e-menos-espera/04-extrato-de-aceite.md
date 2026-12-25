# Extrato de aceite do L9a

A delegação `full` da campanha, assinada em 2026-12-24, autoriza cinco incrementos sobre `27063132`.
O objetivo é que uma volta de conserto custe menos suítes e menos espera, sem afrouxar prova.

1. A REVIEW lê o aviso da suíte que o gate acabou de passar, o mecanismo de prova da ADR 0029 sai, e o
   `review-ci` roda uma vez, depois dos bots.
2. O recibo do plano aceita linha em branco antes de um `F<n>`, e o tempo máximo da sessão do Codex vira a
   chave `CODEX_MAX_TURN_SECONDS`.
3. Retirado em 2026-12-25 por decisão do dono (decisão 11): os Checks lerem o log da suíte. Volta em outra missão.
4. Aviso de dois consertos no mesmo lugar, e a prova geradora da checklist da DOCS.
5. A QA não reabre por uma lista curta de arquivos de registro.

## Decisões do grill

As sete respostas são a opção recomendada (7 de 7), dadas pela delegação e sem o dono na sala. O corpo do PR
as lista para o aceite dele.

## O que toca regra do dono

- O aviso confere só o commit e a árvore limpa. A comparação de ambiente, modo e bytes que o `git status` não
  mostra deixa de existir. Os gates continuam rodando a suíte inteira.
- A decisão 1 do L6d e a ADR 0029 são emendadas pela ADR 0038.
- O vigia de silêncio, ideia 4 do CompozyOS, ficou fora: a medida não o sustentou.
- O texto novo da rule protegida vai como proposta e é aplicado no PR.
