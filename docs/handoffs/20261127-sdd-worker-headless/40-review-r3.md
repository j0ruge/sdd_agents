---
missao: 20261127-sdd-worker-headless
fase: REVIEW
rodada: 3
status: done
sessao: 01a23fcb-e36a-7101-80a0-00e9d07af0ea
data: 2026-12-04 04:10
gate: Em 9c24288659f0d88f06cb7976c127023367592a65, tests/run-all.sh → suite green em 21 etapas, rc 0. Replay dos seis Checks concluídos com rc 0 em árvore limpa. Platô em Error Handling B e Overall B, com R5 pendente. Documentation B é aceito pelo gate.
reviewed_head: 9c24288659f0d88f06cb7976c127023367592a65
---

# Review — rodada r3 — Operar uma campanha SDD full sem manter um terminal aberto

## TL;DR

R3 e R4 passaram no replay. Se o supervisor sai durante o `stop` e a sessão conserva o lock,
o comando diz que falta dono verificado mesmo quando `show` identifica a sessão. R5 registra
a regressão. Error Handling e Overall ficaram em B, as mesmas notas da r2.

## Nota da rodada

`codereview base=b460eda66ba8392c1e7314409f166208094e0008` em `feat/sdd-worker-headless`,
com `9c24288659f0d88f06cb7976c127023367592a65` como `reviewed_head`. O delta inclui o helper de coordenação,
o sensor headless e quatro arquivos de prosa. O handoff da QA registra a caminhada em
`51ce07a2` e zero incrementos de QA. A r2 registra as duas falhas funcionais resolvidas
por R3 e R4 nos casos originais.

`bash tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md` → rc 0 em 364 s. I1, I2, R1, R2, R3 e R4 imprimiram `green`, rc 0 em cada Check. `tests/run-all.sh` → `suite green`, 21 etapas, rc 0 em 1492 s. As duas medições começaram em `9c24288659f0d88f06cb7976c127023367592a65` com árvore limpa. O subtotal Python da etapa Codex registra 35 testes, com 3 casos ignorados. Saídas e códigos de retorno em `/tmp/sdd-review-r3.xio8e3`.

### Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 6 | 238 | 0 | 0 |

O JSON da varredura está em `/tmp/sdd-review-r3.xio8e3/secrets.json`. O diário ficou fora da varredura
e da extração das unidades de prosa por instrução da missão.

### Cobertura e vínculos de risco

| Superfície | Medição |
|---|---|
| `bin/sdd-coordination.py` | `lifecycle` observa a posse de um runner e de uma campanha em processos reais, exercita a distinção de escopo, valida o tipo booleano do marcador e compara as saídas de `ESRCH` e `EPERM` nas duas syscalls. |
| `tests/check-worker-headless.py` | `lifecycle` exercita o término normal, a queda do supervisor e a retomada. `full` exercita os cenários `positive`, `expired`, `no-receipt` e `ambiguous`. |
| Prosa | A verificação leu 93 unidades do procedimento, do handoff de EXEC, da r2 e do checkpoint. A suíte do executor preservou as asserções citadas em `/tmp/sdd-r4.jMjwM6/suite.log`. |

- **Perda de efeito, I2 e R2.** O cenário positivo confere o PR, o head requisitado, o merge
  registrado e seu segundo pai no remoto Git de teste. O caso inconclusivo conserva a
  intenção original, compara estado e refs com os da fronteira de bloqueio e exige aviso e
  zero mutações seguintes. `tests/check-worker-headless.py:1216` e `:1254`.
- **Recebimento do aviso, I1 e R2.** A fixture exige stdin fechado, ausência de TTY e de sessão
  gráfica e lê os cinco campos do aviso no destinatário local. Após a recusa tardia, exige
  um aviso e um registro com o motivo original e compara o número de sessões.
  `tests/check-worker-headless.py:40`, `:101`, `:300` e `:458`.
- **Autorização operacional, I2 e R2.** A fixture aciona os verbos de autoridade sob delegação
  assinada de teste. O fechamento compara o gasto conhecido de US$ 1,23, o total de sessões
  de custo desconhecido reportado pelo worker e a exceção assinada. Também exige TODO-3 e
  a issue 103 abertos no remoto da fixture. `tests/check-worker-headless.py:831`,
  `:1230` e `:1241`. A confirmação de autorização e canal em um piloto é do mantenedor.

