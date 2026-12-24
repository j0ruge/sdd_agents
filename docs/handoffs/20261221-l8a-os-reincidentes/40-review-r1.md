---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 1
status: done
sessao: 01a2a000-b741-75b1-88a4-219af3e9feef
data: 2026-12-22 21:06
gate: `tests/run-all.sh` executada em `8df0bbe99443f59f813af9eca63cfffc6ef413b6` com árvore limpa, rc 0, 23 etapas, 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in. `bash /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executado no mesmo SHA, rc 0. R1 e R2 voltam a EXEC com provas pendentes.
reviewed_head: 8df0bbe99443f59f813af9eca63cfffc6ef413b6
---

# Review — rodada r1 — Os reincidentes

## TL;DR

Revisei integralmente os 24 commits da L8a e retestei o F1. Nota geral B.
Dois achados reproduzidos voltam a EXEC. Um relatório DOCS truncado ainda libera o merge simulado,
e o inventário da R8 passa mesmo se a #533 for fechada sem as saídas exigidas.

## Nota da rodada

O escopo de código vai de `3a439c4af31623848e6f5883d77c94146f652b29` a `8df0bbe99443f59f813af9eca63cfffc6ef413b6`.
`bin/sdd review-base 20261221-l8a-os-reincidentes` devolveu `full — no earlier round`.
Nenhum merge na faixa da missão. Em um grafo temporário com conflito na integração oficial,
o mesmo verbo devolveu `base=5ed4a7e5c47f899a923c82060375b45c9e06fabc` e indicou a junção
`18091851ddcc805873a1a43ad426d8f7ad41b9ab`. Nessa fixture,
`git show --remerge-diff 18091851ddcc805873a1a43ad426d8f7ad41b9ab` mostrou a resolução em
`example.txt`. O Check I4 também cobre dois merges oficiais, merge interno da base, merge alheio
em ambas as ordens, ancestral fora do primeiro pai e histórico incerto.

Suíte integral `tests/run-all.sh` executada em `8df0bbe99443f59f813af9eca63cfffc6ef413b6`, rc 0, 23 etapas, 151 sondas do worker e três casos nativos do Codex pulados pelo opt-in.
O comando `bash /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes`
retornou rc 0 no mesmo SHA. Cada célula foi executada devido à ausência de opt-in para reúso.
A suíte foi medida separadamente, sem um bloco de evidência de reúso no boot.

| Check | Decisão | Saída |
|---|---|---|
| I1 | executado | `1` |
| I2 | executado | `0` |
| I3 | executado | `1` |
| I4 | executado | `1 1` |
| I5 | executado | `1` |
| I6 | executado | `1` |
| I7 | executado | `1 1` |
| I8 | executado | `0` |
| F1 | executado | `1 1` |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"8df0bbe99443f59f813af9eca63cfffc6ef413b6","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Evidências do plano e da QA

| Vínculo | Propriedade conferida e resultado |
|---|---|
| I1 | O diretório `kit [a]` concorre com `kit a`. A escolha da r10 carrega o SHA certo e a fixture cobre a ausência de rodada e a exclusão do handoff arquivado. |
| I2 | O script compara identidades, fontes e lacunas de 50 casos e 12 registros de controle, com sete controles negativos. Falta medir que a #533 permanece aberta diante das lacunas. Achado 2. |
| I3 | Os 15 links do guia têm headings de destino. A remoção simulada do heading de prontidão acusa as referências do pipeline e do comando, mesmo com ambos os links presentes. |
| I4 | Um merge estranho anterior a um oficial ainda produz `full` com o SHA do merge estranho. Runner e worker entregam os SHAs das junções oficiais. |
| I5 | A revisão 6450909798 com o aviso integral retorna `skipReason: "quota"`. Corpo misto, autor humano, outro bot, mudança pedida e thread conservam a recusa aplicável. Sem recibo Codex, a jornada barra a prontidão. |
| I6 | A fixture mede dois documentos pendentes, aplicação parcial, local errado, arquivo homônimo, alteração só local e texto revertido. O Check não cobre relatório existente cuja checklist ficou ilegível. Achado 1. |
| I7 | Os dois títulos do TODO apontam para `b2b7cafbb5586b1a3d8a65995a40d57e928cf48f`. `rendered worker preserves PR arguments and awk input` e `rendered run passes the selected mission` exercitam as duas jornadas em `bash tests/check-worker.sh`. |
| I8 | A receita executada em Git aceitou item resolvido presente e retirada com vínculo histórico. As recusas incluem retirada sem resolução, hash do vizinho, hash desconhecido, commit divergente e reabertura. |
| F1 | O [bloco da QA](30-handoff-qa.md#f1--pr-ready-com-propostas-de-documentos-com-status-mistos) retornou rc 0. Controle e proposta aplicada deram `ready` com o SHA da fixture. O trecho pendente deu rc 1 e nomeou `operations.md` e a divergência do primeiro trecho. |

Em uma segunda fixture, `git show <sha>:<caminho>` confirmou a proposta `New operating rule.` e
a seção `Operations` dos blobs publicados. O SHA aplicado `cb1a5ec96b8c19c9313332ee06e56888dabd6b75`
continha `New operating rule.` e deu rc 0. O SHA pendente `063ea1231a22b328ed972caadf413561d444b2af`
continha `Old operating rule.` e deu rc 1.

### Varredura de credenciais

Regex e Gitleaks retornaram zero achados e zero erros na parte revisável do diff. O diário da
missão ficou fora da leitura e da varredura, conforme o boot.

```json
{
  "findings": [],
  "scanners": [
    "regex",
    "gitleaks"
  ],
  "errors": [],
  "scanned": {
    "files": 32,
    "added_lines": 2721
  }
}
```

### Código sem uso

A varredura PR registrou referências de produção, das fixtures e do unittest para os símbolos
introduzidos. Completei a busca por símbolo no checkout após a saída parcial do agente de
varredura. Nenhum símbolo órfão confirmado. O código preexistente teve leitura contextual.

### Arquivos avaliados

- Core e sensores em `bin/{sdd,sdd-worker}`,
  `tests/{check-gates.sh,check-mutation.sh,check-worker.sh,run-all.sh,test_planner_contract.py}` e
  `check-r8-record.py` da missão.
- Instruções e configuração em `agents/{sdd-docs,sdd-planner,sdd-publisher}.md`,
  `commands/sdd-worker.md`, `config/schema.md`, `templates/pr-body.md` e
  `skills/sdd-worker/CHANGELOG.md`.
- Guias e decisões em `README.md`, `CONTEXT.md`, `docs/{pipeline,worker}.md`,
  `docs/adr/0023-the-next-round-reviews-the-delta.md` e
  `docs/adr/0037-review-scope-and-merge-evidence.md`.
- Fila e evidências em `TODO.md`, `20-handoff-exec.md` histórico da L5b e
  `{00-missao.md,01-plano.md,03-leitura-independente.md,04-ancoras-aprovadas.json,04-extrato-de-aceite.md,20-handoff-exec.md,30-handoff-qa.md,checkpoint.md,record-I2.md}`
  da L8a.

Os sensores de `bin/sdd` usam o verbo e o briefing do runner. Os de `bin/sdd-worker` usam
os verbos públicos com Git local e dublês de GitHub. O teste do planner executa a receita
publicada e o verificador da R8 exercita sete variantes negativas a cada execução.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O runner tem uma decisão de base compartilhada e o worker usa o leitor de checklist do runner. |
| Type Safety | A | Os campos Git e JSON são validados antes do consumo e os trechos são comparados como linhas do blob. |
| Error Handling | B | Um relatório da DOCS sem checklist é tratado como válido pelo item de prontidão. |
| Security | A | A varredura encontrou zero credenciais e a comparação lê objetos Git do SHA publicado sem avaliar texto das propostas como comando. |
| Performance | A | O runner percorre a cadeia de primeiro pai uma vez e o worker carrega uma vez o blob de cada destino que verifica. |
| Test Coverage | B | Os Checks passaram com as fixtures existentes e deixaram descobertos o relatório truncado e o fechamento da issue com lacunas. |
| Documentation | A | O guia, o produtor da DOCS e a ADR descrevem o alcance da revisão e a prova exigida por trecho no SHA publicado. |
| **Overall** | **B** | Duas falhas reproduzidas exigem provas novas em EXEC antes de outra rodada. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O `pr-ready` libera o SHA com relatório DOCS publicado sem checklist legível. | `bin/sdd-worker:2569` |
| 2 | MEDIUM | O Check I2 continua verde com a #533 retirada ou marcada como resolvida e a prova original incompleta. | `docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py:126` |

**1 · I6.** Na fixture `docs_world` de `tests/check-worker.sh`, preparei o PR simulado 412 com os
dois destinos ainda na redação antiga. `bin/sdd-worker pr-ready <diretório-da-missão> 412`, com
`gh` local, deu rc 1 e nomeou os dois documentos. Zerei apenas `45-docs.md` e publiquei esse
estado com `land` da fixture. `git cat-file -s <sha>:<caminho-do-relatório>` confirmou 0 bytes.
No SHA `a6304242d254d2b948ff45fff9c7fe4e7b85af5b`, o mesmo comando deu rc 0 e
`ready a6304242d254d2b948ff45fff9c7fe4e7b85af5b`. O leitor compartilhado retorna `N|` para
a checklist ausente. O worker procura apenas linhas `B|` e interpreta o resultado vazio como
ausência de pendências. O resultado esperado é rc 1 com `not-ready docs` e a identificação do
relatório ilegível. O caso distingue um artefato publicado truncado de um histórico legado sem
artefato e preserva a fronteira da L7f sobre a troca de status de linhas válidas.

**2 · I2.** Em cópia isolada do checkout, executei
`python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py`. O controle com o item
aberto deu rc 0. Ao retirar só o título da #533 e seu corpo do TODO, o comando deu rc 0 e
repetiu `50 casos e 12 controles conferidos`. Em outra variante, com o item presente e
`RESOLVED by 24f1523f`, a mesma saída e o rc 0 se repetiram. O leitor `bash tests/check-todo.sh --resolved` reconheceu o título e esse SHA na segunda variante.
O inventário permaneceu incompleto em ambos. A linha I2 de [Riscos e não-feitos](01-plano.md#riscos-e-não-feitos)
exige manter a issue aberta enquanto faltam provas. O verificador lê inventário e handoff,
sem conferir o título aberto e sem resolução no registro versionado. O esperado é que os
dois cenários negativos retornem rc diferente de zero. O item real está aberto e não foi alterado.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1 | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready refuses a published DOCS report without a checklist' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` |
| R2 | 2 | `o=$(python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py) && grep -Fxc 'I2: item aberto sem resolução enquanto faltar prova original' <<< "$o"` → `1` |

