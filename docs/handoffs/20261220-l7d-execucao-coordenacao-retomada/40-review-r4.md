---
missao: 20261220-l7d-execucao-coordenacao-retomada
fase: REVIEW
rodada: 4
status: done
data: 2026-12-21 15:33
reviewed_head: 9b00b25c924475bffb9f6886c830a61321b34e77
gate: "No SHA 9b00b25c924475bffb9f6886c830a61321b34e77, TEST_CMD tests/run-all.sh executado de forma independente retornou rc 0 em 23 etapas com 1040 âncoras válidas. Os onze Checks executados sem reúso retornaram rc agregado 0 nas duas invocações. Os dois achados da r3 foram corrigidos. A rodada encontrou um ponto cego na célula R3 e uma divergência no recibo."
---

# Review — rodada r4 do PR #627

## TL;DR

Os dois achados da r3 foram corrigidos no runner e na documentação. A célula R3 ainda pode dar verde com a regra de no-work ausente ou com o marcador invertido no manual. O recibo atribui ao gate de QA uma execução registrada como reteste direto.

## Escopo

O `sdd review-base` do kit instalado retornou `d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c`, cabeça de revisão da r3, para o head congelado `9b00b25c924475bffb9f6886c830a61321b34e77`. O delta de quatro commits mudou nove arquivos, com 137 adições e nove remoções. A base do PR é `main`, e os quatro commits constam de `scope.log`. O exame seguiu `codereview base=d6fd9c25034fc24252623b84d7d0ad1b37fc5d2c`, com a regra do papel SDD REVIEW do kit `/home/joruge/.wt/sdd-runtime-l7d-20261220`.

## Credenciais

| Estado | Detectores | Achados | Erros |
|---|---|---|---|
| PASS | Regex e Gitleaks | 0 | 0 |

Os dados originais estão em `secrets.json`.

## Medição independente

Comandos executados na raiz do checkout com `PHASE_ENGINE` e `SDD_MUTATION_FIXTURE_ROOT` ausentes. O caller registrou TEST_CMD verde, sem um bloco confiável `sdd:review-suite`. A suíte foi executada diretamente. Os Checks dependem de fixtures, Git, subprocessos e artefatos da execução. As duas invocações executaram todas as células. A segunda, com `--review` e sem insumos atestados para reúso, emitiu as provas abaixo.

```bash
unset PHASE_ENGINE SDD_MUTATION_FIXTURE_ROOT
tests/run-all.sh
/home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md
/home/joruge/.wt/sdd-runtime-l7d-20261220/tests/check-checkpoint.sh --green docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/checkpoint.md --review 20261220-l7d-execucao-coordenacao-retomada
```

Na execução direta, `suite.rc` e `suite.log` registraram rc 0, 23 etapas, `suite green` e 1040 âncoras de mutação válidas. `checks.rc` e `checks-evidence.rc` registraram rc 0, com onze células verdes em cada execução. `checks.log` e `checks-evidence.log` preservam as saídas independentes.

