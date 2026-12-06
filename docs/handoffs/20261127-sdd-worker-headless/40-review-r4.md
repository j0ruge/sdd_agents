---
missao: 20261127-sdd-worker-headless
fase: REVIEW
rodada: 4
status: done
sessao: 01a2402f-d85c-77b3-a0b8-8be577362d30
data: 2026-12-04 05:59
gate: Em eba6e49d1e3a690f21ada0c77806c09b2903d671, tests/run-all.sh → suite green em 21 etapas, rc 0. O replay dos sete Checks concluídos passou com rc 0. Árvore limpa nas medições. Error Handling passou de B para A após 8609cf04. Documentation e Overall ficaram em B, dentro do mínimo aceito.
reviewed_head: eba6e49d1e3a690f21ada0c77806c09b2903d671
---

# Review — rodada r4 — Operar uma campanha SDD full sem manter um terminal aberto

## TL;DR

O replay confirmou R5 nas duas janelas de pidfd e preservou os diagnósticos de saída completa e permissão.
Os sete Checks concluídos e a suíte passaram. Error Handling subiu de B para A.
A falta de evidência para uma busca da r3 entrou no backlog. A rodada fecha sem novos incrementos.

## Nota da rodada

`codereview base=9c24288659f0d88f06cb7976c127023367592a65` em `feat/sdd-worker-headless`, com
`eba6e49d1e3a690f21ada0c77806c09b2903d671` como `reviewed_head`.
A revisão cobriu dois arquivos Python e a verificação de prosa cobriu 81 unidades em quatro arquivos.
Também foram verificados o Check de R5 e a atualização da contagem do backlog. A QA em
`51ce07a2` registrou as duas jornadas de terminal e zero incrementos F.

- `bash tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md`
  → I1, I2 e R1–R5 imprimiram `green`, rc 0 nos sete Checks e no verificador.
- `tests/run-all.sh` → `suite green`, 21 etapas, rc 0.
- `python3 -B /tmp/sdd-review-r4.WdEtww/replay.py /home/joruge/.wt/sdd-agents-worker-headless-plan`
  → rc 0 em 12 casos diferenciais e um caso adicional após abrir o pidfd. O script usa a fixture
  do HEAD e uma cópia do helper da base, extraída com `git show 9c24288659f0d88f06cb7976c127023367592a65:bin/sdd-coordination.py`.

As três medições partiram de `eba6e49d1e3a690f21ada0c77806c09b2903d671` com a árvore limpa.
Logs e códigos de retorno em `/tmp/sdd-review-r4.WdEtww`.

### Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 8 | 232 | 0 | 0 |

A varredura recebeu o diff de `9c24288659f0d88f06cb7976c127023367592a65...eba6e49d1e3a690f21ada0c77806c09b2903d671`, com exclusão do diário.
A extração de unidades de prosa usou a mesma exclusão. O JSON bruto está em `/tmp/sdd-review-r4.WdEtww/secrets.json`.

### Cobertura e vínculos de risco

| Vínculo | Verificação |
|---|---|
| I1 e R2 · recebimento do aviso | `lifecycle` exige stdin fechado, ausência de TTY e de sessão gráfica. O destinatário registra os cinco campos. O teste lê o motivo no aviso e no registro da parada e confere que a recusa tardia preserva a contagem de sessões. `tests/check-worker-headless.py:40`, `:115`, `:313` e `:475`. |
| I2 e R2 · perda do efeito | `full` compara o SHA solicitado com o segundo pai do merge no Git de teste e confere a identidade dos PRs no diário. A leitura ambígua conserva a intenção original e exige estado, refs e contador de mutações preservados após a fronteira. `tests/check-worker-headless.py:1238` e `:1274`. I1 observa a retomada seguindo o dono do checkout e exige um único registro do efeito em `:353`. |
| I2 e R2 · autorização operacional | `full` confere o gasto conhecido de US$ 1,23 e a exceção assinada no registro final. Exige ainda TODO-3 e a issue 103 abertos e nenhuma mutação após os bloqueios da fixture. `tests/check-worker-headless.py:1253`, `:1262` e `:1295`. A confirmação da autorização e do canal do piloto é do mantenedor. |
| R5 · mudança de dono | `lifecycle` testa saída completa, permissão negada e sessão sobrevivente nas duas syscalls. A asserção do segundo pedido verifica o status do processo encerrado por `SIGTERM`. `tests/check-worker-headless.py:56` e `:487`. |

### Código sem uso

