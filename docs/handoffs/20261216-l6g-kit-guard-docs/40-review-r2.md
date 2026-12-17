---
missao: 20261216-l6g-kit-guard-docs
fase: REVIEW
status: done
rodada: 2
data: 2026-12-16 03:10
gate: "TEST_CMD tests/run-all.sh executado no SHA 361702dc99d5839d2f8b5daff2d63cbfcc1d5019 com rc 0. I1 retornou 0 1 e R1 retornou 0 5 no mesmo SHA."
reviewed_head: 361702dc99d5839d2f8b5daff2d63cbfcc1d5019
---

# Review · L6g · Revalidação da exceção de documentação

## TL;DR

O R1 cobre os quatro achados do CodeRabbit. A guarda refaz as leituras
depois da prova do histórico, preserva os dois caminhos de um rename
staged, compara nomes completos e conserva o par de SHAs no aviso.
A matriz chegou a 32 cenários.

## Provas

- `tests/check-checkpoint.sh --green docs/handoffs/20261216-l6g-kit-guard-docs/checkpoint.md --review 20261216-l6g-kit-guard-docs`
  executou I1 e R1 em `361702dc99d5839d2f8b5daff2d63cbfcc1d5019`. Os resultados
  `0 1` e `0 5` estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-r2-review-checkpoint.log`.
- `tests/run-all.sh` devolveu rc 0 em `361702dc99d5839d2f8b5daff2d63cbfcc1d5019`. A identidade do
  commit está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-r2-review-exact.log` e a saída da
  suíte em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-r2-review-exact-suite.log`.
- O gate da QA Codex passou no mesmo candidato. A jornada e a
  execução estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-r2-qa-gate.log` e
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-r2-qa-gate-suite.log`.
- Os cinco controles ficaram vermelhos em `56e8eb10`, com a
  prova em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-red.log`. A matriz em
  `1f3f2742d66728fcbe5c8a43b9e587854b11e074` passou com 32 casos. Os históricos dos PRs #246 e
  #254 passaram de novo. Saídas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-final-matrix.log`
  e `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-historical.log`.

## Incremento de conserto

R1 agrupa `late-dirty`, `rename-source`, `no-journal`,
`todo-slot` e `baseline-slot`. Os controles mostram a
parada na primeira sessão nas quatro divergências. O caso de
journal sem escrita conserva os dois SHAs no terminal e prossegue.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6g-kit-guard-docs","id":"I1","head":"361702dc99d5839d2f8b5daff2d63cbfcc1d5019","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6g-kit-guard-docs","id":"R1","head":"361702dc99d5839d2f8b5daff2d63cbfcc1d5019","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 5","got":"0 5","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A correção reaproveita o ponto comum da guarda e o registro best-effort do pipeline. |
| Type Safety | A | A lista de paths usa NUL com sentinela de sucesso, e a prova usa os SHAs completos. |
| Error Handling | A | Uma leitura divergente produz a parada e o aviso retém a prova quando o journal falha. |
| Security | A | Os nomes completos bloqueiam diretórios que se passam por arquivos permitidos e o snapshot cobre ambos os lados de um rename. |
| Performance | A | A leitura adicional da árvore roda só depois de a mudança de HEAD satisfazer a prova de fast-forward. |
| Test Coverage | A | Os cinco controles vermelhos passaram na correção, a matriz chegou a 32 e I1 e R1 passaram no candidato. |
| Documentation | A | A ADR e os manuais descrevem a rechecagem, os caminhos exatos e o aviso com os dois SHAs. |
| Overall | A | A suíte, os Checks e o reteste funcional confirmaram a correção dos quatro achados. |

## Disposições

review-disposition review 6365323459 28399ca4d1a802ce069e520062942312c5b9dc69 2e93face51d2c2649a1320bd9b4acfd6d8669741 O aviso do Copilot é a indisponibilidade por cota registrada no adendo da R1.

review-disposition review 6365447802 44618436dcba404050ff15f5d308878584446f9f 1f3f2742d66728fcbe5c8a43b9e587854b11e074 Os controles late-dirty, rename-source e no-journal comprovam a segunda leitura, as duas pontas do rename staged e os dois SHAs no aviso.

review-disposition thread PRRT_kwDOT4v71c7Ez-an 8da7c3fa0e975c9f0b8eac415d77ab975e7010d7 1f3f2742d66728fcbe5c8a43b9e587854b11e074 Os controles todo-slot e baseline-slot rejeitam diretórios com os nomes dos dois arquivos exatos.
