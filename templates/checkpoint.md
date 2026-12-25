---
missao: <YYYYMMDD>-<slug>
atualizado: <YYYY-MM-DD HH:MM>
---

# Checkpoint — <título da missão>

> **Este arquivo é lido por máquina.** O runner faz parse da tabela abaixo para decidir a
> próxima fase. Não mude as colunas, não mude os tokens de status, não quebre linhas dentro de
> uma célula. Detalhe narrativo vai no `01-plano.md`, não aqui.
>
> ⚠️ **Nada de `|` cru na célula do Check.** A tabela é lida com `awk -F'|'`: um pipe cru parte a
> célula em duas, o Status lido passa a ser um pedaço do comando e o Commit passa a ser `pending`.
> O `gate_EXEC` reprova por "invalid status" e o `sdd status` imprime algo de aparência saudável —
> custou uma missão inteira até alguém olhar. O escape do GFM, `\|`, o runner **hoje entende**:
> `checkpoint_rows` remonta a célula por paridade de `\`, como o `gate_REVIEW` já fazia. Isso é
> rede de segurança, não licença — Check que precisaria de pipe continua virando herestring:
> `` o=$(cmd 2>&1); grep -c 'x' <<< "$o" ``, e o `tests/check-checkpoint.sh --check <checkpoint>` do
> kit recusa as duas formas em qualquer checkpoint.
>
> ⚠️ **A célula Commit leva o hash curto NU, sem crase.** `` `abc1234` `` renderiza igual ao hash
> nu, mas é a célula que o runner lê: o `checkpoint_rows` hoje tira a crase dessa coluna, e uma
> célula que não tem forma de SHA reprova o `gate_EXEC` com motivo próprio e para a linha como
> `no-work` antes de abrir sessão. Custou duas sessões EXEC sem trabalho em
> `20260921-amep-backend-0-1-0`.
>
> ⚠️ **Ao mesclar stderr e stdout, o `grep` dessa saída ancora em `^  ok    ` — quatro espaços, com o `^`.**
> Vale para `2>&1` ou qualquer outra grafia de mescla. Se o sensor não consegue rastrear a saída,
> cobra a âncora de todos os `grep` da célula. A marca de aprovação do test runner no início do padrão
> (`'^ *✓ '`) também ancora, e o `grep -c` que espera só zeros dispensa a âncora se a saída do Check
> traz apenas as contagens, um zero por `grep -c`. Sem âncora, grepar só o texto da asserção na saída
> mesclada não distingue `  ok    <asserção>` (stdout) de `  FAIL  <asserção>` (stderr). A forma certa:
> `` o=$(bash tests/check-x.sh 2>&1); grep -c '^  ok    <asserção>' <<< "$o" `` → `1`.
> Use a forma que o log da suíte responde, `o=$(bash tests/check-x.sh 2>&1)`, quando o Check lê
> um sensor. Com `--suite-log <log>`, só vale o resultado de um passo simples quando o recibo
> identifica o produtor `tests/run-all.sh` no mesmo commit e com a árvore limpa. Mesmo uma captura
> única precisa começar no primeiro passo declarado e registrado da suíte serial. As capturas
> seguintes precisam corresponder a passos consecutivos. Antes de uma captura, o leitor só aceita
> declarações literais de configuração e chamadas simples de sensores. Um comando desconhecido
> exige execução ao vivo mesmo que não deixe cabeçalho. A célula pode contar a saída capturada.
> Se contar linhas de um arquivo, roda ao vivo para ler o estado
> deixado pelo sensor. Se o log não responder, o sensor roda.
> O sensor é o `tests/check-checkpoint.sh --check <este checkpoint>` do kit (pelo caminho do kit).
>
> **Check por presença.** Identifique o artefato, a seção ou a linha pertinente, o ID e o
> conteúdo esperado. No controle negativo, deixe as outras condições satisfeitas e ponha o mesmo
> ID em outro artefato ou com outro texto. Rode a célula inteira e confira que só o registro
> correto produz o valor esperado.
>
> ⚠️ **Ato fora do git deixa um commit de registro.** O `gate_EXEC` lê 7 a 64 dígitos hex na
> célula Commit e nada mais. Quando o produto do incremento não é código — e-mail enviado, página da
> KB publicada, config no IdP, issue adotada —, o executor grava a evidência num arquivo da pasta da
> missão (`record-<ID>.md`: o que foi feito, a URL ou o ID que o prova, a data) e commita esse
> arquivo; o hash dele vai na célula. Palavra na célula é rótulo, e o gate a recusa.
>
> **Incremento do operador.** Quando a duração prevista exceder a janela do executor, comece o
> título com `[operator]` e um espaço. O planner descreve o comando, a duração e o Check rápido
> no `01-plano.md`. Na vez dessa linha o runner espera pelo operador. Execute o comando e o
> Check, commite `record-<ID>.md` com o resultado, salve a linha como `done` com o SHA do registro
> e retome com `sdd run <missão>`.
>
> ⚠️ **Passo depois do merge ou numa janela externa não é incremento.** O merge do humano, um
> yokoten nos repos-alvo, um smoke que exige a mesa livre: na tabela, cada um vira um `pending` que
> nunca fecha ou um `blocked` que para a linha inteira.
> O passo vai para `## Pendências para o humano` do `00-missao.md`, ou para a missão seguinte.
>
> Atualizar o checkpoint é o **último ato** de cada incremento — depois do commit, nunca antes.
> Status válidos: `pending` · `doing` · `done` · `blocked`.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | <título curto> | `<comando>` → `<esperado>` | pending | — |
| I2 | <título curto> | `<comando>` → `<esperado>` | pending | — |

