---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: DOCS
status: done
sessao: 01a2aecb-ed8d-79e3-a57a-d83603276e6f
data: 2026-12-25 17:12
gate: 'bash tests/run-all.sh em bb5cad2a2bab6cfc0a0488eb4959c77824dfb88b deu rc 0. bash tests/check-todo.sh --check TODO.md em 26325865 deu rc 0. Log local da suíte em /tmp/sdd-l9a-docs.rwLDDFtY/suite.log.'
---

# Handoff — DOCS — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Manuais e handoff da EXEC sincronizados com os resultados de QA e REVIEW.
A concorrência agora traz o retorno esperado por tipo de chamada. O checklist encaminha a regra protegida ao PR.
A suíte local registrou `suite green` em 23 passos com 1080 âncoras válidas. A medida de campo fica com o worker após a mescla.

## Estado do repo

- **Branch** `feat/l9a-menos-voltas-e-menos-espera`, sem upstream configurado.
- **Último commit verificado na suíte** `bb5cad2a2bab6cfc0a0488eb4959c77824dfb88b`.
- **Árvore de trabalho na abertura da suíte** limpa.
- **Suíte** `bash tests/run-all.sh` deu rc 0. Resultado em `/tmp/sdd-l9a-docs.rwLDDFtY/suite.log`.
- **E2E** `E2E_CMD` vazio. A missão foi percorrida por terminal na [QA](30-handoff-qa.md).

## O que foi feito

- `bb5cad2a` esclareceu quando o worker envia a suíte a stderr e como a exclusão do log
  preserva a árvore, corrigiu a expectativa de concorrência da EXEC e documentou a prova geradora.
