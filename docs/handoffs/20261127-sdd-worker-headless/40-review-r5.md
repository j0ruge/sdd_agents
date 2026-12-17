---
missao: 20261127-sdd-worker-headless
fase: REVIEW
status: done
data: 2026-12-04 12:52
reviewed_head: 8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a
gate: "Pré-voo Codex com tests/run-all.sh rc 0 em 21 etapas. Replay dos sete Checks rc 0 no mesmo head."
---

# Revisão independente r5 — L5d do worker SDD

**PR** [#549](https://github.com/j0ruge/sdd_agents/pull/549), aberto na base `main`. **Branch** `feat/sdd-worker-headless`.
**Base** `9e2f1bf2fef1e636e64744ef3b36edc1e3e28c0c`. **Head publicado** `8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a`.
**Rodada** Revisão integral. O merge `8874b5ec` entrou depois de `40-review-r4.md` e tem a base acima como segundo pai.
**Diferença** 32 commits, 27 arquivos, +3062/−30. Dois arquivos Bash e Python de produção, três arquivos de teste, uma baseline e 21 documentos.

O checkout estava limpo. A seleção do PR, o pré-voo Codex e o replay dos Checks registram o mesmo head. A revisão usou os resultados independentes já gravados e fez controles estáticos e pontuais em modo somente leitura. O pré-voo retornou rc 0 e registra avisos sobre skills de planejamento e defasagem do checkout usado como instalação. O replay retornou rc 0 para I1, I2 e R1 a R5. Seleção do PR (`review-selected-pr.json`) · Pré-voo (`review-preflight.log`) · Replay (`review-replay.log`)

## Detecção de credenciais

| Estado | Scanners | Arquivos | Linhas acrescentadas | Achados | Erros |
|---|---|---:|---:|---:|---:|
| PASS | regex, gitleaks | 27 de 27 | 3062 | 0 | 0 |

A entrada foi o diff integral de zero linhas de contexto entre os SHAs acima. A validação complementar considerou o código Bash e Python, as fixtures e os registros rastreados. A varredura também incluiu `checkpoint-notas.md`.

## Achados

| # | Severidade | Categoria | Tipo | Evidência | Achado e ação |
|---:|---|---|---|---|---|
| 1 | MEDIUM | Tratamento de erros | — | [bin/sdd-coordination.py:536](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L536), [captura:551](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L551), [recusa:595](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L595) | Uma falha ao publicar a posse, como `ENOSPC` na escrita dos metadados, perde sua causa. O supervisor recolhe o filho e sai, e o lançador remete a um log que ficou sem o diagnóstico. Registre a exceção no log de maneira que falha na própria escrita do diagnóstico preserve o encerramento e a limpeza. |
| 2 | MEDIUM | Qualidade dos testes | — | [tests/check-worker-headless.py:152](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L152), [espera:327](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L327) | A criação exclusiva de `effect` torna o arquivo visível antes de concluir a escrita. O teste pode matar o modelo entre a criação e o fechamento e acabar testando a recuperação de um recibo vazio. Sincronize o envio de `SIGKILL` com um marcador emitido após o fechamento. |
| 3 | MEDIUM | Contrato de teste | — | [tests/check-worker-headless.py:922](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L922), [validação:1289](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1289), [commands/sdd-worker.md:890](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/commands/sdd-worker.md#L890) | O cenário de parada grava e lê o handoff em `box`. O caminho de sucesso repete a escolha nas linhas 1050, 1067 e 1268. A fixture fica verde sem produzir o artefato no diretório de campanha usado na retomada. Grave e verifique ali tanto os handoffs presentes quanto os ausentes. |
| 4 | MEDIUM | Qualidade dos testes | — | [tests/check-worker-headless.py:813](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L813), [captura:1218](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1218), [veredito:1295](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1295) | Em `expired` e `no-receipt`, uma mutação ocorrida entre o primeiro evento `stale-receipt` e a captura assíncrona entra no estado inicial da comparação. O veredito das linhas 1295 e 1311 fica cego nesse intervalo. Capture a fronteira no emissor do evento e confira a trilha de mutações posterior, como o controle de merge ambíguo faz na linha 1278. |
| 5 | MEDIUM | Qualidade dos testes | — | [tests/check-worker-headless.py:1069](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1069), [validação:1265](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1265) | O relatório consome `sdd-worker budget` e a expectativa de cobrança vem do mesmo comando. O teste aceita o mesmo número incorreto de sessões desconhecidas nas duas saídas. Derive a contagem esperada das linhas semeadas e dos eventos independentes da fixture e confronte o valor no relatório. |
| 6 | MEDIUM | Qualidade dos testes | — | [tests/check-worker.sh:7884](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker.sh#L7884), [tests/check-worker-headless.py:974](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L974) | Com `PYTHONOPTIMIZE=1`, `python3 -B` remove asserções e omite atos necessários como `sdd-plan-codex finish`. Os modos filhos também recebem chamadas de Python sem isolamento, por exemplo na linha 192. Impeça o modo otimizado em todos os pontos de entrada e mantenha os efeitos obrigatórios fora das asserções. |
| 7 | MEDIUM | Documentação | behavior | [40-review-r2.md:34](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/40-review-r2.md#L34), [40-review-r3.md:85](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/40-review-r3.md#L85) | A tabela histórica da r2 ainda omite a evidência recuperável da varredura. O evento nativo `item_12` confirma rc 0, 9 arquivos, 434 linhas, zero achados e zero erros no recorte registrado. Vincule o JSON confirmado e o recorte à tabela. |
| 8 | MEDIUM | Documentação | behavior | [40-review-r3.md:63](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/40-review-r3.md#L63), [40-review-r4.md:81](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/40-review-r4.md#L81) | A busca histórica ainda ficou sem comando, inclusão e exclusão de arquivos, rc e saída no registro rastreado. O evento nativo `item_59` confirma rc 1 e stdout vazio. Uma busca por árvore no head publicado repetiu o resultado. Vincule o comando e o resultado originais ao relatório histórico. |
| 9 | LOW | Tratamento de erros e documentação | behavior | [bin/sdd-coordination.py:643](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L643), [commands/sdd-worker.md:931](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/commands/sdd-worker.md#L931) | `stop` retorna rc 1 sem diagnóstico quando inexiste diretório de estado ou falta o arquivo de lock. Nos dois casos, o operador recebe menos informação do que o procedimento promete. Emita a mesma recusa de posse não verificada dos demais caminhos sem dono. |
| 10 | LOW | Documentação | behavior | [00-missao.md:7](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/00-missao.md#L7), [estado narrado:47](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/00-missao.md#L47) | A nota de aprovação pendente segue no presente depois de `aprovacao: humano-2026-12-03`. Identifique-a como registro anterior ao aceite ou atualize o estado. O TODO já aponta essa divergência. |
| 11 | LOW | Documentação | behavior | [TODO.md:239](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/TODO.md#L239), [01-plano.md:70](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/01-plano.md#L70) | A entrada aberta ainda descreve aspas escapadas que `46d053d3` corrigiu antes do head publicado. O comando de validação estrutural copiado da linha agora retorna rc 0. Registre a resolução pelo commit e siga a regra do kit para remoção após merge. |
| 12 | LOW | Documentação | behavior | [bin/sdd-worker:2418](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-worker#L2418), [commands/sdd-worker.md:916](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/commands/sdd-worker.md#L916) | A checagem de delegação e orçamento ocorre antes de disputar a trava. Com o dono vivo e a delegação já expirada, o novo lançamento retorna rc 1 pela delegação e o manual prevê rc 75 incondicionalmente. Documente a precedência da admissão e mantenha a orientação de consultar `show` para descobrir o dono. |

Os cinco comentários acionáveis do CodeRabbit correspondem aos itens 2 a 6. A mensagem de cota do Copilot registra que sua revisão não ocorreu e não contém um achado técnico. Evidência selecionada (`review-selected-findings.jsonl`)

### Controles pontuais

- Em memória, uma chamada de `supervise` com `ready=13`, `Path.write_text` retornando `OSError(ENOSPC, "fixture has no space")`, `Path.unlink` simulado e `wait_family` retornando 143 produziu `rc=143`, stdout vazio e stderr vazio. O controle também simulou `setsid`, `subreaper`, `signal.signal`, as funções de identidade e metadados e as operações com descritores e fork. O processo pai de `detach` anuncia somente a falta de posse e o caminho do log ao receber EOF. [Captura de falha](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L551)
- A CLI real de `stop` devolveu rc 1, stdout e stderr vazios tanto para um diretório ausente quanto para um diretório existente sem o lock. Em ambos os casos o lock continuou ausente. [Validação de escopo](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L643)
- `PYTHONOPTIMIZE=1 python3 -B -c 'import sys; print(sys.flags.optimize, __debug__)'` imprimiu `1 False`. Com o intérprete isolado por `-I`, imprimiu `0 True`. A omissão de atos dentro de `assert` decorre da mesma configuração. [Invocação da suíte](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker.sh#L7884)
- A leitura dos eventos nativos `item_12` e `item_59` conferiu os resultados recuperados. A busca repetida por árvore em `9c242886` e `8dc8fd9a` retornou rc 1 com zero linhas de stdout e de stderr em ambos. JSON da r2 (`r2-original-secrets.json`) · JSON da r3 (`r3-original-search.json`) · Contexto histórico (`review-historical-evidence.md`)

## Princípios de qualidade

| Princípio | Resultado |
|---|---|
| Legibilidade e explicitude | A seleção de posse tem um caminho comum para consulta e parada. Os dois diagnósticos de troca e ausência de dono estão nomeados. |
| Simplicidade e composição | O verbo reaproveita a assinatura, o orçamento e a supervisão. A sessão delegada mantém o procedimento anterior. |
| Propagação de falhas | A captura de inicialização perde a causa após abrir o log, e os retornos antecipados de estado ausente silenciam a recusa de parada. |

## Funcionalidade, segurança, desempenho e tipos

- **Funcionalidade.** O Bash resolve a campanha e o diretório Git comum, admite a sessão por delegação assinada, revalida os termos após a posse e executa Codex com o modelo selado. O supervisor espera a família e mantém o lock até a limpeza. As condições de ERP, troca de dono e ausência de posse foram lidas nos chamadores e no replay. [Entrada Bash](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-worker#L2383) · [Supervisão](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L495)
- **Segurança.** A parada exige escopo de campanha, identidade de boot e processo, dispositivo e inode do descritor com flock, pidfd e releitura. O controle de runner comum confirma a fronteira prevista e a varredura de credenciais passou. [Seletor](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L133) · [Parada](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L144)
- **Desempenho.** A aquisição usa flock sem espera. Consultar ou pedir parada observa a posse pelo procfs, e a fixture mede PLAN2 enquanto EXEC1 está vivo. O prazo da etapa afetada subiu de 550 s para 650 s após a medição registrada. [Prazo](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/run-all.sh#L180) · [Ordem](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/tests/check-worker-headless.py#L1204)
- **Tipos e integridade.** O indicador de campanha requer o booleano verdadeiro. Os metadados são gravados por substituição atômica e a saída é vinculada ao ID da execução. A seleção do modelo vem da cópia verificada dos termos, cuja gramática exige modelo Codex válido. [Metadados](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-coordination.py#L534) · [Termos](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/bin/sdd-worker#L212)

## Cobertura de testes

| Componente | Situação | Comprovação |
|---|---|---|
| `bin/sdd-worker` | WITH_TESTS | `lifecycle` e `full` passam pela entrada pública. O teste cobre lançamento, PATH, delegação antes e depois da trava, e os verbos da campanha. |
| `bin/sdd-coordination.py` | WITH_TESTS | `lifecycle` e o sensor de coordenação existentes exercitam processos e locks reais, consulta, parada, pidfd e troca de dono. |
| `tests/check-worker-headless.py` | Integrado | Os quatro mundos cobrem a jornada positiva, expiração, falta do recibo corrente e reconciliação ambígua. Os pontos 2 a 6 limitam o valor de asserções específicas. |
| `tests/check-worker.sh` e `tests/run-all.sh` | Integrados | Os dois modos propagam falha à suíte agregada. O passo tem o prazo explícito de 650 s. |
| Checkpoint e baseline | Verificados | Pré-voo e replay vinculados ao head publicado. Sete Checks verdes, catraca de 70 registros com âncoras válidas, `bash -n` nos três scripts, parse AST dos dois Python, ShellCheck no nível `warning` e `git diff --check` verdes. |

A suíte exercita processos e Git locais, Codex e GitHub simulados e destinatário de teste. A confirmação do canal operacional ficou para o piloto, conforme o aceite. [Handoff QA](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/30-handoff-qa.md) · [Decisão DOCS](https://github.com/j0ruge/sdd_agents/blob/8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a/docs/handoffs/20261127-sdd-worker-headless/45-docs.md#L51)

## Sincronização da documentação

| Área | Resultado |
|---|---|
| README, manual e procedimento | A entrada pública, log, caminho canônico e posse herdada aparecem na documentação. Os retornos de ausência de estado e precedência da admissão divergem nos casos dos itens 9 e 12. |
| CONTEXT, índice, spec e Kaizen | O glossário identifica a posse independente do checkout de missão e o índice aponta para a prova em fixture. O Kaizen documenta as medições realizadas, com a ressalva do limite de cobertura no item 4. |
| R1 e R2 | A posse após queda, a recusa tardia e a preservação da intenção passam pelo replay. A aprovação pendente e o registro de aspas têm o estado descrito nos itens 10 e 11. A evidência de segredos da r2 foi recuperada e ainda carece de vínculo rastreado. |
| R3 e R4 | O replay cobre escopo, encerramento e troca nos dois pontos de pidfd. A busca histórica da r3 foi confirmada e sua citação ainda carece de evidência no documento rastreado. |
| DOCS e PR | O checklist histórico de `45-docs.md` distingue os SHAs anteriores e reserva a nota de versão ao mantenedor. O corpo publicado inclui a proposta, conforme o handoff. |
| Achado anterior excluído da nota | A dependência preexistente de `tomllib` no teste do adaptador permanece registrada no TODO e fora da mudança funcional desta entrega. |

Arquivos revisados em documentação e registros: `README.md`, `commands/sdd-worker.md`, `docs/pipeline.md`, `CONTEXT.md`, `KAIZEN_LOG.md`, `TODO.md`, os dois documentos do índice e plano da frente em `docs/superpowers/specs`, e os treze artefatos de missão, plano, aceite, EXEC, QA, REVIEW r1–r4, DOCS, PR, checkpoint e notas.

## Código morto e limpeza

A busca de referências de símbolos introduzidos ou órfãos deste PR não encontrou remoções acionáveis. `campaign_owner` atende consulta, parada e a recusa de concorrência. `stop_campaign` e `detach` são despachados pelo auxiliar. `headless_grant` tem dois consumidores, e `cmd_headless`, `cmd_headless_session` e `cmd_headless_stop` são alcançados pelo despacho Bash e pelo supervisor. As funções Python novas da fixture têm referências no arquivo ou no despacho de modos filhos. Ruff com `F,E9` e Vulture com confiança 100 retornaram rc 0. A varredura de código preexistente fica para uma execução com foco `dead-code` ou `sweep=full`.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O lançamento reutiliza os verbos de autoridade e o supervisor, com referências verificadas para os símbolos novos. |
| Type Safety | A | A seleção de posse exige um marcador booleano, confirma a identidade do processo e lê o modelo da cópia assinada. |
| Error Handling | B | A inicialização pode perder o diagnóstico de falha de metadados, e a parada sem escopo ou arquivo de lock recusa em silêncio. |
| Security | A | Escopo, boot, identidade, flock e pidfd restringem a parada ao dono verificado, e os dois scanners retornaram zero achados. |
| Performance | A | A trava é não bloqueante e o replay confirma a sobreposição de PLAN2 com EXEC1. |
| Test Coverage | B | Os sete Checks executaram com sucesso, mas as fixtures ainda deixam lacunas na sincronização, nos handoffs, nas mutações, na cobrança e no modo otimizado. |
| Documentation | B | A orientação operacional cobre o fluxo principal, mas preserva divergências sobre retornos e omite vínculos rastreados para duas evidências históricas. |
| **Overall** | **B** | A suíte e o replay do head passaram e a revisão confirmou lacunas acionáveis de diagnóstico, cobertura e documentação. |

## Ações recomendadas

**Correções obrigatórias (CRITICAL)**

_Nenhuma._

**Correções prioritárias (HIGH)**

_Nenhuma._

**Considerar correções (MEDIUM/LOW)**

- Preserve o diagnóstico de inicialização, harmonize as recusas de parada e descreva a ordem das checagens do lançamento.
- Sincronize o recibo da fixture, grave os handoffs no caminho de retomada e meça mutações e sessões desconhecidas com referências independentes.
- Proteja o harness contra Python otimizado e mova os atos necessários para fora das asserções.
- Atualize a nota de aprovação, registre a resolução das aspas e acrescente a evidência recuperada às r2 e r3.

**Forma adiada**

_Nenhuma._

_Escopo da execução: codereview 2.30.1 no Codex, contratos 2.30.3 da instalação conferida, dois agentes por arquivo/contrato (gpt-6.1-terra), zero verificadores de delta, varredura inline, 8 leituras integrais reportadas pelos agentes e 2–10 chamadas por agente._
