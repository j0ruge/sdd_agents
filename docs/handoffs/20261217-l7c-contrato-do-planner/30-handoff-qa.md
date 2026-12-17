---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
sessao: 01a28587-50b7-7b90-9a46-8dc0a0a35eba
data: 2026-12-17 17:11
gate: "No SHA de qa_tested_head, `python3 -B tests/test_planner_contract.py` deu 8/8, `bash tests/check-checkpoint.sh --green docs/handoffs/20261217-l7c-contrato-do-planner/checkpoint.md` deu 9/9 e `bash tests/run-all.sh` deu rc 0 (suite green, 23 etapas). `sdd install` e `sdd link-agents` seguidos da receita de `docs/plan-only.md` produziram um commit de instalação com três arquivos e árvore limpa. `sdd-plan-codex status 20261217-qa-resume` e `sdd-plan-codex recover 20261217-qa-resume` retomaram a pergunta e conservaram o recibo sem publicar o ID. `sdd-plan-codex readback 20261217-qa-readback` preservou o rascunho. `sdd approve 20261217-qa-readback` recusou o parecer após mudar o Check (rc 1) e aceitou após nova leitura (rc 0). `sdd run 20261217-qa-anchor --max-phases 1` deu rc 3 com deriva e zero sessões, com diagnóstico incompleto (F1). `sdd approve 20261217-qa-new-unmarked` e `sdd run 20261217-qa-new-unmarked --max-phases 1` aceitaram e executaram sem recibo de âncoras (F2). `sdd run 20261216-qa-old-approved --max-phases 1` abriu uma sessão para a aprovação legada."
qa_tested_head: 7e1d323f23208377e5e10661998c49e0816790bf
---

# Handoff — QA — Contrato do planner

## TL;DR

Percorri seis jornadas de terminal em fixtures Git. Os oito testes do planner, os nove Checks concluídos e a suíte integral passaram.
Confirmei dois defeitos na primeira EXEC. A recusa omite os textos da âncora e um aceite novo sem `plan_anchors` pode abrir EXEC com deriva.
Registrei dois incrementos de fix (`F1` e `F2`), zero specs de navegador e zero decisões humanas.

## Estado do repo

