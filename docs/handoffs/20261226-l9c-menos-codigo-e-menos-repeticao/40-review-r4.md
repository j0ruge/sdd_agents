---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: REVIEW
rodada: 4
status: done
sessao: 01a2b4d1-f36b-7071-87a6-fc44c5f962ad
data: 2026-12-26 21:12
gate: 'TEST_CMD `tests/run-all.sh`, rc 0, 23 passos e `suite green`, reaproveitada do runner em `beb134674b80fcc12b7e570177825e016aa3a443` com árvore limpa. Log `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-205901-QziMv0.log`. Nove Checks em `0 1`, rc 0 em 197 s. R4 fechou o falso verde com reserva. Test Coverage B pela regressão da fixture em UID 0. A diferença de privilégios muda o veredito da sonda e o R5 mede essa causa nova.'
reviewed_head: beb134674b80fcc12b7e570177825e016aa3a443
---

# Review — rodada r4 — Menos código e menos repetição

## TL;DR

Os nove Checks passaram. R4 fechou o falso verde quando há reserva. A sonda nova passa como usuário comum e falha em UID 0 antes dos replays do cenário ilegível. O achado MEDIUM virou R5. F3 segue como limite aceito.

## Nota da rodada

Apliquei `codereview base=82425cc99c879bd7f5cb3f2e080183d24cb0b320` no Codex até `beb134674b80fcc12b7e570177825e016aa3a443`. `e5ca81bc` registrou a r3, abriu R4 e atualizou o backlog e seu contador. `1100cfc7` mudou o produtor e a fixture. `23d27332` fechou R4 no checkpoint. `a1f0558e` registrou o reteste e abriu F3. `beb13467` documentou a decisão do dono e retirou F3 da tabela. A análise cobriu os dois scripts, o contador e os cinco documentos do delta. As notas fornecidas no boot representam o diário.

