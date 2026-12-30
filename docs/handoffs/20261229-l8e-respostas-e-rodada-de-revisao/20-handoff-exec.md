---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: EXEC
status: done
sessao: 01a2c437-687c-7893-8676-c4cb5e036887
data: 2026-12-29 21:18
gate: `nice -n 10 tests/run-all.sh` em `d2640b61dff2514dfb40938b4c45f3d8141419dd` → rc 0 em 516 s, 23 etapas, 198 probes do worker e 1083 âncoras de mutação. `nice -n 10 bash tests/check-checkpoint.sh --green .sdd/cache/checkpoint.md` no mesmo SHA → rc 0, quatro Checks verdes. O arquivo temporário reproduziu a tabela final.
---

# Handoff — EXEC — Respostas e rodada de revisão do worker

## TL;DR

Os quatro incrementos fecharam. O worker diferencia as disposições, espera o recibo do head pedido e exige os resultados das junções da rodada delta. QA e REVIEW aplicam a admissão antes de abrir consertos. A suíte e os quatro Checks passaram. QA começa pelos cenários de terminal abaixo.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, checkout de execução sem remotos configurados.
- **Último commit avaliado** `d2640b61dff2514dfb40938b4c45f3d8141419dd` (`docs(todo): registrar o recibo da admissão em QA e REVIEW`).
- **Árvore avaliada** limpa. A suíte final rodou em cópia descartável desse commit, fora de `/tmp`, para que os sensores que isolam o ambiente Git enxergassem os commits locais do EXEC.
- **Suíte** `nice -n 10 tests/run-all.sh` em `d2640b61dff2514dfb40938b4c45f3d8141419dd` saiu com rc 0 em 516 s. As 23 etapas incluem Bash, ShellCheck, 198 probes do worker e 1083 âncoras de mutação.
- **Baseline do I4** o mesmo comando em `31e56cf6077fed7884af9f4ad59899f31b8b4b6f` saiu com rc 0 em 510 s. O Check editorial retornou `0 1 0` antes da mudança e `0 4 0` depois. O primeiro resultado já contava o chapéu de REVIEW alterado no I3.
- **Primeira tentativa final** em `/tmp`, rc 1 em 483 s. A sonda de autonomia `writer: a repo outside the temp roots still writes the real ledger` recebeu `1 refused 0` para `3 silent 1`, pois o controle foi criado dentro de `/tmp`. Os probes `local ci runs the kit suite in a supported snapshot` e `worker suite supports a temporary checkout` também falharam porque a alternativa em `/var/tmp` era somente leitura. A repetição fora de `/tmp` passou.
- **E2E** `E2E_CMD` vazio. As jornadas deste lote são de terminal e usam fixtures locais.

## O que foi feito

- `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` — I1. Verificou disposição, fingerprint e resposta, inclusive quando o CodeRabbit fecha o fio antes da publicação no cenário do PR #674.
- `88962a8d53c74c3fec61d3531526a25074eed49d` — I2. Acrescentou `codex-wait` para reler o mesmo comentário e conservar o prazo do pedido, com prontidão avaliada à parte.
- `13b95c49e146549ac9f4d8ba8ddb2cd7240695da` — I3. Entregou as linhas por SHA no briefing e exigiu o resultado de cada junção no intervalo da rodada publicada.
- `cd4d926bfcbf837d8fcdab8e473a91326e14afaf` — I4. Aplicou a admissão nas duas variantes do TODO e nos chapéus de QA e REVIEW. Conferiu a igualdade dos dois espelhos após `./bin/sdd install --force`.
- `7958cd696d860ab5a7cdaa62dcf125027ce14813` — corrigiu a posição dos marcadores de I2 e I3 no TODO após a autoria datada ter causado a falha da baseline anterior.

### Recibos dos seis títulos

| Incremento | Título literal | Conserto | Commit do recibo | Saída do Check |
|---|---|---|---|---|
| I1 | O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato | `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` | `c3475ef0294189ade244c8d6a25365be0902743d` | `0 1` |
| I1 | O `pr-ready` só aceita a conversa fechada que diz "Fixed in", até quando nada foi consertado | `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` | `c3475ef0294189ade244c8d6a25365be0902743d` | `0 1` |
| I1 | O `review-findings --resolve` responde "Fixed in" a um achado que só foi adiado | `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` | `c3475ef0294189ade244c8d6a25365be0902743d` | `0 1` |
| I4 | A revisão e a QA abrem conserto para falha que só existe provocada à mão | `cd4d926bfcbf837d8fcdab8e473a91326e14afaf` | `d2640b61dff2514dfb40938b4c45f3d8141419dd` | `0 4 0` |
| I2 | O worker não tem como esperar o recibo do Codex, e cada sessão reescreve a espera | `88962a8d53c74c3fec61d3531526a25074eed49d` | `0524958ea36a5ff12ed9525e561abbe85ed2ac24` | `0 1` |
| I3 | O `pr-ready` aceita uma rodada delta sem a prova da leitura das junções | `13b95c49e146549ac9f4d8ba8ddb2cd7240695da` | `d2436c67124b3be05905762eb4ff458c80e7d6e1` | `0 1` |

