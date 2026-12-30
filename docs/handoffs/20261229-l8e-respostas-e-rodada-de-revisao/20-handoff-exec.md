---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: EXEC
status: done
sessao: 01a2c4e9-a5be-7cd0-8d0c-ebb887aedf51
data: 2026-12-30 10:38
gate: `nice tests/run-all.sh` em `0e8efdd4615aad54840a73217c9b11eda5f26567` → rc 0 em 518 s, 204 sondas do worker e 1083 âncoras de mutação.
---

# Handoff — EXEC — Respostas e rodada de revisão do worker

## TL;DR

R2 retirou a leitura do recuo de cercas, que invertia o veredito depois de uma cerca em lista. Um registro só conta em parágrafo próprio, na coluna 1, fora de cerca e de bloco de comentário HTML. Só cerca na coluna 1 é reconhecida. A suíte ficou verde e o Check R2 retornou `0 1 1`. QA começa por esse Check.

## Estado do repo

- **Reteste do gate de EXEC** `nice -n 10 tests/run-all.sh` em `44d13b197dc20f60cd5ce01a8737cbb23c235fc4` → rc 0 em 532 s, 23 etapas, 202 sondas do worker e 1083 âncoras de mutação.
- **Baseline da recuperação** `nice -n 10 tests/run-all.sh` em `7f029fdab34526edfcb015194eaaec9e88743f4e` → rc 0 em 534 s.

- **Suíte do F2** `nice -n 10 tests/run-all.sh` saiu com rc 0 em 591 s na árvore do conserto `03f4b7c2991b7d30157ddffb3d89ced39db48080`. A baseline em `87a043cd3efe33774b5fb0defc397e9783a3afcd` saiu com rc 0 em 557 s.
- **Suíte do R1** `nice -n 10 tests/run-all.sh` saiu com rc 0 em 584 s na árvore do conserto `c19e503f1512f5a61b9bf13276ac98f4478edc14`. A baseline no commit `a9130384e43ee5db9698eea017dd5f4d14a14edc` saiu com rc 0 em 549 s.
- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, checkout de execução sem remotos configurados.
- **Commit do conserto de F1** `a87dab206c9598becc0c3325723ed3aadaa346f3`. A árvore testada é a mesma do commit.
- **Commit avaliado no I4** `d2640b61dff2514dfb40938b4c45f3d8141419dd` (`docs(todo): registrar o recibo da admissão em QA e REVIEW`).
- **Árvore avaliada no I4** limpa. A suíte final rodou em cópia descartável desse commit, fora de `/tmp`, para que os sensores que isolam o ambiente Git enxergassem os commits locais do EXEC.
- **Suíte do I4** `nice -n 10 tests/run-all.sh` em `d2640b61dff2514dfb40938b4c45f3d8141419dd` saiu com rc 0 em 516 s. As 23 etapas incluem Bash, ShellCheck, 198 probes do worker e 1083 âncoras de mutação.
- **Baseline do I4** o mesmo comando em `31e56cf6077fed7884af9f4ad59899f31b8b4b6f` saiu com rc 0 em 510 s. O Check editorial retornou `0 1 0` antes da mudança e `0 4 0` depois. O primeiro resultado já contava o chapéu de REVIEW alterado no I3.
- **Primeira tentativa final** em `/tmp`, rc 1 em 483 s. A sonda de autonomia `writer: a repo outside the temp roots still writes the real ledger` recebeu `1 refused 0` para `3 silent 1`, pois o controle foi criado dentro de `/tmp`. Os probes `local ci runs the kit suite in a supported snapshot` e `worker suite supports a temporary checkout` também falharam porque a alternativa em `/var/tmp` era somente leitura. A repetição fora de `/tmp` passou.
- **E2E** `E2E_CMD` vazio. As jornadas deste lote são de terminal e usam fixtures locais.

## O que foi feito

- `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` — I1. Verificou disposição, fingerprint e resposta, inclusive quando o CodeRabbit fecha o fio antes da publicação no cenário do PR #674.
- `88962a8d53c74c3fec61d3531526a25074eed49d` — I2. Acrescentou `codex-wait` para reler o mesmo comentário e conservar o prazo do pedido, com prontidão avaliada à parte.
- `13b95c49e146549ac9f4d8ba8ddb2cd7240695da` — I3. Entregou as linhas por SHA no briefing e exigiu o resultado de cada junção no intervalo da rodada publicada.
- `cd4d926bfcbf837d8fcdab8e473a91326e14afaf` — I4. Aplicou a admissão nas duas variantes do TODO e nos chapéus de QA e REVIEW. Conferiu a igualdade dos dois espelhos após `./bin/sdd install --force`.
- `7958cd696d860ab5a7cdaa62dcf125027ce14813` — corrigiu a posição dos marcadores de I2 e I3 no TODO após a autoria datada ter causado a falha da baseline anterior.

### Retorno da QA — F1