> **As notas de execução não moram aqui.** Elas ficam em `checkpoint-notas.md`, ao lado deste
> arquivo, append-only, e o prompt de boot inlina as últimas 10 — a sessão nunca abre aquele
> arquivo. Medido: as notas eram 69% deste arquivo, e este arquivo era 44,7% de tudo que a missão
> releu. Este aqui é a **tabela** que o runner parseia, e só ela.
>
> ⚠️ Missão começada **antes** de `20260904-a-dieta-de-contexto` mantém as notas dentro do próprio
> `checkpoint.md`: o runner detecta pela presença do arquivo irmão e não migra nada em voo.

## Insumos dos Checks da REVIEW (opcional)

Declare os insumos fora da tabela. Só declare um Check após inspecionar a célula e confirmar
um conjunto finito de arquivos diretos e transitivos, configurações e ferramentas efetivas.
Cada declaração tem um ID, caminhos literais relativos à raiz e ferramentas identificadas por
`@<nome>`. Uma leitura dinâmica, efeito colateral relevante ou dependência externa cuja identidade
não pode ser verificada exige execução. Checks que leem logs do runner ou metadados da sessão, como o
ID de coordenação e o rótulo do reflog, ficam fora do opt-in.

~~~text
<!-- sdd:review-inputs-v1 -->
sdd:review-inputs I1 tests/check-example.sh tests/fixtures/example.txt @cat
<!-- /sdd:review-inputs-v1 -->
~~~

Na REVIEW, `--green <checkpoint> --review <missão>` consulta a base pelo leitor do kit.
O revisor passa `--verified-inputs <sha>:<ids>` com os IDs cuja declaração ele conferiu
contra os insumos completos. O SHA deve ser o HEAD revisado. Sem essa confirmação e uma
prova compatível, o sensor executa a célula. A chamada `--green <checkpoint>` mede todas
as linhas concluídas. Nas duas, um sensor pedido por várias células roda uma vez só, quando cada uma
começa por `o=$(bash tests/check-<nome>.sh 2>&1); …`, tudo está commitado e os Checks podem rodar lado a
lado (no kit, ou com `SDD_TEST_JOBS` acima de 1). Guarde os registros `sdd:check-evidence` produzidos pelo sensor no relatório
da rodada, entre `<!-- sdd:review-evidence-v1 -->` e `<!-- /sdd:review-evidence-v1 -->`.
A evidência vincula a rodada ao SHA revisado e usa os arquivos inteiros, incluindo o instrumento.

## Incrementos de fix (QA e REVIEW)

> Duas fases escrevem na tabela acima depois do EXEC, pelo mesmo motivo e pela mesma rota: quem
> **acha** não conserta, e o `current_phase()` devolve a bola ao EXEC sozinho porque uma linha
> `pending` reprova o `gate_EXEC` antes de o gate da fase que a escreveu ser lido.
>
> **`F<n>` — `sdd-qa`**, quando um bug sanável é reprovado. O Check obrigatoriamente inclui
> **regression test passa** + **re-walk da jornada impactada verde**. Bug que exige julgamento
> humano NÃO vira fix — vai para "Decisions for a Human" no handoff de QA.
>
> **`R<n>` — `sdd-reviewer`**, um por conserto CRITICAL/HIGH requerido. Reúna os consertos MEDIUM/LOW baratos requeridos
> num único lote por rodada, com um Check por achado dentro da célula. Inclua o conserto exigido
> pelo aceite funcional com nota A.
> Um LOW dispensável que preserva a nota fica no relatório com critério e motivo. Achado caro,
> defeito fora de escopo ou problema só de prosa que baixa a nota vai para `TODO_FILE`.
> Julgamento humano vai para as pendências do `40-review-r<N>.md`.