A receita `Check for closing a TODO item` retornou `resolved` (rc 0) para cada título no checkout e na cópia antes e depois da remoção simulada. Os controles recusaram remoção sem recibo, marcador vizinho, SHA desconhecido, conserto fora da história e reabertura sem resolução. Os três Checks funcionais reaproveitaram a saída de `bash tests/check-worker.sh` da suíte verde em `d2640b61dff2514dfb40938b4c45f3d8141419dd` e exigiram uma aprovação exata por grupo. `nice -n 10 bash tests/check-todo.sh --check TODO.md` e `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` retornaram rc 0, com 20 âncoras medidas e zero fora do alvo.

### Matriz de admissão do I4

| Caso revisto nos quatro textos | Encaminhamento |
|---|---|
| R8 do L8b, com rc 1 injetado em `find /proc/self/fd` e sem ocorrência em uso real demonstrada | Registrar a condição, a evidência e o limite no relatório. |
| F3 do L9c, com mudança e restauração de permissões provocadas na mesma suíte | Registrar a condição, a evidência e o limite no handoff. |
| Defeito reproduzível que afeta um projeto real | Aplicar a admissão e, se o conserto for requerido, encaminhar com a reprodução para `R<n>` ou `F<n>`. |
| Falha de segurança, perda de dados ou falso verde alcançável em uso real | Admitir desde a primeira ocorrência. |
| Incômodo sem impacto real | Ignorar. Para o incômodo admissível contornado sem parar a corrida ou alterar o veredito, guardar a primeira ocorrência e aplicar `RECURRED` quando voltar. |
| Falha injetada para simular uma condição demonstrada em uso real | Usar a simulação como reprodução e aplicar a admissão normal. |

O passo documentado do kit que volta a custar uma rodada, suíte ou commits manuais em outro projeto continua admitido desde a primeira ocorrência. A verificação dos destinos e exceções foi uma leitura conjunta, enquanto o Check editorial mediu os quatro arquivos e o whitespace.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Quatro incrementos concluídos e os comandos exatos dos Checks. |
| [01-plano.md](01-plano.md) | Matriz funcional, controles e receita dos recibos. |
| [anatomy-proposal.md](anatomy-proposal.md) | Texto literal de I3 para a reconciliação da regra de anatomia na DOCS. |
| [TODO.md](../../../TODO.md) | Seis títulos preservados com os recibos, à espera da prova de integração. |

## Boot da próxima fase

Leia `00-missao.md`, `01-plano.md` e a tabela de `checkpoint.md`. Na raiz do checkout, rode `nice -n 10 bash tests/check-worker.sh`. Os três grupos do checkpoint usam um Git e um GitHub simulados. No I1, percorra a resposta de adiamento e recusa e a confirmação terminal do CodeRabbit antes e depois da resposta. Confira a mensagem exata, a autoria e a idempotência. No I2, releia a atualização do mesmo ID, verifique o saldo do prazo numa retomada e compare o recibo com achados ao veredito de prontidão. No I3, percorra as duas integrações até a rodada publicada, retire isoladamente cada resultado, verifique a recusa e restaure o resultado.

No I4, compare os destinos da matriz nas seções de admissão de `templates/todo.md`, `templates/todo.pt-BR.md`, `agents/sdd-reviewer.md` § 3 e `agents/sdd-qa.md` §§ 3–4. O Check editorial confirma a integridade do diff. A avaliação do sentido é feita pela matriz. Para conferir as ocorrências de referência, use os registros de [R8 do L8b](../20261228-l8b-runner-sensores-e-chapeus/40-review-r8.md) e [F3 do L9c](../20261226-l9c-menos-codigo-e-menos-repeticao/30-handoff-qa.md#f3--a-reserva-e-a-invalidação-falham-na-mesma-suíte).

## Pendências / Decisions for a Human

Nenhuma decisão pendente para QA.

## Riscos e não-feitos

- As conversas e a edição do recibo foram verificadas em fixtures locais. A próxima atuação real no GitHub depende do fluxo normal da campanha.
- O catálogo integral de mutação fica para o fecho da campanha. I3 mediu isoladamente o mutante `WORKER_ready_ignores_junction_results` com controle verde e mutante recusado.
- A proposta de anatomia segue para DOCS. A resolução no TODO segue para limpeza pós-merge após comprovação de integração.

## Achados fora de escopo

Nenhum achado novo admitido.