| Check | Decisão | Esperado e observado | rc da célula |
|---|---|---|---|
| I1 | Executado integralmente | `1 1 1 1 1 1 1 1` | 0 |
| I2 | Executado integralmente | `1 1 1` | 0 |
| I3 | Executado integralmente | `1 1 1 1` | 0 |
| I4 | Executado integralmente | `1 1 1` | 0 |
| I5 | Executado integralmente | `1 1` | 0 |
| I6 | Executado integralmente | `1 1` | 0 |
| I7 | Executado integralmente | `1 1 1` | 0 |
| F1 | Executado integralmente | `0 1 1 1 1 1 1` | 0 |
| R1 | Executado integralmente | `0 1 1 1 1 1 1 1` | 0 |
| R2 | Executado integralmente | `1 1 1 1 1` | 0 |
| R3 | Executado integralmente | `1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I1","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1 1 1 1","got":"1 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I2","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I3","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I4","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I5","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I6","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"I7","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"F1","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1","got":"0 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R1","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1 1 1","got":"0 1 1 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R2","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261220-l7d-execucao-coordenacao-retomada","id":"R3","head":"9b00b25c924475bffb9f6886c830a61321b34e77","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

## O que fechou da rodada anterior

1. **Posse após PR, MEDIUM da r3.** O commit `76aeedcbcaf8628c534e931f2e16bdf83511d65a` faz o aviso compartilhado por primeira tentativa e retry exigir que `sdd checkout-owner` imprima `CHECKOUT-FREE` no worktree. Os dois pontos de impressão estão em `bin/sdd:11973` e `:12102`. O manual traz a confirmação na receita de espera por PID e na orientação pós-PR em `docs/failure-modes.md:899–900` e `:1230–1231`. As duas asserções de autonomia ficaram vermelhas na referência e verdes após a correção. Os controles de teto e PR bloqueado preservam a ausência do aviso. A prova de posse da r3 registrou o worker encerrado, um descendente vivo, `CHECKOUT-OWNER` com rc 0 enquanto havia posse, recusa concorrente com rc 75 e `CHECKOUT-FREE` após a saída do descendente. O helper de coordenação e a função de consulta permanecem iguais ao da prova.
2. **Exclusividade de no-work, LOW da r3.** O mesmo commit retira “a única que para a linha” em `.claude/rules/anatomia-do-agente.md:626` e mantém a condição específica de `no_work_escalation`. `bin/sdd:11636` e `:12269` continuam demonstrando que um handoff bloqueado também interrompe a admissão. A nota de R3 e a linha I4/R3 de `45-docs.md:51` apontam ao commit e à confirmação do estado final.

## Disposições da revisão externa

O inventário `../r4-findings.jsonl` contém dois registros de review. Os corpos foram conferidos como evidência.

review-disposition review 6442738944 dd83ad8c958f6a14ca0f7583e080bf8a84ada92b e85a383ba8fee728cc31cd2dd19bb810880461bb A mensagem registra exclusivamente o esgotamento da cota do solicitante para avaliar o commit associado.

review-disposition review 6442930262 0b7ffb15c3075bb37286e08a7c9aeae41ec421b7 76aeedcbcaf8628c534e931f2e16bdf83511d65a O aviso nos dois caminhos e o manual exigem CHECKOUT-FREE após a espera pelo runner, como confirmam a prova de posse e as duas asserções de autonomia. A regra de no-work retira a exclusividade indevida e preserva a condição de parada antes da sessão, em conformidade com as portas de handoff bloqueado.

## Achados novos

| # | Severidade | Evidência e efeito | Local |
|---|---|---|---|
| 1 | MEDIUM | A célula R3 imprime `1` com o arquivo da regra ausente porque `! grep` aceita também o erro de leitura, e imprime `1` com os dois marcadores do manual trocados para `CHECKOUT-OWNER` porque a busca encontra a introdução genérica. O log `r3-check-document-controls.log` preserva os dois falsos verdes, o controle nominal e a volta da alegação antiga, que dá rc 1. Os textos e o aviso entregues no SHA têm os marcadores corretos. | `checkpoint.md:20` |
| 2 | MEDIUM | O recibo atribui ao gate de QA a suíte “sobre o commit verificado”. A atualização fez esse termo apontar a `b6551ce9c43663bbfb6ad9827e5750a4bb4b46a5`, que as evidências associam à suíte e aos Checks executados diretamente. O handoff de QA registra `5466ce763f9b73261908774a1f0563f15eb2c1a6`. A divergência é de atribuição da medição. | `50-pr.md:14` |

O primeiro achado é um ponto cego de sensor da passada 6.11, que não altera a nota por si só. Ele incide sobre a prova do reparo nesta missão. O segundo é uma divergência de documentação introduzida pela mudança de referente em `verified_head:`, embora a frase tenha sido preservada da versão anterior.

## Validação do recibo

O PR #627 respondeu `OPEN`, base `main` e head `9b00b25c924475bffb9f6886c830a61321b34e77`. O commit registrado no recibo, `b6551ce9c43663bbfb6ad9827e5750a4bb4b46a5`, é ancestral do head publicado. Entre eles mudou somente `50-pr.md`, caso aceito pela regra de caminhos de `gate_PR` em `bin/sdd:3090–3130`. O comando de projeção histórico está associado a esse mesmo SHA e à base `2703f7fac307f27d73427fafb745ccc69161e73b`, com 78 entradas, zero fora do alvo e zero números duplicados. `pr-receipt.log` preserva a conferência e os códigos de saída históricos. A janela de verificação do recibo e a medição independente desta rodada usam SHAs diferentes. `final-state.log` confirma a árvore limpa e o mesmo PR aberto no head após o término das medições.

## Incrementos de conserto (R<n>)

Proposta de um único R4 para os dois ajustes. A reprodução de documentação deve exigir a linha positiva de no-work e `CHECKOUT-FREE` nas duas instruções específicas, com os controles de regra ausente, alegação antiga e marcador errado em vermelho. A conferência do recibo deve rastrear cada medição ao SHA e à origem registrada em seu log. A autorização desta rodada abrange o relatório externo ao checkout.

## Mitigações de `risk_links: v1`

| Plano | Cobertura conferida na composição do Check |
|---|---|
| I1, linha 217 | I1, F1 e R1 cobrem derivação, fase forçada, Jira ligado e desligado, controle sem handoff, recusa ordinária e bloqueio declarado pela sessão. |
| I2, linha 218 | I2 e R1 ligam a receita do guia aos controles de `check-hat.sh` para processos separados, redirecionamento, alteração rastreada e arquivo novo preservados. |
| I3, linha 219 | I3 e R1 usam asserções de `check-dry-run.sh` de ordem no journal, subtotal medido, origem desconhecida e controles de stream encerrado e árvore suja. |
| I4, linha 220 | I4 e as quatro asserções de autonomia medem a volta a PLAN em ambos os caminhos, teto e PR bloqueado. A prova de posse confirma o motivo da instrução acrescentada por R3. |
| I5, linha 221 | I5 e R1 comparam resposta afirmativa e negativa, base e branch lateral, ponto de aprovação, pais e artefatos do commit. |
| I6, linha 222 | I6 e R1 medem refs locais, atraso de conteúdo em stdout e atraso comportamental em stderr, no caso com dois caminhos no mesmo commit. |
| I7, linha 223 | I7 e R1 comparam checkout principal e ligado, ausência e pasta vazia, boot bill e o resumo com uma sessão, dois turnos e uma recusa. |

## Cobertura do delta

| Superfície | Prova |
|---|---|
| `bin/sdd` e `tests/check-autonomy.sh` | Mensagem única consumida pelos dois caminhos de PR e um teste com quatro cenários que lê sua posição. O diff funcional atualiza a string consumida por essas duas chamadas. |
| `docs/failure-modes.md` e `.claude/rules/anatomia-do-agente.md` | Conferência com a implementação de posse e as portas de admissão, corroborada pelo verificador de prosa. |
| `checkpoint.md` | As onze células medidas sem reúso, com controles adversos adicionais sobre a parte documental de R3. |
| `40-review-r3.md`, `45-docs.md`, `50-pr.md` e `checkpoint-notas.md` | Leitura do histórico contra os registros de suíte, Checks, PR e execução. Os marcadores da r3 são processados pelo leitor de evidência e foram tratados como contrato, inclusive a ordem, round e SHA dos dez registros. |

A varredura do delta achou os dois consumidores de `pr_recheck_notice` e os quatro de `pr_recheck_shape`, sem símbolos adicionados ou órfãos. `git diff --check` apontou uma linha vazia no fim do registro histórico `40-review-r3.md:118`, observação de forma sem efeito na nota. As alterações são uma string de aviso, uma expressão de asserção, uma célula e registros da missão. A alteração de produção é a string estática no aviso compartilhado do runner. A sintaxe Bash passou nos scripts envolvidos em `syntax.log`.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O aviso compartilhado cobre as duas passagens pelo gate de PR e preserva o fluxo existente. |
| Type Safety | A | A mudança mantém o aviso como texto e preserva os formatos das asserções, dos vetores e dos códigos de saída. |
| Error Handling | A | Os controles preservaram as saídas de PR bloqueado e de teto, e o aviso exige confirmação explícita de que o checkout está livre. |
| Security | A | Regex e Gitleaks examinaram o delta de nove arquivos e registraram zero achados e zero erros. |
| Performance | A | O custo do aviso permanece limitado à expansão de uma string compartilhada pelo runner. |
| Test Coverage | A | A suíte independente passou em 23 etapas e os onze Checks coincidiram com o esperado, com o ponto cego documental de R3 reproduzido em controles separados. |
| Documentation | B | O manual e a regra de no-work refletem o runner, e o recibo atribui ao gate de QA o teste independente em `b6551ce9`. |
| **Overall** | **B** | Os dois achados da r3 foram corrigidos, e a rodada encontrou um falso verde no Check R3 e uma atribuição incorreta no recibo. |

### Recommended Actions

**Must Fix (CRITICAL)**

_Nenhuma._

**Should Fix (HIGH)**

_Nenhuma._

**Consider Fixing (MEDIUM/LOW)**

- Endurecer a célula R3 contra as duas regressões reproduzidas e ajustar a atribuição no recibo.

**Deferred (form)**

- Linha vazia ao final de `40-review-r3.md:118`.

**Outside scope (tracker)**

_Nenhum._

_Cost footprint: codereview 2.30.6, um agente de revisão de arquivos e duas passagens de verificação de prosa (gpt-6.1-terra), primeira verificação de prosa incompleta com complementação dirigida, conferência cruzada e varredura inline, uma execução de TEST_CMD, dois replays integrais do checkpoint e quatro controles documentais em fixture._

## Prova de R4

O controle nominal mantém a orientação correta. As quatro variações verificam a ausência da regra,
o marcador incorreto nas duas orientações separadamente e a descrição antiga de no-work. A última
asserção confere a atribuição da medição ao commit do recibo.

```python
# BEGIN REVIEW R4
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root=Path.cwd()
mission=root/"docs/handoffs/20261220-l7d-execucao-coordenacao-retomada"
r3=next(line for line in (mission/"checkpoint.md").read_text().splitlines() if line.startswith("| R3 |"))
command=r3.split("`")[1]
prefix="bash tests/check-autonomy.sh >/dev/null && "
assert command.startswith(prefix)
command=command.removeprefix(prefix)
manual_path=Path("docs/failure-modes.md")
rule_path=Path(".claude/rules/anatomia-do-agente.md")
manual=(root/manual_path).read_text()
rule=(root/rule_path).read_text()

