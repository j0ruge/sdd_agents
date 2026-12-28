---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: DOCS
status: done
sessao: 01a2bc4f-0319-7df2-a450-1e749543bb2b
data: 2026-12-28 08:10
gate: Em `1b738cd95dd5bd94069297ccf8c9e39ed32a797f`, `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0, 3.298 linhas de aprovação. Em `1b738cd95dd5bd94069297ccf8c9e39ed32a797f`, `nice -n 10 bash tests/check-todo.sh --check TODO.md` e `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → 40 achados, 0 âncoras fora do alvo. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → 3 recibos. `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md` e `bash bin/sdd adr check --mission 20261228-l7f-install-e-marca-aplicada-da-docs` → rc 0.
---

# Handoff — DOCS — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O README orienta a revisão de `TEST_CMD` e `READ_EXTRA` na primeira instalação. A ADR 0019 aponta para a decisão vigente e o KAIZEN_LOG registra as comparações das fixtures.
O checklist traz uma proposta para a seção 2 de `.claude/rules/anatomia-do-agente.md`, a ser aplicada por pessoa autorizada no PR.
O publisher leva a proposta completa ao PR e conserva os dois achados de documentação já registrados na fila.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream local configurado.
- **Último commit medido** `1b738cd95dd5bd94069297ccf8c9e39ed32a797f`, documentação da configuração inicial e registro kaizen.
- **Árvore de trabalho durante as verificações** limpa.
- **Suíte** Em `1b738cd95dd5bd94069297ccf8c9e39ed32a797f`, `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0, 3.298 linhas de aprovação.
- **E2E** `E2E_CMD` vazio. A QA registrou as jornadas de terminal em [30-handoff-qa.md](30-handoff-qa.md).

## O que foi feito

- `1b738cd9` — Atualizei o roteiro de instalação, liguei a ADR 0019 à ADR 0041 e registrei as medidas das fixtures no KAIZEN_LOG.
- `be8a05e9` — Conferi a orientação de aplicação no modelo, no publisher, no espelho e no pipeline, além dos dois textos da skill do worker.
- `77248348`, `3a58d5ec` e `53a05eb6` — Conferi os três recibos, os dois achados abertos na REVIEW e suas âncoras.

## Checklist de deriva documental (Drift checklist)

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| Instalação e revisão da configuração inicial | `README.md` | ✅ | Roteiro de primeira instalação e reinstalação em `1b738cd9`. |
| I1 e R2 · montagem de `TEST_CMD` em Node e diagnóstico do manifesto | `config/schema.md`, `config/starter.conf` | ✅ | Scripts utilizáveis, lockfiles e pendência em `f85c02d3`. Validação JSON estrita e diagnóstico no preflight em `750dc213`. |
| I1, F1 e R1 · leitura inicial de skills com Claude | `config/schema.md`, `config/starter.conf` | ✅ | Descoberta compartilhada e preservação da configuração em `f85c02d3`. Ausência de `HOME` em `72b8c0b5`. Escopo de links em `41f526e8`. A grafia com raiz explícita está registrada no TODO. |
| Política de autorização inicial de leitura | `docs/adr/0019-the-session-reads-what-the-boot-names.md`, `docs/adr/0041-seed-read-extra-on-install.md` | ✅ | ADR 0041 aceita em `25b9b9ca` e atualizada em `41f526e8`. Referência na ADR 0019 em `1b738cd9`. |
| Autorização inicial no contrato dos agentes | `.claude/rules/anatomia-do-agente.md` | ⛔ | Seção 2. Substituir as três linhas do parágrafo que começa com «Depois da regra dos templates vêm as do **projeto**» pelo trecho proposto, antes de «ganha também a regra do alvo resolvido». |
| I2 · registro da aplicação de propostas | `templates/pr-body.md`, `agents/sdd-publisher.md`, `.claude/agents/sdd-publisher.md`, `docs/pipeline.md` | ✅ | Status e evidência em células separadas e proposta preservada em `be8a05e9`. Fonte e espelho idênticos. O passo de commitar o checklist está registrado no TODO. |
| I2 · descrição da skill e histórico da L7e | `skills/sdd-worker/SKILL.md`, `skills/sdd-worker/CHANGELOG.md` | ✅ | Consulta avulsa e nota histórica conferidas com o roteiro em `be8a05e9`. |
| Antes e depois das jornadas | `KAIZEN_LOG.md` | ✅ | Bloco novo com o ID inteiro e medidas das fixtures em `1b738cd9`. |
| Recibos, achados da REVIEW e âncoras deslocadas | `TODO.md` | ✅ | Recibos em `77248348` e `3a58d5ec`. Dois achados de prosa em `53a05eb6`. As 40 âncoras passaram. |
| `tests/check-preflight.sh`, `tests/check-mutation.sh` e `tests/health-baseline.txt` | — | n/a | Fixtures, sabotagem do diagnóstico e contagem da fila são verificações internas. A configuração pública está no schema. |
| Plano, checkpoint, notas e handoffs da missão | — | n/a | Registros da execução, dos retestes e das decisões da missão. A orientação de uso está nos documentos acima. |

## Artefatos

| Arquivo | O que contém |
|---|---|
| [README.md](../../../README.md) | Roteiro de instalação e referências para revisar a configuração nova. |
| [config/schema.md](../../../config/schema.md) | Valores gerados para os comandos Node e as leituras externas. |
| [KAIZEN_LOG.md](../../../KAIZEN_LOG.md) | Comparações antes e depois, com links para as provas. |
| [anatomy-proposal.md](anatomy-proposal.md) | Origem do texto de substituição para o PR. |

## Boot da próxima fase

1. Leia o checklist acima, a seção de texto proposto e as escolhas do grill em [00-missao.md](00-missao.md).
2. Rode `bash bin/sdd why 20261228-l7f-install-e-marca-aplicada-da-docs DOCS` na raiz. A conclusão deve listar a proposta para `.claude/rules/anatomia-do-agente.md`.
3. Monte o corpo do PR a partir de [templates/pr-body.md](../../../templates/pr-body.md). Leve a localização e o trecho integral da anatomia ao checklist humano. Preserve a proposta após a aplicação.

## Pendências / Decisions for a Human

- Aplicar a proposta da seção 2 da anatomia no PR. Após commitar a regra, registrar somente `✅` em `Status` e o SHA da aplicação em `Evidence`. Commitar também o checklist atualizado.

## Riscos e não-feitos

- Os achados de prosa 3 e 4 da REVIEW continuam abertos para tratamento na fila. O segundo cobre a grafia absoluta observada quando a raiz explícita fica fora de `HOME`.
- A comparação de whitespace desde `a426be07` aponta três ocorrências anteriores a DOCS em `03-leitura-independente.md`. O diff da fase passou em `git diff --check`.

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `as regras da varredura (`mut_RUN_read_rules_bare_beside_guarded`, `mut_RUN_read_rules_list_unscanned`).`:
> Depois da regra dos templates vêm as do **projeto** (ADR 0019 §2, alterada pela ADR 0041).
> Ao criar `.sdd/config.sh`, o `sdd install` usa a busca do preflight para preencher `READ_EXTRA`
> com as entradas válidas e necessárias para as fases Claude habilitadas. O install mostra os
> diretórios autorizados e avisa sobre as pendências. A configuração fica sob controle do
> projeto e reinstalações a preservam, inclusive com `--force`. Quando ausente, a chave vale vazio.
> Os caminhos sob a home usam `$HOME` no arquivo rastreado e os demais ficam absolutos. Cada entrada
> vira uma regra só de leitura, e a que é symlink

## Achados fora de escopo

A seção aberta de [TODO.md](../../../TODO.md) contém as duas entradas da REVIEW verificadas nesta fase. Ambas têm título, local, símbolo, direção, fonte e autoria. Os três itens com recibo seguem na fila até a limpeza pós-merge.

- **A orientação de aplicação da DOCS omite o commit do checklist** · `templates/pr-body.md:57` (`45-docs.md`).
- **A documentação de READ_EXTRA generaliza a grafia com HOME** · `config/schema.md:197` (`authorizations and reports`).
- **O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo** · conserto `be8a05e9`, recibo `3a58d5ec`.
- **O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test`** · conserto `f85c02d3`, recibo `77248348`.
- **O `sdd install` deixa vazio o `READ_EXTRA` que o `sdd preflight` pede logo em seguida** · conserto `f85c02d3`, recibo `77248348`.
