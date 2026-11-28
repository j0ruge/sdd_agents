---
missao: 20261126-l5b-o-worker-e-os-verbos-dele
fase: REVIEW
rodada: 10
status: done
data: 2026-11-28 04:56
reviewed_head: f02f2be1f085c126740eea9a8339024cceeef6be
gate: PHASE_ENGINE=codex sdd preflight no head publicado f02f2be1 → rc 0, TEST_CMD ran green, árvore limpa e 27 ADRs válidas. A revisão completa reproduziu duas falhas de gate e um caso ATX. R13–R19 aguardam correção e verificação.
---

# Review — rodada r10 — O worker e os verbos dele

## TL;DR

O head integrado do PR #529 tem suíte verde. A revisão completa com Codex Sol `xhigh` reprovou o head ao confirmar dois bloqueios em autorização e evidência de suíte. A revisão também confirmou uma falha no reconhecimento de títulos em listas. O CodeRabbit trouxe verificações adicionais para os mesmos contratos.

## Escopo e prova

- Base `cfed016fa49723d56a2aa281808ce22f7f48c021`, head publicado `f02f2be1f085c126740eea9a8339024cceeef6be`, 82 commits e 45 arquivos. `sdd review-base` solicitou revisão completa porque `2629c1c6` integra a base depois da r9.
- Preflight Codex no head exato em `/tmp/sdd-l5b-publish.vRniKc/review-suite.log`, com saída `TEST_CMD ran green`. A revisão independente conferiu sintaxe, lint, classificação e retestes direcionados em cópias locais.
- `TODO.md` e catraca ficaram em 81, com 81 âncoras válidas. Os 77 títulos que permaneceram na base continuam presentes, os 23 itens limpos no #519 ficaram retirados e os quatro itens novos da L5b permanecem em aberto.
- Os 18 títulos correspondem às 18 issues abertas no GitHub. Os 18 hashes de `RESOLVED by` pertencem ao head e estão fora da base. A evidência funcional da #419 precisa incluir o conserto de `local/ci` antes de sua limpeza.
- O CodeRabbit publicou 17 threads inline e registrou um apontamento fora do diff sobre o `README.md`. O Copilot informou que sua cota estava esgotada. O recibo do Codex no GitHub segue para o head revisto e publicado.

### Secrets Detection

PASS. A pré-varredura com `regex` e `gitleaks` cobriu as adições nos 45 arquivos e voltou sem ocorrências ou erros.

## Achados da revisão independente

| Severidade | Evidência | Incremento |
|---|---|---|
| HIGH | `bin/sdd-worker:1595–1616` aceita `TEST_CMD` só com espaços. Em fixture local, o comando vazio foi recusado, um comando de suíte produziu a marca esperada e o valor só com espaços publicou sucesso sem essa marca. O gate `pr-ready` usa o status no mesmo SHA. | R14 |
| HIGH | O bloco de `run` em `commands/sdd-worker.md:289–319` reutiliza autorização e orçamento medidos antes de uma espera. O cenário de expiração com relógio simulado abriu o runner Claude após o preflight. O Codex faz nova consulta antes do modelo. | R13 |
| MEDIUM | `bin/sdd-worker-ahead:102–135` calcula o conteúdo relativo à lista para HTML e lê a linha inteira para títulos. A jornada confirma a contagem errada de títulos ATX no item. Já há um registro no TODO. | R18 |
| LOW | `KAIZEN_LOG.md:22` atribui a suíte da r9 ao commit `8b093116`, que é a implementação do R12. A r9 mediu `1446b628`, com os mesmos blobs de produto e teste. | R19 |

A implementação da reserva foi acompanhada por busca de referências no diff. A varredura de código morto do diff voltou sem símbolos introduzidos e órfãos. O contrato do planner usa a fila canônica como fonte da tarefa e a instrução escrita como condição de disparo. Essa distinção segue a decisão 7 do grill.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O leitor perde o recuo do item quando conta títulos ATX. |
| Type Safety | A | As formas da entrada e do JSON foram verificadas e nenhuma falha de tipo ficou comprovada. |
| Error Handling | B | A autorização vencida e a configuração sem comando ainda podem produzir sucesso operacional. |
| Security | B | A rota Claude pode iniciar sem concessão vigente depois do preflight. |
| Performance | A | A reserva reaproveita o relay e o diferencial conserva o limite da varredura medido na r9. |
| Test Coverage | B | As sondas existentes escapavam das duas falhas de gate e da contagem ATX. |
| Documentation | B | O runbook omite a nova aferição após a espera e o Kaizen atribui a suíte ao SHA de implementação. |
| **Overall** | **B** | Duas falhas de gate foram confirmadas no head efetivamente publicado. |