- `a87dab206c9598becc0c3325723ed3aadaa346f3` — calculou o saldo antes de cada consulta ao GitHub e aplicou esse limite ao processo. O vencimento devolve `no-receipt` com rc 1. Uma resposta ilegível dentro do prazo mantém rc 3. O leitor compartilhado e a confirmação do head continuam no mesmo fluxo.
- A baseline em `ef38dfab2210e27366e2a62d24d593954649c4be` passou com `nice -n 10 tests/run-all.sh` (rc 0 em 618 s). O teste focal antes do conserto devolveu rc 1. Cada uma das quatro respostas válidas de 8 s excedeu o saldo de 3 s. O mesmo grupo passou após o conserto, incluindo a consulta ao repositório, a releitura final do PR e o controle rápido.
- `nice -n 10 tests/run-all.sh` na árvore de `a87dab206c9598becc0c3325723ed3aadaa346f3` passou em 525 s. O sensor do worker deu uma aprovação para `codex wait bounds slow API calls` e outra para `codex wait follows the requested head`. Check F1 `0 1 1`.
- Na raiz em `a87dab206c9598becc0c3325723ed3aadaa346f3`, o bloco de reprodução do F1 em `30-handoff-qa.md` deu `receipt a87dab206c9598becc0c3325723ed3aadaa346f3` com rc 0 em 0 s no controle. As duas consultas lentas deram `no-receipt` com rc 1 em 3 s (comentários) e 3 s (consulta inicial ao PR). [Reprodução de F1](30-handoff-qa.md#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido)

### Retorno da REVIEW r1 — R1

- `c19e503f1512f5a61b9bf13276ac98f4478edc14` — o leitor compartilhado ignora o conteúdo de comentários HTML e mantém o reconhecimento de cercas Markdown. A junção só conta quando o resultado ativo está preenchido. O filtro recusa `<result>` e `<resultado>`.
- O vermelho focal em `review_integration_briefing` mostrou `ready` para o resultado em comentário e para o marcador em português. O controle com dois resultados ativos restaurou `ready` após a correção.
- O controle de sabotagem passou sob os mesmos limites dos 15 mutantes individuais. Cada execução teve grupo de processos próprio, prazo de 60 s e memória virtual de 2 GiB por processo. As notas registram a sonda que recusou cada mutante.

### Retorno da QA — F2

- `03f4b7c2991b7d30157ddffb3d89ced39db48080` — o leitor compartilhado distingue delimitadores HTML de crases pareadas na mesma linha. A varredura continua após cada citação para identificar comentários reais.
- Antes do conserto, a reprodução da QA devolveu rc 1 e `missing result for integration junction` com as duas provas ativas. O novo grupo focal falhou na citação original e na citação com três crases. Os controles de I3 e R1 passaram.
- Depois do conserto, a reprodução devolveu rc 0 e `ready <head-da-rodada>`. O grupo focal também passou com crase escapada, crase sem par e comentário real depois da citação. A suíte confirmou o Check F2 e a matriz de disposições de I1. As 20 âncoras do TODO passaram. [Reprodução de F2](30-handoff-qa.md#f2--o-código-em-linha-oculta-resultados-válidos)

### Retorno da QA — F3

- `fc48be6c0f65d1978c2288fedf8a51c4d679b3e4` — `review_evidence_lines` exige parágrafo próprio e abre comentário só em linha que começa por `<!--`. Código entre crases e comentário em linha não atravessam parágrafo, então as duas reproduções de F3 são cobertas sem interpretar Markdown em linha. O texto após `<!--` só é descartado ao julgar o resultado da junção.
- Os três controles de crase de F2 que punham linha vazia dentro de um comentário no meio da frase viraram um só, no mesmo parágrafo. Com linha vazia, o CommonMark mostra o texto, e a prova é ativa.
- A cerca recuada em até três espaços passou a ser reconhecida no mawk, com sonda própria. R2 desfez esta parte.

### Retorno da REVIEW r2 — R2

- `5cdb6bcf4a7d8db46552921e4eb090c89cd85e9d` — `review_evidence_lines` reconhece cerca só na coluna 1. O fechamento recuado de uma cerca em lista deixa de contar como abertura. A sonda `junction readiness respects fences in lists` cobre a prova ativa depois da lista e o exemplo cercado depois da lista, e ficou vermelha com o leitor anterior nos dois casos.
- O registro em parágrafo próprio, na coluna 1, passou a constar em `agents/sdd-reviewer.md`, `commands/sdd-worker.md`, `docs/worker.md` e `templates/review.md`. Atende o achado #2 da r2, com recibo no TODO.
- Saiu a sonda `junctions-indented-fence`. O dono aceitou o limite: um exemplo na coluna 1 dentro de cerca recuada conta como registro. Não há caso real, e o item das cercas recuadas vai para os decididos no pós-merge.

### Reteste do gate de EXEC

- `44d13b197dc20f60cd5ce01a8737cbb23c235fc4` — a fixture de revisão seletiva usa uma data controlada. No mesmo dia, reaproveita a prova de I1. Ao avançar a data da fixture, reexecuta I1 por mudança de insumos. Ao restaurar a data, volta a reaproveitar a prova.
- O log do gate registrou a execução inesperada de I1 após a virada do dia. Um dublê de `date +%F` no `PATH` adiantou a data quando I7 entrou no checkpoint da fixture. Na baseline, `nice -n 10 bash tests/check-checkpoint.sh --selftest` com esse dublê devolveu rc 90 e `I1 executed: inputs changed`. Com o conserto, o mesmo comando devolveu rc 0.
- A suíte final confirmou as aprovações do worker dos Checks I1, I2, I3, F1, R1 e F2. I4 retornou `0 4 0`. A validação do checkpoint passou com sete linhas, e o TODO manteve as 20 âncoras válidas e os seis recibos.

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
| [checkpoint.md](checkpoint.md) | Oito incrementos concluídos e os comandos exatos dos Checks. |
| [40-review-r1.md](40-review-r1.md#achados-da-rodada) | Reprodução original do falso verde de R1. |
| [30-handoff-qa.md](30-handoff-qa.md) | Reproduções de F1 e F2 e resultados esperados. |
| [01-plano.md](01-plano.md) | Matriz funcional, controles e receita dos recibos. |
| [anatomy-proposal.md](anatomy-proposal.md) | Texto literal de I3 para a reconciliação da regra de anatomia na DOCS. |
| [TODO.md](../../../TODO.md) | Sete títulos preservados com os recibos, à espera da prova de integração. |

## Boot da próxima fase

Comece pelo Check R2 de `checkpoint.md` na raiz e espere `0 1 1`. Repita as duas chamadas da reprodução da r2 no head atual. O limite da cerca recuada com exemplo na coluna 1 é decisão do dono e não abre `F<n>`. [Achado R2](40-review-r2.md#achados-da-rodada)

Repita o Check F3 de `checkpoint.md` na raiz e espere `0 1 1 1 1 1 1`. Repita as duas reproduções de F3 no head atual. [Reprodução de F3](30-handoff-qa.md#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada)

Repita o Check F2 de `checkpoint.md` na raiz e espere `0 1 1 1 1`. O sensor publica uma rodada delta com duas junções da base oficial e cita `<!--` entre crases antes das provas. Confira `ready` com as duas provas ativas e a recusa com o SHA da junção quando um comentário HTML real oculta um resultado. [Reprodução de F2](30-handoff-qa.md#f2--o-código-em-linha-oculta-resultados-válidos)

Execute o Check R1 de `checkpoint.md` na raiz e espere `0 1 1 1`. A jornada usa duas junções da base oficial, rodadas commitadas e GitHub simulado. Confira a recusa com o SHA da junção quando o resultado estiver oculto ou por preencher. Confira `ready` para o resultado ativo `empty diff`. [Achado R1](40-review-r1.md#achados-da-rodada)

Comece pela célula F1 de `checkpoint.md` e espere `0 1 1`. Na raiz, repita o bloco Bash do F1 com o dublê de GitHub e registre o reteste no head avaliado pela QA. A revisão recebe os quatro controles de consulta, as três âncoras anteriores do worker e a matriz de admissão de I4. [Reprodução de F1](30-handoff-qa.md#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido)

Leia `00-missao.md`, `01-plano.md` e a tabela de `checkpoint.md`. Na raiz do checkout, rode `nice -n 10 bash tests/check-worker.sh`. Os três grupos do checkpoint usam um Git e um GitHub simulados. No I1, percorra a resposta de adiamento e recusa e a confirmação terminal do CodeRabbit antes e depois da resposta. Confira a mensagem exata, a autoria e a idempotência. No I2, releia a atualização do mesmo ID, verifique o saldo do prazo numa retomada e compare o recibo com achados ao veredito de prontidão. No I3, percorra as duas integrações até a rodada publicada, retire isoladamente cada resultado, verifique a recusa e restaure o resultado.

No I4, compare os destinos da matriz nas seções de admissão de `templates/todo.md`, `templates/todo.pt-BR.md`, `agents/sdd-reviewer.md` § 3 e `agents/sdd-qa.md` §§ 3–4. O Check editorial confirma a integridade do diff. A avaliação do sentido é feita pela matriz. Para conferir as ocorrências de referência, use os registros de [R8 do L8b](../20261228-l8b-runner-sensores-e-chapeus/40-review-r8.md) e [F3 do L9c](../20261226-l9c-menos-codigo-e-menos-repeticao/30-handoff-qa.md#f3--a-reserva-e-a-invalidação-falham-na-mesma-suíte).

## Pendências / Decisions for a Human

Nenhuma decisão pendente para QA.

## Riscos e não-feitos

- Um registro colado à linha de texto anterior não conta. O `pr-ready` recusa e nomeia a junção.
- As conversas e a edição do recibo foram verificadas em fixtures locais. A próxima atuação real no GitHub depende do fluxo normal da campanha.
- O catálogo integral de mutação fica para o fecho da campanha. I3 mediu isoladamente o mutante `WORKER_ready_ignores_junction_results` com controle verde e mutante recusado.
- A proposta de anatomia segue para DOCS. A resolução no TODO segue para limpeza pós-merge após comprovação de integração.

## Achados fora de escopo

Nenhum achado novo admitido.