- `26325865` completou as medidas no kaizen e registrou a resolução da divergência no backlog.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [KAIZEN_LOG.md](../../../KAIZEN_LOG.md) | Base do L8a, resultados verificados e alvos de campo. |
| [Guia do worker](../../worker.md#review-suite-evidence) | Validade do aviso, saída em stderr e admissão do checkout. |
| [Handoff da EXEC](20-handoff-exec.md#boot-da-próxima-fase) | Retornos por cenário de concorrência. |
| [Checkpoint](checkpoint.md) | Dez incrementos concluídos e respectivos Checks. |

## Checklist de drift

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| `bin/sdd` e `bin/sdd-worker`, aviso da suíte verde e execução sem log | `docs/worker.md`, `docs/pipeline.md`, `README.md` | ✅ | Aviso, elegibilidade do log e admissão do checkout em `85e840c1`, `822105a1` e `bb5cad2a`. R11 consolidou o comportamento em `f2c5de1f`. |
| Ato `review`, recibos e execução de `review-ci` | `commands/sdd-worker.md`, `docs/worker.md`, `README.md` | ✅ | Sequência de push, bots, disposições e suíte em `85e840c1`. |
| Contrato da sessão REVIEW e retirada do I3 | `agents/sdd-reviewer.md`, `.claude/agents/sdd-reviewer.md`, `templates/review.md`, `docs/pipeline.md` | ✅ | Aviso em `85e840c1`. Execução das células e replay seletivo existente em `0839c968`. |
| `bin/sdd-codex` e limite do turno em `bin/sdd` | `config/schema.md`, `config/starter.conf`, `docs/worker.md` | ✅ | Chave, faixa, precedência e instruções de operação em `d97fe224`. |
| `bin/sdd-plan-readback.py`, separadores e recibos legados | `docs/plan-only.md` | ✅ | Limites do recibo em `1f539c8d`. Fixture legada em `17fc305b`. |
| Aviso de consertos repetidos e `.gitattributes` | `docs/pipeline.md` | ✅ | Aviso no boot, exclusões e nomes aproximados dos hunks em `c67c3b67`. |
| Teste gerador de checklist e dependência opcional | `README.md`, `docs/pipeline.md` | ✅ | Crédito ao parser em `c67c3b67`. Cobertura, critério de falha e skip em `bb5cad2a`. |
| Revalidação da QA depois de um `R<n>` | `docs/pipeline.md` | ✅ | Lista de registros excluídos e demais caminhos na comparação em `4eff86fd`. |
| Contrato de suíte da REVIEW e alcance da revalidação de QA | ADRs `0029` e `0038` | ✅ | Emenda da suíte e da QA, com retirada do I3 registrada em `85e840c1` e `0839c968`. |
| Sondas, fixture legada, catálogo e censo de idioma em `tests/` | — | n/a | Evidência interna dos comportamentos acima. A extensão opcional da suíte e o formato do recibo já estão no manual. |
| Handoffs, checkpoint e evidência de F6/R11 | `20-handoff-exec.md`, `30-handoff-qa.md` | ✅ | Reteste de chamadas independentes e aninhadas em `5f5697ba` e `bb5cad2a`. O checkpoint e as rodadas preservam a trilha de validação. |
| Backlog de documentação, âncoras e catraca | `TODO.md`, `tests/health-baseline.txt` | ✅ | Itens da missão conferidos. Referências em `bb5cad2a`. Resolução da concorrência em `26325865`. |
| Medidas de melhoria e verificação em campo | `KAIZEN_LOG.md` | ✅ | Entrada própria com a base do L8a, as provas e os alvos da primeira missão após a mescla em `26325865`. |
| Convenções do aviso, teto do Codex, aviso de consertos e revalidação da QA | `.claude/rules/anatomia-do-agente.md` | ⛔ | § 3, § 4 e o trecho do Codex no § 6. Texto abaixo para o responsável pelo PR. |
| Glossário de domínio | `CONTEXT.md` | n/a | As mudanças ajustam execução e validade de provas já descritas pelas ADRs. Os termos de domínio conservam as definições. |

## Boot da próxima fase

Leia este checklist, as [pendências do plano](00-missao.md#pendências-para-o-humano)
e a [REVIEW r8](40-review-r8.md). Confira o gate com
`bin/sdd why 20261224-l9a-menos-voltas-e-menos-espera DOCS`. Na publicação, leve ao PR o
texto proposto para a regra protegida. A [QA](30-handoff-qa.md#r11--destino-do-log-e-concorrência)
tem a evidência pública de F6 e R11.

## Pendências / Decisions for a Human

- Aplicar o texto proposto da regra protegida por meio do responsável pelo PR.
- Conferir as decisões para aceite na [missão](00-missao.md#pendências-para-o-humano).

## Riscos e não-feitos

- O efeito sobre o tempo de uma volta, as novas rodadas de QA e as corridas de `review-ci`
  será medido pelo worker na primeira missão sobre o kit mergeado.
- As propostas do plano sobre vigia de silêncio e entrada do TODO seguem para triagem do relay.

## Achados fora de escopo

- O fracionamento de `docs/pipeline.md` tem uma decisão em [TODO.md](../../../TODO.md#decidido--não-reabrir).
  As seções do ledger e do juiz somam 591 de 2 212 linhas (26,7%). O limiar registrado para reabrir
  é 40% ou a leitura do manual pelo boot. O prompt de boot segue apontando para o contrato de
  cada fase e seus artefatos.

## Texto proposto

- No § 3, substitua o parágrafo que começa com “O boot da REVIEW pode carregar” pelo primeiro trecho.
- No § 3, aplique o segundo trecho depois do novo parágrafo do aviso.
- No § 4, substitua a frase que começa com “Um `R<n>` concluído reabre a QA” e termina em “evidência anterior fica defasada.” pelo terceiro trecho.
- No § 6, acrescente o quarto trecho depois do parágrafo que descreve o preflight do Codex.

## Aplicação da regra protegida
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `gate; cada gate segue rodando a suíte. Limite: arquivo ignorado pelo git não é olhado.`:
>
> A REVIEW lê o mesmo aviso de suíte verde que a EXEC e a QA. O aviso vem do boot do runner ou
> da saída de `sdd-worker review-suite`, que o imprime quando o Git ignora o diretório de logs.
> O revisor cita o commit e o log do aviso quando o `HEAD` continua nesse commit e
> `git status --porcelain --untracked-files=all --ignore-submodules=none` retorna vazio.
> Sem aviso válido, executa o `TEST_CMD` integral. Cada gate continua executando a suíte.
> O Git não inclui arquivos ignorados nessa verificação.

In `.claude/rules/anatomia-do-agente.md`, after `O Git não inclui arquivos ignorados nessa verificação.`:
>
> A QA e a REVIEW recebem no boot até cinco lugares tocados por dois ou mais consertos concluídos.
> O aviso lista os IDs por arquivo e pelo nome aproximado do cabeçalho de hunk do Git. A pasta da
> missão, os arquivos Markdown e os caminhos reconhecidos como testes ficam fora. Antes de abrir
> outro conserto no mesmo lugar, o relatório identifica o que os anteriores têm em comum e qual
> estado ainda falta cobrir. O aviso é consultivo e independe do resultado dos gates.

In `.claude/rules/anatomia-do-agente.md`, after `Desde `20261215-l6d-qa-pos-review`, o handoff registra em `qa_tested_head` a árvore avaliada.`:
>
> Depois de um `R<n>` concluído, a comparação com a árvore avaliada exclui a pasta de handoff
> da missão, o `TODO_FILE` configurado, a catraca `tests/health-baseline.txt`, os arquivos de raiz
> `README.md`, `CONTEXT.md` e `KAIZEN_LOG.md` e os arquivos `.md` diretamente em `docs/`.
> Qualquer outro caminho, inclusive em subpastas de `docs/` ou recém-criado, reabre a QA quando
> a evidência anterior fica defasada.

In `.claude/rules/anatomia-do-agente.md`, after ``CODEX_TEST_LOOPBACK=on` usa o perfil de `127.0.0.1` para `TEST_CMD` nos gates e no preflight.`:
>
> Os turnos lançados pelo runner têm teto de 3 600 segundos por padrão. O projeto pode configurá-lo de 1 a 14 400 segundos
> pela chave `CODEX_MAX_TURN_SECONDS` em `.sdd/config.sh`. O runner desconsidera a variável
> homônima herdada do ambiente e passa o valor ao adaptador por `--max-turn-seconds`.
> `SDD_CODEX_MAX_TURN_SECONDS` permite ao operador reduzir o teto em vigor. PLAN, preflight
> e a sonda do sandbox conservam o comportamento anterior.

## Achados de TODO.md conferidos

- Exemplo de F que passa no lint e falha no Check, com a fonte da r5 acrescentada.
- Registro do commit anterior ao desbloqueio da EXEC, resolvido em `88862c15`.
- Retorno de chamadas sobrepostas do `review-suite`, com âncora corrigida e resolução em `bb5cad2a`.
- Repetição dos sensores pelos Checks, com fonte da r4 acrescentada. O desenho mais simples segue aberto.
- Resoluções já registradas para a prova antiga do `review-suite`, a ordem de `review-ci`,
  o teto do Codex, o recibo do plano e a reabertura da QA por registros.
- Desmembramento do manual do pipeline, conferido contra o critério da seção de decididos.

`bash tests/check-todo.sh --check TODO.md` em `26325865` confirmou a forma e as âncoras dos 51 achados.
