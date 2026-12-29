# Extrato de aceite — L8e

Medido em 2026-12-29 16:57, sob a delegação `full` assinada pelo dono em 2026-12-29 (`9a3adc51f1ac`).

- **O que muda:** a resposta do worker num achado diz se ele foi consertado, adiado ou recusado, e a recusa nomeia a prova que faltou; `sdd-worker codex-wait` espera o recibo do Codex no head pedido, até 60 minutos; o `pr-ready` exige na rodada uma linha por junção com a `main`; falha que só aparece com erro injetado à mão vira limite registrado, sem abrir `R<n>` ou `F<n>`.
- **Tamanho:** 4 incrementos para seis itens da fila, estimados pelo planejador em 40–55, 30–45, 40–55 e 15–30 minutos. Formatos novos: a palavra do resultado na disposição e a linha `review-junction`. A disposição antiga continua valendo como consertada.
- **Ponytail:** uma linha por item na nota de dimensionamento do `01-plano.md`. Cortados um segundo leitor de disposições, um estado próprio para a espera, um segundo cálculo de junções e testes que leem prosa.
- **Grill:** duas perguntas, respondidas pelo worker com a recomendação. Na segunda, o worker acrescentou que o texto entregue ao revisor já traz a linha com o SHA de cada junção.
- **Provas:** `--check` 4 linhas, nenhuma cega; `--risks` rc 0; `--red` 4 de 4 vermelhos no HEAD; leitura independente APTO. Com isso, os critérios c e d do quadro PLAN-AUTO, que o rascunho deixou pendentes, estão atendidos.
