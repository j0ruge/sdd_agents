---
missao: 20261126-l5b-o-worker-e-os-verbos-dele
fase: REVIEW
rodada: 12
status: done
sessao: 01a22455-8c28-7713-8cb2-72704a889a65
data: 2026-11-28 20:06
gate: "tests/run-all.sh em a976e52b9313b4538f0af9b752442ec2df51bd7d com árvore limpa. Interrompido pelo limite externo de 900 s da rodada, rc 124. Dezenove etapas iniciadas, 2458 asserções ok e nenhuma falha até a interrupção na etapa do worker. As três etapas restantes foram verificadas isoladamente no mesmo SHA. tests/check-worker.sh rc 0, 125 sondas. tests/check-codex-runner.sh rc 0, 3 casos em skipped. tests/check-mutation.sh --anchors rc 0, 1017 âncoras. Sem selo da suíte integral. Overall sobe de C para B. Code Quality, Error Handling, Security e Test Coverage seguem em B. R24 e R25 pendentes."
reviewed_head: a976e52b9313b4538f0af9b752442ec2df51bd7d
---

# Review — rodada r12 — O worker e os verbos dele

## TL;DR

Dois achados reproduzidos no delta da r11. O gate de merge aceita um PR sem as escolhas do grill quando o leitor confunde uma continuação de parágrafo com uma lista. A nova sonda de `local/ci` também reprova um checkout sob `/tmp` antes de rodar seus controles. R24 e R25 estão pendentes. Nenhum código foi alterado nesta rodada.

## Nota da rodada

`/codereview:codereview base=9c0b5e0e3f31a0ec8c16c8efe1241275e3db7451`, aplicado ao delta até `a976e52b9313b4538f0af9b752442ec2df51bd7d`. A rodada leu o QA e os quatro achados da r11. Foram 10 arquivos analisados. O arquivo de notas do checkpoint foi excluído da leitura e da varredura. A árvore estava limpa no início e na conferência após os testes. Git e Bash rodaram localmente, com GitHub simulado e sem publicação, merge ou sessão de modelo do worker.

### Secrets Detection

| Status | Scanners | Ocorrências | Erros |
|---|---|---:|---:|
| PASS | `regex`, `gitleaks` | 0 | 0 |

O pré-scan leu 481 linhas acrescentadas nos 10 arquivos do delta analisado.

### Cobertura e referências do delta

| Superfície | Evidência |
|---|---|
| `bin/sdd` | O subcomando interno `_test-cmd-check` recusa só comentários, espaços, `true` após comentário e listagem após comentário. Aceita a suíte com comentário inicial que menciona `--list`. |
| `bin/sdd-worker` e `tests/check-worker.sh` | As sondas de publicação por SHA, do snapshot e de cercas Markdown passaram no worktree de revisão. As reproduções adicionais distinguem os dois casos ausentes da suíte. |
| `commands/sdd-worker.md` | O bloco `merge_recovery` executado retorna `retry`, `stale` e `postmerge` nos respectivos controles. O sensor da jornada verifica os gates para o head novo, o procedimento documenta a baixa da intenção anterior, e não houve teste com merge real. |
| Contratos e handoffs | `config/schema.md`, `docs/pipeline.md`, `TODO.md`, handoff de EXEC, checkpoint e r11 conferidos contra o delta. Os quatro hashes correspondem aos incrementos fechados. A varredura de referências com grep não apontou símbolo novo órfão. Dívida anterior ficou fora da varredura. |

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | O estado de lista do leitor do grill ignora se um marcador ordenado pode iniciar um bloco naquela posição. |
| Type Safety | A | O delta mantém validação explícita da forma dos SHAs e dos campos JSON da retomada, com controles para campos ausentes, malformados e de outro head. |
| Error Handling | B | O leitor trata a seção perdida como ausência válida, sem diagnóstico. A sonda de snapshot reprova antes de executar os controles se a cópia de trabalho está sob temporários. |
| Security | B | O item grill aceita o corpo sem escolhas versionadas no SHA em um caso válido de Markdown. Não houve segredo literal no delta. |
| Performance | A | A retomada usa uma consulta e a revisão executa uma suíte por ato. Em amostra sintética de até 32 mil tabs numa linha, a leitura manteve a saída e terminou em até 0,37 s, embora a expansão escale de forma não linear. |
| Test Coverage | B | Os quatro sensores da r11 existem e passam no worktree normal, mas não cobrem a continuação de parágrafo no grill nem preservam o uso do sensor em checkout temporário. |
| Documentation | A | O schema especifica a checagem de comentários e o procedimento distingue a baixa de uma intenção do registro de um merge. O desvio do grill é de implementação do contrato, não de redação. |
| **Overall** | **B** | Um achado alto e um médio confirmados no delta. As quatro correções da r11 passam nos regimes originais, com dois casos novos ainda pendentes. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Uma continuação de parágrafo lida como lista oculta o título do grill e permite `ready` sem comparar o corpo do PR. | `bin/sdd-worker:1948–1964`, `bin/sdd-worker:1986` |
| 2 | MEDIUM | A sonda do snapshot torna `tests/check-worker.sh` vermelho em uma cópia sob `/tmp` sem override, antes de rodar qualquer controle do ledger. | `tests/check-worker.sh:2148–2153` |