Reaproveitei `tests/run-all.sh` do runner, rc 0, 23 passos e `suite green`, no SHA limpo `beb134674b80fcc12b7e570177825e016aa3a443`. Log original em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-205901-QziMv0.log`. O status completo deu saída vazia e os diffs do índice e da árvore estavam vazios. O stream incompleto `EXEC-20261226-204814-7a051e33.stream.jsonl` está sob `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/`, ignorado pelo Git. A revisão preservou o arquivo. Nenhum `.bak` ou mutante aplicado apareceu no status ou no diff.

Executei `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md --review 20261226-l9c-menos-codigo-e-menos-repeticao` no SHA `beb134674b80fcc12b7e570177825e016aa3a443`. O comando deu rc 0 em 197 s. O checkpoint não declara insumos para reúso entre rodadas. O replay executou as nove células sem `--verified-inputs`. Os registros estão em `/tmp/sdd-l9c-review-r4.X2bHl5/checks.log` e `/tmp/sdd-l9c-review-r4.X2bHl5/suite.log`.

| Check | Decisão | Evidência |
|---|---|---|
| I1 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| I2 | Executado | `0 1`. Execução de `check-hat.sh` nesta rodada. |
| I3 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| F1 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| R1 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| R2 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| R3 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| F2 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |
| R4 | Executado | `0 1`. Execução compartilhada de `check-health.sh` nesta rodada. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I1","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I2","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I3","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F1","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R1","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R2","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R3","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F2","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R4","head":"beb134674b80fcc12b7e570177825e016aa3a443","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

Regex e Gitleaks examinaram oito arquivos e 305 linhas adicionadas, com zero ocorrências e zero erros. O recorte excluiu o diário conforme o boot. Resultado em `/tmp/sdd-l9c-review-r4.X2bHl5/secrets.json`.

### Riscos vinculados

| Risco do plano | Incrementos | Prova conferida |
|---|---|---|
| `01-plano.md:184`, prova antiga, incompleta ou de outro checkout | I1, R1, R2, R3, F2, R4 | I1 exige recuo após mudança de commit, árvore suja, suíte vermelha ou saída ausente. R1, R2, R3 e F2 confirmam o recuo sob concorrência, outro checkout e duas capturas. R4 mediu os dois replays após falha de listagem com reserva no usuário comum. O reteste em UID 0 expôs a lacuna do instrumento, tratada em R5. F3 tem a disposição registrada pela QA. |
| `01-plano.md:185`, economia e equivalência | I1 | O par de EXEC contou 464 s a frio, 1 s com reúso e quatro sensores evitados. Nesta rodada, o controle íntegro de R4 deu rc 0 sem novas chamadas. O paralelo voltou a executar ambos os sensores quando a prova deixou de ser válida. |
| `01-plano.md:186`, orientações conflitantes | I2 | O Check manteve a prova dos quatro chapéus e dos sete pontos. O handoff de QA registra a revisão das entradas. |
| `01-plano.md:187`, repetir falha legítima ou aceitar mutante lento | I3, F1 | O log do runner confirma a expiração inconclusiva em mutante e o 124 antecipado com uma tentativa e rc 1 nos três modos. |
| `01-plano.md:188`, primeira tentativa parcial virar prova | I3 | O log do runner registra duas tentativas, um aviso, uma chamada do vizinho na suíte e replay rc 1 com chamadas `1 0`. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A enumeração e a remoção têm um único caminho e o controle íntegro usa a mesma fixture que o recuo. |
| Type Safety | A | O caminho privado tem chave hexadecimal. A seleção recebe dois caminhos cotados e os replays comparam código e contagens. |
| Error Handling | A | A falha de listagem ou remoção preservou a reserva sem publicação. Os dois replays deram o mesmo vermelho. |
| Security | A | A varredura encontrou zero credenciais. A invalidação ficou no diretório privado e o controle preservou o arquivo fora de `run.*`. |
| Performance | A | O controle íntegro de R4 reutilizou os dois sensores sem chamadas novas. A medição pareada de I1 registrou 464 s a frio e 1 s com reúso. |
| Test Coverage | B | Os nove Checks passaram no usuário padrão. R4 falha em UID 0 porque o modo 300 continua legível e a sonda não injeta a recusa. |
| Documentation | B | A regra geral da ADR 0039 ainda inclui o modo mutante. O item da r3 no backlog cobre esse descompasso. |
| **Overall** | **B** | R4 encerrou o falso verde com reserva. O R5 trata o falso vermelho da sonda quando há privilégio de leitura. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A sonda obrigatória de R4 dá falso vermelho com permissão de leitura sobre a pasta em modo `300`. | `tests/check-health.sh:2069`, `tests/check-health.sh:2396`, `tests/check-health.sh:2417` |

### 1. A sonda de R4 falha quando o executor lê a pasta em modo 300

Na raiz, execute as duas variantes abaixo. O roteiro extrai a fixture de `tests/check-health.sh` e roda o produtor e o leitor reais num Git descartável. O namespace permite comparar IDs efetivos no mesmo host, sem depender de uma conta root no host.

```bash
repro=/tmp/sdd-l9c-review-r4.X2bHl5/replay-r4-permissoes.sh
nice -n 10 timeout 100 bash "$repro"
nice -n 10 timeout 100 unshare --user --map-root-user -- bash "$repro"
```

Em UID 1001, `find` e `test -r` deram rc 1 sob modo `300`. A sonda deu rc 0. Nos dois controles verdes houve zero novas chamadas. Depois da suíte serial vermelha, os replays paralelo e a frio deram rc 1 e uma chamada por sensor nos cenários íntegro e ilegível.

Em UID 0, `find` e `test -r` deram rc 0 sob o mesmo modo. O controle íntegro passou e o controle verde anterior à tentativa de recusa reutilizou os dois sensores. Na suíte seguinte, o stub sai com 89 em `tests/check-health.sh:2069` antes de emitir a testemunha exigida em `tests/check-health.sh:2417`. A suíte interna termina com uma falha e a sonda R4 devolve rc 1 antes de medir os replays. É uma regressão do sensor obrigatório em execução com esse privilégio. O próprio arquivo já prevê UID 0 em outra sonda, em `tests/check-health.sh:2653`. Logs em `/tmp/sdd-l9c-review-r4.X2bHl5/r4-uid-1001.log` e `/tmp/sdd-l9c-review-r4.X2bHl5/r4-uid-0.log`.

O R5 deve provar que o erro de enumeração realmente chegou ao produtor, com reserva criada, em uma fixture que funcione com e sem privilégio de leitura. O controle elegível precisa continuar em rc 0 com zero chamadas. Após a suíte serial vermelha, ambos os replays devem dar rc 1 e uma chamada por sensor, com a mesma saída das duas células. Pular a sonda em UID 0 deixaria a mitigação sem prova nesse ambiente.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R5 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: capture listing failure is exercised regardless of read privileges$' <<< "$o"); echo "$r $n"` → `0 1` |

## O que virou incremento

