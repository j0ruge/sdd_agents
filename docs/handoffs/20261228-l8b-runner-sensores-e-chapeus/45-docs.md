---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: DOCS
status: done
sessao: 01a2c298-766a-70a2-aa7c-e26414a3e987
data: 2026-12-29 13:23
gate: "Em `bde121125b2f47eeda44cf94ba18bf26f572b3b9`, `nice -n 10 bash tests/check-todo.sh --check TODO.md`, `nice -n 10 bash tests/check-todo.sh --anchors TODO.md`, `nice -n 10 bash tests/check-todo.sh --findings-baseline TODO.md tests/health-baseline.txt` e `nice -n 10 bash tests/check-lang.sh` retornaram rc 0. Foram medidas 38 âncoras e nenhuma fora do alvo."
---

# Handoff — DOCS — Runner, sensores e chapéus

## TL;DR

Os manuais do runner e as remissões dos ADRs foram alinhados em `bde12112`. O checklist inclui a proposta para a rule protegida, aplicada em `fd9e38f4`. O publisher leva os trechos ao PR para conferência do dono.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream configurado.
- **Commit da documentação viva** `bde121125b2f47eeda44cf94ba18bf26f572b3b9`.
- **Working tree** limpa antes da escrita deste handoff.
- **Suíte** `tests/run-all.sh` passou em 23 etapas na evidência da REVIEW r7, em `a529dd7c`.
- **E2E** `E2E_CMD` vazio. A QA verificou as jornadas com stubs locais.

## O que foi feito

- `bde12112` · Alinhados o manual do aceite de vários ADRs e a convenção de sincronização dos agentes. Registradas as medições no KAIZEN_LOG.
- `bde12112` · Conferida a fila do TODO e registrado o limite aceito da fixture do pool entre as decisões.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `45-docs.md` | Checklist e proposta literal para a rule protegida. |
| `KAIZEN_LOG.md` | Medições da missão e custo evitado em execuções. |
| `TODO.md` | Achados abertos, recibos e limites decididos. |

## Boot da próxima fase

Comece pelo checklist abaixo e pelo extrato `04-extrato-de-aceite.md`. Confirme a documentação com `bash bin/sdd why 20261228-l8b-runner-sensores-e-chapeus DOCS`. Leve os trechos da proposta para o corpo do PR. A prova de QA está em `30-handoff-qa.md` e os dezessete Checks em `checkpoint.md`.

## Pendências / Decisions for a Human

- Conferir no PR os trechos aplicados em `.claude/rules/anatomia-do-agente.md` (`fd9e38f4`).

## Riscos e não-feitos

- Com `CODEX_TEST_LOOPBACK=on`, uma regressão de socket pode aparecer quando o gate roda a suíte após o último incremento.
- O limite de configuração de I5 permite uma listagem atribuída à base errada. Confirmar o conserto na base antes da limpeza.
- Uma falha na leitura dos descritores pela fixture do pool pode fazer a asserção contar zero slots sem medição. A r7 reproduziu o limite com falha injetada e o dono aceitou o comportamento.

## Achados fora de escopo

- O quadro do PLAN-AUTO desatualizado segue em `TODO.md`. A busca de referências sem recibo e a intermitência das jornadas do worker saíram da fila na triagem do worker e ficam nas notas da campanha.

