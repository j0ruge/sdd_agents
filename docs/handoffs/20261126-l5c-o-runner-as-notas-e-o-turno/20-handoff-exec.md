---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: EXEC
status: done
sessao: 01a22d73-379c-7903-85c7-d7f595db9d30
data: 2026-11-30 14:58
gate: 'bash tests/run-all.sh em 5b0c3385: rc 0, suite green; bash tests/check-preflight.sh em 5b0c3385: rc 0 e uma marca nominal do I8. O checkpoint registra oito entregas alcançáveis.'
---

# Handoff — EXEC — O runner, as notas, o plano e o turno

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os oito incrementos do L5c estão concluídos e a suíte do kit passou.
A primeira verificação da QA é caminhar os fluxos públicos com os fixtures: notas, aprovação, preflight e publicação.

## Estado do repo

- **Branch:** `fix/l5c-o-runner-as-notas-e-o-turno`, sem upstream configurado. A referência local `origin/main` está em `8419a3ec`.
- **Último commit de implementação:** `5b0c3385` — escolha da forma de grill pelo harness.
- **Working tree:** o fechamento inclui como commit separado o handoff, o checkpoint, a nota e a prova do TODO.
- **Suíte:** `bash tests/run-all.sh` → `suite green`, rc 0, na base `c90e72be` e na implementação `5b0c3385`.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Oito Checks nominais, comandos completos e SHAs. |
| `01-plano.md` | Disposição dos nove achados, ordem de provas e roteiros de QA e REVIEW. |
| `TODO.md` | Provas de resolução sem baixar a catraca. São 70 itens e nenhuma âncora fora do alvo. |

## Boot da próxima fase

Leia `00-missao.md`, a seção «Verificação end-to-end» de `01-plano.md` e o `checkpoint.md` desta missão. Na raiz do checkout, a configuração usa `TEST_CMD=tests/run-all.sh` e não configura E2E. Não há aplicação a iniciar.

- Use `bash tests/check-worker.sh` para comparar as leituras de notas no runner e no worker, e `bash tests/check-checkpoint.sh --selftest` para conferir o diagnóstico de Check divergente.
- Use `bash tests/check-gates.sh` para percorrer a recusa de aprovação, o controle limpo e os vínculos de riscos, incluindo o formato legado.
- Use `bash tests/check-todo.sh --selftest` e `bash tests/check-templates.sh` para verificar a árvore projetada e a parada antes do push. O publish do teste usa remoto descartável.
- Use `bash tests/check-dry-run.sh` para inspecionar o turno entregue. Use `bash tests/check-preflight.sh` e `bash tests/check-codex-runner.sh` para observar a descoberta pelo harness e a orientação do espelho do planner. No I8, a cópia só em cache não vale e a falta de uma skill opcional não altera os requisitos das outras fases.
- Na REVIEW, use o `--green` sobre o checkpoint após inspecionar as células, antes de atribuir cada nota.

## Pendências / Decisions for a Human

- Não surgiu decisão de escopo no EXEC. Se a base avançar depois da medição, quem fizer o merge repete a prova com o novo par de SHAs.

## Riscos e não-feitos

- O diagnóstico Claude do I8 usa a lista da sonda existente. Sem essa lista, não afirma que mediu a disponibilidade. O planner decide pela lista de sua própria sessão.
- Os testes usaram fixtures do harness, sem sessão de planner ao vivo, sem publicação externa e sem executar `sdd health` no checkout com itens em aberto. A limpeza do TODO fica para o pós-merge.

## Achados fora de escopo

- Nenhum achado novo no I8. Os achados anteriores da execução permanecem em `TODO.md`, incluindo o autocontrole dos templates com diretório simbólico e a descoberta de rodada em checkout com colchetes.
