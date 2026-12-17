---
missao: 20261127-sdd-worker-headless
fase: REVIEW
status: done
data: 2026-12-04 13:53
reviewed_head: 775afa7b1d451f0d7e2c2b6200f221a4d3146b96
gate: "Pré-voo Codex com tests/run-all.sh rc 0 em 21 etapas. Replay dos oito Checks rc 0 no mesmo head."
---

---
missao: 20261127-sdd-worker-headless
fase: REVIEW
status: done
reviewed_head: 775afa7b1d451f0d7e2c2b6200f221a4d3146b96
gate: "Pré-voo Codex com TEST_CMD completo e replay de oito Checks, ambos rc 0 no head publicado. Revisão independente encontrou dois achados LOW em diagnóstico e documentação."
---

# Revisão independente r6 do worker SDD headless

## Escopo e evidência

O [PR #549](https://github.com/j0ruge/sdd_agents/pull/549) estava aberto em `main` com a branch `feat/sdd-worker-headless` no SHA `775afa7b1d451f0d7e2c2b6200f221a4d3146b96`. O checkout estava limpo. O `sdd review-base` selecionou `40-review-r5.md` e seu head, `8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a`, como a base ancestral do delta. São quatro commits, dez arquivos, 272 linhas acrescentadas e 46 removidas. O delta tem dois arquivos Python, um deles sensor executável, e oito documentos. A verificação de prosa cobriu 105 unidades nesses documentos, com os achados abertos da r5 conferidos individualmente. [Recibo da seleção](41-evidencias-r6-r7.md#recibos-da-r6) · [Estado do PR na seleção](41-evidencias-r6-r7.md#r6)

O pré-voo Codex no SHA publicado retornou rc 0 com `tests/run-all.sh`. O replay no mesmo SHA retornou rc 0 para I1, I2 e R1 a R6. A suíte inclui os quatro mundos da fixture, os dois diagnósticos de R6 e 195 verificações de coordenação. O pré-voo registrou 70 itens do TODO com âncoras válidas, 28 ADRs verificadas e dois avisos sobre as skills do planner e a defasagem da instalação local do kit. A revisão reutilizou essas execuções e fez checagens pontuais em memória. [Pré-voo, suíte e replay](41-evidencias-r6-r7.md#recibos-da-r6)

O commit de reparo `61cab4e02300c20859ae37c5af12514283ac3246` é ancestral do head revisado e os dois arquivos Python são idênticos nos dois SHAs. O commit `775afa7b` acrescenta ao candidato `68766779` somente a atualização de `50-pr.md`. A leitura atual do GitHub confirmou o head, a base e a proposta de changelog reservada ao mantenedor no checklist do PR. [SHA do reparo](r5-repair-code.head) · [Pré-voo do candidato](r5-repair-preflight.log) · [Projeção](r5-repair-projection.log) · [Corpo do PR](https://github.com/j0ruge/sdd_agents/pull/549)

## Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 10 de 10 | 272 | 0 | 0 |

A entrada foi o diff de zero linhas de contexto do delta selecionado. Os dois arquivos Python passaram também por leitura dos trechos alterados e dos respectivos chamadores.

## Achados

| # | Severidade | Categoria | Tipo | Local | Achado e ação |
|---:|---|---|---|---|---|
| 1 | LOW | Tratamento de erros | — | [Emissão do diagnóstico](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/bin/sdd-coordination.py#L559) · [Leitura pelo lançador](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/bin/sdd-coordination.py#L603) | O supervisor envia o diagnóstico em UTF-8 e o lançador lê o pipe com o codec do locale. Com EUC-JP, o travessão do próprio diagnóstico provoca `UnicodeDecodeError` antes da recusa que informa a causa e o caminho do log. Com ISO-8859-1, o texto fica corrompido. Fixar UTF-8 nos dois extremos do protocolo, incluindo a mensagem de posse. |
| 2 | LOW | Documentação | behavior | [Descrição da aprovação](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/00-missao.md#L47) · [Extrato prévio](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/aceite-do-plano.md#L7) | A nota passou a situar a pendência no rascunho, mas atribui ao extrato vinculado uma revalidação e uma aprovação que ele ainda exige. Referenciar o extrato pelo que ele comprova e apontar separadamente para os registros de revalidação e aprovação. |

O controle de codificação avaliou em memória a expressão do diagnóstico da linha 559, aplicou o mesmo `str.encode(errors='replace')` e leu os bytes com `TextIOWrapper` nos três codecs. UTF-8 retornou o texto exato. EUC-JP rejeitou o byte `0xe2` na posição 30 e ISO-8859-1 retornou texto diferente. O host disponibiliza apenas locales UTF-8 e C/POSIX. O teste pontual modelou a decodificação do pipe, enquanto o pré-voo mediu o caminho real sob o locale do host.

A aprovação consta no frontmatter e no commit gerado por `sdd approve`. O extrato foi criado no commit de revalidação do plano, anterior ao commit de aprovação. A referência ao extrato no checklist do PR também pode distinguir a prova da base da aprovação formal. [Revalidação](https://github.com/j0ruge/sdd_agents/commit/46d053d3bcc9485fca2f786ba776d674dd943789) · [Aprovação](https://github.com/j0ruge/sdd_agents/commit/facaf28cb88294464095384e8577ff70b734f0bf) · [PR #549](https://github.com/j0ruge/sdd_agents/pull/549)

## Revalidação dos 12 achados da r5

| R5 | Veredito | Evidência no delta |
|---:|---|---|
| 1 | Corrigido no caminho medido, com regressão de codificação no achado 1 desta rodada. | Em falha ao publicar metadados, `supervise` registra a exceção, envia a causa pelo pipe e preserva `wait_family` e a limpeza. O controle da fixture saiu rc 1 na versão sem a escrita do log e rc 0 após o reparo. O controle com o log indisponível preservou a causa no lançador e recolheu o filho. [Supervisor](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/bin/sdd-coordination.py#L539) · [Vermelho](review-admission-diagnostic-red.log) · [Verde](review-admission-diagnostic-green.log) · [Log indisponível](review-admission-log-unwritable.log) |
| 2 | Corrigido. | O recibo ainda é criado exclusivamente. O marcador `effect-ready` só é publicado após o fechamento, e o pai aguarda o marcador e confere o conteúdo antes do sinal. O atraso na escrita deu rc 1 antes e rc 0 depois. [Escrita](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L152) · [Espera](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L353) · [Antes](review-effect-delay-before.log) · [Depois](review-effect-delay-after.log) |
| 3 | Corrigido. | A campanha recebe os handoffs de parada e sucesso. A prova lê L1 e L2 no percurso positivo e exige ausência de L2 nos três mundos de parada. Restaurar o escritor antigo para o diretório de fixture deu rc 1 pela ausência do handoff no local exigido. [Escrita de parada](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L946) · [Leitura de parada](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L1320) · [Controle negativo](review-handoff-path-control.log) |
| 4 | Corrigido. | O emissor do primeiro recibo antigo inclui o estado simulado e as refs no evento. O veredito compara as duas capturas e rejeita qualquer evento posterior de mutação. O controle de fronteira deu rc 1 com uma linha de mutação posterior, e `expired` e `no-receipt` passaram na suíte intacta. [Emissor](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L837) · [Comparação](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L1326) · [Controle negativo](r6-boundary-control.log) |
| 5 | Corrigido. | O fixture conta linhas sem custo medido no ledger para as sessões e consumos de plano da campanha e exige o total explícito no relatório. A alteração que manipula a contagem de orçamento passava antes com rc 0 e agora fica vermelha com rc 1 no oráculo do ledger. [Oráculo](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L1288) · [Antes](review-count-before.log) · [Depois](review-count-after.log) |
| 6 | Corrigido. | A guarda precede o despacho de todos os modos do script, inclusive os filhos. Os atos de preparar o primeiro plano, materializá-lo e recuperar o plano seguinte são executados antes das asserções. `lifecycle`, `full`, `fixture-runner` e `full-gh` em modo otimizado saíram rc 1 com o diagnóstico explícito. [Guarda](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L1379) · [Materialização](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/tests/check-worker-headless.py#L1002) · [Controle](review-optimized-guards.log) |
| 7 | Corrigido. | A r2 registra ambos os SHAs, a exclusão de `checkpoint-notas.md` e o JSON de `item_12`. O JSON original confirmou rc 0, nove arquivos, 434 linhas e zero achados e erros. [Registro rastreado](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/40-review-r2.md#L38) · [Evento](r2-original-secrets.json) |
| 8 | Corrigido. | A r3 identifica `item_59`, commit, padrão, inclusões, exclusão e rc 1 com stdout vazio. Os dois comandos por árvore correspondem aos recibos e ambos registram zero linhas de saída. [Registro rastreado](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/40-review-r3.md#L67) · [Evento](r3-original-search.json) · [Histórico](r3-search-historical.rc) · [Integrado](r3-search-integrated.rc) |
| 9 | Corrigido. | `stop` usa a mesma recusa explícita quando a abertura devolve `FileNotFoundError`, preserva rc 1 e mantém ausentes o diretório ou o lock. A abertura direta também elimina a janela entre testar existência e abrir com criação. [Despacho](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/bin/sdd-coordination.py#L661) · [Vermelho](review-stop-empty-red.log) · [Verde](review-stop-empty-green.log) |
| 10 | A pendência foi situada no rascunho. Novo erro de atribuição permanece no achado 2 desta rodada. | A nota de `00-missao.md` usa o passado e o frontmatter continua registrando a aprovação humana. O link atual descreve um extrato anterior à aprovação. [Nota](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/00-missao.md#L47) · [Extrato](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/aceite-do-plano.md#L7) |
| 11 | Corrigido. | O TODO preserva a âncora e marca `RESOLVED by 46d053d3bcc9`. O comando do plano tem aspas executáveis e o controle estrutural guardado retornou rc 0. [Entrada](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/TODO.md#L239) · [Plano](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/01-plano.md#L70) · [Controle](r1-plan-quote.rc) |
| 12 | Corrigido. | O procedimento torna a recusa rc 75 condicionada à admissão inicial e mantém a consulta `show`. O Bash confere delegação e orçamento em `headless_grant` antes de despachar `detach`. [Procedimento](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/commands/sdd-worker.md#L916) · [Entrada Bash](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/bin/sdd-worker#L2418) |

A revisão do CodeRabbit `6191630583` enumera os mesmos cinco achados das threads, sem uma sexta observação independente. No inventário selecionado as threads `w6R7`, `w6SF`, `w6SL` e `w6SO`, correspondentes aos itens 2–5, estavam resolvidas. A thread `w6SU`, correspondente ao item 6, estava aberta no GitHub, com correção técnica confirmada pela guarda e pelos quatro controles. A revisão do Copilot `6191454448` registra indisponibilidade por cota. [Inventário](r6-selected-findings.jsonl) · [Revisão CodeRabbit](https://github.com/j0ruge/sdd_agents/pull/549#pullrequestreview-6191630583)

## Princípios de qualidade, segurança, desempenho e tipos

| Área | Resultado |
|---|---|
| Qualidade | A recusa sem dono é compartilhada pelos dois caminhos. A abertura direta evita a sequência de existência seguida de criação. O sensor usa o ledger, a fronteira de eventos e o diretório de campanha como evidências observáveis. |
| Tipos e integridade | Os dois arquivos Python passaram pelo parse AST. A mudança mantém o contrato de códigos de retorno e o selecionador de posse. O achado de codificação está no transporte textual da falha de admissão. |
| Tratamento de erros | Log e mensagem de lançamento são tentativas independentes de reporte. A limpeza e a espera da família continuam após falhas na escrita, com a ressalva do codec no consumidor da mensagem. |
| Segurança | Consulta e parada abrem o lock com `O_NOFOLLOW`, sem criá-lo. A validação de escopo, boot, processo, flock e pidfd permanece nos caminhos que autorizam o sinal. |
| Desempenho | A disputa do lock continua não bloqueante. O novo registro da fronteira acrescenta uma leitura de refs na fixture, e o cenário de sucesso comprova PLAN2 antes do fim de EXEC1. |

## Cobertura e sincronização da documentação

| Superfície | Evidência |
|---|---|
| Coordenação e diagnóstico | `tests/check-coordination.sh` passou com 195 verificações. `lifecycle` e R6 cobrem a falta de estado, a falha de publicação e a limpeza de temporários. |
| Fluxo da campanha | O `full` cobre os mundos positivo, delegação expirada, falta de recibo corrente e merge ambíguo. Atraso, caminho de handoff, contagem incorreta de orçamento e mutação posterior foram discriminados pelos controles da revisão. |
| Manual, checkpoint e PR | A precedência de admissão coincide com o Bash. A oitava célula aponta para o commit de reparo e exige os dois diagnósticos. A prova de publicação registra o SHA testado antes do commit exclusivo do handoff. |
| Documentos históricos | Os três resultados da r5 inicialmente questionados foram confirmados nas respostas nativas do rollout da própria revisão. A varredura retornou 27 arquivos, 3062 linhas e zero achados e erros, repetidos nesta rodada. Os controles históricos confirmaram `supervise` com rc 143 e os dois `stop` com rc 1, todos com stdout e stderr vazios, e lock ausente nos dois `stop`. |
| Aprovação e changelog | A atribuição do link de aprovação é o achado de documentação. O corpo atual do PR preserva a proposta de changelog e o checklist do mantenedor. |

Os oito documentos inspecionados foram `TODO.md`, `commands/sdd-worker.md` e os arquivos `00-missao.md`, `40-review-r2.md`, `40-review-r3.md`, `40-review-r5.md`, `50-pr.md` e `checkpoint.md` do handoff. Evidência original da r5 no rollout `01a241b8-2439-7b10-8dd9-dfe007a53378`, chamadas `call_cd5d038ed12c4804b415bccac4ade4b6` e `call_2fc36559060e4ab2b8639409e71b190c`. [Relatório histórico](https://github.com/j0ruge/sdd_agents/blob/775afa7b1d451f0d7e2c2b6200f221a4d3146b96/docs/handoffs/20261127-sdd-worker-headless/40-review-r5.md)

## Código morto e limpeza

A busca pelas referências dos símbolos introduzidos ou afetados no delta localizou dois chamadores de `no_campaign_owner` e os produtores e leitores dos novos marcadores da fixture. Vulture com confiança 100, Ruff com `F,E9` e `git diff --check` passaram. A busca foi limitada às introduções e aos possíveis órfãos do delta.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A recusa sem dono é compartilhada e os novos oráculos da fixture leem efeitos observáveis. |
| Type Safety | A | Os dois arquivos Python passaram no parse AST e preservam os tipos e códigos de retorno consumidos pelos chamadores. |
| Error Handling | B | A causa da falha de admissão chega ao lançador no locale medido, mas a codificação do pipe ainda pode ocultá-la em locales Linux com outros codecs. |
| Security | A | A parada mantém as verificações de identidade, posse e pidfd, e a varredura do delta retornou zero credenciais. |
| Performance | A | O lock continua não bloqueante e a suíte confirma que PLAN2 inicia antes do fim de EXEC1. |
| Test Coverage | A | A suíte e os oito Checks passaram no SHA publicado e os controles negativos distinguiram cada comportamento reparado na fixture. |
| Documentation | B | A nota histórica aponta para um extrato prévio como se ele registrasse a aprovação efetiva. |
| **Overall** | **B** | O pré-voo e o replay passaram no head publicado, com dois achados de baixa severidade em diagnóstico e documentação. |

## Ações recomendadas

**Correções obrigatórias (CRITICAL)**

_Nenhuma._

**Correções prioritárias (HIGH)**

_Nenhuma._

**Considerar correções (MEDIUM/LOW)**

- Fixar o codec UTF-8 do pipe entre supervisor e lançador, com a mesma codificação para posse e diagnóstico.
- Apontar para a revalidação e a aprovação efetivas na nota da missão e distinguir o extrato prévio desses registros.

**Forma adiada**

_Nenhuma._

**Achados fora do escopo da verificação**

_Nenhum._

_Escopo da execução. Skill codereview 2.30.1 no Codex e instalação 2.30.3 conferida, com diferença restrita à versão no SKILL.md. Dois arquivos Python revisados inline, um verificador de prosa gpt-6.1-terra com 105 unidades e 18 chamadas, varredura de código morto inline._

## Disposições das revisões no GitHub

review-disposition review 6191454448 10fc2fe55a2d6c6abc217633793a5876537efc51 8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a Aviso de falta de cota. O Copilot confirmou que não revisou e não apresentou um achado técnico.

review-disposition review 6191630583 32fb0fbe774e281309252600c284384c76cf064d 61cab4e02300c20859ae37c5af12514283ac3246 Os cinco achados foram reproduzidos e tratados no sensor headless. O recibo é fechado antes do marcador, os handoffs ficam no diretório canônico, a fronteira do recibo obsoleto é inspecionada, a contagem vem do ledger e a execução otimizada é recusada. Os cenários lifecycle e full e os controles negativos estão registrados na rodada.

review-disposition thread PRRT_kwDOT4v71c6_w6R7 c3501e3de308225a3fdb7ae2bc1939c275ca4725 61cab4e02300c20859ae37c5af12514283ac3246 O marcador só fica visível após fechar o recibo. A espera controlada de 0,5 s falhou antes do reparo e passou depois no cenário lifecycle.

review-disposition thread PRRT_kwDOT4v71c6_w6SF d81d77ae4a31b3194f53acb63dfbb5f0d0ae45a2 61cab4e02300c20859ae37c5af12514283ac3246 O cenário full grava e lê os handoffs no diretório da campanha. O controle que fez o escritor voltar ao diretório temporário falhou no caminho esperado.

review-disposition thread PRRT_kwDOT4v71c6_w6SL 64b7da41d18b1117739421efd63a8df34c26019d 61cab4e02300c20859ae37c5af12514283ac3246 O cenário full captura estado e refs no primeiro recibo obsoleto e verifica a trilha de mutações posterior. O controle com mutação inserida nessa fronteira falhou no head reparado.

review-disposition thread PRRT_kwDOT4v71c6_w6SO ce9dca3b42c6851b027b89090015b03e6cbeb730 61cab4e02300c20859ae37c5af12514283ac3246 O cenário positivo de full deriva a quantidade de sessões desconhecidas do ledger da fixture. Reduzir a contagem impressa em um passou no teste antigo e falhou na asserção independente.

review-disposition thread PRRT_kwDOT4v71c6_w6SU 017a07b73d62f284e8c016874868de456b806453 61cab4e02300c20859ae37c5af12514283ac3246 A entrada Python recusa asserções desativadas em lifecycle, full e nos modos filhos. PYTHONOPTIMIZE=1 confirmou a recusa, e a materialização e retomada do plano ficam fora de assert.
