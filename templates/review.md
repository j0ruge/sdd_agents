---
missao: <YYYYMMDD>-<slug>
fase: REVIEW
rodada: <N — 1, 2, 3…; o arquivo se chama 40-review-r<N>.md>
status: <done | blocked — blocked só para a rodada que não pôde ser feita ou que espera decisão humana; rodada com achados é done, com a nota real>
sessao: <uuid da sessão que produziu esta rodada — serve para --resume>
data: <YYYY-MM-DD HH:MM>
gate: <a evidência de que o gate desta rodada passou — TEST_CMD resumido e árvore limpa; cada medida com o comando inteiro e o sha em que rodou, para ser refeita; "saídas em <caminho>" só quando o arquivo está lá>
reviewed_head: <o `git rev-parse HEAD` que a rodada leu antes de revisar, o sha inteiro (40 hex; 64 num repositório SHA-256) — a próxima rodada revisa só o delta a partir dele>
---

# Review — rodada r<N> — <título da missão>

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

<No máximo 5 linhas. O que foi revisado, quantos achados, quantos viraram `R<n>`, o que sobrou.
Esta rodada não conserta: o que ela entrega é a nota, os achados e os incrementos.>

## Nota da rodada

Registre o escopo. Se o briefing trouxer junções, leia cada `git show --remerge-diff <sha>`
e copie cada linha `review-junction <sha-completo> <resultado>` para um parágrafo próprio, na coluna 1, fora de listas e cercas.
Substitua `<result>` pela conclusão da leitura, inclusive `empty diff` quando o diff estiver vazio.

Em `gate:`, informe o comando integral de suíte, SHA, rc e se a suíte executou ou foi
reaproveitada. No reúso, cite o commit e o log original indicados no aviso da suíte verde. Registre o resultado
da suíte mesmo quando um Check divergir.

Antes da nota, registre o comando `tests/check-checkpoint.sh --green <checkpoint> --review <missão>`,
acrescente `--verified-inputs <sha>:<ids>` quando usado e informe o rc agregado e o SHA avaliado.
Informe por Check a decisão e o motivo. No reúso, cite o relatório
anterior e a rodada e o SHA da execução original. Copie as linhas `sdd:check-evidence` do sensor
sem editar, na ordem emitida, entre os marcadores abaixo. Retire a cerca Markdown ao escrever a prova.

~~~text
<!-- sdd:review-evidence-v1 -->
<!-- /sdd:review-evidence-v1 -->
~~~

Se um Check divergir, inclua nos achados o ID, o esperado, o obtido e o rc. Nenhuma linha `done`
significa que não houve medição. Registre também o `TEST_CMD` em `gate:` mesmo se um Check divergir.

⚠️ **O heading abaixo é `###` — três sustenidos — e a tabela é a do `codereview`.** O
`gate_REVIEW` procura o literal `^###[[:space:]]+Overall Grade` e faz parse das colunas
`Criterion` / `Grade` / `Rationale`. Escrito como `##`, o gate responde `NO-TABLE` e a rodada
não fecha — duas sessões independentes já derivaram esse erro, e este template existe por causa
delas. Não renomeie as colunas, não traduza os critérios: eles são contrato do skill, inglês em
qualquer repo.

A tabela deve conter as sete linhas de critérios e `Overall`, com os nomes abaixo. Mantenha
as linhas contíguas. Depois do início da tabela, a primeira linha em branco, linha de prosa,
novo título ou fim do arquivo encerra a leitura.

Qualquer critério com nota diferente de `A` reprova, **exceto** os nomeados em
`REVIEW_PROSE_CRITERIA` (`Documentation` e `Overall`), que passam com `REVIEW_PROSE_MIN_GRADE`
(`B`) ou melhor — ali a nota é sobre a prosa da própria missão, e conserto de prosa escreve prosa
nova para a rodada seguinte medir. Critério que a config não nomeia é estrito, inclusive nome que
ninguém conhece. `—` para "não analisado" reprova em qualquer linha. Revisão parcial não é
revisão: se um critério não foi analisado, analise.

