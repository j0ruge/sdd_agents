---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 2
status: done
sessao: 01a22ea5-2eff-73a2-b3b6-3d6835099ab9
data: 2026-11-30 20:32
gate: 'Em 5c3cf923d5271f91c485bd41a3501415aa381521, npm_config_update_notifier=false bash tests/run-all.sh retornou rc 0 (21 etapas, suite green, 1021 âncoras de mutantes). bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md retornou rc 0 (10/10 Checks). Árvore limpa nas medições. Sem incremento pendente.'
reviewed_head: 5c3cf923d5271f91c485bd41a3501415aa381521
---

# Review — rodada r2 — O runner, as notas, o plano e o turno

## TL;DR

Rodada DELTA de `004c06c6` a `5c3cf923`. Os quatro achados da r1 têm provas verdes nos commits de R1 e R2.
A suíte completa passou nas 21 etapas e os dez Checks concluídos foram reexecutados com sucesso.
Nota A em todos os critérios. Nenhum novo incremento, alteração de código ou pendência para EXEC.

## Nota da rodada

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O publisher compara a ref efetiva com a branch declarada antes de buscar a base, e o relay valida a versão na entrada existente de materialização. |
| Type Safety | A | O relay compara a lista de valores com o único marcador admitido, e o publisher usa igualdade literal entre refs completas. |
| Error Handling | A | A falta da opção de Git acrescenta uma falha ao preflight, a divergência de branch para antes do fetch e o relay recusa o marcador inválido antes de gravar. |
| Security | A | Regex e gitleaks não encontraram credenciais no delta varrido, e a prova da mescla continua vinculada ao SHA usado no envio. |
| Performance | A | O preflight consulta apenas a ajuda local do Git. A nova guarda do publisher não acrescenta operação remota, e o autocontrole do sensor tem limites de tempo e memória. |
| Test Coverage | A | Os quatro reparos têm controles positivos e negativos nos testes nominais. A suíte passou e os dez Checks concluídos conservaram seus resultados. |
| Documentation | A | Os trechos alterados distinguem a sonda de capacidade da prova antes do push e a entrada de rascunho novo da leitura de missão legada. |
| **Overall** | **A** | Os quatro achados anteriores fecharam com reparos alcançáveis e provas repetidas. Não houve regressão confirmada no delta. |

## Achados da rodada

Nenhum achado novo confirmado no delta.

## Incrementos de conserto (R<n>)

Nenhum incremento novo. As dez linhas concluídas do checkpoint permanecem como estavam.

## O que virou incremento

| Achado da r1 | Incremento e commit | Prova repetida no HEAD revisado |
|---|---|---|
| #1 · Git sem projeção só diagnosticado na publicação | R1 · `53fd54a8`, documentação em `5e22c963` | O Git compatível recebeu a confirmação da opção. O fixture que remove só `--write-tree` manteve `--path-format`, acrescentou exatamente uma falha e indicou Git 2.38+. A projeção do publisher continuou coberta. Check `0 1 0 1`. |
| #2 · Publisher aceitava outra branch não-base | R2 · `c2a8db59` | O teste extrai a função do chapéu e verifica branch divergente, base, HEAD destacado e declaração vazia. Nos quatro casos, exige `status: blocked`, diagnóstico e trilha sem fetch, medição nem pedido de push. O controle nominal manteve os caminhos de publicação. O espelho instalado é idêntico byte a byte. |
| #3 · Relay aceitava novo rascunho sem a versão | R2 · `c2a8db59` | `python3 tests/check-codex-planner.py PlannerTest.test_new_draft_requires_risk_link_version` executou um teste e retornou rc 0. Ausência, vazio, versão diferente, duplicata e marcador fora do frontmatter foram recusados sem materializar. Um único marcador canônico materializou em cada controle. |
| #4 · Piso de 32 não detectava duas provas ausentes | R2 · `c2a8db59` | O autocontrole confirmou 34 asserções no controle e exigiu rc 1 com o diagnóstico de 32 após retirar as duas provas de mitigação na cópia temporária. O Check agregado de R2 imprimiu `0 1 1 0 1`. |

## O que foi refutado

