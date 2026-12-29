---
missao: <YYYYMMDD>-<slug>
titulo: <uma linha — o que o usuário ganha quando isto estiver pronto>
data: <YYYY-MM-DD>
versao: <ex.: 0.7.0 — obrigatório quando JIRA_ENABLED=true; confirmado pelo humano no planejamento>
branch: <nome da branch de trabalho — sdd approve/run/retry faz checkout dela, criando-a da atual se não existir; placeholder entre <> = não troca nada, e só vale com JIRA_ENABLED=true (sem Jira o gate_PLAN exige um nome real)>
aprovacao: <auto | humano-YYYY-MM-DD>
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: <none | TBD | caminho de ADR ou lista de caminhos separados por vírgulas — aloque o primeiro com `sdd adr new --slug <s> --spec <este arquivo>`; sob ADR_CHECK=block o gate de PLAN recusa vazio, TBD e este placeholder>
ddd: <aplicado | n/a>
qa: <vazio, ou skipped quando o grill decide que o diff não chega ao usuário — só o literal skipped desvia a rota da QA; a justificativa vai nas Decisões do grill>
kaizen_log: <vazio, ou skipped quando o K8 é ✗ com o humano — só o literal skipped dispensa a entrada do KAIZEN_LOG.md>
campaign: <vazio, ou o id da campanha a que esta missão pertence>
lot: <vazio, ou o lote dela na campanha: L<n>>
---

# Missão — <título>

> Escrito pelo `sdd-planner` com o humano presente. É a única fonte da **intenção**; o `01-plano.md`
> é a fonte do **como**. Toda sessão headless começa lendo estes dois.

## Problema (Gemba)

<O que está acontecendo hoje, verificado no repo/produto — não suposto. Cite arquivo:linha,
comportamento observado, print de erro. Se você não foi olhar, não escreva aqui.>

## Métrica

<Como saberemos que resolveu, em número ou em fato binário verificável. Ex.: "spinner aparece em
<200ms em 3 jornadas medidas" / "0 ocorrências de text-[10px] no componente".>

## Resultado esperado

<O estado do mundo depois da missão, em 3–5 linhas. Escreva para alguém que não participou do grill.>

## Fora de escopo

<O que deliberadamente NÃO será feito nesta missão, e para onde foi (TODO.md, missão futura).>

## Gate PLAN-AUTO

Preenchido pelo `sdd-planner` **com evidência**. Todos ✅ → `aprovacao` fica vazio do mesmo jeito: o
humano lê o plano no passo de aceite do `/sdd-plan` e aprova com `sdd approve`. O `auto` só entra
quando o humano o pediu no grill, e aí o pipeline segue sozinho até o PR (ADR 0018 §3 do kit sdd).
Qualquer ✗ → `aprovacao` fica vazio e o runner para pedindo aprovação humana explícita, nomeando o critério.

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas (🚩 vazia ou itens deferidos com dono) | <✅/✗> | <onde ver> |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | <✅/✗> | <seção abaixo> |
| c | Plano passa no teste de autocontenção (sessão nova só com 00/01/checkpoint executa) | <✅/✗> | <como foi testado> |
| d | Todo incremento do `checkpoint.md` tem Check executável (comando → esperado), vermelho no HEAD pelo `tests/check-checkpoint.sh --red` do kit | <✅/✗> | <contagem, rc do `--red` e rc de `tests/check-checkpoint.sh --risks <pasta-da-missão>`> |
| e | `versao:` confirmada pelo humano (ou `JIRA_ENABLED=false`) | <✅/✗> | <valor / n/a> |
| f | `adr:` registra um ou mais caminhos de ADR, ou o literal `none` | <✅/✗> | <quais ADRs, ou por que `none`> |

Para cada ADR adicional, use `sdd adr new --slug <s>`, preencha o `Spec:` com o caminho
deste arquivo e acrescente o caminho do ADR ao campo `adr:`, separado por vírgula.

## Checklist kaizen (`kaizen-software`)

> O K8 desta tabela é prosa: quem dispensa a entrada do KAIZEN_LOG.md é só o literal kaizen_log: skipped no frontmatter, decidido com o humano no grill.

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | <✅/✗> | |
| K2 | Problema declarado com métrica | <✅/✗> | |
| K3 | Desperdícios identificados e cortados | <✅/✗> | |
| K4 | Fatiamento incremental, cada fatia verificável | <✅/✗> | |
| K5 | Check por artefato (rótulo ≠ artefato) | <✅/✗> | |
| K6 | Jidoka — o que para a linha está definido | <✅/✗> | |
| K7 | SDCA — a melhoria vira padrão (doc/rule/teste) | <✅/✗> | |
| K8 | Registro no KAIZEN_LOG | <✅/✗> | |

## Checklist DDD (`ddd`) — condicional

> Acionado **só** quando a missão toca modelagem de domínio/arquitetura (aggregates, bounded
> contexts, eventos, entidades novas, contratos entre módulos). Missão mecânica/visual/trivial →
> marque `n/a — sem toque de domínio` com uma linha de justificativa. Em dúvida, acione.

<`n/a — sem toque de domínio: <justificativa em 1 linha>` OU a tabela D1–D6 preenchida>

## Decisões do grill (não re-litigar)

1. <decisão + porquê em uma linha>
   - answer: <(recommended), ou (other: <a opção escolhida>); uma linha por resposta>

## Pendências para o humano

<Vazio, ou itens que exigem julgamento humano genuíno. Não bloqueiam o pipeline: viram seção do PR.>