## Checklist de documentação (drift)

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| I1, R3 e R5 · baseline e âncoras do TODO | `docs/finding-prs.md`, `templates/todo.md`, `templates/todo.pt-BR.md` | ✅ | O baseline fornece conteúdo e links históricos. O conserto reaponta a âncora removida. `1ad2a1ff`, `4a00847a`, `d00c17e2`. |
| I2 · descarte, mescla e marca de aprovação | `docs/pipeline.md`, `templates/checkpoint.md`, `templates/plano.md` | ✅ | Ordem dos redirecionamentos, contagem de IDs e `NO_COLOR=1` em `8f0dc94e`. |
| I3 · retomada e cópias dos chapéus | `docs/pipeline.md`, `docs/worker.md`, `commands/sdd-worker.md`, `CLAUDE.md` | ✅ | O worker vincula o aviso à missão selecionada. O guia do repo distingue a carga dos agentes em Claude e Codex. `e675830a`, `bde12112`. |
| I4 e R3 · aceite e vínculo de vários ADRs | `README.md`, `docs/pipeline.md`, `docs/plan-only.md`, `templates/missao.md`, `templates/plano.md` | ✅ | Lista e escopo do aceite, nome com barra inicial e procedimento para ADR adicional. `1320e41c`, `4a00847a`, `bde12112`. |
| I4 e I5 · decisões emendadas | `docs/adr/0042-mission-approval-and-close.md`, `docs/adr/0008-adr-ids-are-allocated-and-links-are-checked.md`, `docs/adr/0025-ids-across-refs-and-the-second-proof-of-a-resolution.md` | ✅ | Decisão aceita em `bf339530` e remissões das decisões anteriores em `bde12112`. |
| I5, F1–F4, R1–R2, R4 e R6–R7 · seleção, busca e listagem de `sdd close` | `docs/pipeline.md` | ✅ | Busca exata para entradas numéricas, OID obtido pela chamada, base ocupada e limite aceito. `341938bf`, `438d8adc`, `124847e3`, `c056deb8`, `559baaef`. |
| I6 · simplificação, sabotagem, Check de QA e autocontenção | `agents/sdd-*.md`, `.claude/agents/sdd-*.md`, `commands/sdd-plan.md`, `templates/plano.md`, `docs/pipeline.md` | ✅ | Fontes e cópias dos quatro chapéus, leitura independente e contrato de boot em `6e18dadf`. |
| I6 · execução Codex e loopback do gate | `config/schema.md`, `docs/pipeline.md`, `agents/sdd-executor.md` | ✅ | Diagnóstico de socket local, registro do teste e verificação depois dos incrementos em `6e18dadf`. |
| I6 · lembrete de terceiros no `sdd health` | `README.md` | ✅ | Prazo de 30 dias e assunto exato do commit de conferência em `6e18dadf`. |
| I2, I3, I4 e I6 · anatomia do agente | `.claude/rules/anatomia-do-agente.md` | ✅ | Seções 3, 4 e 6 aplicadas pelo worker em `fd9e38f4`, com o parágrafo antigo da seção 4 substituído. Aceite do dono pedido no PR. |
| Sensores de ADR, autonomia, checkpoint, Codex, gates, health, idioma, mutação, preflight, TODO, worker e contrato do planner | — | n/a | As fixtures exercitam os contratos descritos nas linhas anteriores. A leitura de descritores em `2c643c93` corrige a própria fixture. O limite aceito consta no TODO. |
| Fila e catraca de achados | `TODO.md`, `tests/health-baseline.txt` | ✅ | Treze recibos na EXEC. A catraca em `d64fa745` corresponde aos 38 itens conferidos em `bde12112`. A triagem de `fd9e38f4` tirou dois itens, e a catraca passou a 36. |
| Medição antes e depois | `KAIZEN_LOG.md` | ✅ | Entrada própria com medições, custo em execuções e limites em `bde12112`. |
| Artefatos da missão | — | n/a | Plano, aceite, checkpoint, handoffs e proposta guardam a evidência do trabalho. A operação está descrita nos manuais das linhas anteriores. |

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `fica verde no instante em que o I1 fecha. Prova "não verde", não "vermelho pelo motivo certo".`:
> Na regra 2 do `tests/check-checkpoint.sh`, `>/dev/null 2>&1` em posição de
> operador e nessa ordem descarta os dois fluxos. Uma mescla efetiva na mesma
> célula continua exigindo âncora. A marca `✓` reconhece linhas de aprovação.
> Para contar casos distintos, usar `NO_COLOR=1`, extrair os IDs do nome final
> de cada caso e deduplicá-los antes da contagem.

