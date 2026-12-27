---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: REVIEW
rodada: 1
status: done
sessao: 01a2b661-5285-7fa0-b66e-a03910082717
data: 2026-12-27 04:29
gate: `tests/run-all.sh` rc 0 no HEAD limpo `e4fa76a25c59c59c7796c66b79557e27d82b39fd`, reaproveitado da execução do runner em `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-qa-test-20261227-041447-LkM6Vi.log` (suite green, 1.080 âncoras). Leitor dos Checks rc 0 nesse HEAD. O isolamento da origem destacada falhou e os Checks I1 e I2 deixam duas mitigações sem prova vinculada. R1 e R2 seguem pending.
reviewed_head: e4fa76a25c59c59c7796c66b79557e27d82b39fd
---

# Review — rodada r1 — Kit fixo por corrida e suíte reaproveitada

## TL;DR

Revisão FULL dos 26 caminhos alterados desde `ec4771bf`. I1, I2 e F1 ficaram verdes no HEAD revisado.
A origem com HEAD destacado ainda deixa a edição local chegar a EXEC e reproduz `KIT-TOUCHED`.
Dois Checks também deixam sem prova direta mitigações de I1 e I2 que a suíte cobre separadamente.
Três achados geraram R1 e R2. Overall **B**.

## Nota da rodada

Executei `/home/joruge/.wt/sdd-runtime-l9b/tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md --review 20261227-l9b-kit-fixo-e-suite-reaproveitada` da raiz com HEAD limpo `e4fa76a25c59c59c7796c66b79557e27d82b39fd`. O leitor devolveu rc 0. A seção de insumos do checkpoint dispensa reúso seletivo entre commits. Os três Checks compartilham a saída de `bash tests/check-autonomy.sh` da suíte verde do mesmo SHA. O leitor classifica cada veredicto como `executed` porque a rodada não declarou `--verified-inputs`.

| Check | Obtido | Origem da medição |
|---|---|---|
| I1 | `0 1`, rc 0 | Asserção de reúso dos gates na execução original da suíte de `e4fa76a2`. |
| I2 | `0 1`, rc 0 | Asserção de seleção e guarda na mesma execução. |
| F1 | `0 1 1`, rc 0 | Asserções da cópia manual limpa e suja na mesma execução. Reteste independente abaixo. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I1","head":"e4fa76a25c59c59c7796c66b79557e27d82b39fd","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"I2","head":"e4fa76a25c59c59c7796c66b79557e27d82b39fd","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261227-l9b-kit-fixo-e-suite-reaproveitada","id":"F1","head":"e4fa76a25c59c59c7796c66b79557e27d82b39fd","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Validação dos riscos do plano

| Linha de `01-plano.md` | Check | O que a prova mede |
|---|---|---|
| 190 | I1 | Exige nova chamada para delta externo ou misto, outra missão, prefixo, rename nos dois sentidos, não ancestralidade, falha do Git, árvore suja e sequência verde → vermelho → registro. |
| 191 | I1 | As duas mensagens reapontam ao log de EXEC e SHA `6afd1096`. A sessão REVIEW simulada fez chamada própria em `814e15c6`. Uma chamada real e outra `--dry-run` mediram de novo em `77d7e1cf`. |
| 192–193 | I1 | E2E de comando idêntico fez chamada própria e devolveu app indisponível. O publisher simulado mediu `65c3dd35`, aceitou o registro e recusou alteração externa. A forma do checkpoint é risco aceito. A prova de `review-ci` existe na suíte do worker, fora do Check vinculado. Ver achado 2. |
| 194 | I2 | `run` e `retry` concorrentes compartilharam a cópia. O concorrente no mesmo checkout recebeu rc 75. A preservação da autorização delegada tem sensor separado. Ver achado 3. |
| 195 | I2, F1 | Um único worktree no SHA concorrente. Controles de clone, destino redirecionado, cópia gerenciada suja e cópia manual vinculada suja. A origem destacada ficou descoberta. Ver achado 1. |
| 196 | I2 | Divergência antes de sessão nova, retry e sessão interna, link quebrado e zero chamadas adicionais. O stub registra templates da cópia e ausência de permissão de leitura ampla da origem. |
| 197 | I2 | A edição da cópia ativa produz `KIT-TOUCHED`. A sonda exige um aviso de atraso e compara `kit_sha`, `runner_sha` e `kit_rev` do ledger com os commits. Uma edição da origem destacada produz a mesma parada indevida. Ver achado 1. |
| 198 | I2 | Kit Git criado a partir do runner em teste, com SHA aferido no processo filho, prazo de 60 s para prontidão e limites explícitos nos processos. |
| 199 | I2 | A saída informa o caminho da cópia. A retenção manual é decisão do plano. A proposta de anatomia traz inspeção e remoção para DOCS. |

A suíte do HEAD revisado comprova o cenário de `review-ci` simulado. A prova de publicação será a execução de `review-ci` no HEAD publicado.

