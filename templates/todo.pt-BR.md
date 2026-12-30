# TODO

Achados que **não cabem na missão atual** — registrados, nunca perdidos, nunca desvio de escopo.
Formato e ciclo de vida: `templates/todo.pt-BR.md` do kit sdd (uma variante por `OUTPUT_LANG`); a
forma é medida por `tests/check-todo.sh --check TODO.md --allow-empty`, do kit.

> **Esqueleto.** Dois `##`, nesta ordem, cada um seguido na linha de baixo pelo seu marcador:
> `<!-- sdd:open -->` para os achados, `<!-- sdd:decided -->` para o que não se reabre. O texto do
> heading é livre e segue o `OUTPUT_LANG`; o marcador nunca muda. Nenhum outro `##`. Dentro da
> seção aberta, as categorias `###` são livres (tema, quem destrava, "Bloqueia", "Decisão
> pendente"). Análise longa e roadmap moram em `docs/`; o item aponta com `Fonte:`.
>
> **Achado aberto** — cerca de 6 linhas (teto 8), caixa sempre vazia, atribuição na última linha, ou
> na de cima da `RECURRED`. Número que muda vai no corpo, nunca no título: o título é a chave do
> espelho de issues, e uma medida nele troca a chave a cada medição.
>
> ```md
> - [ ] **<título>** — `<arquivo:linha>` (`<símbolo>`) — <por que importa>. Direção: <o que fazer>.
>   Fonte: `<docs/…>` — descoberto por `<agente>` na missão `<slug>` (YYYY-MM-DD)
> ```
>
> **A âncora é medida.** O primeiro caminho depois do título nomeia um arquivo deste repositório, e
> o `<símbolo>` entre parênteses logo depois dele é **obrigatório**: uma crase de 4+ caracteres que
> ocorre nesse arquivo a até 10 linhas da linha — em qualquer ponto dele para `:1` ou sem linha. É a
> única crase medida, e a que o relatório de âncora fora do alvo nomeia. Nenhuma linha física da
> seção aberta passa de 120 caracteres, salvo `RECURRED` bem formada ou linha recuada só com a âncora.
> ([ADR 0011 do kit sdd](https://github.com/j0ruge/sdd_agents/blob/main/docs/adr/0011-ancora-do-todo-carrega-simbolo.md))
>
> **`#N` solto num arquivo que numera.** Quando um item aberto tem o título começando por
> `**<N>. `, o arquivo numera os itens, e um `#N` solto no corpo que coincide com o número de um
> item é recusado: para um leitor é o item N, para outro o PR N. Escreva `item N`, ou `PR #N`,
> `issue #N` ou `dono/repo#N` para o que não é o item. Num arquivo que não numera, o `#N` passa.
> Um `PR #N` solto é um pull request já mergeado deste repositório: sob `--baseline`, o `PR #N`
> de um item novo só passa quando o assunto de um commit cita `#N`. O resto, inclusive um PR
> deste repositório ainda aberto, vai como `dono/repo#N`.
>
> **Admissão de achados.** Ignore achados sem impacto em projeto real, salvo falha de segurança,
> perda de dados ou sensor ou gate que aprova o que não mediu. Registre essas exceções desde a
> primeira ocorrência quando a falha for alcançável em uso real. Para os demais achados admissíveis,
> procure a primeira ocorrência nas notas da campanha ou, fora de campanha, no handoff da missão.
> O incômodo contornado na hora que não parou a corrida nem deu veredito errado fica ali na
> íntegra na primeira vez. Se voltar, registre com `RECURRED` ou acrescente a ocorrência à linha
> `RECURRED` do item equivalente já aberto.
> Registre desde a primeira ocorrência o passo escrito do kit que vai voltar a cobrar de outro projeto
> uma rodada de revisão, uma suíte ou commits à mão.
>
> Falha reproduzida apenas pela injeção manual de um erro sem caminho demonstrado em uso real fica
> como limite no relatório ou no handoff. Registre ali a condição injetada, a evidência e o limite.
> Mantenha o caso fora do TODO, de `R<n>` e de `F<n>`. Simular uma condição demonstrada em uso real
> continua valendo como reprodução.
>
> **Registro decidido** — uma linha física, sem caixa, apontando a evidência:
>
> ```md
> - **<título>** — <o que se decidiu e por quê> — `<ADR | handoff | teste>` (YYYY-MM-DD)
> ```
>
> **Ciclo de vida.** Consertado por commit: o corpo ganha `RESOLVED by <hash>` (token do kit, igual
> em todo idioma). O item é **apagado**, nunca marcado, quando cada hash passa numa das duas provas.
> Ou `git merge-base --is-ancestor <hash> <DEFAULT_BRANCH>` retorna 0, ou
> `git merge-base --is-ancestor <hash> <head do PR>` retorna 0 e
> `gh pr view <PR> --json state,headRefOid` informa `MERGED` para esse head na hora da consulta.
> Encontre o PR com `gh pr list --search <hash> --state merged --json number,headRefOid`.
> Uma subseção esvaziada mantém seu título. Refutado, decidido, wont-fix ou risco aceito: não há o que
> commitar, então sai da seção aberta e vira registro decidido no mesmo commit. Duplicado é
> apagado, citando o sobrevivente; o que veio de outro projeto ou missão é antes dobrado na
> `RECURRED` do sobrevivente, como entrada nova (abaixo). Antes de registrar, leia os decididos e os
> abertos: o que está nos decididos não volta, e o que está nos abertos ganha uma entrada na
> `RECURRED`.
> Se o conserto remover ou mover o símbolo da âncora, reapontar para o texto ou símbolo substituto
> no commit do conserto. O sensor continua conferindo a âncora dos itens com `RESOLVED by`.
>
> **Onde vai o `RESOLVED by`.** No fim da última linha do corpo, ou dentro da linha `Fonte:` antes
> do `— descoberto por`; nunca numa linha própria, que num item no teto vira a 9ª linha
> (`9 content lines, cap is 8`), nem depois do descoberto-por, que tem de ser o último campo, nem na
> linha `RECURRED`. Sem espaço nos 120 caracteres, encurte o corpo.
>
> **Reincidência.** Achado que volta (outro projeto, missão ou sessão) ganha uma entrada, nunca um
> item novo. As entradas ficam numa linha só, `RECURRED <n>: <onde> (YYYY-MM-DD); …` (token do kit,
> igual em todo idioma), recuada dois espaços como o resto do item. Na primeira volta ela entra como
> a nova última linha do item, embaixo do descoberto-por, que não muda de texto e assim passa para a
> linha de cima dela; nas seguintes, a volta é mais uma entrada nessa linha, e o `<n>` sobe um. A
> primeira ocorrência fica no descoberto-por, e o `<n>` conta as voltas. Da mais velha para a mais
> nova, uma entrada por projeto e missão: a volta de um projeto e missão já listados, ou dos do
> próprio descoberto-por, não soma nada. O `<onde>` tem letras ASCII, dígitos e `._/-`, começa por
> letra ou dígito, não tem espaço, crase nem `#`, e nomeia a volta como `<projeto>/<missão>`
> (`dotp-remake/3.4b`), `<projeto>/pr<N>` (`magic_tutor/pr25`) ou, sem missão nem PR,
> `<projeto>/<YYYYMMDD>` do dia da sessão, com `-2`, `-3`… para as sessões seguintes desse dia
> (`magic_tutor/20261020-2`); `<projeto>` sozinho só na primeira volta dele sem missão nem PR. Bem
> formada, a linha não conta no teto nem na largura. Achado que está nos decididos não ganha linha:
> avise o humano, que decide se reabre.

## Aberto
<!-- sdd:open -->

## Decidido — não reabrir
<!-- sdd:decided -->