Ruff (`F401,F821,F841`) e Vulture (confiança mínima de 100) saíram com rc 0 nos dois
arquivos Python do delta. `stop_probe` é usado no despacho `fixture-stop`, e o novo
marcador é produzido pelo supervisor e consultado pelo seletor de dono. A busca pela
instrução antiga de enviar `TERM` ao supervisor ficou sem correspondências na
superfície consultada.

### Evidência recuperada na publicação

O evento nativo item_59 em `9c24288659f0d88f06cb7976c127023367592a65` executou `rg -n`
com o padrão abaixo em `bin`, `commands`, `docs` e `README.md`,
excluído `**/checkpoint-notas.md`. Retornou rc 1 e stdout vazio.

```text
send `TERM` directly|send `TERM` to (its |the )?supervisor|kill -TERM.*supervisor
```

Os replays por árvore Git no SHA histórico e no candidato integrado
usaram o mesmo padrão e também retornaram rc 1 e zero linhas em ambos.

```bash
git grep -n -E send\ \`TERM\`\ directly\|send\ \`TERM\`\ to\ \(its\ \|the\ \)\?supervisor\|kill\ -TERM.\*supervisor 9c24288659f0d88f06cb7976c127023367592a65 -- bin commands docs README.md :\(glob\,exclude\)\*\*/checkpoint-notas.md
git grep -n -E send\ \`TERM\`\ directly\|send\ \`TERM\`\ to\ \(its\ \|the\ \)\?supervisor\|kill\ -TERM.\*supervisor 8874b5ec5c7c823ac9ad0e270b736a893a8dc44f -- bin commands docs README.md :\(glob\,exclude\)\*\*/checkpoint-notas.md
```

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O marcador é produzido no supervisor e consumido pelo seletor comum de consulta e parada. As ferramentas de análise dos dois arquivos do delta passaram. |
| Type Safety | A | O marcador exige o booleano verdadeiro. O replay recusa a string equivalente, identidade obsoleta e descritor incompatível. |
| Error Handling | B | A recusa nova de ESRCH contradiz a consulta de posse quando a sessão sobrevive à queda do supervisor nas duas janelas medidas. |
| Security | A | O escopo do runner comum foi recusado e os controles comprovam a proteção por lock, identidade de processo, pidfd e releitura dos metadados. |
| Performance | A | A consulta observou a posse sem disputar o lock e a caminhada de dois lotes preservou a ordem EXEC1, PLAN2, fim de EXEC1. |
| Test Coverage | A | O replay cobriu os Checks de escopo e de encerramento nas duas syscalls, além dos casos ligados às três mitigações do plano. R5 registra a reprodução da troca de dono. |
| Documentation | B | As duas ressalvas da r1 continuam no backlog. O resultado bruto da varredura da r2 carece de referência recuperável. |
| **Overall** | **B** | R3 e R4 fecharam os casos originais. A nova recusa incorreta mantém Error Handling em B. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | LOW | Com a saída do supervisor durante qualquer chamada de pidfd, a recusa diz que a campanha está sem dono verificado enquanto a sessão viva mantém o lock. | `bin/sdd-coordination.py:144`, `:155` e `:157` |
| 2 | MEDIUM | A tabela histórica da varredura da r2 informa zero achados e erros sem apontar para a saída bruta reproduzível daquela medição. | `docs/handoffs/20261127-sdd-worker-headless/40-review-r2.md:34` |

