---
missao: 20261215-l6d-qa-pos-review
data: 2026-12-15
---

# Plano — A QA revalida o veredito quando a revisão muda o que foi testado

## Contexto verificado

- `rg -n 'qa_fix_ahead_of|^qa_substep\(|^gate_QA\(' bin/sdd` localiza os dois leitores do frescor e o retorno antecipado de `skipped`. O helper lê apenas `F<n>` na base `c652ba25`.
- `rg -n 'D21|1144 s' docs/handoffs/20261012-a-rota-da-qa/00-missao.md` localiza a decisão e a medição histórica do custo do reteste.
- `rg -n 'freshness:|with an interface|no interface' tests/check-gates.sh` localiza os casos de frescor existentes. Reaproveitar o fixture de fases para verificar as duas rotas e contar as chamadas.

## Incrementos

### I1 — Revalidar o veredito quando um `R<n>` traz mudança fora do handoff

**Onde:** `bin/sdd`, `tests/check-gates.sh`, `tests/check-dry-run.sh`, `agents/sdd-qa.md`, `templates/handoff.md` e `docs/pipeline.md` no EXEC. A cópia do agente vem do instalador autorizado. Atualizar a regra de verificação em `.claude/rules/anatomia-do-agente.md` pelo responsável com escrita autorizada no checkout do kit.

**Como (TDD):** Registrar em `30-handoff-qa.md` o SHA completo da árvore avaliada no campo `qa_tested_head`. O leitor verifica que o valor é um commit ancestral do candidato. Reusar `checkpoint_rows`, `qa_rewritten_after` e o leitor de artefatos da missão. Acrescentar a decisão para `R<n>` concluído nos caminhos que hoje consomem o frescor. Comparar a árvore avaliada com a árvore atual, considerando todos os commits do incremento e os dois nomes de um caminho renomeado. Dispensar nova sessão quando a comparação verificável se limita aos handoffs desta missão. Preservar vereditos legados quando não houver `R<n>` novo. Com evidência insuficiente e `R<n>` ainda não coberto, retornar à QA pela rota aplicável e registrar o novo commit avaliado.

Para o relatório da missão e para handoffs legados sem `qa_tested_head`, a comparação pode usar o último commit que tocou o artefato quando ele é anterior à correção. Um relatório trazido por merge ou restaurado depois da correção passa pela prova de origem dos bytes em `qa_rewritten_after` antes de ser aceito.

Escrever primeiro os casos do sensor. Com interface, um `R<n>` que toca um caminho fora do handoff requer o reteste no relatório, mesmo se o handoff de fechamento já tiver sido alterado. Sem interface ou com `skipped`, o gate pede um novo fechamento. Um `R<n>` só de artefatos da missão mantém o veredito. Cobrir também `F<n>`, um `R<n>` em mais de um commit, evidências legadas, evidência atualizada e a ausência de um `R<n>` concluído. Contar os retornos ao reteste antes e depois e registrar os resultados do fixture.

**Check:** ver `checkpoint.md`. O sensor deve imprimir a linha de aprovação da família de revalidação e retornar 0.

A partir da [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), a entrega fica em um incremento. O leitor de frescor e a rota do reteste já existem e a decisão de revalidação depende do mesmo conjunto de provas.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| O gate aceita uma evidência anterior a uma alteração da revisão | Média | Conferir o commit avaliado, o delta completo e o relatório da missão quando houver interface. | I1 |
| Artefatos da própria missão disparam QA em toda rodada | Média | Provar com fixture que um delta restrito ao handoff preserva o veredito. | I1 |
| Missões anteriores entram em QA sem mudança da revisão | Média | Preservar o caminho legado quando não houver `R<n>` novo a conferir. | I1 |

## Verificação end-to-end

Executar `tests/check-gates.sh` e verificar que o delta restrito ao handoff gera zero retornos
à QA, enquanto uma correção que muda outro caminho gera a rota de reteste ou fechamento prevista.
Atualizar a evidência no mesmo fixture e confirmar que a próxima fase volta a ser REVIEW.
