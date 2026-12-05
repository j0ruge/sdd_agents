---
missao: 20261127-sdd-worker-headless
fase: REVIEW
status: done
data: 2026-12-05 13:06
reviewed_head: 5937b2b2c6f6b791862b60cadb6cf01897baa028
gate: "Pré-voo Codex com TEST_CMD rc 0 e replay dos oito Checks rc 0 no SHA revisado. O controle de locale confirmou os bytes do caminho no recibo."
---

# Revisão de código R9 do worker SDD headless

**Campanha** `20261117-zerar-as-issues`, L5d · **Branch** `feat/sdd-worker-headless` → `main` · **PR** #549

**Head revisado** `5937b2b2c6f6b791862b60cadb6cf01897baa028`

**Base do delta** `69d85a4271f7d28990b441fc849d10a82ce19f9b`, head revisado pela R8 e ancestral do head publicado

**Alterações** 5 commits, 5 arquivos (1 CODE, 1 TESTS de contrato, 3 DOCS), 210 adições e 5 remoções

**Rodada** verificação de três documentos em 119 unidades de prosa, com revisão dos arquivos Python e dos achados abertos da R8

O recibo `r9-all.scope` seleciona esse par. O recibo `r9-all-content-published.json` e a leitura independente do PR confirmam o head, a base do PR `9e2f1bf2fef1e636e64744ef3b36edc1e3e28c0c` e o estado aberto, fora de rascunho e `MERGEABLE`. A diferença entre `4f0038ec` e `5937b2b2` está no índice de evidências históricas. As verificações de código que dependem dos dois arquivos Python continuam aplicáveis porque seus blobs são idênticos. Os resultados de pré-voo, replay e locale abaixo correspondem à execução em `5937b2b2`. [PR #549](https://github.com/j0ruge/sdd_agents/pull/549) · [Delta da R9](https://github.com/j0ruge/sdd_agents/compare/69d85a4271f7d28990b441fc849d10a82ce19f9b...5937b2b2c6f6b791862b60cadb6cf01897baa028) · [Atualização do índice](https://github.com/j0ruge/sdd_agents/compare/4f0038ec7dca9f867f01762e3767343f8db376b0...5937b2b2c6f6b791862b60cadb6cf01897baa028)

## Detecção de credenciais

| # | Arquivo | Linha | Tipo | Trecho mascarado | Severidade | Ação |
|---|---|---:|---|---|---|---|

**Status `PASS`**. O recibo `r9-all-secrets.json` e a reexecução independente registram Regex e Gitleaks, cinco arquivos, 210 linhas adicionadas, zero achados e zero erros. Para reproduzir, envie `git diff --unified=0 <base-da-R9>...<head-da-R9>` à entrada padrão de `bash <diretório-da-skill-codereview>/scripts/scan_secrets.sh`.

## Achados

| # | Severidade | Categoria | Tipo | Local | Achado | Ação sugerida |
|---|---|---|---|---|---|---|
| 1 | LOW | Documentação | form | [R6, seleção](40-review-r6.md#escopo-e-evidência) | Permanece da R8 nº 1. A referência histórica a `r6-scope.log` continua no local original e aponta para um recibo vazio. O índice documenta os SHAs e os recibos que registram a seleção. | Consultar [a seleção publicada no índice](41-evidencias-r6-r7.md#r6). |
| 2 | LOW | Documentação | form | [R7, recibos](40-review-r7.md#revisão-independente-r7-do-worker-sdd-headless) | Permanece da R8 nº 2. Os relatórios históricos preservam os vínculos aos recibos locais. O índice já oferece resultados, SHAs, hashes e reprodução dos gates, além dos extratos do aceite e das varreduras para as linhas 37 e 57 da R7. | Consultar [os resultados, o aceite e a reprodução](41-evidencias-r6-r7.md). |

O verificador leu as 119 unidades sem novos achados. Na primeira medição da R9, as duas afirmações questionadas na R8 foram confirmadas pelo registro nativo da revisão. A primeira mediu dois arquivos, 121 adições, zero achados e zero erros com Regex e Gitleaks, e a repetição sobre `453ddfce` a `69d85a42` retornou os mesmos valores. A segunda confirmou a representação de stderr em locale C para quatro caminhos, incluindo um ASCII, dois com UTF-8 multibyte e um com byte `0xff`, a partir da transformação que a fixture da R8 usa. [R8](40-review-r8.md#revisão-de-código-r8-do-worker-sdd-headless) · [Controle em código](https://github.com/j0ruge/sdd_agents/blob/69d85a4271f7d28990b441fc849d10a82ce19f9b/tests/check-worker-headless.py#L307)

## Princípios de qualidade

| Princípio | Violações | Maior severidade | Evidência |
|---|---:|---|---|
| Legibilidade | 0 | — | O comentário explica o tratamento de bytes do sistema de arquivos no pipe interno. |
| Explícito antes de implícito | 0 | — | Os dois lados do pipe especificam UTF-8 e `surrogatepass`. |
| Simples antes de complexo | 0 | — | O ajuste usa os fluxos de texto existentes e um caso de teste em `detach`. |
| Fluxo plano | 0 | — | O reparo acrescenta a opção de erros ao produtor e ao consumidor que já existem. |
| Erros observáveis | 0 | — | A fixture verifica rc, diagnóstico, caminho do log e limpeza após falha de metadados. |

## Resumo de defeitos, segurança, desempenho e tipos

| Categoria | Achados | CRITICAL | HIGH | MEDIUM | LOW |
|---|---:|---:|---:|---:|---:|
| Defeitos | 0 | 0 | 0 | 0 | 0 |
| Segurança | 0 | 0 | 0 | 0 | 0 |
| Credenciais | 0 | 0 | 0 | 0 | 0 |
| Desempenho | 0 | 0 | 0 | 0 | 0 |
| Tipos | 0 | 0 | 0 | 0 | 0 |
| Documentação | 2 | 0 | 0 | 0 | 2 |
| Código morto | 0 | 0 | 0 | 0 | 0 |

O produtor e o consumidor usam o mesmo tratamento de codificação. O recibo é texto no pipe e a fixture compara os bytes emitidos pelo lançador com os caminhos gerados por `os.fsencode`. A decisão de posse continua condicionada à identidade verificada do processo e ao flock. Ruff `F,E9`, Vulture com confiança mínima 100 e `git diff --check` passaram. O recorte de desempenho tem duas conversões lineares no tamanho do recibo, uma em cada ponta do lançamento. [Escritor](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L550) · [Leitor](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L604) · [Posse](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L112) · [Sensor](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/tests/check-worker-headless.py#L307)

## Cobertura de testes

| Arquivo de produção | Estado | Teste | Evidência |
|---|---|---|---|
| `bin/sdd-coordination.py` | WITH_TESTS | `tests/check-worker-headless.py` | A fixture força locale C com modo UTF-8 desligado, exige rc 0 e compara os bytes dos caminhos no recibo de `detach`. O controle anterior em `r9-locale-red.log` e `.rc` falhou com rc 1, e a correção entrou em `9a4a4023`. [Asserções](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/tests/check-worker-headless.py#L307) · [Commit do reparo](https://github.com/j0ruge/sdd_agents/commit/9a4a402367f6c47c873402f0553ea7389dd53ee1) |

**Cobertura dos arquivos de produção alterados** 1/1 (100% dos arquivos, com teste atualizado).

| Verificação em `5937b2b2` | Recibo e resultado | Reprodução em checkout isolado do head |
|---|---|---|
| Pré-voo Codex | `r9-all-preflight.head`, `.rc` e `.log` registram o SHA, rc 0 e `TEST_CMD ran green (tests/run-all.sh)`. O log mantém avisos sobre skills do planner e a cópia de instalação do kit. | `PHASE_ENGINE=codex sdd preflight` no ambiente Codex configurado, ou `bash tests/run-all.sh` para a suíte. |
| Oito Checks | `r9-all-replay.head`, `.rc` e `.log` registram o SHA, rc 0 e `green` para I1, I2 e R1 a R6. | `tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md`. |
| Controle de locale | `r9-all-focused.head` e `.rc` registram o SHA e rc 0, e `r9-all-focused-area.log` e `r9-all-focused-área.log` registram asserções de preservação de bytes e falha de metadados. | Em cada diretório existente `area` e `área`, use `LC_ALL=C.UTF-8 TMPDIR="$diretorio" python3 -B tests/check-worker-headless.py lifecycle`. |
| Projeção | `r9-all-projection-probe.log` vincula base do PR e head, com 70 itens abertos, zero números duplicados e zero âncoras fora do alvo. | Na árvore projetada de `9e2f1bf2` e `5937b2b2`, rode `tests/check-todo.sh` da raiz. |

## Sincronização da documentação

| Área | Estado | Evidência |
|---|---|---|
| R6 e R7 | Resultados confirmados | Os escopos, rc 0 e hashes de pré-voo e replay conferem com `r6.scope`, `r7.scope` e os recibos correspondentes. [Índice](41-evidencias-r6-r7.md#r6) |
| R7:37 | Extrato publicado | O diário registra `approve` em 2026-12-03 às 15:20, revalidação em `46d053d3`, verificação da L5b com rc 0 e dois Checks de implementação pendentes e vermelhos, seguida de aceite delegado em `facaf28c` e seleção de `run`. [Extrato](41-evidencias-r6-r7.md#aceite-delegado-e-varredura-citados-na-r7) · [Aceite](https://github.com/j0ruge/sdd_agents/blob/facaf28cb88294464095384e8577ff70b734f0bf/docs/handoffs/20261127-sdd-worker-headless/00-missao.md#L7) |
| R7:57 | Extrato publicado | Os recibos nativos confirmam Regex e Gitleaks com 10 arquivos e 272 adições em `8dc8fd9a...775afa7b` e 27 arquivos e 3.062 adições em `9e2f1bf2...8dc8fd9a`, com zero achados e zero erros em ambos. [Recortes e IDs](41-evidencias-r6-r7.md#aceite-delegado-e-varredura-citados-na-r7) |
| R8 | Gates reproduzíveis | `69d85a42` é o alvo dos três recibos com rc 0 e do foco `area green` e `área green`, e `b2848f46` é a publicação do relatório e o head do status histórico `local/ci success` 60744203604 de `j0ruge`. [Evidências e comandos](41-evidencias-r6-r7.md#r8) |
| Recuperação após perda do supervisor | Contrato confirmado | O procedimento permite consultar e parar o worker enquanto verificável e aguardar a saída de trabalho sobrevivente antes de uma nova admissão. [Procedimento](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/commands/sdd-worker.md#L921) |

### Revisões no GitHub

A revisão `6202730469` lista sete apontamentos em seis threads no head da R8. A revisão `6203876847` lista um apontamento acionável no head `4f0038ec`. A comparação de `r9-reviews-at-portability.json`, `r9-cr-6203876847-comments.json`, `r9-cr-6203876847-position.json` e `r9-all-selected-findings.jsonl` identifica a thread `AHnvu` no comentário 4811648922 sobre as linhas 66–69 da R8. [Revisão 6202730469](https://github.com/j0ruge/sdd_agents/pull/549#pullrequestreview-6202730469) · [Revisão 6203876847](https://github.com/j0ruge/sdd_agents/pull/549#pullrequestreview-6203876847)

| Thread | Veredito técnico no head revisado | Estado no inventário selecionado |
|---|---|---|
| [AFhtY](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760749) | Os dois pontos descrevem efeitos da retenção conservadora. No controle isolado `r9-lock-control.log`, `show` identifica o worker após a queda do supervisor, `stop` recusa quando só resta um descendente e novo lançamento recebe 75 até a saída dele. A sessão recuperada passa pela admissão normal. O código separa a guarda da campanha da guarda de cada checkout e exige supervisão viva para reentrada no escopo herdado, conforme o contrato aprovado. [Contrato de recuperação](https://github.com/j0ruge/sdd_agents/commit/d6eb0e393a1f97beeaddf34b86ac2c81d4cd4fad) · [Escopo](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-worker#L2421) · [Autorização](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L168) | Aberta, com a decisão técnica registrada no nível da revisão na proposta `r9-all-selected-dispositions.txt`. |
| [AFhtb](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760753) | O reparo preserva bytes de caminhos não ASCII no recibo e a regressão passou nos dois diretórios temporários. [Reparo](https://github.com/j0ruge/sdd_agents/commit/9a4a402367f6c47c873402f0553ea7389dd53ee1) | Resolvida. |
| [AFhte](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760758) | O índice publica a seleção histórica e identifica o recibo vazio citado na R6. [Seleção R6](41-evidencias-r6-r7.md#r6) | Aberta. |
| [AFhtf](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760761) | O índice publica os resultados de suíte via pré-voo e de replay da R6, com SHAs, hashes e comandos. [Gates da R6](41-evidencias-r6-r7.md#r6) | Aberta. |
| [AFhtk](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760768) | O índice publica SHAs, rc, resultados de pré-voo e replay e o controle do locale da R7, com comandos para a reprodução. [Gates da R7](41-evidencias-r6-r7.md#r7) | Aberta. |
| [AFhto](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4810760772) | A atualização publica os extratos do diário e das duas varreduras que dão suporte às linhas 37 e 57 da R7. [Extratos](41-evidencias-r6-r7.md#aceite-delegado-e-varredura-citados-na-r7) | Aberta. |
| [AHnvu](https://github.com/j0ruge/sdd_agents/pull/549#discussion_r4811648922) | A atualização publica o head da R8, os resultados do pré-voo, do replay e do Check R6 nos dois diretórios, os comandos de reprodução e a distinção entre o SHA medido e o SHA do status histórico. A observação do LanguageTool sobre a frase da linha 67 é de forma. [Evidências da R8](41-evidencias-r6-r7.md#r8) | Aberta. |

O inventário selecionado tem seis threads abertas e o gate as recusa. O mesmo inventário registra `w6SU` resolvida e contém uma resposta com o fingerprint anterior `017a07b7` para o reparo `61cab4e0`, enquanto o fingerprint atual começa com `8c0e41d9`. O controle histórico `r9-fingerprint-control.log` constatou rc 1 com a resposta observada e rc 0 ao comparar localmente uma resposta com o fingerprint atualizado e a mesma prova. São pendências de prontidão do PR. [Verificação de prontidão](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-worker#L1932)

## Código morto e limpeza

**Status limpo**. Os dois arquivos Python têm os mesmos blobs da primeira medição da R9. A inspeção de referências confirmou os chamadores de `supervise`, `detach` e `lifecycle`, e as novas variáveis da fixture têm uso local. Vulture com confiança mínima 100 passou nos dois arquivos. A varredura de código preexistente é opt-in com `dead-code` ou `sweep=full`. [Chamada de supervise](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L622) · [Chamada de detach](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/bin/sdd-coordination.py#L705) · [Entrada do lifecycle](https://github.com/j0ruge/sdd_agents/blob/5937b2b2c6f6b791862b60cadb6cf01897baa028/tests/check-worker-headless.py#L1405)

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O produtor e o consumidor do pipe usam o mesmo tratamento explícito de UTF-8 no recibo de admissão. |
| Type Safety | A | Ruff passou nos dois arquivos Python e a fixture compara a saída em bytes com caminhos gerados por `os.fsencode`. |
| Error Handling | A | O cenário de falha de metadados verifica rc 1, stdout vazio, diagnóstico, log e remoção do arquivo temporário. |
| Security | A | Regex e Gitleaks registraram zero achados em 210 adições e o controle de retenção de posse continua aplicável ao mesmo código. |
| Performance | A | As duas conversões são lineares no tamanho do recibo e ocorrem uma vez por lançamento. |
| Test Coverage | A | O pré-voo, os oito Checks e o cenário `lifecycle` em `area` e `área` passaram em `5937b2b2`. |
| Documentation | A | As 119 unidades de prosa conferem com as fontes e o índice publica as evidências de aceite, varredura e gates citadas por R7 e R8. |
| **Overall** | **A** | O delta em `5937b2b2` corrige a admissão em locale C e os dois achados restantes dizem respeito à navegação pelos recibos históricos. |

## Ações recomendadas

**Correções obrigatórias (CRITICAL)**

_Nenhuma._

**Correções prioritárias (HIGH)**

_Nenhuma._

**Considerar correções (MEDIUM/LOW)**

_Nenhuma._

**Forma adiada**

- Consultar o índice para os vínculos dos recibos originais preservados nas revisões anteriores.

**Fora do escopo (tracker)**

_Nenhum._

_Cost footprint: skill v2.30.3 instalada, carregada no Codex como v2.30.1, 0 agentes por arquivo, 1 verificador (gpt-6.1-terra), varredura inline, 3 documentos integralmente verificados, 14 chamadas informadas pelo verificador e 15 chamadas shell nesta medição._

## Avaliação da guarda da campanha

`PRRT_kwDOT4v71c7AFhtY` · `abb87cf6860c039abd0b6b63da7af714c5f0676f` · `d6eb0e393a1f97beeaddf34b86ac2c81d4cd4fad`. O controle isolado confirmou retenção conservadora do lock após a saída do supervisor e do worker, com novo lançamento só após a saída do descendente. A guarda da campanha usa escopo separado da guarda do checkout. A reentrada após perder o supervisor não é requisito da recuperação aprovada.

O corpo da revisão atribui dois apontamentos a essa posição do diff. A retenção comprovada cobre o trabalho sobrevivente. A autorização do kit continua associada ao checkout efetivo. O procedimento de retomada requer reconciliar a campanha após a saída do trabalho sobrevivente.

## Disposições das revisões no GitHub

review-disposition review 6191454448 10fc2fe55a2d6c6abc217633793a5876537efc51 8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a Aviso de falta de cota. O Copilot confirmou que não revisou e não apresentou um achado técnico.

review-disposition review 6191630583 32fb0fbe774e281309252600c284384c76cf064d 61cab4e02300c20859ae37c5af12514283ac3246 Os cinco achados foram reproduzidos e tratados no sensor headless. O recibo é fechado antes do marcador, os handoffs ficam no diretório canônico, a fronteira do recibo obsoleto é inspecionada, a contagem vem do ledger e a execução otimizada é recusada. Os cenários lifecycle e full e os controles negativos estão registrados na rodada.

review-disposition review 6202730469 dcaf0d91f73afb68067edadcb7eabd22d24ddc72 5937b2b2c6f6b791862b60cadb6cf01897baa028 Sete pontos nas seis threads. Em AFhtY, retenção e ausência de autorização de reentrada após perda do supervisor conforme o contrato d6eb0e393a1f97beeaddf34b86ac2c81d4cd4fad, com controle isolado de retomada. Em AFhtb, admissão C com bytes não ASCII reparada em 9a4a402367f6c47c873402f0553ea7389dd53ee1. Em AFhte, seleção histórica da R6 recuperada. Em AFhtf e AFhtk, resultados e comandos históricos da suíte e replay publicados no índice. Em AFhto, o índice substitui a dependência de acesso ao diário e ao rollout para a conferência dos resultados, preservando os registros originais.

review-disposition review 6203876847 eba568649d8906b9e874515e2c7b16f03d05452e 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice acrescenta o extrato verificável para a cobertura da R8 nas linhas 66 a 69, incluindo os SHAs históricos, resultados e comandos de reprodução. A observação da ferramenta de gramática é de forma.

review-disposition thread PRRT_kwDOT4v71c6_w6R7 c3501e3de308225a3fdb7ae2bc1939c275ca4725 61cab4e02300c20859ae37c5af12514283ac3246 O marcador só fica visível após fechar o recibo. A espera controlada de 0,5 s falhou antes do reparo e passou depois no cenário lifecycle.

review-disposition thread PRRT_kwDOT4v71c6_w6SF d81d77ae4a31b3194f53acb63dfbb5f0d0ae45a2 61cab4e02300c20859ae37c5af12514283ac3246 O cenário full grava e lê os handoffs no diretório da campanha. O controle que fez o escritor voltar ao diretório temporário falhou no caminho esperado.

review-disposition thread PRRT_kwDOT4v71c6_w6SL 64b7da41d18b1117739421efd63a8df34c26019d 61cab4e02300c20859ae37c5af12514283ac3246 O cenário full captura estado e refs no primeiro recibo obsoleto e verifica a trilha de mutações posterior. O controle com mutação inserida nessa fronteira falhou no head reparado.

review-disposition thread PRRT_kwDOT4v71c6_w6SO ce9dca3b42c6851b027b89090015b03e6cbeb730 61cab4e02300c20859ae37c5af12514283ac3246 O cenário positivo de full deriva a quantidade de sessões desconhecidas do ledger da fixture. Reduzir a contagem impressa em um passou no teste antigo e falhou na asserção independente.

review-disposition thread PRRT_kwDOT4v71c6_w6SU 8c0e41d92bd91211df0cd5e5684256f993ad660f 61cab4e02300c20859ae37c5af12514283ac3246 A entrada Python recusa asserções desativadas em lifecycle, full e nos modos filhos. PYTHONOPTIMIZE=1 confirmou a recusa, e a materialização e retomada do plano ficam fora de assert. O bot acrescentou confirmação ao corpo original. A resposta conserva o fingerprint anterior e a thread continua resolvida.

review-disposition thread PRRT_kwDOT4v71c7AFhtb c66e77d6bb431259a533df64b383df0aca2a6a66 9a4a402367f6c47c873402f0553ea7389dd53ee1 O pipe UTF-8 preserva surrogates nos dois lados. O teste de admissão em locale C reproduziu a recusa anterior e agora confirma o recibo com os bytes do caminho. O CodeRabbit marcou a thread resolvida no push do candidato.

review-disposition thread PRRT_kwDOT4v71c7AFhte be519374254bf638d7723f6704b5df6c8723fcb7 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice 41-evidencias-r6-r7.md aponta r6.scope e r6-select.log e registra o recibo vazio citado pela R6, com os SHAs de seleção.

review-disposition thread PRRT_kwDOT4v71c7AFhtf 92fa05e51b5855f91ee5b986431a002663a7459b 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice 41-evidencias-r6-r7.md documenta no checkout o pré-voo e o replay históricos da R6 pelos SHAs efetivos, códigos de saída, comandos e hashes dos originais.

review-disposition thread PRRT_kwDOT4v71c7AFhtk 517c9dc8de4327ed34931c3ef941d8c1eb0fe65b 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice 41-evidencias-r6-r7.md publica a evidência da R7 por SHA, códigos de saída, comandos e hashes dos originais.

review-disposition thread PRRT_kwDOT4v71c7AFhto f328bc9d6ee5ae820fb4a054e62a72697ccbab1b 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice 41-evidencias-r6-r7.md oferece evidência portátil dos atos e do controle histórico com TMPDIR, com o diário e o registro de sessão completos no estado local. Abrange as referências portáteis para R7:37 e R7:57.

review-disposition thread PRRT_kwDOT4v71c7AHnvu d65894f7f05ab53a1a303f8cf5653b6ebd4e6b62 5937b2b2c6f6b791862b60cadb6cf01897baa028 O índice 41-evidencias-r6-r7.md publica o pré-voo, o replay e o Check R6 em dois TMPDIR no conteúdo 69d85a42 e o local/ci success em b2848f46. Os comandos para checkout externo estão no índice. A observação gramatical não afeta a medição histórica.