Nenhum símbolo introduzido ou órfão foi encontrado no delta.
Ruff (`F401,F821,F841`) e Vulture (confiança mínima de 100) retornaram rc 0 para os dois
arquivos Python. A varredura de símbolos do delta confirmou o despacho de `stop_probe`
em `fixture-stop` e o uso de `campaign_owner` na releitura. O código desse caminho acrescenta
uma leitura de posse após a recusa, com fechamento do descritor preservado.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A releitura reaproveita o seletor de posse e mantém as duas recusas explícitas. Ruff e Vulture retornaram rc 0. |
| Type Safety | A | A releitura passa pelo mesmo seletor que valida o marcador booleano, a identidade e o descritor. |
| Error Handling | A | Nas duas janelas, a sessão viva gera a recusa por troca. A saída completa e o erro de permissão mantêm diagnósticos distintos. |
| Security | A | O primeiro pedido recusa a posse alterada e fecha o pidfd. O pedido seguinte sinaliza a sessão verificada. A varredura de credenciais passou. |
| Performance | A | No caminho de recusa a releitura tem custo limitado e observa a posse sem disputar o lock. |
| Test Coverage | A | Os sete Checks passaram. O replay confirmou a regressão na base e a diferença no HEAD com controles de saída e permissão. |
| Documentation | B | O manual acompanha o novo diagnóstico. A busca citada na r3 ficou sem comando, escopo e resultado bruto recuperáveis. |
| **Overall** | **B** | Os critérios funcionais passaram. A rastreabilidade da busca histórica e as ressalvas de prosa já registradas permanecem no backlog. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A r3 afirma que a busca pela instrução antiga ficou sem correspondências e deixa de identificar o padrão, o escopo e o resultado original. | `docs/handoffs/20261127-sdd-worker-headless/40-review-r3.md:63` |

O inventário de `/tmp/sdd-review-r3.xio8e3` contém artefatos da suíte, dos Checks, da reprodução
e da varredura de credenciais. A afirmação sobre a busca aparece sem comando ou referência
ao resultado. A verificação de prosa confirmou a ausência de evidência para essa afirmação.
O achado é de documentação e foi registrado no backlog.

## Incrementos de conserto (R<n>)

Nenhum.

## O que virou incremento

**R5**, fechado em `8609cf04`. O replay usou o mesmo sensor do HEAD com os helpers da base e do HEAD.
Na base, nas duas janelas, o primeiro pedido retornou rc 1 e informou ausência de dono apesar
da sessão sobrevivente. No HEAD, retornou rc 1 com `campaign owner changed; run show before retrying`.
A fixture confirmou o dono em `show`, entregou `TERM` no segundo pedido e coletou a saída da sessão.
O Check de R5 também passou na suíte e no replay do checkpoint.
Saída em `/tmp/sdd-review-r4.WdEtww/replay.log`.

## O que foi refutado

- A releitura poderia classificar qualquer `ESRCH` como troca. Quando supervisor e sessão
  terminaram, as duas janelas devolveram rc 1 por ausência de dono. Os dois controles de
  `EPERM` continuaram em `CHECKOUT-UNAVAILABLE` com o erro original.
- Uma troca entre abrir o pidfd e revalidar a posse poderia enviar o primeiro sinal.
  Na fixture adicional, o primeiro pedido recusou a troca, chamou a rotina de envio zero vezes
  e deixou o descritor fechado. Um segundo pedido retornou rc 0, a sessão terminou com `SIGTERM`
  e a consulta ficou vazia. As evidências dos dois casos estão em `/tmp/sdd-review-r4.WdEtww/replay.log`.
- A grafia anterior do manual foi buscada com
  `git -P grep -n -F 'If the owner exits before the pidfd opens or before the signal' <sha> -- bin commands tests docs ':!docs/handoffs' ':!**/checkpoint-notas.md'`.
  A base `9c24288659f0d88f06cb7976c127023367592a65` retornou rc 0 com uma correspondência em `commands/sdd-worker.md:931`.
  O HEAD `eba6e49d1e3a690f21ada0c77806c09b2903d671` retornou rc 1 e zero correspondências.
  A nova medição está em `/tmp/sdd-review-r4.WdEtww/old-spelling.log`.

## Achados fora de escopo

O achado 1 entrou em `TODO.md` › **Comentário e registro** com o título
**A busca por instruções antigas da revisão r3 carece de evidência**.
O item aberto sobre a varredura de credenciais da r2 acompanha uma medição diferente.
As duas ressalvas de prosa da r1 continuam registradas.

## Pendências / Decisions for a Human

Nenhuma.

### Ações da revisão

**Prioridade crítica**

Nenhuma.

**Prioridade alta**

Nenhuma.

**Prioridade média ou baixa**

O achado de documentação foi registrado no backlog.

**Prosa adiada**

Preservar o comando, o escopo, o código de retorno e a saída das buscas ao registrar as evidências da revisão.

**Achados adicionais do verificador fora de escopo**

Nenhum.

### Custo da revisão

_Skill codereview do Codex 2.30.1 com referência de instalação 2.30.2. Os arquivos principais das duas cópias
diferem na linha de versão e o scanner é idêntico. Os dois arquivos Python e a varredura de símbolos foram
analisados nesta sessão. Um verificador gpt-6.1-terra leu 81 unidades em 6 chamadas._
