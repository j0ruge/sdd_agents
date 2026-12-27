# Extrato de aceite — L9b

O dono escreveu "Pode aprovar" em 27/12/2026, antes de o plano ficar pronto. Este é o resumo do que foi aprovado em nome dele.

**O que muda**

1. **Suíte reaproveitada, só em missão do kit.** Se depois da última suíte verde só a pasta da missão mudou, o gate usa aquele resultado e diz de qual commit ele veio. Na dúvida, roda de novo. A suíte do `review-ci`, antes do merge, roda sempre inteira.
2. **Kit fixo nos projetos.** `sdd run`, `sdd retry` e `sdd close` rodam de uma cópia do kit no commit do momento. Editar o checkout principal do kit no meio de uma corrida deixa de pará-la, salvo quando a edição muda um agente ligado. Editar a cópia em uso ainda para.

**Escolhas do grill**

- O dono escolheu: reaproveitar a suíte só no kit.
- O worker respondeu pela opção recomendada: a cópia vale para `run`, `retry` e `close`; se a cópia falhar, a corrida para antes de abrir sessão.
- Respondida com a autorização por escrito do dono: dez projetos leem os agentes por link para o kit principal. Editar ou atualizar um desses agentes ainda para a corrida deles.

**O que o dono precisa saber**

- Cada versão do kit usada deixa uma cópia de uns 20 MB em `~/.cache/sdd/kits/`. A remoção é manual.
- Um erro de forma no checkpoint pode aparecer só na suíte inteira seguinte.

**Fora do lote:** checklist da DOCS em JSON, e encurtar o `CLAUDE.md` (issue #665).

**Provas:** dois Checks vermelhos na base, leitura independente APTO, ADR 0040.
