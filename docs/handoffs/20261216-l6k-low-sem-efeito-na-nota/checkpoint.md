---
missao: 20261216-l6k-low-sem-efeito-na-nota
atualizado: 2026-12-16 18:18
---

# Checkpoint — O LOW que preserva a nota

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Alinhar os destinos da REVIEW e provar a rejeição da regra antiga em cada ocorrência | `o=$(bash tests/check-templates.sh) && grep -cx '^  ok    review routing rejects unconditional LOW batching$' <<< "$o"` → `1` | done | b8861986bc0b8f9d3e18bf7c032d55bca14088a1 |

## Insumos dos Checks da REVIEW (opcional)

Executar o Check. O selftest cria controles em cópias temporárias e mede o resultado de processos filhos.

## Incrementos de fix (QA e REVIEW)

A QA registra defeitos sanáveis em `F<n>`, com teste de regressão e reexecução da jornada afetada. A REVIEW registra um `R<n>` por CRITICAL/HIGH a corrigir e reúne os consertos MEDIUM/LOW baratos requeridos em um lote por rodada, com Check próprio por achado. Um LOW dispensável que preserva a nota fica no relatório com o critério e o motivo. LOW documental de forma fica em `Deferred (form)`. Achado só de prosa que baixa a nota e defeito real fora do escopo seguem para `TODO_FILE`. Julgamento humano vai para as pendências da rodada.