## O que virou incremento

- R1 mede a recusa do relatório publicado sem checklist e repete a jornada que libera o SHA com os trechos aplicados.
- R2 mantém o inventário incompleto verificável e exige controles para retirada e marcação de resolução sem prova completa.

## O que foi refutado

- A suspeita de nova falha do F1 foi refutada pelo reteste independente e pela leitura dos blobs.
- O apontamento de idioma em `templates/pr-body.md:52` foi refutado pela regra de `CLAUDE.md:32` que inclui os templates e o corpo do PR no conteúdo em pt-BR.
- A suspeita de que a extração tirou `docs/worker.md` da varredura de release foi refutada pela lista real de `bin/sdd:8914`, que inclui todos os `docs/*.md` de primeiro nível.

## Achados fora de escopo

Nenhum achado novo fora do escopo. A #533 conserva seu registro aberto pelas lacunas históricas.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

R1 em EXEC.

**Consider Fixing (MEDIUM/LOW)**

R2 em EXEC pelo vínculo de risco do I2.

**Deferred (form)**

- LOW · `check-r8-record.py:1` da missão. Uma docstring de módulo deixaria explícito que o script mede a fidelidade do inventário histórico. O registro e o handoff já documentam essa finalidade. A nota de Documentation se mantém.

_Cost footprint: skill Codex v2.30.6 solicitada, v2.30.7 do plugin consultada na checagem da árvore limpa, 7 agentes por arquivo (gpt-6.1-terra), 0 verificadores, varredura PR por agente e complemento inline. Os agentes por arquivo reportaram 22 leituras integrais e 2–6 chamadas por tarefa._
