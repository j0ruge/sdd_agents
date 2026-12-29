---
missao: 20261228-l8b-runner-sensores-e-chapeus
atualizado: 2026-12-28 23:27
---

# Checkpoint — Runner, sensores e chapéus

> Arquivo lido por máquina. Manter as cinco colunas, uma linha por incremento e os tokens `pending`, `doing`, `done` e `blocked`. Cada Check contém comando e esperado entre crases, sem pipe na célula. A saída mesclada exige padrão ancorado em `^  ok    `.
>
> Executar uma suíte por vez, com `nice -n 10` na invocação externa e sem definir `SDD_TEST_JOBS`. Atualizar o checkpoint por último, depois do commit. A coluna Commit recebe somente o SHA curto nu, sem crases. Os recibos dos títulos de TODO ficam associados ao conserto na evidência da EXEC.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Medir a âncora na árvore certa | `o=$(bash tests/check-todo.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    rule: anchors use the relevant tree (' <<< "$o"); echo "$r0 $n0"` → `0 1` | done | 1ad2a1ff |
| I2 | Distinguir descarte de mescla | `o=$(bash tests/check-checkpoint.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    null discard keeps real merges guarded$' <<< "$o"); echo "$r0 $n0"` → `0 1` | done | 8f0dc94e |
| I3 | Retomar pela evidência da missão e avisar sobre cópias | `o=$(bash tests/check-preflight.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    resume checks phase evidence and agent copies$' <<< "$o"); o=$(bash tests/check-worker.sh 2>&1); r1=$?; n1=$(grep -c '^  ok    launch accepts only the selected resume$' <<< "$o"); echo "$r0 $n0 $r1 $n1"` → `0 1 0 1` | done | e675830a |
| I4 | Validar e aprovar todos os ADRs declarados | `o=$(bash tests/check-gates.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    approval covers the declared ADR set$' <<< "$o"); echo "$r0 $n0"` → `0 1` | done | 1320e41c |
| I5 | Listar resoluções com a base em outro worktree | `o=$(bash tests/check-gates.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r0 $n0"` → `0 1` | done | 341938bf |
| I6 | Simplificar consertos repetidos, alinhar chapéus e lembrar versões | `o=$(bash tests/check-autonomy.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    three hats share repeated fix locations$' <<< "$o"); o=$(bash tests/check-health.sh 2>&1); r1=$?; n1=$(grep -c '^  ok    third party reminder only warns when due$' <<< "$o"); echo "$r0 $n0 $r1 $n1"` → `0 1 0 1` | done | 6e18dadf |
| F1 | Priorizar a missão exata no fechamento do checkout atrasado (`30-handoff-qa.md`, seção F1) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); n1=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r $n0 $n1"` → `0 1 1` | done | dd5c0593 |
| R1 | simplificar e refazer a seleção de missão no `sdd close` (achado 1 da r1) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n=$(grep -c '^  ok    close rejects the neighboring mission after a failed exact fetch$' <<< "$o"); a=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); b=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r $n $a $b"` → `0 1 1 1` | done | 6efc78ae |
| R2 | Fixar a origem do OID da base no fechamento (achado 2 da r1) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n=$(grep -c '^  ok    close uses the base fetched by this invocation with competing fetches$' <<< "$o"); a=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); b=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); echo "$r $n $a $b"` → `0 1 1 1` | done | 438d8adc |
| R3 | Medir a perda de âncoras internas e aceitar o nome com barra em `sdd approve` (achados 3 e 4 da r1) | `o=$(bash tests/check-todo.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    anchors detect the removal of a valid internal symlink$' <<< "$o"); o=$(bash tests/check-gates.sh 2>&1); r1=$?; n1=$(grep -c '^  ok    approval accepts slash-prefixed mission names with declared ADRs$' <<< "$o"); echo "$r0 $n0 $r1 $n1"` → `0 1 0 1` | done | 4a00847a |
| R4 | simplificar e refazer a seleção de missão no `sdd close` diante de configuração ilegível (achado 1 da r2) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close rejects an inconclusive upstream configuration lookup$' <<< "$o"); n1=$(grep -c '^  ok    close rejects the neighboring mission after a failed exact fetch$' <<< "$o"); n2=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); n3=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); n4=$(grep -c '^  ok    close uses the base fetched by this invocation with competing fetches$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3 $n4"` → `0 1 1 1 1 1` | done | 82301cd7 |
| R5 | Medir a perda de âncora com cadeia interna de links acima de 40 saltos (achado 2 da r2) | `o=$(bash tests/check-todo.sh 2>&1); r=$?; n0=$(grep -c '^  ok    anchors detect the removal of a valid deep internal symlink chain$' <<< "$o"); n1=$(grep -c '^  ok    anchors detect the removal of a valid internal symlink$' <<< "$o"); echo "$r $n0 $n1"` → `0 1 1` | done | d00c17e2 |
| F2 | Simplificar e refazer a seleção da base em `sdd close` com múltiplas refs de mescla (`30-handoff-qa.md`, seção F2) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close follows the upstream with multiple configured merge refs$' <<< "$o"); n1=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); n2=$(grep -c '^  ok    close rejects an inconclusive upstream configuration lookup$' <<< "$o"); echo "$r $n0 $n1 $n2"` → `0 1 1 1` | done | 22aa9320 |
| R6 | simplificar e refazer a descoberta da base em `sdd close` quando a configuração existe sem ref de acompanhamento utilizável (achado 1 da r3) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close distinguishes an unmapped upstream from no upstream$' <<< "$o"); n1=$(grep -c '^  ok    close lists resolved findings with an unmapped upstream across worktrees$' <<< "$o"); n2=$(grep -c '^  ok    close follows the upstream with multiple configured merge refs$' <<< "$o"); n3=$(grep -c '^  ok    close rejects an inconclusive upstream configuration lookup$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3"` → `0 1 1 1 1` | done | 124847e3 |

> As notas de execução ficam em `checkpoint-notas.md`, no layout append-only do kit. O boot fornece as notas recentes. Não escrever narrativa dentro da tabela. Registrar nas notas as medições, os controles negativos e os nomes dos testes atingidos exclusivamente pela restrição de socket local quando a opção estiver ligada.
>
> Atos externos exigem registro commitado com seu SHA. Passos posteriores ao merge não são incrementos desta tabela.

## Insumos dos Checks da REVIEW (opcional)

Sem opt-in nesta missão. Os sensores usam repositórios descartáveis, histórico Git, configurações, stubs de comandos e boot do runner. Não foi comprovado um conjunto estático completo de insumos para dispensar execuções. Usar o leitor do kit e conservar as evidências de REVIEW vinculadas ao SHA revisado. Os sensores pedidos por mais de uma célula mantêm a forma canônica para o compartilhamento de execução suportado pelo leitor.

## Incrementos de fix (QA e REVIEW)

A fase que encontra o defeito acrescenta a linha `pending` na tabela. O EXEC recebe o trabalho pela derivação normal da fase.

- `F<n>` pertence à QA. O Check executável exige o teste de regressão e a repetição verde da jornada atingida. Falha que exige julgamento humano genuíno segue o contrato existente do handoff.
- `R<n>` pertence à REVIEW. Um incremento por correção CRITICAL/HIGH exigida. Reunir os MEDIUM/LOW baratos e exigidos em um lote por rodada, com prova de cada achado, incluindo a correção exigida pelo aceite funcional. Demais destinos seguem o contrato do reviewer.
- Com dois consertos concluídos na mesma parte e novo defeito ali, REVIEW ou QA abre um único incremento `simplificar e refazer <parte>`, sem duplicar uma linha já aberta. Referenciar as duas tentativas e preservar os testes que demonstram os casos. O EXEC retira os remendos e produz a versão mais simples que passa nesses testes. Não abrir um terceiro remendo nem introduzir parada ou confirmação humana.
- Uma nota de sabotagem que envolva segredo descreve a natureza da linha e o resultado da verificação sem reproduzir o literal. Toda linha concluída recebe o SHA nu do commit correspondente.
