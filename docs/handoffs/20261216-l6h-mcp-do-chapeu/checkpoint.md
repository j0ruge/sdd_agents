---
missao: 20261216-l6h-mcp-do-chapeu
atualizado: 2026-12-16 04:52
---

# Checkpoint — O MCP do chapéu

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Aplicar a autorização STDIO do chapéu em Claude e Codex e provar admissão e recusa pelas portas do runner | `o=$(if [ -f tests/check-hat-mcp.sh ]; then bash tests/check-hat-mcp.sh; fi); r=$?; a=$(grep -cxF '  ok    hat MCP authorization matrix' <<< "$o"); echo "$r $a"` → `0 1` | done | 5e5bc5303d109d65dc3db0e75afdc61bec530cc9 |

## Insumos dos Checks da REVIEW (opcional)

O Check executa processos e monta instalações de fixture em tempo de execução. A REVIEW executa a célula no SHA revisado.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para regressão sanável e inclui no Check o teste de regressão e a repetição da jornada afetada. A REVIEW acrescenta `R<n>` segundo o contrato da rodada. O executor registra o hash curto do commit e atualiza a linha como último ato do incremento.