- **Branch:** `codex/l7c-contrato-do-planner`, cortada de `56a66441fbd52df327804c5d5066bb7a0bffa9f3`.
- **Último commit avaliado:** `7e1d323f23208377e5e10661998c49e0816790bf`.
- **Working tree:** limpa durante a medição.
- **Suíte:** `bash tests/run-all.sh` → rc 0, `suite green`, 23 etapas e 1039 âncoras do catálogo válidas.
- **E2E:** rota de terminal conforme `.sdd/config.sh`. O kit tem `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

`python3 -B tests/test_planner_contract.py` retornou rc 0, `Ran 8 tests`, `OK`.
`bash tests/check-checkpoint.sh --green docs/handoffs/20261217-l7c-contrato-do-planner/checkpoint.md` confirmou os nove Checks concluídos, incluindo R1.
`bash tests/check-todo.sh --anchors TODO.md` confirmou 83 referências, zero fora do alvo.

| Incremento / issue | Commit | Resultado do Check |
|---|---|---|
| I1 / #481 | `8bc8e42d` | Marcas inválidas entram em M e a recomendação chega ao artefato. |
| I2 / #486 | `870c3909` | A consulta distingue o checkout ocupado, os vizinhos livres e a posse inconclusiva. |
| I3 / #488 | `dca905be` | `status` e `recover` omitiram a sentinela em stdout e stderr. O transporte recebeu o ID privado e o recibo ficou registrado uma vez. |
| I4 / #496 | `f08326a2` | A receita isolou `.sdd/config.sh`, `.gitignore` e `TODO.md` no commit e recusou o índice já ocupado. |
| I5 / #499 | `f2988fa4` | O parecer saiu de uma sessão de leitura sem `--resume`. Após mudar o Check de I1, `approve` deu rc 1 com `the receipt does not attest to this version of the plan` e preservou o HEAD. Novo parecer liberou o aceite. |
| I6 / #500 | `2ac1bc3d` | O avanço da ref preservou a prova histórica. Ref sem ancestral e objeto ou conteúdo incorretos foram recusados. |
| I7 / #523 | `6a1ffbea` | O Check completo ficou vermelho para ID no vizinho ou com texto divergente e verde para o registro exato. |
| I8 / #524 | `b45de811` | O plano com recibo bloqueou a primeira EXEC com deriva, rc 3 e zero sessões. Após restaurar a linha, `run` deu rc 0 e abriu uma sessão. |
| R1 / #499 | `a0c34898` | `readback` gravou o parecer e preservou os bytes de `00-missao.md`. |

No controle legado, o binário de `56a66441fbd52df327804c5d5066bb7a0bffa9f3` aprovou o plano.
O runner avaliado retornou rc 0 e abriu uma sessão após o deslocamento da linha. O controle de aceite novo está em F2.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | F1 e F2 em `pending`, cada um com a regressão e a repetição da jornada na CLI. |
| `checkpoint-notas.md` | Uma nota de encaminhamento por incremento. |
| `tests/test_planner_contract.py` | Fixtures Git usados como base para repetir as jornadas. |

### F1

A recusa de deriva em `bin/sdd-plan-anchors.py:94` resume os conteúdos em hashes e confunde fim de arquivo com uma linha vazia.

1. Use a preparação Git de `PlannerContractTest.test_anchor_drift`. Em uma missão `20261217-qa-anchor` com `plan_anchors: v1`, registre `anchor.txt:2`. Grave e commite o arquivo original com `printf 'start\napproved evidence\nend\n' > anchor.txt` antes de aceitar com `sdd approve 20261217-qa-anchor`. Use um provedor simulado que conte as sessões abertas.
2. Antes da primeira EXEC, escreva uma das entradas abaixo em `anchor.txt`. Execute `sdd run 20261217-qa-anchor --max-phases 1` para cada entrada.
3. Restaure a entrada original e repita o comando como controle positivo. Na reprodução o controle deu rc 0 e abriu uma sessão.

| Entrada em `anchor.txt` | Observado, rc 3 e zero sessões em cada caso | Esperado, também com rc 3 e zero sessões |
|---|---|---|
| `printf 'inserted\nstart\napproved evidence\nend\n'` | Caminho `anchor.txt:2`, dois hashes e indicação da linha 3. | Exibir `approved evidence` como texto esperado, `start` como texto encontrado e indicar a linha 3. |
| `printf 'start\n'` | `found sha256 e3b0c442…`, o hash vazio. | Indicar fim de arquivo na linha 2. |
| `printf 'start\n\n'` | O mesmo diagnóstico da entrada truncada. | Indicar que a linha 2 existe e está vazia. |

Reteste pendente. O Check roda a regressão do diagnóstico e a jornada de lançamento de `test_anchor_drift`. Repita as três entradas pela CLI e o controle após a restauração.

### F2

`plan_anchor_action` em `bin/sdd:10839` dispensa a prova quando o campo e o recibo estão ausentes, inclusive na chamada feita por um aceite novo.

1. No mesmo tipo de fixture Git, prepare `20261217-qa-new-unmarked` com `aprovacao:` vazio, bloco de âncoras declarando `anchor.txt:2` e `plan_readback: v1`. Omita `plan_anchors` e `04-ancoras-aprovadas.json`. Commite o arquivo original `start\napproved evidence\nend\n`. Grave um parecer válido de I1 usando `snapshot` e `record` de `bin/sdd-plan-readback.py` com veredito `APTO`, e confirme o recibo com `check`.
2. Execute `sdd approve 20261217-qa-new-unmarked` e responda `y`. No SHA avaliado, retornou rc 0 e a aprovação foi commitada sem `04-ancoras-aprovadas.json`. Insira `inserted\n` no topo de `anchor.txt` e execute `sdd run 20261217-qa-new-unmarked --max-phases 1`. O comando retornou rc 0 e abriu uma sessão com a âncora deslocada.
3. Para o controle, use uma segunda missão, `20261216-qa-old-approved`, com `anchor.txt:2` e sem os campos de protocolo. Aprove-a usando o binário do objeto `56a66441fbd52df327804c5d5066bb7a0bffa9f3`. Com a mesma deriva, o binário atual executou `sdd run 20261216-qa-old-approved --max-phases 1` com rc 0 e uma sessão.

Esperado: um novo aceite exige prova versionada de âncoras e a deriva impede a primeira EXEC. A aprovação feita sob o contrato anterior segue habilitada. Reteste pendente. O Check roda o caso do aceite novo e a jornada da primeira EXEC. Repita também o controle com a aprovação legada.

## Boot da próxima fase

EXEC começa pelas entradas F1 e F2 deste handoff e pelos respectivos Checks em `checkpoint.md`. Após os dois incrementos em `done`, repetir as jornadas no novo HEAD e registrar os retestes aqui. REVIEW deve conferir os oito pares issue–SHA da tabela, R1 e as provas de reteste da admissão da primeira EXEC.

## Pendências / Decisions for a Human

Nenhuma.

## Riscos e não-feitos

- As jornadas usam provedores simulados. A suíte padrão deixou de fora os três testes nativos que exigem `SDD_TEST_NATIVE_CODEX`.

## Achados fora de escopo

Nenhum confirmado.