In `.claude/rules/anatomia-do-agente.md`, after `Em QA, a leitura do bloqueio precede a conferência do limite do TL;DR.`:
> Desde `20260925-o-sensor-le-o-que-a-ancora-diz`, `config_read_key` distingue erro de
> sintaxe de erro de avaliação e `test_cmd_lists_only` reconhece o modo `--list`.
>
> O preflight consulta a branch atual, a identidade da missão e o registro de uma sessão
> de fase no `pipeline.log` da própria missão. Na retomada, uma falha do `TEST_CMD` com
> F/R em `pending` ou `doing` gera aviso com missão, rc, IDs e caminho do log. Para a
> árvore suja, o aviso informa a contagem e os caminhos que a próxima sessão recebe como
> sobras. Depois dos consertos, o gate de EXEC exige a suíte verde. A revisão pela rota
> do worker exige a árvore limpa. Para o primeiro lançamento, permanece a exceção
> de manifesto ausente comprovado por `test_cmd_missing_manifest`.
>
> O preflight exige cópias instaladas e iguais às fontes com Claude. No Codex, uma
> cópia Claude instalada e divergente gera aviso de sincronização.
>
> A âncora do `TODO.md` é medida pelo sensor da ADR 0011. Desde #232 a Âncora 3 do
> `gate_QA` lê a decisão do bug `deferred` com `bug_decision_recorded`. A decisão fica
> em uma seção singular `## Decis…`, fora de cerca e com data. Sem essa prova, o bug
> conta como `agent`, barra e é nomeado no motivo.

In `.claude/rules/anatomia-do-agente.md`, after `próprio kit roda sob `block` desde `20261004-lote-4-a-catraca-zera` (§5).`:
> Quando a missão declara vários ADRs em `adr:`, o `gate_PLAN` confere o vínculo de cada
> arquivo com `00-missao.md` e o `gate_EXEC` volta a verificá-los. Antes de gravar o aceite,
> `sdd approve` confere a lista inteira, verifica o escopo das mudanças antes e depois da
> troca de branch e recusa âncoras nas linhas de status que vai atualizar. O mesmo commit
> de aprovação registra os ADRs propostos como `accepted`.

In `.claude/rules/anatomia-do-agente.md`, after `arquivos `29-qa-refutada-*.md` ao reunir os achados da missão para o PR.`:
> A leitura independente de PLAN recebe os três artefatos, o checkout e o contrato
> do executor do mesmo kit dos templates. O boot de EXEC, REVIEW e QA lista os
> lugares em que dois F/R distintos e concluídos tocaram o mesmo arquivo e cabeçalho
> de hunk. Confirmado novo defeito, REVIEW ou QA reúne a evidência numa única
> simplificação. O EXEC retira os remendos, cobre o caso ausente e preserva os testes.

In `.claude/rules/anatomia-do-agente.md`, after `de cada merge-base (ADR 0018 §4); o dono é o `sdd-docs`.`:
> Quando um scanner mede a remoção de um segredo, registrar arquivo, natureza da
> mudança e resultado. Manter o literal fora da nota, do diff de evidência e do relatório.

In `.claude/rules/anatomia-do-agente.md`, after ``CODEX_TEST_LOOPBACK=on` usa o perfil de `127.0.0.1` para `TEST_CMD` nos gates e no preflight.`:
> Com a opção ligada, EXEC Codex registra os testes atingidos exclusivamente por
> recusa de socket local do sandbox e prossegue. O gate executa a suíte com loopback
> após a conclusão dos incrementos. Uma regressão de socket pode aparecer só nesse
> ponto. Falhas de outras causas ou sem diagnóstico seguem as regras usuais.

## Itens do TODO conferidos

- Aceite com medições em estado de rascunho. Âncora no quadro do PLAN-AUTO e fonte na r1.
- Busca de referências sem recibo. Âncora na r5 e fonte na r6.
- Prova atribuída à base errada e leitura inconclusiva da fixture do pool. Limites aceitos, com ponteiros para r5 e r7.
- Treze achados com recibos e Checks nominais na EXEC. A conferência do TODO mediu 38 âncoras, todas no alvo, e confirmou a catraca.
