---
missao: 20261127-sdd-worker-headless
fase: REVIEW
rodada: 2
status: done
sessao: 01a23f33-0b24-7ff2-b7fb-d8370f4234bd
data: 2026-12-04 01:28
gate: Em b460eda66ba8392c1e7314409f166208094e0008, tests/run-all.sh → suite green em 21 etapas, rc 0 e árvore limpa. I1, I2, R1 e R2 passaram no replay. Error Handling B, com R3 e R4 pendentes. Test Coverage subiu de B para A com os commits de execução.
reviewed_head: b460eda66ba8392c1e7314409f166208094e0008
---

# Review — rodada r2 — Operar uma campanha SDD full sem manter um terminal aberto

## TL;DR

R1 e R2 passaram no replay dos quatro Checks. A revisão delta encontrou duas falhas no novo `stop`. O comando pode interromper um runner comum e, se o dono acabar durante a solicitação, confunde a saída com falha do ambiente. R3 e R4 registram as regressões. Error Handling permanece em B e Test Coverage subiu para A.

## Nota da rodada

`codereview base=1d0aad6ea37139e7a61f4e05c8ae1cf6a7bd7d72` em `feat/sdd-worker-headless`, com `b460eda66ba8392c1e7314409f166208094e0008` como `reviewed_head`. Foram revistos o helper de coordenação, a fixture headless, o prazo da etapa do worker e as unidades alteradas do procedimento e dos registros. O handoff de QA confirmou a caminhada anterior em `51ce07a2`, com 21 etapas verdes e zero incrementos de QA. R1 e R2 foram relidos no HEAD desta rodada.

`bash tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md` → rc 0 em 344 s, com quatro Checks `done` executados e cada um com `green`. `tests/run-all.sh` → `suite green`, 21 etapas e rc 0 em 1499 s. A árvore estava limpa nas duas medições, no HEAD `b460eda66ba8392c1e7314409f166208094e0008`. Saídas em `/tmp/sdd-review-r2.0us1l1/checkpoint.log` e `/tmp/sdd-review-r2.0us1l1/suite.log`.

| PR da fixture | Head revisado | Merge no Git local |
|---|---|---|
| #1 L1 | `16c693770fd652cefa801e93f4d3467fb153abe3` | `dc67e8e669f1d4ea51e7369d76dc0b81cb28b28b` |
| #2 Acompanhamento de L1 | `22210f9824a9b1e4b867cc687e8a6541e3732b8d` | `e6adf474d5f13c36b94451194d00c11a14b27b55` |
| #3 L2 | `dcd3029c1b169aced1a79bdf4b67c0e7181381db` | `83ca6f6d2b616b9e26350b2d044ff652d5e8f596` |

### Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 9 | 434 | 0 | 0 |

A primeira chamada de escopo automatizado incluiu indevidamente o diário de notas no diff. A varredura usada na tabela e o recorte enviado à verificação de prosa excluíram esse arquivo. Os resultados automatizados iniciais sobre o diário ficaram fora dos achados.

### Evidência recuperada na publicação

A execução nativa item_12 confirmou o diff de `1d0aad6ea37139e7a61f4e05c8ae1cf6a7bd7d72` a
`b460eda66ba8392c1e7314409f166208094e0008`, excluído `checkpoint-notas.md`. A parte da saída
correspondente ao scanner foi conferida com o JSON preservado.

```json
{
  "findings": [],
  "scanners": [
    "regex",
    "gitleaks"
  ],
  "errors": [],
  "scanned": {
    "files": 9,
    "added_lines": 434
  }
}
```

### Cobertura e vínculos de risco

| Superfície | Medição |
|---|---|
| `bin/sdd-coordination.py` | O cenário `lifecycle` abre e disputa locks reais, perde o supervisor, rejeita metadados obsoletos e exercita a parada e a retomada. A suíte também executa o teste do dono único do checkout. As reproduções abaixo exercitam a fronteira entre os escopos e a saída durante o `stop`. |
| `tests/check-worker-headless.py` | O replay cobre o ciclo de vida, o cenário positivo de dois lotes e as paradas `expired`, `no-receipt` e `ambiguous`. O relato de encerramento e a leitura inconclusiva têm asserções próprias. |
| `tests/run-all.sh` | A etapa do worker executa o sensor integrado. O aumento do prazo de 550 para 650 s refere-se à etapa `the worker answers from artifacts`. A suíte desta rodada mede o conjunto no prazo configurado. |
| Prosa e registros | A verificação de 14 unidades conferiu o procedimento headless, os registros de EXEC, checkpoint e backlog. Os dois achados de prosa da r1 permanecem abertos no backlog. |

