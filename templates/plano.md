---
missao: <YYYYMMDD>-<slug>
data: <YYYY-MM-DD>
---

# Plano — <título da missão>

> **Teste de autocontenção:** uma sessão nova recebe o checkout, os três artefatos e o contrato do
> executor do kit que forneceu os templates. O aceite regular commita a missão e prepara a branch
> declarada, ou o TICKET Claude registra a branch criada. No aceite automático, confirme a preparação.
> O boot fornece a configuração, os templates e as notas recentes. Os três artefatos precisam indicar
> onde começar I1, a mudança, o Check e o resultado esperado.

## Contexto verificado (não re-descobrir)

<Fatos do repo confirmados durante o planejamento: caminhos, comandos que funcionam, versões,
pitfalls conhecidos. Cada linha economiza uma exploração cara em sessão headless. Ao lado de toda
contagem e de toda âncora vai o comando que a mediu: o aceite do `/sdd-plan` roda de novo uma
amostra deles, e fato sem comando não se reconfere.>

- <fato> — `<comando que mediu>` → `<o que ele imprimiu>`, ao lado de toda contagem e de toda âncora
  `arquivo:linha` (a âncora sem o comando volta ao planner no aceite)
- <fato externo> — <checkout>, <SHA de commit>, <predicado>, `<comando>` → `<resultado>`.
  Para um merge, comprove ancestralidade na ref de destino. Para conteúdo, leia o caminho no
  commit registrado e compare o trecho que sustenta o fato.

Declare as âncoras locais que o aceite deve conferir. Use uma linha
`sdd:plan-anchor caminho/arquivo:123` por referência no bloco. Quando o contexto não tiver
referência local por linha, deixe o bloco vazio. Fatos externos ficam fora dele.

<!-- sdd:plan-anchors-v1 -->
<!-- /sdd:plan-anchors-v1 -->

## Arquitetura da mudança

<Como a solução se encaixa no que já existe: arquivos tocados, contratos, fluxo de dados.
Diagrama só se ele explicar algo que o texto não explica.>

## Incrementos

A tabela executável vive em `checkpoint.md` (é ela que o runner lê). Aqui fica o **porquê** de
cada fatia — o detalhe que não cabe numa célula.

### <ID> — <título do incremento>

**O quê:** <a mudança, concreta>
**Onde:** `<caminhos editáveis e fase responsável>`
**Como (TDD):** <o teste que vem primeiro, e o que ele deve falhar antes de passar>
**Check:** `<comando>` → `<resultado esperado>`
**Sensor durável:** <teste/spec/lint que fica no CI provando isto para sempre — ou justificativa
de por que só cabe checagem manual efêmera aqui>
**Reversível por:** <como desfazer, se for a única fatia revertida>

Para um destino protegido em `.claude/`, registre o caminho e quem pode aplicar a proposta no PR.
No EXEC, registre o texto proposto em um arquivo da missão e use esse arquivo no Check.
A DOCS leva o texto proposto a `45-docs.md` para publicação no PR.
Se a instalação for autorizada, indique a fonte editável e o comando documentado.
Para outro destino protegido, confirme uma rota autorizada no grill antes de atribuir o incremento.

<!-- Preencha a tabela com um ID exato do checkpoint, como I1, ou com um destino concreto, como
`adiado → 20270101-proxima-missao`. O comando e o esperado ficam no Check do incremento.
Não use pipes dentro das células. Se não houver riscos, substitua a tabela por `Sem riscos.`. -->

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| <o quê> | <alta/média/baixa> | <o que fazemos se acontecer> | <ID exato ou destino do adiamento> |

## Verificação end-to-end

<O que provar quando todos os incrementos estiverem `done` — o comando e o resultado que
demonstram a métrica do `00-missao.md`.>