- O rc 129 da ajuda não significa que a opção esteja ausente. No Git 2.43.0, `git merge-tree --write-tree -h` retornou 129 e anunciou `--write-tree`. O preflight identifica a linha da opção, e o controle sem ela toma o ramo de falha.
- A nova versão obrigatória não migra retroativamente planos legados. A exigência do relay vem antes de gravar um rascunho novo. A prova de I6 preservou o controle de missão legada na rota regular.
- A falta de saída bruta antiga nos insumos dos verificadores não demonstrou desvio nos resultados de EXEC. Esta rodada mediu novamente a suíte, os Checks e a contagem no HEAD declarado. As degradações históricas continuam atribuídas ao registro de EXEC, sem tratá-las como novas execuções da REVIEW.

## Achados fora de escopo

Nenhum achado novo a registrar. O relato histórico de intermitência do fixture de READ_EXTRA já tem item aberto e não foi refutado por uma execução verde. O backlog e a catraca foram preservados.

## Pendências / Decisions for a Human

Nenhuma nesta rodada.

## Evidências e cobertura

- Base DELTA `004c06c65290ca024722ce0aea6e48466f2b663d`, ancestral do `reviewed_head`. Foram seis commits e 17 arquivos inspecionados. O arquivo de notas ficou fora do diff lido e do pré-scan, conforme o escopo da rodada. O [relatório da QA](30-handoff-qa.md) registra os nove achados de origem, sem novos F.
- `npm_config_update_notifier=false bash tests/run-all.sh` retornou rc 0 em 1.244 s e confirmou 21 etapas e 1.021 âncoras aplicáveis no catálogo. A suíte não executou a campanha de mutação completa.
- `bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md` retornou rc 0 em 1.298 s. I1–I6 e I8 imprimiram `0 1`, I7 imprimiu `0 1 1`, R1 imprimiu `0 1 0 1` e R2 imprimiu `0 1 1 0 1`. Os dez SHAs de entrega são ancestrais do HEAD revisado. As provas nominais conservam as mitigações do plano identificadas pela QA, inclusive o controle legado, a parada do publisher e as duas regras de Bash medidas independentemente.
- `bash tests/check-todo.sh --count TODO.md` retornou 71, igual a `todo-findings 71`. `bash tests/check-todo.sh --anchors TODO.md` confirmou 71 medidas e zero fora do alvo.
- `bash tests/check-todo.sh --projected-merge 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0 5c3cf923d5271f91c485bd41a3501415aa381521 TODO.md` retornou rc 0, sem números abertos repetidos, com 71 âncoras medidas e zero fora do alvo. Vale para o par local, sem fetch ou push. Não houve execução operacional de `sdd health` no checkout da missão.

### Secrets Detection

| Status | Escopo | Resultado |
|---|---|---|
| PASS | 17 arquivos e 322 linhas adicionadas | Regex e gitleaks, zero achados e zero erros |

### Qualidade, testes e documentação

O preflight e o relay têm testes atualizados. O contrato de templates executa o bloco Bash do publisher em fixture com envio simulado e mede o piso em uma cópia temporária. O README, o guia de falhas e a descrição do pipeline concordam sobre a exigência de Git na publicação e sobre a continuidade da prova do par base e missão. Não há alteração de interface visual.

### Código morto e limpeza

Entre os símbolos novos no delta, `review_floor_probe` tem chamada no sensor, `mut_PRE_merge_tree_unchecked` consta no catálogo e o novo teste do relay é descoberto pelo unittest. A grafia anterior do diagnóstico do publisher não tem referência nos caminhos consultados. Não foi feita varredura de dívida anterior.

## Boot da próxima fase

Para DOCS, use as nove disposições e os SHAs de `30-handoff-qa.md`, o checkpoint e as provas de R1–R2 desta rodada para o registro da missão. A projeção local não substitui a prova do par que for publicado.

### Recommended Actions

- **Must Fix (CRITICAL)** — nenhum.
- **Should Fix (HIGH)** — nenhum.
- **Consider Fixing (MEDIUM/LOW)** — nenhum novo.
- **Deferred (form)** — nenhum.
- **Outside scope (tracker)** — nenhum novo.

_Cost footprint — codereview v2.30.2, cópia solicitada v2.30.1 difere apenas no campo de versão. Dois agentes por arquivo ou grupo e dois verificadores (gpt-6.1-terra), varredura inline limitada ao delta, quatro leituras integrais relatadas pelos agentes e 7–23 chamadas por agente._