- **Perda de efeito, I2 e R2.** O remoto de fixture confirma o merge antes de devolver erro. O caso positivo exige a identidade do PR, head e merge registrados e confere o segundo pai no Git local. O caso inconclusivo preserva a intenção original com o mesmo PR e head, compara refs, estado e eventos na fronteira, exige um único aviso e verifica zero mutações seguintes. `tests/check-worker-headless.py:1149`, `:1171`, `:1186`.
- **Recebimento do aviso, I1 e R2.** O destinatário lê o ambiente do pager sem desktop e sem terminal e confere os campos recebidos. Na recusa tardia, o teste sincroniza a expiração com a publicação da posse e exige um aviso, um registro e zero novas sessões. `tests/check-worker-headless.py:40`, `:63`, `:408`.
- **Autorização operacional, I2 e R2.** A fixture assinada usa os verbos do kit. O fechamento exige o subtotal de US$ 1,23 sobre US$ 10,00, a linha de cobrança com sessões de custo desconhecido, a exceção assinada e a identificação de TODO-3 e issue 103 como itens fora da fila. O piloto real fica sob autorização do mantenedor. `tests/check-worker-headless.py:1094`, `:1162`, `:1174`.

A varredura de símbolos acrescentados e removidos no delta confirmou usos de `campaign_owner`, `stop_campaign` e dos auxiliares da fixture. Ruff (`F401,F821,F841`), Vulture com confiança mínima de 100 e `bash -n tests/run-all.sh` passaram. A busca pela instrução antiga de enviar `TERM` ao supervisor e pela mensagem antiga de saída bem-sucedida encontrou apenas o registro histórico da r1 para a segunda grafia.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O helper centraliza a seleção do dono e a confirmação usa o mesmo caminho para consulta, recusa e parada. A varredura dos símbolos do delta ficou limpa. |
| Type Safety | A | O replay recusa metadados sem identidade válida, com processo ausente ou com descritor incompatível com o lock. |
| Error Handling | B | A parada de campanha aceita um runner comum e o fim concorrente do dono cai no diagnóstico de indisponibilidade. R3 e R4 registram os dois casos. |
| Security | A | O pidfd e a releitura dos metadados sustentam a identidade do processo. A varredura de credenciais passou. O achado de escopo ocorre entre processos coordenados do mesmo usuário. |
| Performance | A | As consultas de posse observam o lock sem disputá-lo, e o cenário completo manteve a sobreposição de EXEC1 e PLAN2. |
| Test Coverage | A | Os quatro Checks passaram. Os sensores acrescentados em R1 e R2 cobrem as lacunas da r1 e verificam as três mitigações do plano. As duas regressões de parada têm Checks novos. |
| Documentation | B | A aprovação contraditória e a sintaxe dos comandos copiáveis permanecem registradas no backlog da r1. |
| **Overall** | **B** | Os commits de R1 e R2 aumentaram a cobertura demonstrada. Os dois novos casos de parada mantêm aberto o critério Error Handling. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A interface de campanha publica o supervisor de uma execução comum como dono de campanha e permite enviar `TERM` a esse runner. | `bin/sdd-coordination.py:133`, `:144`, `:630`, `:648` |
| 2 | LOW | Se o dono acaba depois da seleção ou imediatamente antes do sinal, `stop` devolve uma mensagem de indisponibilidade da coordenação com requisitos do host. | `bin/sdd-coordination.py:147`, `:150`, `:688` |

