---
missao: 20261216-l6i-preserva-achados-qa
titulo: A QA reabre e o achado do handoff refutado chega inteiro ao PR
data: 2026-12-16
versao:
branch: codex/l6i-preserva-achados-qa
aprovacao: humano-2026-12-16
risk_links: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6i
---

# Missão — A QA reabre e o achado do handoff refutado chega inteiro ao PR

## Problema (Gemba)

A receita de `agents/sdd-qa.md:81` manda remover `qa: skipped` e apagar o handoff bloqueado. No `magic_tutor`, o commit `74c5610` seguiu essa receita. A árvore perdeu o `30-handoff-qa.md` de 133 linhas. No pai do commit, as linhas 129–131 desse arquivo contêm um único achado `- kit:` cuja explicação ocupa três linhas. O publisher lê os handoffs da árvore atual, e sua instrução em `agents/sdd-publisher.md:116` ainda pede uma linha por achado. Esse é o item da L6i na fila canônica. [Issue #396](https://github.com/j0ruge/sdd_agents/issues/396)

## Métrica

No mesmo cenário funcional, um achado multilinha entra no handoff bloqueado. Depois da recuperação, há um arquivo rastreado idêntico ao original, a QA aceita nova prova e a fase chega a `REVIEW`. Com as demais condições do PR satisfeitas, omitir o achado retém a fase em `PR` com a razão `0 of the 1 kit:`. Copiar o item com todas as continuações produz texto idêntico ao do arquivo e permite `DONE`.

## Resultado esperado

O humano consegue corrigir a declaração, preservar a evidência e retomar a missão no alvo em um commit. A QA lê a nova prova pelo caminho habitual. Ao preparar o PR, o publisher encontra o achado na própria missão e leva a explicação completa a quem fará a triagem.

## Fora de escopo

Migração retroativa do `magic_tutor`, escrita no repositório do kit a partir de um alvo, novo comando de recuperação e alteração dos critérios de `gate_QA` ou `gate_PR`. O catálogo integral de mutação fica para o fechamento da campanha `20261117-zerar-as-issues`.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas | ✅ | Destino do handoff e conteúdo do PR decididos abaixo. |
| b | Kaizen e DDD | ✅ | K1–K8 endereçados e DDD justificado abaixo. |
| c | Autocontenção | ✅ | Revisão por leitura dos três rascunhos. I1 identifica a receita, a preparação do alvo de teste, a prova nas duas portas e os donos. |
| d | Check executável vermelho no HEAD e vínculos de riscos válidos | ✅ | `--check`, `--red` e `--risks` terminaram com rc 0. I1 imprimiu `0 0` na base `6d25bdf4` e espera `0 1`. O caso histórico e uma fixture reproduziram a remoção do item completo. |
| e | Versão | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR decidida | ✅ | `none`. A recuperação usa a convenção de handoffs e as portas existentes. A alteração da receita é local e reversível. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Conferidos o commit do alvo, o item anterior à remoção e os leitores do kit. |
| K2 | Métrica | ✅ | Identidade do arquivo e do item no PR, mais o avanço das fases. |
| K3 | Desperdícios | ✅ | Um movimento local conserva também os achados sem marcador. |
| K4 | Fatiamento | ✅ | I1 entrega e prova a recuperação de ponta a ponta. |
| K5 | Check por artefato | ✅ | O teste examina a árvore commitada, a saída do runner e o corpo de PR da fixture. |
| K6 | Jidoka | ✅ | Colisão no destino interrompe a recuperação. Perda da continuação, QA presa ou PR aceito com o achado ausente reprova I1. |
| K7 | SDCA | ✅ | Receita, instrução do publisher e suíte funcional passam a descrever a mesma jornada. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registrará o antes/depois medido em I1 com o ID da missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. A mudança usa o handoff, o achado e o corpo de PR já reconhecidos pelo kit.

## Decisões do grill (não re-litigar)

1. Question 2e303428c6a3426db7ed6196f16bfa58
   - question: Como a recuperação deve preservar os achados quando a QA refuta \`qa: skipped\`?&#10;&#10;A) Mover o handoff bloqueado inteiro com \`git mv\` para \`29-qa-refutada-&lt;sha&gt;.md\` na mesma missão, remover \`qa: skipped\` e commitar as duas mudanças juntas. Recomendo esta opção. Em \`74c5610\`, a remoção do handoff tirou da árvore 133 linhas, incluindo um achado \`kit:\` com continuação. O prefixo \`29-\` mantém esse registro ao alcance do publisher e da contagem do PR. O caminho \`30-handoff-qa.md\` fica livre para a nova QA.&#10;&#10;B) Copiar apenas a seção de achados fora de escopo para um handoff rastreado com prefixo \`29-\` e remover o \`30-handoff-qa.md\` no mesmo commit. A QA também reabre e o PR continua cobrando o achado, mas a recuperação passa a depender de copiar a seção inteira, inclusive as linhas de continuação.
   - answer: (other: A) Mover o handoff bloqueado inteiro com \`git mv\` para \`29-qa-refutada-&lt;sha&gt;.md\` na mesma missão, remover \`qa: skipped\` e commitar as duas mudanças juntas. Recomendo esta opção. Em \`74c5610\`, a remoção do handoff tirou da árvore 133 linhas, incluindo um achado \`kit:\` com continuação. O prefixo \`29-\` mantém esse registro ao alcance do publisher e da contagem do PR. O caminho \`30-handoff-qa.md\` fica livre para a nova QA.)

2. Question 9222fd70ff3f4979acd4ff85190ada1e
   - question: No corpo do PR, como o publisher deve levar um achado \`- kit:\` cuja descrição continua na linha seguinte, como ocorreu em \`74c5610\`?&#10;&#10;A) Copiar o item completo, incluindo a continuação. Recomendo esta opção para que o leitor do PR receba o achado inteiro. O teste funcional compara o texto com o item arquivado. O gate de PR continua contando uma ocorrência por marcador \`- kit:\`.&#10;&#10;B) Copiar apenas a linha que começa com \`- kit:\`, como o publisher orienta hoje. O texto completo continua disponível no handoff \`29-\`, mas o leitor precisa abri-lo para ler a continuação.
   - answer: (other: A) Copiar o item completo, incluindo a continuação. Recomendo esta opção para que o leitor do PR receba o achado inteiro. O teste funcional compara o texto com o item arquivado. O gate de PR continua contando uma ocorrência por marcador \`- kit:\`.)

## Pendências para o humano

Nenhuma decisão de produto em aberto. O aceite regular do SDD ocorre depois da materialização e da verificação do critério d.