**Achado 1.** Em quatro campanhas descartáveis, sincronizei a saída entre a seleção
do dono e a abertura do pidfd, e depois entre a releitura da posse e o sinal. Quando
a sessão terminou com o supervisor, cada syscall real devolveu `ESRCH`, `stop`
devolveu rc 1 com a recusa esperada e `show` ficou vazio. Ao encerrar só o supervisor
nas mesmas janelas, cada syscall devolveu o mesmo erro e `stop` deu a mesma recusa.
A consulta durante e após a recusa identificou a sessão viva como dona do lock.
Um segundo `stop` retornou rc 0 e entregou `TERM` à sessão verificada. A recusa
inicial evita sinalizar outra identidade e a mensagem deixa o operador sem o motivo
da recusa ou a orientação para consultar a posse novamente. O procedimento em
`commands/sdd-worker.md:931` descreve a mesma recusa para as duas situações.
`bash tests/check-checkpoint.sh --red /tmp/sdd-review-r3.xio8e3/red-tree/checkpoint.md` executou o Check de R5
em uma cópia do checkpoint ligada à fixture do HEAD. O Check imprimiu `red` e o verificador
retornou rc 0. Uma asserção direta do diagnóstico retornou rc 1. Saídas em
`/tmp/sdd-review-r3.xio8e3/r5-checkpoint-red.log`, `/tmp/sdd-review-r3.xio8e3/stop-handover-red.log` e
`/tmp/sdd-review-r3.xio8e3/stop-handover.log`.

**Achado 2.** A tabela e suas cópias em `review-body.md` e `rendered-review.md`
registram o veredito. Os arquivos preservados em `/tmp/sdd-review-r2.0us1l1`
incluem os logs dos Checks, da suíte e de reproduções, sem o JSON ou a saída dos scanners daquela rodada.
A varredura desta rodada produziu seu próprio JSON, para o delta atual.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R5 | 1 | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign stop reports owner change when the verified session survives' <<< "$o"; then echo green; else echo red; fi` → `green` |

## O que virou incremento

- **R3**, execução em `d5bfeea4`. O replay confirmou o dono do runner via
  `show … pipeline`, a consulta de campanha vazia, a recusa de `stop … campaign` com
  rc 1 e o runner ainda vivo. O controle de campanha recebeu `TERM`.
- **R4**, execução em `a40f1444`. O replay confirmou `ESRCH` nas duas syscalls
  após aguardar a saída completa do dono descartável. A CLI devolveu rc 1 com a recusa por ausência
  de dono. O controle de `EPERM` nas duas chamadas manteve `CHECKOUT-UNAVAILABLE`
  com o erro original.
- **R5** exige um diagnóstico de troca nas duas janelas, com a sessão sobrevivente
  verificável e viva após a primeira recusa. O novo pedido deve entregar `TERM` à
  sessão verificada e liberar a posse para retomada. Os controles de sessão encerrada
  e de permissão continuam sob o Check de R4.

## O que foi refutado

- As durações da r2 estão nos arquivos `checkpoint.seconds` e `suite.seconds`
  em `/tmp/sdd-review-r2.0us1l1`. Eles registram 344 s e 1499 s.
- O replay vermelho da r2 está em `/tmp/sdd-review-r2.0us1l1/red.log`. O log registra
  R3 e R4 vermelhos e o resumo dos dois Checks. O verificador emite esse resumo
  no ramo que retorna rc 0.
- A hipótese de que qualquer saída concorrente continuaria gerando indisponibilidade
  foi refutada pelos controles de R4. O caso novo envolve uma sessão verificável
  que mantém a posse depois da saída do supervisor.

## Achados fora de escopo

- Achado 2 registrado em `TODO.md`, sob **Comentário e registro**, como
  **A revisão r2 carece da saída bruta da varredura de credenciais**. As duas ressalvas de prosa da r1 continuam registradas.

## Pendências / Decisions for a Human

O conjunto de notas ficou igual ao da r2. Error Handling manteve a REVIEW aberta
e Overall permaneceu B. R5 fica registrado para a decisão do mantenedor sobre a retomada do ciclo.

### Ações da revisão

**Prioridade crítica**

Nenhuma.

**Prioridade alta**

Nenhuma.

**Prioridade média ou baixa**

- R5 cobre a troca de dono durante a parada e a nova solicitação ao dono verificado.
- O registro da varredura histórica está no backlog.

**Prosa adiada**

- As duas ressalvas da r1 permanecem no backlog.

**Achados adicionais do verificador fora de escopo**

Nenhum.

### Custo da revisão

_Skill codereview 2.30.1 solicitada, `installPath` do Claude Code em 2.30.2. Análise e varredura de símbolos de dois arquivos Python pelo orquestrador.
Um verificador gpt-6.1-terra leu 93 unidades em 11 chamadas._
