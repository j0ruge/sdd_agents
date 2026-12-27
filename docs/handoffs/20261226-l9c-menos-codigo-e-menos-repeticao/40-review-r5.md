---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: REVIEW
rodada: 5
status: done
sessao: 01a2b537-fd04-7672-bb1e-a5d9b7b5db98
data: 2026-12-26 23:04
gate: 'TEST_CMD `tests/run-all.sh`, rc 0, 23 passos e `suite green`, reaproveitada do runner no SHA limpo `7460fe51366cee2a573504d15c1dca58c6e3c1ca`. Log original `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-225007-YUelBt.log`. Dez Checks em `0 1`, rc 0 em 235 s no mesmo SHA, evidência em `/tmp/sdd-l9c-review-r5.ItszmR/checks.log`. R5 fecha o falso vermelho de UID 0. A barreira ampliada de F2 preserva o veredito. Todos os critérios estritos em A. Documentation em B pela ressalva já registrada da ADR.'
reviewed_head: 7460fe51366cee2a573504d15c1dca58c6e3c1ca
---

# Review — rodada r5 — Menos código e menos repetição

## TL;DR

Os dez Checks passaram. R5 confirmou a recusa de listagem com a pasta legível em UID 1001 e UID 0. A sonda detectou o falso verde ao ignorar o erro em uma cópia.
F2 manteve a paridade com a barreira de 60 s. Test Coverage passou de B para A. A rodada encerra sem novos incrementos.

## Nota da rodada

Apliquei `codereview base=beb134674b80fcc12b7e570177825e016aa3a443` no Codex até `7460fe51366cee2a573504d15c1dca58c6e3c1ca`, na branch `feat/l9c-menos-codigo-e-menos-repeticao`. O recorte contém cinco commits. Revisei `tests/check-health.sh`, o handoff da QA, o checkpoint e a r4. O diário foi representado pelas notas do boot.

- `6d866f2f` registrou o falso vermelho da r4 e abriu R5.
- `ac0c4fb5` registrou F2 como `blocked` após a expiração da barreira na suíte de base.
- `b1409917` mudou a fixture de R5 e ampliou a barreira de F2. A mudança funcional do delta está nesse commit.
- `b5549094` fechou R5 e restaurou F2 como `done`, com seu SHA original `68bccf0d`.
- `7460fe51` registrou a revalidação da QA. Os blobs de `tests/check-health.sh` em `b5549094` e no SHA revisado são idênticos.

