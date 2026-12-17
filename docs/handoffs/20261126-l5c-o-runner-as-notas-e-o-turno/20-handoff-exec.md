---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: EXEC
status: done
sessao: 01a22e64-82c9-73f0-9c6d-40c7ea77e16b
data: 2026-11-30 19:26
gate: 'npm_config_update_notifier=false bash tests/run-all.sh em c2a8db59: rc 0, suite green, 21 etapas e 1021 âncoras de mutantes válidas. Check R2 no mesmo conteúdo: 0 1 1 0 1. Todos os dez incrementos têm commit alcançável.'
---

# Handoff — EXEC — O runner, as notas, o plano e o turno

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os dez incrementos do checkpoint estão concluídos, incluindo R1 e R2 da REVIEW r1.
A suíte completa passou. A próxima verificação deve repetir o preflight de Git, a identidade da branch, a versão do rascunho e o piso de asserções antes de atribuir nova nota.

## Estado do repo

- **Branch:** `fix/l5c-o-runner-as-notas-e-o-turno`, sem upstream configurado. A referência local `origin/main` está em `8419a3ec`.
- **Último commit de implementação:** `c2a8db59` — fecha o R2.
- **Working tree:** limpo durante a medição em `c2a8db59`. Os registros de fechamento ficam em commit separado.
- **Suíte:** `npm_config_update_notifier=false bash tests/run-all.sh` → `suite green`, rc 0, na base `2918c52c` e em `c2a8db59`.
- **E2E:** sem `E2E_CMD` configurado. As jornadas de CLI usam repositórios e respostas do harness de teste.

## O que foi feito

- `bceac57a` — Delimitou e conferiu a tabela de notas no runner e no worker. O diagnóstico distinto do worker já tinha prova em `f7b8071` (L5b).
- `7862a9cf` — Fez a REVIEW reler os Checks `done` e nomear o incremento divergente, com esperado, obtido e rc.
- `8016c436` — Mediu âncoras e números do TODO na árvore de mescla projetada, sem alterar o checkout.
- `af9bb52f` — Aplicou a prova ao par base/HEAD antes de cada push prescrito ao publisher, com parada se a prova não concluir.
- `59d02c78` — Fez a aprovação recusar alterações externas e listar os caminhos antes de gravar a aprovação ou alterar o índice.
- `6ca59ad5` — Vinculou mitigações dos novos planos a um Check ou a uma missão de destino. A REVIEW avalia a suficiência.
- `1b6f504b` — Incluiu no turno comum duas regras com provas independentes, uma para timeout de Bash e outra para alvo literal de remoção.
- `5b0c3385` — Fez o planner escolher entre o par de skills e a forma combinada listada. O preflight diagnostica ambas e avisa sobre a capacidade ausente.

## Retorno da REVIEW r1

- `53fd54a8` (R1) — O preflight distingue Git com e sem suporte a `merge-tree --write-tree`, sem substituir a prova do publisher. Diagnóstico documentado em `5e22c963`.
- `c2a8db59` (R2) — O publisher compara a branch efetiva com a declarada antes do fetch e preserva a projeção na branch correta. O relay exige um único `risk_links: v1` no frontmatter de rascunhos novos antes de gravar. A REVIEW exige 34 asserções e acusa quando só 32 rodam.
- No R2, `bash tests/check-templates.sh` retornou rc 0 com as duas marcas novas e manteve a marca da prova da projeção. `python3 tests/check-codex-planner.py PlannerTest.test_new_draft_requires_risk_link_version` retornou rc 0 e um teste. As degradações dirigidas ficaram vermelhas e as cópias restauradas passaram.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Dez Checks nominais, comandos completos e SHAs. |
| `01-plano.md` | Disposição dos nove achados, ordem de provas e roteiros de QA e REVIEW. |
| `TODO.md` | Provas de resolução sem baixar a catraca. São 71 itens e nenhuma âncora fora do alvo. |

## Boot da próxima fase

Leia `00-missao.md`, a seção «Verificação end-to-end» de `01-plano.md` e o `checkpoint.md` desta missão. Na raiz do checkout, a configuração usa `TEST_CMD=tests/run-all.sh` e não configura E2E. Não há aplicação a iniciar.

- Use `bash tests/check-worker.sh` para comparar as leituras de notas no runner e no worker, e `bash tests/check-checkpoint.sh --selftest` para conferir o diagnóstico de Check divergente.
- Use `bash tests/check-gates.sh` para percorrer a recusa de aprovação, o controle limpo e os vínculos de riscos, incluindo o formato legado.
- Use `bash tests/check-todo.sh --selftest` e `bash tests/check-templates.sh` para verificar a árvore projetada e a parada antes do push. O publish do teste usa remoto descartável.
- Use `bash tests/check-dry-run.sh` para inspecionar o turno entregue. Use `bash tests/check-preflight.sh` e `bash tests/check-codex-runner.sh` para observar a descoberta pelo harness e a orientação do espelho do planner. No I8, a cópia só em cache não vale e a falta de uma skill opcional não altera os requisitos das outras fases.
- Para R1, repita `bash tests/check-preflight.sh` e confira o controle de publicação em `bash tests/check-templates.sh`. Para R2, use o Check da linha R2 e valide a recusa antes do fetch, o rascunho com versão única e a queda de 34 para 32 asserções. A branch vem de `00-missao.md` na sequência do publisher. PLAN continua lendo missões já materializadas sem a chave de versão.
- Na REVIEW, inspecione as células e rode `bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md` antes de atribuir a nota da rodada.

## Pendências / Decisions for a Human

- Não surgiu decisão de escopo no EXEC. Se a base avançar depois da medição, quem fizer o merge repete a prova com o novo par de SHAs.

## Riscos e não-feitos

- O diagnóstico Claude do I8 usa a lista da sonda existente. Sem essa lista, não afirma que mediu a disponibilidade. O planner decide pela lista de sua própria sessão.
- Se a missão não declarar uma branch publicável, o publisher para antes de buscar a base. A checagem de capacidade do Git no R1 não dispensa a prova da mescla na hora do envio.
- Os testes usaram fixtures do harness, sem sessão de planner ao vivo, sem publicação externa e sem executar `sdd health` no checkout com itens em aberto. A limpeza do TODO fica para o pós-merge.

## Achados fora de escopo

- Nenhum achado novo no R2. Os achados anteriores da execução permanecem em `TODO.md`, incluindo o autocontrole dos templates com diretório simbólico e a descoberta de rodada em checkout com colchetes.