## Incrementos de correção

- **R13.** Após o preflight, reler orçamento, seleção e `allows` antes de iniciar o PID, incluindo vigência, teto vigente e consentimento assistido. Após os gates que podem demorar, revalidar o teto do Claude antes da abertura em `run` e `retry`. Falha de leitura do config encerra a tentativa. Preserve a guarda de config do Codex. Cubra os caminhos públicos de `run` e `retry`, a passagem autorizada e as recusas, com processos simulados. [Preflight e abertura](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726050984) · [Leitura de configuração](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726050989)
- **R14.** Recusar `TEST_CMD` vazio, composto de espaços ou que o preflight já classifica como sem testes. Reaproveitar a regra que existe. Vincular o resultado a conteúdo estável no SHA, sem perder as entradas legítimas da suíte. Exigir testes rodados antes de `success` e checar o produtor e o gate consumidor. Preserve falha, curso incompleto e mudança de head. [Valor em branco](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726050994) · [Comando sem suíte](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726050997) · [Árvore testada](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051002)
- **R15.** Reconsultar o estado da thread no ponto de resolver, inclusive quando a resposta do worker veio de tentativa anterior, mantendo evidência e head. O leitor do grill exige a seção real, ignora exemplos cercados e recusa duas seções reais. [Thread](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051004) · [Grill](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051006)
- **R16.** Fotografar a base antes das provas de ancestralidade, incluir arquivos locais não rastreados na verificação de escopo e amarrar a concessão de merge à identidade da missão no SHA selecionado. Preservar o identificador literal da campanha. Use o leitor de identidade do kit em ambos os lados e preserve o consentimento assistido vinculado ao comando exato. [Base](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051010) · [Árvore](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051019) · [Vínculo](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051021) · [Campanha](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051025)
- **R17.** Registrar ou recuperar a intenção de merge antes de avançar o lote. Exigir confirmação do merge pelo GitHub na retomada, conservar a obrigação de pós-merge antes de chamar `next` e evitar duplicar PR de acompanhamento. [Retomada](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051009)
- **R18.** Contar títulos ATX no contêiner onde aparecem, validar unicidade e manter os controles de R5–R12. A jornada usa serviços simulados e o wrapper CLI sem argumento deve usar a raiz do kit. Conferir a chamada explícita existente. Vincular a resolução ao registro ATX já aberto. [ATX](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051008) · [Wrapper](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051028)
- **R19.** Fazer o sensor conferir a passagem dos campos na chamada real do pager, preservando os controles negativos. Ajustar os escapes da tabela de contexto, o alcance do teto que mede custo conhecido, a descrição do `local/ci` no README e o SHA medido no Kaizen. [Tabela](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051027) · [Teto](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051031) · [Pager](https://github.com/j0ruge/sdd_agents/pull/529#discussion_r4726051033)

Cada ajuste requer um controle positivo e a falha pela causa correspondente em fixture local. Não usar GitHub real nem abrir sessões pagas nas sondas. Agrupe as testemunhas independentes sob o marcador de cada incremento e rode os Checks já concluídos quando sua superfície for tocada. Use o mínimo de código que conserve as evidências dos atos aprovados.

## Pendências para o mantenedor

- Aplicação do texto proposto em `skills/sdd-worker/CHANGELOG.md`, conforme a DOCS. O PR lista a proposta.

### Recommended Actions

- **Must Fix (CRITICAL).** Nenhum achado crítico confirmado.
- **Should Fix (HIGH).** R13 e R14 antes de publicar evidência verde ou avançar ao merge. Verificar e resolver os demais itens em R15–R19.
- **Consider Fixing (MEDIUM/LOW).** Corrigir a rastreabilidade no Kaizen e validar a apresentação das instruções no mesmo fluxo.

_Cost footprint — Codex Sol `xhigh` na revisão independente, com passes gpt-6.1-terra. A revisão consultou a skill v2.27.38 e a referência instalada v2.30.2. Houve passes auxiliares parciais. Custo faturado indisponível._