### Secrets Detection

**PASS.** O pré-scan do diff com `regex` e `gitleaks` registrou zero achados e zero erros em 25 arquivos. A revisão incluiu `checkpoint-notas.md` somente na listagem dos caminhos, conforme a instrução de boot.

### Zen Principles Summary

A seleção compartilha o helper de identidade Git e separa preparação, revalidação e admissão. No desvio que trata HEAD destacado, o retorno deveria corresponder à instalação que o ramo conseguiu verificar.

### Bug / Security / Performance / Types Summary

Um defeito de admissão reproduzido, duas lacunas de cobertura vinculada e um ajuste de forma. O diff desativa hooks na criação da cópia e verifica a identidade, o caminho físico e as permissões do destino gerenciado. A jornada elegível de I1 mediu uma execução real e dois reúsos em 2 s. O controle em outro clone mediu três execuções e zero reúsos em 2 s. A suíte cobre sintaxe Bash, lint e âncoras de mutação.

### Test Coverage

`bin/sdd` tem testes alterados em `tests/check-autonomy.sh`, `tests/check-worker-admission.py`, `tests/check-coordination.sh` e `tests/check-preflight.sh`. Conferi também os ajustes nas demais fixtures e o controle do HEAD publicado em `tests/check-worker.sh:3000`. A QA e esta rodada repetiram F1. O cenário de origem destacada em R1 e a ligação das provas em R2 completam os Checks de aceite.

### Documentation Sync

O aceite, o checkpoint, os handoffs e a ADR 0040 descrevem a prova dos gates, a cópia fixa e a exceção de agente ligado. A atualização operacional segue na proposta de anatomia e na etapa DOCS prevista no plano.

### Dead Code & Cleanup

A busca por referências dos símbolos introduzidos no diff encontrou consumidores de `reusable_suite_head`, `kit_head_short`, `kit_pin_prepare`, `kit_pin_ready`, `kit_pin_project`, `PINNED_PROJECT_KIT` e `sdd_fixture_plain_kit`. As novas funções de fixture têm chamadas ou são extraídas pelo sensor. Zero símbolos novos órfãos confirmados.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | O mesmo retorno antecipado atende à cópia manual vinculada e à origem destacada, com validação apenas na primeira. |
| Type Safety | A | Os estados da preparação são códigos Bash, o SHA é validado e as chamadas preservam os argumentos. Sintaxe e lint passaram. |
| Error Handling | B | A corrida admite a origem destacada suja e a primeira edição posterior interrompe EXEC com KIT-TOUCHED. |
| Security | A | A cópia gerenciada verifica identidade e caminho físico e a guarda mede o agente ligado. A varredura de credenciais ficou limpa. |
| Performance | A | I1 fez uma execução e dois reúsos na jornada de 2 s, com três execuções no controle em outro clone. |
| Test Coverage | B | Os Checks ficaram verdes com a origem destacada descoberta e sem verificar diretamente duas mitigações vinculadas de I1 e I2. |
| Documentation | A | O plano, a ADR e os handoffs identificam o comportamento esperado e a origem da evidência. Há um espaço final dispensável. |
| **Overall** | **B** | O efeito de I2 ainda falha na origem destacada e os Checks precisam vincular as duas provas independentes. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O checkout principal com HEAD destacado é usado no lugar da cópia gerenciada, mesmo com alterações locais. | `bin/sdd:14753` |
| 2 | MEDIUM | O Check I1 encerra verde sem medir `review-ci` no HEAD publicado simulado, risco na linha 192 do plano. | `tests/check-autonomy.sh:8444` |
| 3 | MEDIUM | O Check I2 encerra verde sem medir a preservação da autorização delegada na troca de processo, risco na linha 194 do plano. | `tests/check-autonomy.sh:8742` |

**1 — Admissão da origem destacada.** `git symbolic-ref` devolve 1 em uma cópia manual vinculada e no checkout principal destacado. O teste de limpeza só roda quando `gitdir != common`, mas `PINNED_PROJECT_KIT=1` e o retorno do ramo valem para ambos. O checkout principal destacado segue pelo próprio diretório, com suas alterações locais.

Usei a fixture de F1 com Git e Claude simulados, acrescentando um par de clones com mesmo SHA e projetos independentes. No segundo clone, `git switch --detach HEAD` destacou o checkout principal. Nos dois, editei `TODO.md` antes da chamada e fiz o stub acrescentar uma linha ao mesmo arquivo durante EXEC. O comando foi `timeout -k 5 30 "$PILOT_ORIGIN/bin/sdd" run 20260101-fixture`. Runner `e4fa76a25c59c59c7796c66b79557e27d82b39fd`, SHA dos dois kits `776de39805262452ed9ebd3ddb68f6feb80fa4b8`. Saída em `/tmp/sdd-review-l9b-lVOr5p/compare-origins.log`.

