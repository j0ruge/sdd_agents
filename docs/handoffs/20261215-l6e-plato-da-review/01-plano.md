---
missao: 20261215-l6e-plato-da-review
data: 2026-12-15
---

# Plano — A REVIEW distingue achados persistentes de progresso com a mesma nota

## Contexto verificado

- `rg -n 'same set of letters|A plateau means' agents/sdd-reviewer.md` localiza a regra atual de parada. Ela usa as notas e remete aos commits que concluíram `R<n>`.
- `rg -n '^review_base_line\(|^review_delta_prompt\(|^checkpoint_rows\(' bin/sdd` localiza a decisão delta e o leitor do checkpoint. O boot já conhece o SHA que a rodada anterior leu.
- O registro na [issue #263](https://github.com/j0ruge/sdd_agents/issues/263) descreve notas B repetidas, `R<n>` resolvidos e a entrada de uma atualização de dependência entre duas rodadas.

## Incrementos

### I1 — Vincular o progresso da revisão aos achados e ao intervalo avaliado

**Onde:** `bin/sdd`, `agents/sdd-reviewer.md`, `templates/review.md`, `docs/pipeline.md`, `tests/check-dry-run.sh` e `tests/check-templates.sh` no EXEC. A cópia do agente vem do instalador autorizado. O responsável com escrita autorizada atualiza `.claude/rules/anatomia-do-agente.md` para registrar o conteúdo do boot.

**Como (TDD):** Usar a base delta já validada e os commits de linhas `R<n>` concluídas. Mostrar os SHAs do intervalo que o checkpoint não vincula diretamente a essas linhas. Provar em uma projeção que um commit independente aparece e o commit citado pelo `R<n>` é excluído da lista. Tratar uma revisão integral com base diferente como outro escopo de avaliação.

O revisor registra no relatório se cada achado anterior foi corrigido, persiste pela mesma causa ou pertence a um escopo alterado. Uma nota repetida admite outra rodada quando o relatório demonstra correções e aponta achado distinto. A decisão de parar cita o achado que persiste, uma regressão verificada no mesmo escopo ou a mudança interveniente que impede a comparação. O template usa os campos existentes do relatório e o sensor verifica a instrução de comparação.

Pela [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), a mudança reaproveita o boot delta, o checkpoint e o relatório. O incremento prova em conjunto quem produz a evidência e como ela orienta a revisão.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Uma letra repetida encerra uma revisão que está corrigindo problemas diferentes | Média | Conferir a causa dos achados e as correções comprovadas no relatório. | I1 |
| Um commit esperado da QA ou intermediário do executor é tratado como mudança independente | Média | Publicar apenas o vínculo que o checkpoint prova e exigir que o revisor classifique o restante pelos artefatos. | I1 |
| O boot lista uma correção já vinculada como alteração sem vínculo | Média | Provar a presença do commit externo e a ausência do commit `R<n>` no mesmo exemplo. | I1 |

## Verificação end-to-end

Executar a projeção da revisão delta e o sensor de templates. Conferir que o boot delimita
o intervalo, que a lista separa commits citados pelo checkpoint e que o relatório exige
uma decisão fundamentada nos achados.