```md
| R5 | Fazer a sonda de R4 exercitar a recusa de listagem mesmo quando o executor consegue ler o modo `300`. Repetir os controles e os replays da seção 1 de `40-review-r4.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: capture listing failure is exercised regardless of read privileges$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |
```

- `1100cfc7` fechou o achado 1 da r3. Reexecutei `DENY_OPEN=0 FAIL_DELETE_ONLY=0 nice -n 10 timeout 60 bash /tmp/sdd-l9c-review-r4.X2bHl5/replay-modo.sh` e repeti com `DENY_OPEN=1`, primeiro com `FAIL_DELETE_ONLY=0` e depois com `FAIL_DELETE_ONLY=1`. Os três roteiros deram rc 0. No controle íntegro restaram zero capturas. Após recusa da listagem ou remoção, restaram duas. Nos três casos, a suíte serial e os dois replays deram rc 1, com uma chamada do sensor em falha por replay. O Check de R4 deu `0 1` e contou o vizinho. Logs em `/tmp/sdd-l9c-review-r4.X2bHl5/intact.log`, `/tmp/sdd-l9c-review-r4.X2bHl5/unreadable.log` e `/tmp/sdd-l9c-review-r4.X2bHl5/remove.log`.
- O achado 1 desta rodada tem causa distinta. A dependência do privilégio de leitura está na fixture de R4 e derruba o sensor, enquanto a falha anterior estava na enumeração do produtor e aprovava com prova antiga. Error Handling passou de B para A. Test Coverage fica em B pelo achado novo e segue para EXEC.
- F3 continua como limite aceito pelo dono. Reproduzi com `DENY_OPEN=1 FAIL_DELETE_ONLY=0 nice -n 10 timeout 60 bash /tmp/sdd-l9c-review-r4.X2bHl5/replay-sem-reserva.sh`, rc 0 do roteiro. A perda simultânea da reserva e da listagem deixou a captura antiga. Após suíte serial rc 1, o replay paralelo deu rc 0 com zero chamadas e o frio deu rc 1 com uma chamada. A reprodução está em `/tmp/sdd-l9c-review-r4.X2bHl5/f3.log` e a disposição em `30-handoff-qa.md:107`.

## O que foi refutado

- **A falha transitória de remoção ainda deixaria a prova antiga aprovar mesmo com reserva.** No reteste `/tmp/sdd-l9c-review-r4.X2bHl5/remove.log`, `rm` deu rc 1, ficaram duas capturas e ambos os replays deram rc 1, com uma chamada do sensor em falha.
- **O vermelho de UID 0 indicaria quebra do reúso elegível.** No log `/tmp/sdd-l9c-review-r4.X2bHl5/r4-uid-0.log`, as duas suítes verdes da fixture foram reutilizadas com rc 0 e zero novas chamadas. O vermelho apareceu quando o stub exigiu que o modo `300` impedisse leitura.

## Achados fora de escopo

- A redação da ADR sobre mutantes, achado 2 da r3, segue no item de `TODO.md:120`, em **Comentário e registro**. A alteração desta rodada está restrita ao achado da sonda.

## Pendências / Decisions for a Human

Nenhuma pendente. A decisão sobre F3 já consta do handoff de QA.

### Varredura de código sem uso

`REUSE_UNREADABLE` é lida pelo stub e pelo wrapper de `mkdir`. `UNREADABLE_DESC` e `UNREADABLE_REPORT` alimentam o resultado da sonda. `reuse-parallel` é produzido e comparado na fixture. A troca do laço por `find` não deixou uma interface antiga no delta.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- Fechar R5 provando em TDD a execução da sonda com recusa efetiva da listagem e reserva existente, independentemente do privilégio de leitura.

**Deferred (form)**

- `30-handoff-qa.md:105` tem um espaço ao fim da linha. O detalhe de edição preserva o comando e o resultado esperado, por isso não altera Documentation nem Overall.

**Outside scope (tracker)**

Nenhum achado novo.

_Footprint da skill: v2.30.6 em `/home/joruge/.codex/skill-versions/codereview/2.30.6/SKILL.md`, sem comparação com a versão publicada. Análise dos dois scripts e varredura na sessão principal. Um verificador gpt-6.1-terra leu 144 unidades em cinco documentos, com sete chamadas reportadas. A sessão principal conferiu a tabela do checkpoint, o contador do backlog e os marcadores e registros da r3 que fazem parte do contrato do leitor._