| Origem | rc | Sessões | KIT-TOUCHED | Ledger | Tempo |
|---|---|---|---|---|---|
| Checkout principal em branch | 3 | 2 | 0 | `kit_dirty=false` nas duas | 2 s |
| Checkout principal destacado | 3 | 1 | 1 | `kit_dirty=true` | 1 s |

A primeira corrida encerrou por falta de progresso da fixture. A segunda parou na primeira sessão por edição do kit, com SHA idêntico antes e depois. As edições ficaram nas respectivas origens. A origem destacada deve usar a cópia gerenciada limpa do SHA escolhido e a edição da origem deve permitir a segunda sessão do mesmo cenário.

**2 — Prova de publicação em I1.** O Check conta somente a asserção emitida depois das três jornadas e de `suite_reuse_controls`. O controle em `tests/check-autonomy.sh:8402` chama o publisher simulado e `gate_PR`. O sensor do worker em `tests/check-worker.sh:3039` é que exige uma execução real para o HEAD simulado posterior ao relatório. No log verde, `local ci requires real tests on stable head content` aparece na execução de `check-worker.sh`. O resultado `0 1` de I1 saiu da execução de `check-autonomy.sh`. Falta exigir no Check vinculado a execução independente no HEAD publicado, com as duas revisões distintas.

**3 — Prova de autorização em I2.** A fixture `kit_pin_probe` prova reentrada, posse do checkout e rc 75. Ela não apresenta autorização delegada ao processo. Rodei `python3 -B tests/check-worker-admission.py "$PWD" grant` no HEAD revisado, rc 0, com Claude e worker simulados. Esse sensor em `tests/check-worker-admission.py:398` exige uma chamada com o teto autorizado e recusa teto incorreto ou delegação alterada, mas a asserção de I2 independe dele. Falta tornar observável no Check vinculado a preservação da autorização na passagem pela cópia gerenciada e pelo coordenador.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | 1 | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    detached primary kit uses a clean managed copy$' <<< "$o"); b=$(grep -c '^  ok    detached primary origin edit leaves the project run uninterrupted$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |
| R2 | 2 e 3 | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    review-ci measures the published head independently of gate reuse$' <<< "$o"); b=$(grep -c '^  ok    pinned kit preserves the delegated grant through coordinated admission$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

As linhas abaixo entram na tabela de `checkpoint.md`.

```md
| R1 | Isolar o checkout principal com HEAD destacado em corridas de projeto (achado 1 da r1) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    detached primary kit uses a clean managed copy$' <<< "$o"); b=$(grep -c '^  ok    detached primary origin edit leaves the project run uninterrupted$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
| R2 | Vincular as provas de review-ci e da autorização delegada de I1 e I2 (achados 2 e 3 da r1) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    review-ci measures the published head independently of gate reuse$' <<< "$o"); b=$(grep -c '^  ok    pinned kit preserves the delegated grant through coordinated admission$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

R1 exige prova da cópia gerenciada limpa e nova caminhada da corrida com edição da origem destacada. R2 exige uma asserção por risco, conectada ao Check da missão e apoiada nos controles existentes do worker.

## O que foi refutado

- **A cópia manual vinculada ainda admite sujeira (F1).** O bloco do handoff de QA foi repetido no HEAD `e4fa76a25c59c59c7796c66b79557e27d82b39fd`. Na cópia manual `bc2a2de92e0647d895cd4aed0c554e0a9f8bccae`, a limpa devolveu rc 0 e uma sessão com `kit_dirty=false`. Após editar `TODO.md`, a suja devolveu rc 1, nomeou o diretório e teve zero chamadas e zero sessões. Saída em `/tmp/sdd-review-l9b-lVOr5p/replay-f1.log`.
- **Os dois reúsos atribuem a suíte ao SHA consumidor.** O log de QA repete SHA e log de EXEC nas duas mensagens e registra uma chamada própria da sessão REVIEW. O controle de publisher recusa conteúdo externo posterior e o worker mede o HEAD publicado simulado. A lacuna de R2 está no vínculo dos Checks.

## Achados fora de escopo

Nenhum achado admitido no backlog.

## Pendências / Decisions for a Human

Nenhuma decisão nova nesta rodada.

## Recommended Actions

### Must Fix (CRITICAL)

Nenhuma.

### Should Fix (HIGH)

- Executar R1 e reavaliar o isolamento no checkout principal destacado.

### Consider Fixing (MEDIUM/LOW)

- Executar R2 com as provas vinculadas do HEAD publicado simulado e da autorização delegada.

### Deferred (form)

- LOW, Documentation, `03-leitura-independente.md:4`. O espaço final em `approved_fixes:` foi sinalizado por `git diff --check`. O campo segue legível e a forma dispensa outra rodada.

_Cost footprint: skill v2.30.6, 2 agentes por arquivo (gpt-6.1-terra), 0 verificadores, varredura de código morto na sessão principal com git grep, 9 documentos lidos integralmente pelos agentes, 3 a 5 chamadas por agente conforme os retornos._
