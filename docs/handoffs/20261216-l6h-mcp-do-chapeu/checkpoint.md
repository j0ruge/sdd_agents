---
missao: 20261216-l6h-mcp-do-chapeu
atualizado: 2026-12-16 08:35
---

# Checkpoint — O MCP do chapéu

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Aplicar a autorização STDIO do chapéu em Claude e Codex e provar admissão e recusa pelas portas do runner | `o=$(if [ -f tests/check-hat-mcp.sh ]; then bash tests/check-hat-mcp.sh; fi); r=$?; a=$(grep -cxF '  ok    hat MCP authorization matrix' <<< "$o"); echo "$r $a"` → `0 1` | done | 5e5bc5303d109d65dc3db0e75afdc61bec530cc9 |
| R1 | Retestar a projeção de ambiente, o limite do argv do provedor e a identidade de chamadas | `python3 -I tests/check-codex-adapter.py >/dev/null 2>&1; echo "$?"` → `0` | done | d668f161c301364965feb6a89a195afb2e642c13 |
| R2 | Confirmar a variável Git no servidor escolhido e sua ausência do provedor Codex e da shell do modelo | `python3 -I tests/check-codex-adapter.py AdapterTests.test_only_declared_mcp_servers_pass_the_native_boundary AdapterTests.test_mcp_environment_is_scoped_to_each_server >/dev/null 2>&1; echo "$?"` → `0` | done | 281cbbaaa6dc9163a304d1e56ff4a90a3356f63a |
| R3 | Revalidar o boot, os nomes reservados e o transporte de valores grandes | `bash tests/check-hat-mcp.sh >/dev/null 2>&1; m=$?; python3 -I tests/check-codex-adapter.py AdapterTests.test_large_mcp_environment_does_not_exceed_the_exec_entry_limit >/dev/null 2>&1; a=$?; echo "$m $a"` → `0 0` | done | 7711d583bd068016f432327a4cd7b852f0e4d051 |

## Insumos dos Checks da REVIEW (opcional)

O Check executa processos e monta instalações de fixture em tempo de execução. A REVIEW executa a célula no SHA revisado.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para regressão sanável e inclui no Check o teste de regressão e a repetição da jornada afetada. A REVIEW acrescenta `R<n>` segundo o contrato da rodada. O executor registra o hash curto do commit e atualiza a linha como último ato do incremento.