Reaproveitei `tests/run-all.sh` do runner em `7460fe51366cee2a573504d15c1dca58c6e3c1ca`, rc 0, 23 passos e `suite green`. Confirmei a saída vazia de `git status --porcelain --untracked-files=all --ignore-submodules=none` antes e depois dos replays. A evidência da suíte está em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-qa-test-20261226-225007-YUelBt.log`.

Executei `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l9c/tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md --review 20261226-l9c-menos-codigo-e-menos-repeticao` no SHA `7460fe51366cee2a573504d15c1dca58c6e3c1ca`, rc 0 em 235 s. As células rodaram nesta revisão. O checkpoint dispensa a declaração de insumos entre rodadas porque as sondas usam fixtures dinâmicas e estado do Git. Os registros estão em `/tmp/sdd-l9c-review-r5.ItszmR/checks.log` e `/tmp/sdd-l9c-review-r5.ItszmR/suite.log`. O sensor estrutural `--check` confirmou dez linhas sob a regra de âncora. A verificação com `--risks` deu rc 0.

| Check | Decisão | Evidência |
|---|---|---|
| I1 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| I2 | Executado | `0 1`, rc 0. Execução de `check-hat.sh` nesta rodada. |
| I3 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| F1 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| R1 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| R2 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| R3 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| F2 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| R4 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |
| R5 | Executado | `0 1`, rc 0. Uma execução de `check-health.sh` compartilhada na rodada. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I1","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I2","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"I3","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F1","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R1","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R2","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R3","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"F2","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R4","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261226-l9c-menos-codigo-e-menos-repeticao","id":"R5","head":"7460fe51366cee2a573504d15c1dca58c6e3c1ca","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

Regex e Gitleaks examinaram quatro arquivos e 214 linhas adicionadas do delta, com zero ocorrências e zero erros. Saída em `/tmp/sdd-l9c-review-r5.ItszmR/secrets.json`.

### Riscos vinculados

| Linha do plano e risco | Vínculo | Prova conferida |
|---|---|---|
| `01-plano.md:184`, prova antiga, incompleta ou de outro checkout | I1 | O controle verde usa zero chamadas. Mudança de commit, árvore suja e suíte vermelha chamam os dois sensores. Saída ausente chama somente o afetado. R1, R2, R3, F2, R4 e R5 complementam a prova para concorrência, isolamento e falha de listagem. |
| `01-plano.md:185`, economia e equivalência do veredito | I1 | A medição pareada do EXEC registrou 464 s a frio e 1 s com reúso, com quatro sensores evitados. A fixture compara a saída do controle frio com o controle elegível e rejeita a expectativa deliberadamente errada. |
| `01-plano.md:186`, orientações conflitantes | I2 | A asserção confirma quatro chapéus e sete pontos. O handoff de QA confirma a leitura da regra de admissão e seus casos. |
| `01-plano.md:187`, repetir falha legítima ou aceitar mutante lento | I3 | A suíte aprova o controle de expiração inconclusiva em mutante. F1 confirma uma tentativa e rc 1 para saída própria 124 em série, paralelo e mutante. |
| `01-plano.md:188`, saída parcial aprovada pelo Check | I3 | O log do runner registra duas tentativas, um aviso, uma execução do vizinho na suíte e replay rc 1 com chamadas `1 0`. A sonda exige a saída parcial no log humano e o resultado da execução fresca no Check. |

### Qualidade do delta

O wrapper decide pela igualdade do caminho, encaminha as outras chamadas a `/usr/bin/find` com os argumentos preservados e emite a testemunha apenas com a pasta legível. O rc 1 da falha simulada é explícito. A espera da fixture tem prazo finito e diagnóstico com o nome da barreira. As duas suítes internas têm limite de 150 s. `bash -n tests/check-health.sh` deu rc 0. A comparação do ShellCheck 0.10.0 manteve 115 diagnósticos informativos ou de estilo, com zero diagnósticos nas linhas adicionadas e zero novos diagnósticos por código, severidade e mensagem. As saídas estão em `/tmp/sdd-l9c-review-r5.ItszmR/shellcheck-base.json` e `/tmp/sdd-l9c-review-r5.ItszmR/shellcheck-head.json`.

Os três documentos passaram pela revisão por arquivo. O handoff, a tabela e a r4 carregam campos, Checks ou linhas de evidência consumidos pelo runner. A classificação abrangeu 120 unidades em três documentos e um script. A nota de Documentação conserva o descompasso da ADR já apontado na r3.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A recusa é injetada no único comando pertinente e os dois cenários usam as mesmas asserções de resultado. |
| Type Safety | A | O wrapper compara um caminho cotado e delega com os argumentos preservados. Os replays comparam rc e contagens exatas. |
| Error Handling | A | A testemunha exige falha de listagem com pasta legível. Após a suíte vermelha, os replays executam o sensor e preservam a falha nos dois modos. |
| Security | A | As alterações escrevem na fixture descartável. O arquivo vizinho é preservado e a varredura de segredos encontrou zero ocorrências. |
| Performance | A | O controle elegível continua com zero chamadas em ambos os UIDs. A janela maior se limita à espera das sondas de concorrência. |
| Test Coverage | A | Os dez Checks passaram. O reteste de R5 concordou nos dois UIDs, rejeitou a sabotagem do tratamento de rc e F2 passou com a espera ampliada. |
| Documentation | B | A abrangência da redação da ADR 0039 para mutantes segue registrada no backlog desde a r3. O handoff de QA descreve a falha injetada e o reteste. |
| **Overall** | **A** | R5 fecha a causa que mantinha Test Coverage em B. O replay com atraso controlado confirmou F2 e o delta deixou zero novos achados obrigatórios. |

## Achados da rodada

Nenhum achado novo. O único achado obrigatório da r4 foi encerrado pela prova de R5.

## Incrementos de conserto (R<n>)

Nenhum incremento novo. As dez linhas do checkpoint estão em `done`.

## O que virou incremento

- O achado 1 da r4 virou R5 e fechou em `b1409917`. A sonda exige a mensagem de recusa com a pasta legível em `tests/check-health.sh:2393` e `tests/check-health.sh:2415`. A aprovação de R5 em `tests/check-health.sh:2530` depende do cenário completo, incluindo a paridade das células e a preservação do arquivo vizinho. R4 e R5 deram `0 1`. Essa prova encerra a dependência de privilégio que mantinha Test Coverage em B na r4.
- F2 conservou `68bccf0d` como o commit do conserto de reúso. `b1409917` ampliou a espera de `pool_race_wait` para cerca de 60 s em `tests/check-health.sh:2227` e o teto de cada suíte para 150 s. No log da base indicado no boot, a expiração estava em `release-newer`, antes dos replays. F2 deu `0 1` nesta rodada.

### Reproduções

Na raiz, use `lab=/tmp/sdd-l9c-review-r5.ItszmR` e `qa=/tmp/sdd-l9c-qa-r5.a3IPmV/replay-fixture.sh`. Cada roteiro chama produtor e leitor reais em Git descartável, com sensores contados.

| Cenário | Comando | Resultado |
|---|---|---|
| R5 em UID 1001 | `TMPDIR="$lab" nice -n 10 timeout -k 4 175 bash "$qa" unreadable` | Roteiro rc 0. Controle íntegro e cenário de recusa deram rc 0 sem chamadas na condição elegível. Após suíte serial vermelha, ambos os replays deram rc 1 com chamadas `1 1` em cada cenário. Log `r5-uid1001.log`. |
| R5 em UID 0 | `TMPDIR="$lab" nice -n 10 timeout -k 4 175 unshare --map-root-user -- bash "$qa" unreadable` | Roteiro rc 0 e os mesmos vereditos e contagens em UID 0 no namespace. Log `r5-uid0.log`. |
| R5 com tratamento de rc sabotado | `TMPDIR="$lab" nice -n 10 timeout -k 4 175 bash "$lab/replay-r5-ignore.rc.sh" unreadable` | Troquei `\|\| SENSOR_OUT=''` por `\|\| true` apenas no produtor da fixture antes do commit local. Controle íntegro passou. Sob recusa, paralelo rc 0 e chamadas `0 0`, a frio rc 1 e chamadas `1 1`. A sonda deu rc 1. Log `r5-mutante.log`. |
| F2 com atraso de 12 s e janela atual | `TMPDIR="$lab" nice -n 10 timeout -k 4 175 bash "$lab/replay-f2-slow.sh" preparing` | Roteiro rc 0. Suítes anterior e posterior com rc 0 e 1. Os dois replays deram rc 1 e chamadas `1 1`. Log `f2-60s.log`. |
| F2 com o mesmo atraso e janela de 10 s | `TMPDIR="$lab" nice -n 10 timeout -k 4 175 bash "$lab/replay-f2-slow-old-window.sh" preparing` | Roteiro rc 1. A execução expirou em `release-newer` antes do replay, como no log da base. O roteiro difere do controle anterior somente pelo limite de iterações da barreira. Log `f2-10s.log`. |

## O que foi refutado

- **A recusa de listagem ainda depende do privilégio do executor.** Os retestes `/tmp/sdd-l9c-review-r5.ItszmR/r5-uid1001.log` e `/tmp/sdd-l9c-review-r5.ItszmR/r5-uid0.log` passaram com a condição de pasta legível e a mesma divergência programada das células I1 e I2 nos dois replays.
- **A testemunha de recusa seria suficiente para aprovar R5.** Com a testemunha ainda ativa e o rc ignorado pelo produtor da fixture, `/tmp/sdd-l9c-review-r5.ItszmR/r5-mutante.log` registrou a divergência de vereditos e a sonda reprovou.
- **O vermelho de F2 na base demonstraria uma regressão no reúso.** A janela de 10 s expirou antes da medição. Com o mesmo atraso e a janela de 60 s, `/tmp/sdd-l9c-review-r5.ItszmR/f2-60s.log` confirmou a paridade entre o replay paralelo e a frio.

## Achados fora de escopo

A redação da ADR 0039 sobre o modo mutante segue no item registrado pela r3 em `TODO.md`, seção “Comentário e registro”.

F3 segue como limite aceito pelo dono em `beb13467`. O cenário e a evidência da rodada anterior estão em `30-handoff-qa.md:80`.

## Pendências / Decisions for a Human

Nenhuma.

### Varredura de código sem uso

O wrapper de `find` entra no PATH da suíte serial da fixture. A variável `REUSE_UNREADABLE` é passada na chamada e consumida pelo wrapper. A testemunha emitida tem uma asserção ancorada, e o identificador da sonda R5 é consumido pelo Check em `checkpoint.md:21`. A busca pela testemunha anterior não encontrou leitores remanescentes. A varredura ficou nos símbolos do delta.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

Nenhum achado novo.

**Deferred (form)**

Nenhum achado novo.

**Outside scope (tracker)**

A ressalva sobre mutantes na ADR 0039 já consta no backlog.

_Footprint da skill: v2.30.6 em `/home/joruge/.codex/skill-versions/codereview/2.30.6/SKILL.md` e v2.30.7 no marketplace local em `8485da1b`. A diferença de procedimento é a inclusão de mudanças pendentes, e o status estava limpo. Dois agentes por arquivo gpt-6.1-terra, zero verificadores de prosa, 7 e 14 chamadas reportadas pelos agentes e 12 leituras integrais reportadas. O script e a varredura de código sem uso foram analisados na sessão principal._
