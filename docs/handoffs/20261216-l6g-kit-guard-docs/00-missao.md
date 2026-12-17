---
missao: 20261216-l6g-kit-guard-docs
titulo: A corrida do alvo continua após uma integração externa comprovada de documentação
data: 2026-12-16
versao:
branch: codex/l6g-kit-guard-docs
aprovacao: humano-2026-12-16
risk_links: v1
adr: docs/adr/0031-kit-guard-external-docs-fast-forward.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6g
---

# Missão — A corrida do alvo continua após uma integração externa comprovada de documentação

## Problema (Gemba)

O item L6g da fila canônica corresponde à [issue #311](https://github.com/j0ruge/sdd_agents/issues/311). O `TODO.md:184` registra duas paradas na corrida do lighthouse após o operador integrar os PRs #246 e #254 no checkout do kit. O reflog registrou `merge origin/main: Fast-forward`. O guardião atual trata qualquer divergência entre as amostras como motivo para parar. Com os pares de SHAs reais dos dois PRs e amostras limpas, a função atual armou `KIT_TOUCHED_WHY` nos dois casos.

Existe também uma parada correta no mesmo mecanismo. Às 00:22:02 de 16/12, a QA de `20261215-setor-vira-localidade` registrou `KIT-TOUCHED` com `6bc180ff|true` nas duas pontas. A linha `BLOCKED` identificou nova edição do conteúdo de `docs/superpowers/campaigns/20261117-zerar-as-issues/journal.md`. O sinal que detectou a edição foi a comparação da árvore suja.

## Métrica

Para cada integração que satisfaz a ADR, exatamente um aviso no `pipeline.log` do alvo, zero escaladas `kit-touched` e continuação observável da corrida. Para cada controle de bloqueio, uma divergência comprovadamente exercitada, registro `KIT-TOUCHED`, `kind: kit-touched` e rc 3 na porta exercitada. O controle do diário deve identificar o caminho mesmo quando SHA e indicador de sujeira são idênticos nas duas pontas.

## Resultado esperado

O operador consegue identificar a fase e os SHAs da integração que o guardião admitiu. O guardião conserva a evidência de edições locais, movimentos da sessão e alterações intermediárias de comportamento. Quando os dados disponíveis admitem mais de uma explicação, a corrida para pelo mecanismo existente. A raiz canônica da campanha serve somente como fonte de leitura.

## Fora de escopo

Outros lotes, política de `kit behind`, roteamento do diário da campanha, mudanças na guarda do chapéu, redefinição do eixo `kit_rev`, novo evento do ledger e nova opção de configuração. O catálogo integral de mutação e seu carimbo ficam para o fechamento da campanha por decisão do dono. A baixa definitiva da issue e da catraca segue o pós-merge da campanha.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill encerrado | ✅ | Três escolhas recebidas pelo relay e registradas abaixo. |
| b | Kaizen e DDD | ✅ | K1–K8 com responsáveis definidos. DDD justificado abaixo. |
| c | Autocontenção | ✅ | O plano identifica as funções, o fixture, o grafo Git, as observações por regime, as quatro portas e os comandos para executar I1. |
| d | Check vermelho e riscos vinculados | ✅ | Arquivos materializados em `0c17e6a5ecbc2306d5a6fc15bb21638878e5aa73`. `--check`, `--risks-required` e `--red` passaram. I1 imprimiu `0 0` para o alvo `0 1`. |
| e | Versão | ✅ | `JIRA_ENABLED=false`. |
| f | ADR alocada | ✅ | `docs/adr/0031-kit-guard-external-docs-fast-forward.md` está proposta e passou em `sdd adr check --phase plan`. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Dois históricos Git, duas classificações pelo código atual e log do incidente do diário. |
| K2 | Métrica | ✅ | Aviso único, continuação e zero escaladas no positivo. Parada identificável nos controles. |
| K3 | Desperdício | ✅ | Reaproveitar a fotografia da sujeira, o journal, a escalada e o fixture de autonomia. |
| K4 | Incremento | ✅ | Um commit entrega e prova a exceção completa. |
| K5 | Artefato | ✅ | O sensor examina resultado da corrida, journal e ledger. |
| K6 | Jidoka | ✅ | Prova parcial devolve a divergência ao bloqueio atual. |
| K7 | Padrão | ✅ | ADR, sensor de autonomia e atualização do modo de falha. |
| K8 | Registro | ✅ | DOCS registra no `KAIZEN_LOG.md` os números efetivamente medidos antes e depois, citando a missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. A ADR decide a evidência operacional necessária para uma exceção dentro do guardião existente. O vocabulário, o formato do ledger e a fronteira entre kit e alvo já existem.

## Decisões do grill (não re-litigar)

1. Question ac6b7ef353d745e39b7e845a9b18ff25
   - question: Que prova de integração externa a ADR do L6g deve exigir para a corrida continuar com um aviso no journal?&#10;&#10;A) Recomendada. Aceitar uma única entrada nova no reflog do kit que registre um merge fast-forward externo, como o \`merge origin/main: Fast-forward\` observado. A entrada deve ligar o HEAD inicial ao final e pode trazer vários commits. Esse recorte cobre o incidente e mantém o bloqueio se houver outra movimentação na mesma janela.&#10;&#10;B) Aceitar também uma sequência de fast-forwards externos na mesma janela, desde que o guardião comprove a origem e o intervalo de cada avanço.&#10;&#10;Nas duas opções, uma alteração em \`bin\`, \`agents\`, \`templates\` ou \`config\` em qualquer commit do intervalo mantém o bloqueio, mesmo que seja revertida depois. O bloqueio também vale para reflog ilegível ou ambíguo, movimentação com o rótulo da sessão e mudança na sujeira do kit, inclusive nova edição de um diário já sujo.
   - answer: (other: Recomendada. Aceitar uma única entrada nova no reflog do kit que registre um merge fast-forward externo, como o \`merge origin/main: Fast-forward\` observado. A entrada deve ligar o HEAD inicial ao final e pode trazer vários commits. Esse recorte cobre o incidente e mantém o bloqueio se houver outra movimentação na mesma janela.)

2. Question 4b01236c148f4833a0569fa40f4f8665
   - question: Quais caminhos podem mudar nesse único fast-forward para que o guardião registre o aviso e a corrida continue?&#10;&#10;A) Recomendada. Restringir a exceção a \`docs/\`, \`TODO.md\` e \`tests/health-baseline.txt\`. Esses caminhos cobrem os PRs #246 e #254. Uma mudança em \`tests/check-autonomy.sh\`, por exemplo, continua bloqueando. A ADR mantém \`KIT\_BEHAVIOR\_PATHS\` como veto em todo o intervalo.&#10;&#10;B) Seguir o critério mais amplo escrito no TODO. Qualquer caminho fora de \`KIT\_BEHAVIOR\_PATHS\` pode gerar aviso, inclusive \`tests/check-autonomy.sh\` e \`commands/\`, se todas as demais condições do guardião forem satisfeitas.
   - answer: (other: Recomendada. Restringir a exceção a \`docs/\`, \`TODO.md\` e \`tests/health-baseline.txt\`. Esses caminhos cobrem os PRs #246 e #254. Uma mudança em \`tests/check-autonomy.sh\`, por exemplo, continua bloqueando. A ADR mantém \`KIT\_BEHAVIOR\_PATHS\` como veto em todo o intervalo.)

3. Question b6120af4236d4431b93acbe7e79d352f
   - question: Como a ADR deve tratar um merge de sincronização dentro do histórico trazido pelo fast-forward?&#10;&#10;Conferi os dois PRs. Em ambos, a branch de documentação recebeu um merge da \`main\` antes da integração. No #246, comparar \`37982733\` só com o primeiro pai aponta mudanças em \`bin/sdd\` e \`agents/\` que já estavam na base. Compará-lo com o pai vindo da \`main\` mostra que a diferença se restringe aos caminhos autorizados. O #254 tem o mesmo padrão.&#10;&#10;A) Recomendada. Reconhecer essa sincronização quando o pai trazido da \`main\` já era ancestral do HEAD inicial e o resultado do merge coincide com esse pai em todos os caminhos fora da lista autorizada. Examinar também os commits laterais e cada avanço da linha principal. Assim, uma edição de \`bin/sdd\` feita e revertida na branch continua bloqueando, e os dois PRs observados podem gerar aviso.&#10;&#10;B) Bloquear sempre que um merge interno diferir do primeiro pai fora da lista autorizada. A prova é mais simples, mas os históricos reais de #246 e #254 continuam bloqueando a corrida.
   - answer: (other: Recomendada. Reconhecer essa sincronização quando o pai trazido da \`main\` já era ancestral do HEAD inicial e o resultado do merge coincide com esse pai em todos os caminhos fora da lista autorizada. Examinar também os commits laterais e cada avanço da linha principal. Assim, uma edição de \`bin/sdd\` feita e revertida na branch continua bloqueando, e os dois PRs observados podem gerar aviso.)

## Pendências para o humano

Nenhuma escolha de desenho em aberto. O aceite regular ocorre após a alocação da ADR e a repetição dos sensores no rascunho materializado. O corpo do PR deve expor as três escolhas para o dono da campanha.
