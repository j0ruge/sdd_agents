---
missao: 20261216-l6h-mcp-do-chapeu
fase: DOCS
status: done
data: 2026-12-16 06:45
gate: "O checklist confere a autorização externa, as convenções das fases, a jornada real e a prova da resolução no TODO."
---

# Handoff DOCS · L6h

## TL;DR

A documentação descreve como o operador escolhe um catálogo STDIO,
como a instalação declara um nome e como cada backend registra uma
violação da seleção.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Contrato | `docs/adr/0032-hat-mcp-authorization.md` | ✅ | O aceite em bb4ccf92 registra o catálogo externo, o STDIO e a autorização por nome. |
| Configuração | `config/schema.md` e `README.md` | ✅ | 5e5bc530 documenta SDD_MCP_CONFIG, o exemplo de fixture e a declaração no chapéu da instalação. |
| Operação e telemetria | `docs/pipeline.md` | ✅ | 5e5bc530 distingue inventário observado do Claude e chamadas observadas do Codex. |
| Regra do kit | `.claude/rules/anatomia-do-agente.md` | ✅ | A atualização de 5e5bc530 foi aplicada em condução direta no checkout do kit, com o contrato da ADR 0032. |
| QA e kaizen | `30-handoff-qa.md` e `KAIZEN_LOG.md` | ✅ | O reteste confirma seis cenários com as CLIs, provedor sintético e servidores inertes. |
| Backlog | `TODO.md` | ✅ | O item da #359 aponta para 5e5bc530. O sensor conferiu as 68 âncoras. |


## Reteste da documentação após o PR

A revisão em `22b31100c4261fe045f58482585805c8a71c0ee8` confirmou os nomes de variáveis por servidor
no esquema, o limite de MCP do prompt Codex no pipeline e a orientação
sobre credenciais na ADR 0032. A jornada medida está em
[prova de ambiente e argumentos](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-review-native-proof.log).


A R3 confirmou no esquema o envio de variáveis de Git nomeadas para
o servidor escolhido. A política do provedor e da shell conserva a
filtragem existente. [Provas](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-review-native-proof.log)


A R4 conferiu as variáveis adicionais do catálogo, os nomes
reservados pelo runner e a saída do boot.
[Artefato público de provas](evidence-L6h.md)


A R5 verificou o catálogo e a regra do kit com a prova pública de
retry, retirada da autorização e close nas CLIs instaladas.
[Resultados por porta](evidence-L6h.md#jornada-por-porta)