def replace_once(text, old, new):
    assert text.count(old)==1, old
    return text.replace(old,new,1)

def probe(manual_text, rule_text):
    with tempfile.TemporaryDirectory(prefix="sdd-r4-docs-") as name:
        scratch=Path(name)
        for path, content in ((manual_path,manual_text),(rule_path,rule_text)):
            if content is None:
                continue
            output=scratch/path
            output.parent.mkdir(parents=True,exist_ok=True)
            output.write_text(content)
        result=subprocess.run(["bash","-c",command],cwd=scratch,capture_output=True,text=True,timeout=10)
        return result.returncode==0 and result.stdout.strip()=="1"

ordinal_prefix='(`kind: "no-work"`) — para a linha'
old_ordinal='(`kind: "no-work"`) — a única que para a linha'
bad_detached=replace_once(manual,"Wait for it to report `CHECKOUT-FREE`","Wait for it to report `CHECKOUT-OWNER`")
bad_post_pr=replace_once(manual,"and wait for `CHECKOUT-FREE`","and wait for `CHECKOUT-OWNER`")
bad_post_pr_command=replace_once(manual,"Run `sdd checkout-owner` from that worktree","Check ownership from that worktree")
bad_detached_command=replace_once(
    manual, "Run `sdd checkout-owner` in that worktree. ", ""
)
receipt=(mission/"50-pr.md").read_text()
verified=re.search(r"^verified_head: ([a-f0-9]{40})$",receipt,re.M)
assert verified
declared=verified.group(1)