1. Em diretórios temporários, iniciei `sdd-coordination.py enter <checkout> <estado> pipeline <fixture> run`. A consulta com `show <checkout> <estado> pipeline` confirmou a posse e o processo continuava vivo. Com o mesmo checkout e estado, `show … campaign` publicou `CHECKOUT-OWNER` com o supervisor como dono. `stop … campaign` retornou rc 0, sem diagnóstico, e o `enter` encerrou com rc 143. No controle, `detach … campaign` seguido de `stop … campaign` encerrou o supervisor da própria campanha com rc 0 no comando de parada. `campaign_owner` compara raiz, boot e lock. O `kind` do comando vem dos argumentos de consulta e a seleção aceita o registro do runner. A falha pode interromper uma execução mantida sob outro escopo. Saída em `/tmp/sdd-review-r2.0us1l1/stop-scope.log`.
2. Em duas sessões descartáveis, sincronizei o encerramento normal do supervisor com a chamada real de `os.pidfd_open` e, na segunda, com a de `signal.pidfd_send_signal` após a releitura. A cada vez, o supervisor saiu antes da chamada e a CLI respondeu rc 1 com `CHECKOUT-UNAVAILABLE: coordination failed: [Errno 3] No such process` seguido dos requisitos de Python e Linux. O controle, consultando o mesmo estado após a saída, respondeu rc 1 com `headless stop refused — no verified campaign owner`. O host permaneceu apto e o diagnóstico foi o único efeito observado. Saída em `/tmp/sdd-review-r2.0us1l1/stop-exit.log`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R3 | 1 | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign control ignores a live pipeline owner and stops only the campaign' <<< "$o"; then echo green; else echo red; fi` → `green` |
| R4 | 2 | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign stop handles owner exit before pidfd open and before signal' <<< "$o"; then echo green; else echo red; fi` → `green` |

## O que virou incremento

- R3 exige que `show` e `stop` de campanha recusem a posse de um runner comum e que o runner permaneça vivo. O controle positivo solicita a parada da campanha verificada e observa seu término. O cenário `lifecycle` continua medindo a recuperação da campanha.
- R4 exige que a corrida em cada chamada de pidfd seja tratada como encerramento concorrente do dono, com diagnóstico coerente. A regressão deve manter o comportamento dos demais erros do ambiente e o caminho de parada normal.
- O Check de R1 passou sobre a perda do supervisor, a posse consultável e a parada do órfão. O commit de execução é `d6eb0e39`.
- O Check de R2 passou sobre a recusa tardia, a leitura inconclusiva e o relatório final. O commit de execução é `c6bd2bd7`.

`bash tests/check-checkpoint.sh --red /tmp/sdd-review-r2.0us1l1/red-tree/checkpoint.md` retornou rc 0 e mediu os dois Checks pendentes vermelhos. Os dois cenários de erro foram reproduzidos separadamente no código de `b460eda6`.

## O que foi refutado

- Faltariam saídas para as medições registradas no handoff de EXEC. `lifecycle.log` e `full.log`, em `/tmp/sdd-r2-verificacao.cESCNm93`, contêm as três asserções de R2. `suite-650.log` da mesma verificação termina em `suite green`. A evidência veio da caminhada do executor e o replay desta rodada conferiu as mesmas propriedades no novo HEAD.
- As linhas `→ green` do checkpoint seriam alegações sem evidência. A coluna define a saída esperada de cada comando. O replay desta rodada executou R1 e R2 e observou literalmente `green`, rc 0 em ambos.
- Mudar a identidade depois de abrir o pidfd habilitaria a parada com a identidade antiga. O `lifecycle` substituiu o registro após fixar o PID, observou rc 1, verificou que o processo ficou vivo e que o descritor foi fechado. A reprodução de R4 conserva essa proteção e expõe o diagnóstico de `ESRCH`.

## Achados fora de escopo

- As duas ressalvas de prosa sobre missão e plano foram registradas em `TODO.md` na r1 e continuam abertas. A rodada verificou as unidades alteradas e a rastreabilidade desses itens.

## Pendências / Decisions for a Human

Nenhuma para esta rodada. A assinatura e a confirmação de entrega no canal operacional pertencem ao aceite do eventual piloto, conforme a missão.

### Ações da revisão

**Prioridade crítica**

Nenhuma.

**Prioridade alta**

- Executar R3 e verificar o isolamento entre a campanha e o runner comum com ambos os controles.

**Prioridade média ou baixa**

- Executar R4 e exercitar a saída do dono nas duas chamadas de pidfd.

**Prosa adiada**

- Dois itens da r1 no backlog.

**Achados adicionais do verificador fora de escopo**

Nenhum.

### Custo da revisão

_Skill codereview 2.30.1 carregada, referências 2.30.2 da instalação, com diferença na versão do SKILL.md. Análise de três arquivos de código e varredura de símbolos no orquestrador. Um verificador `gpt-6.1-terra` leu 14 unidades em 22 chamadas. O delta incluiu os registros da rodada anterior e as notas excluídas da análise._