**1. Grill sem as escolhas.** Em um repo descartável, comitei o trecho abaixo no `00-missao.md`. No modo CommonMark de `markdown_it`, há dois `h2` de raiz e uma única lista ordenada, sob o título do grill. O `2.` imediatamente após texto não abre uma lista. O leitor do head incrementa `depth` mesmo assim e não reconhece o título com três espaços de recuo.

```markdown
## Examples

Refer to the previous example.
2. This continues the paragraph.
   ## Grill decisions

1. Keep this decision.
   - answer: (recommended)
```

Com `bash bin/sdd-worker pr-grill "$mission_dir"`, a base devolveu a escolha e o head não imprimiu nada, ambos com rc 0. O item `pr_grill_ready` da base consultou o corpo uma vez e recusou `## Summary`. No head ele saiu 0 com zero leituras. Reaproveitei as fixtures `land` e `serve` de `tests/check-worker.sh` para caminhar o verbo público `sdd-worker pr-ready "$mission_dir" "$pr"` com os outros sete itens verdes. Com corpo sem escolhas a base retornou `not-ready grill` (rc 1) e o head retornou `ready <sha>` (rc 0). Com corpo completo ambos retornaram `ready`. Tirar apenas os três espaços do título também fez ambas as versões recusarem o corpo incompleto. Não é uma falha de cercas no caso reproduzido, pois não há cerca na entrada.

**2. Sonda dependente do local do checkout.** Extraí a base e o head com `git archive <sha> -- agents bin config commands tests templates docs/pipeline.md README.md CONTEXT.md` para cópias sob `/tmp`. Em cada cópia rodei `env -u SDD_MUTATION_FIXTURE_ROOT -u TMPDIR timeout -k 5s 240s bash tests/check-worker.sh`. Na base as 121 sondas passaram, rc 0. No head as 124 asserções restantes passaram e a única falha foi `fixture must be outside /tmp`, rc 1. O novo probe cria a testemunha em `$ROOT` e rejeita o caminho resultante antes de tentar o clone. A recusa não depende de a máquina ter `/var/tmp` gravável. A testemunha do ledger fora de `/tmp` continua necessária para distinguir os dois regimes. O defeito é confundir o local do checkout com o da testemunha, e não a própria guarda do ledger.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R24 | #1 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    worker preserves real grill decisions across markdown fences$' <<< "$o")" = 1 ] && grep -c '^  ok    worker requires grill choices after paragraph continuations$' <<< "$o"` → `1` |
| R25 | #2 | `o=$(bash tests/check-worker.sh 2>&1) && [ "$(grep -c '^  ok    local ci runs the kit suite in a supported snapshot$' <<< "$o")" = 1 ] && grep -c '^  ok    worker suite supports a temporary checkout$' <<< "$o"` → `1` |