⚠️ **A coluna `Rationale` também é lida, e placeholder nela reprova.** Célula vazia, célula
inteira entre `<` e `>` (é assim que os `<…>` abaixo vêm), célula que é só pontuação (`-`, `?`,
`...`, `…`) ou uma das palavras de preenchimento `PREENCHER` / `TODO` / `TBD` / `FIXME` / `XXX` /
`WIP` / `FILL ME`: o gate nomeia o critério e recusa a rodada. As palavras são comparadas como
**palavra**, não como grafia — `TODO:` e `TBD.` são a mesma coisa que as peladas, e foi por uma
tecla dessas que o selo já foi comprado. O `A` é comprado pela frase, não pela letra: a r1 de
`20260818-lote-facil` deixou `PREENCHER` nas sete justificativas e teria sido certificada.
Pontuação sozinha nunca é a ofensa — frase real que termina em ponto é frase real —, e `clean`,
`n/a` e `—` **não** são placeholder: são as justificativas curtas do próprio `codereview` e querem
dizer "medido, nada a dizer".

A mesma recusa vale para o campo `gate:` do frontmatter, a outra metade do selo: preencha com a
evidência real da rodada, nunca com o `<…>` que este template entrega. Ausente ele é deixado em
paz — há rodadas mais velhas que o campo —, mas **presente** reprova por qualquer placeholder,
inclusive o campo escrito e deixado em branco.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | <A> | <por quê, em uma frase> |
| Type Safety | <A> | <…> |
| Error Handling | <A> | <…> |
| Security | <A> | <…> |
| Performance | <A> | <…> |
| Test Coverage | <A> | <…> |
| Documentation | <A> | <…> |
| **Overall** | **<A>** | <…> |

## Achados da rodada

> Um item por achado, com severidade e âncora em `arquivo:linha`. O achado que precisa de conserto
> aparece de novo na seção seguinte, como incremento `R<n>` — nunca com hash: quem conserta é o
> executor, na sessão de depois. O que foi refutado vai para `## O que foi refutado`, com evidência.

Compare os achados em aberto pela causa e pelo escopo avaliados na rodada anterior.
Registre o commit e o Check que comprovam cada correção. Identifique o achado que persiste
pela mesma causa e os achados que surgiram com outra causa ou com uma mudança de escopo.
Quando a nota se repetir, cite a evidência que justifica continuar ou parar a revisão.

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | <CRITICAL \| HIGH \| MEDIUM \| LOW> | <o quê> | `<arquivo:linha>` |

## Incrementos de conserto (R<n>)

> **Esta rodada não conserta.** Cada achado que precisa de conserto vira uma linha `R<n>` na tabela
> de incrementos do `checkpoint.md`, e o `sdd-executor` a fecha em TDD, numa sessão de contexto
> próprio. Dê um `R<n>` a cada conserto CRITICAL/HIGH. Reúna os consertos MEDIUM/LOW baratos requeridos
> em um único lote com um Check por achado. Um aceite funcional pode exigir o conserto com nota A.
>
> Um LOW dispensável que preserva a nota fica no relatório, com localização, critério e motivo.
> Registre LOW de forma em `Deferred (form)`. Encaminhe a `TODO_FILE` o defeito caro ou fora de escopo
> e o achado só de prosa que baixa `Documentation`. Registre as decisões humanas nas pendências.
>
> ⚠️ Nada de `|` cru na célula do Check — a tabela é lida com `awk -F'|'`. Herestring, como abaixo.

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | <achado #1> | `o=$(bash tests/check-x.sh 2>&1); grep -c '^  ok    <asserção>' <<< "$o"` → `1` |

## O que virou incremento

> Um `R<n>` por item, com a linha exata que foi para o `checkpoint.md`. Achado "resolvido" sem
> incremento é rótulo: quem prova que fechou é o commit do executor, na rodada seguinte.
>
> Achado de rodada anterior já fechado entra aqui com o hash do executor e como se prova que fechou.

- <achado> — virou `R<n>` — <o que o Check exige para fechar>
- <achado da rodada anterior> — fechado em `<hash do sdd-executor>` — <como se prova que fechou>

## O que foi refutado

> Achado que você acredita estar errado **não** se resolve mudando o código para agradá-lo.
> Verifique; se estiver errado, registre aqui o porquê, com evidência. Concordar
> performaticamente com uma crítica equivocada é pior que o achado original.

- <achado> — refutado porque <evidência medida, não opinião>

## Achados fora de escopo

> O que não cabe nesta missão vai para o `TODO_FILE`, nunca para o diff: um item por achado, na
> seção `<!-- sdd:open -->`, no formato de `templates/todo.md`, e a referência aqui.

- <achado> — registrado no `TODO.md` (<data>)

## Pendências / Decisions for a Human

> O que exige julgamento humano: trade-off de arquitetura, quebra de contrato, decisão de produto.
> Se não houver, escreva `Nenhuma.` — a seção vazia é ambígua.