def receipt_ok(text):
    verified=re.search(r"^verified_head: ([a-f0-9]{40})$",text,re.M)
    if not verified:
        return False
    head=verified.group(1)
    notes=(mission/"checkpoint-notas.md").read_text()
    measured=re.findall(r"Suíte de publicação de 23 etapas e onze Checks aprovados no SHA `([a-f0-9]{40})`\.",notes)
    if head not in measured:
        return False
    return (
        f"tests/run-all.sh e os onze Checks retornaram rc 0 no head {head}" in text
        and f"Suíte de 23 etapas e onze Checks verdes no commit `{head}`" in text
        and "passou no gate de QA do runner sobre o commit verificado" not in text
    )

other="5466ce763f9b73261908774a1f0563f15eb2c1a6"
assert declared!=other
if sys.argv[1:] == ["--command-boundaries"]:
    bad_detached_executable=replace_once(
        manual, "Run `sdd checkout-owner` in that worktree.",
        "Run `echo checkout-owner` in that worktree."
    )
    bad_post_pr_subcommand=replace_once(
        manual, "Run `sdd checkout-owner` from that worktree",
        "Run `sdd checkout-owner-disabled` from that worktree"
    )
    print(int(not probe(bad_detached_executable,rule)),
          int(not probe(bad_post_pr_subcommand,rule)))
else:
    print(*(int(value) for value in (
        probe(manual,rule),
        not probe(manual,None),
        not probe(bad_detached,rule),
        not probe(bad_post_pr,rule),
        not probe(manual,replace_once(rule,ordinal_prefix,old_ordinal)),
        receipt_ok(receipt),
        not probe(bad_post_pr_command,rule),
        not probe(bad_detached_command,rule),
        not receipt_ok(receipt.replace(declared,other)),
    )))
# END REVIEW R4
```