## O que virou incremento

- **R24 (#1)** — O Check exige que `pr-grill` publique a escolha depois da continuação do parágrafo e que `pr-ready` recuse sua ausência e aceite o corpo completo. Manter os controles das cercas e distinguir uma lista ordenada real iniciada por `2.` após uma linha em branco.
- **R25 (#2)** — O Check exige o cenário de checkout sob `/tmp` com local externo utilizável e sem exportação manual para evitar a regressão. Preservar os quatro controles do ledger, o override explícito e os eventos de `local/ci` no SHA testado.

Fechamentos verificados da r11:

- **R20** — `74631feb`. A sonda de `local/ci` recusa comentário isolado ou múltiplos comentários e conserva o status pendente. A suíte real após comentário produz sucesso. O controle direto do verificador também recusa a listagem.
- **R21** — `6be1fb07`. A sonda em worktree suportado força a ausência de `/var/tmp` e confirma os quatro controles do ledger e a transição de `pending` para `success` com raiz padrão e override. O achado #2 está no cenário novo em que o checkout de origem está sob `/tmp`.
- **R22** — `4f0dbe40`. A sonda conserva os blocos de código da decisão e recusa corpo truncado nos casos de cerca, lista e código recuado. O achado #1 usa a continuação de um parágrafo fora da lista.
- **R23** — `5ee9c7d0`. O bloco real de `merge_recovery` devolveu `stale <new-head>` para o novo SHA, `retry` no SHA anterior aberto e `postmerge <merge-sha> main` no SHA anterior mergeado. A sonda de jornada comprovou a ordem orçamento, prontidão e concessão, com o consentimento antigo recusado.

## O que foi refutado

- **Comentário inicial que cita `--list` ainda impediria a suíte real.** No verificador do head, `# não usar --list` antes da suíte saiu 0. A mesma palavra como argumento do comando saiu 1. O controle equivalente da base recusou ambos.
- **Qualquer outro head encerraria a intenção anterior.** O bloco real `merge_recovery`, com `gh` simulado, retornou rc 3 e stdout vazio se o campo `mergeCommit` faltava, se vinha preenchido em PR aberto ou se o merge confirmado era de outro head. Nenhum dos três produziu `stale` ou `postmerge`.
- **A seção do grill sumiria por causa da cerca.** O caso diferencial falha sem nenhuma cerca. A suposta divergência de redação sobre cercas tem a mesma causa funcional do achado #1, então não há duplicata de prosa.

## Achados fora de escopo

Nenhum achado novo fora do delta ou exclusivamente de prosa. O arquivo de achados e sua catraca ficaram intactos.

## Pendências / Decisions for a Human

Nenhuma decisão humana nova. Em relação à r11, Overall sobe de C para B com quatro commits de correção e retestes independentes. Code Quality, Error Handling, Security e Test Coverage permanecem em B por causa dos achados desta rodada. O gate não fecha e os dois incrementos seguem para EXEC.

### Recommended Actions

**Must Fix (CRITICAL)**

_Nenhum._

**Should Fix (HIGH)**

- Fechar R24 e provar tanto a publicação das escolhas quanto a recusa do corpo incompleto pelo verbo público.

**Consider Fixing (MEDIUM/LOW)**

- Fechar R25 sem tornar opcional a testemunha externa do ledger.

_Cost footprint — codereview v2.27.38 no caminho solicitado, com v2.30.2 registrada na instalação Claude. Três agentes de arquivo e um de varredura, todos gpt-6.1-terra. Entre os agentes de arquivo, 3–11 chamadas e zero arquivos longos lidos integralmente, com duas chamadas na varredura. Custo faturado indisponível._
