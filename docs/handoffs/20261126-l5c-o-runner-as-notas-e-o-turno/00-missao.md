---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
titulo: O runner verifica as notas, os Checks concluídos e o TODO da mescla que será publicada
data: 2026-11-26
versao:
branch: fix/l5c-o-runner-as-notas-e-o-turno
aprovacao: humano-2026-11-30
adr: docs/adr/0028-review-checks-and-projected-merge.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L5c
---

# Missão — O runner, as notas, o plano e o turno

## Limite de verificação

Inspecionar e verificar defensivamente com provas positivas e testes normais. Não produzir exploits ou reproduções de vulnerabilidades. O preflight, a suíte, as permissões e o recibo continuam obrigatórios. Não executar sdd health enquanto houver issues abertas.

## Problema (Gemba)

A revisão de 30/11/2026 encontrou o L5b integrado. O PR #529 entrou em `d69b7e1b` e a limpeza do PR #531 entrou em `8419a3ec`, HEAD desta branch. O commit `f7b8071` já dá ao worker um teste que distingue critério ausente de árvore suja. Em `8419a3ec`, porém, os três leitores do worker ainda admitem uma linha de critério depois do fim da tabela. No runner, `gate_REVIEW` ainda usa a contagem de linhas para decidir se há tabela e pode aceitar uma rodada parcial. O primeiro incremento conserva a prova que o L5b entregou e cobre essas duas lacunas.

Os outros sete achados também continuam abertos. A REVIEW não relê os Checks `done`. O publisher verifica o HEAD antes de publicar e pode deixar passar um TODO inválido na mescla. O approve pode concluir com alterações externas sem diagnóstico. Uma mitigação pode chegar à REVIEW sem incremento que a prove. Duas regras de Bash faltam no turno comum. O planner ainda exige nomes de skills que podem faltar na sessão. O plano identifica a fonte e o incremento de cada achado.

## Métrica

- Cada um dos nove achados recebe uma disposição individual, uma asserção que distingue defeito de correção e o SHA alcançável que entrega a correção. A cobertura herdada do L5b é identificada separadamente.
- A mesma rodada produz a mesma delimitação de tabela e os mesmos critérios presentes no runner e no worker. Cada programa continua aplicando sua política de notas.
- Na REVIEW, um Check concluído divergente identifica o incremento, o esperado e o obtido. Antes de publicar, uma mescla com âncora inválida ou número de item repetido produz `status: blocked` e zero pushes.
- Cada linha concluída do checkpoint tem Check verde e SHA verificável. A contagem oficial do TODO coincide com a catraca na base efetivamente medida.

## Resultado esperado

O revisor consegue explicar qual critério, Check ou mitigação impede uma nota A. O responsável pela aprovação vê quais caminhos externos exigem tratamento antes de repetir `sdd approve`. O publisher identifica os commits de base e de missão cuja mescla verificou. Os prompts entregues às fases explicam os limites de Bash, e o planner escolhe a forma de grill disponível na sessão.

## Fora de escopo

O lote contém exclusivamente os nove achados da seção L5c da campanha. `local/ci`, threads, recibos e as demais entregas do L5b só participam como pré-condições dos fixtures. A #467 pertence ao L7e. A execução headless da campanha, a revalidação pelo responsável pelo merge quando a base avançar e a limpeza pós-merge têm seus próprios donos. Este rascunho não os executa.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Decisões recebidas pelo relay e preservadas abaixo. A dependência de integração foi conferida no Git. |
| b | Checklist kaizen e DDD | ✅ | K1–K8 e D1–D6 abaixo. A entrada no KAIZEN_LOG é entrega de DOCS. |
| c | Autocontenção em sessão nova | ✅ | Leitura independente de Sol xhigh confirmou que os três arquivos identificam checkout, base, consumidores, fixture, primeiro Check e controles nominais de I1. |
| d | Check executável e vermelho no HEAD por incremento | ✅ | No HEAD 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0, a estrutura mediu oito linhas ancoradas e --red terminou rc 0 com oito Checks vermelhos pelo resultado esperado. Saída no aceite-do-plano.md. |
| e | Versão confirmada ou Jira desabilitado | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR decidido e alocado | ✅ | ADR 0028 alocado pelo comando sdd adr new. O sdd adr check --phase plan confirmou o vínculo nos dois sentidos. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Conferidos o merge, o commit do I7 do L5b, a nota de execução, os leitores atuais, os nove itens e a catraca. |
| K2 | Métrica | ✅ | Nove disposições com prova, mais os resultados observáveis por fase. |
| K3 | Desperdício | ✅ | Reutilizar o fixture limpo do L5b e a enumeração de critérios que o worker já confronta com o template. |
| K4 | Incrementos | ✅ | Oito entregas verificáveis. A medição da árvore projetada e seu uso pelo publisher têm testes e commits distintos. |
| K5 | Check por artefato | ✅ | Cada Check exige o rc da suíte e a ocorrência de suas asserções nominais. |
| K6 | Jidoka | ✅ | REVIEW identifica a linha divergente. Aprovação identifica caminhos externos. Publicação identifica o par de commits e a causa da parada. |
| K7 | Padronização | ✅ | Testes entram nas suítes existentes. Chapéus e templates incorporam o procedimento na fase que o usa. |
| K8 | Registro | ✅ | DOCS registra antes, depois, SHAs e limites em `KAIZEN_LOG.md`, citando a missão. |

## Checklist DDD (`ddd`) — condicional

| # | Aspecto | Status | Aplicação |
|---|---|---|---|
| D1 | Linguagem | ✅ | Rodada, critério, Check, incremento, missão e lote preservam o vocabulário do kit. |
| D2 | Identidade | ✅ | Nome do template identifica critério. ID do checkpoint identifica incremento. SHA identifica commit. |
| D3 | Fronteiras | ✅ | O runner decide a fase da missão. O worker decide a prontidão da campanha. Ambos consomem a rodada. |
| D4 | Invariantes | ✅ | Uma linha solta não completa uma tabela. A prova da mescla vale para o par base/HEAD medido. |
| D5 | Donos | ✅ | Planner vincula a mitigação, reviewer avalia sua suficiência, executor corrige e publisher mede antes do push. |
| D6 | Compatibilidade | ✅ | A regra de riscos se aplica ao novo formato. Os planos aprovados sob o contrato anterior continuam legíveis. |

## Decisões do grill (não re-litigar)

1. Question 98a31bc1e23e45f1b0e867435d5a4c9e
   - question: Quando o L5c deve integrar as mudanças nos leitores da tabela de notas? O L5c parte de cfed016. O plano aprovado do L5b, no commit f0ac0c9, já prevê no I7 corrigir os testes de pr-ready para que uma árvore suja não esconda a falha de um critério ausente.&#10;&#10;A) Aguardar a integração do L5b na main antes de executar o L5c (recomendada). Na base integrada, conferir o commit dos testes do I7 e usar as mesmas rodadas de revisão para provar que worker e runner encerram a tabela na primeira linha em branco e identificam um critério ausente.&#10;&#10;B) Começar pelos achados independentes do L5c enquanto o L5b roda. Deixar os dois achados da tabela para depois da integração do L5b e revalidar, na nova base, os Checks dos incrementos já concluídos.
   - answer: (other: A) Aguardar a integração do L5b na main antes de executar o L5c (recomendada). Na base integrada, conferir o commit dos testes do I7 e usar as mesmas rodadas de revisão para provar que worker e runner encerram a tabela na primeira linha em branco e identificam um critério ausente.)

2. Question 8663e8de08bb455da1ad4d06ae5d0692
   - question: Como o \`sdd approve\` deve agir quando encontra alterações fora da pasta da missão e do ADR declarado? Hoje ele limita o commit a esses dois caminhos. O Git mostra quais outros arquivos mudaram, mas não identifica quem fez cada alteração.&#10;&#10;A) Listar os caminhos externos e interromper antes de gravar a aprovação ou alterar o índice (recomendada). O responsável pode commitar à parte o que pertence ao plano e preservar o trabalho alheio antes de repetir o \`approve\`. A mesma regra vale com ou sem terminal interativo.&#10;&#10;B) Listar os caminhos e permitir que o responsável selecione explicitamente quais entram no commit de aprovação. Em execução sem terminal, interromper se houver alterações externas sem seleção explícita.
   - answer: (other: A) Listar os caminhos externos e interromper antes de gravar a aprovação ou alterar o índice (recomendada). O responsável pode commitar à parte o que pertence ao plano e preservar o trabalho alheio antes de repetir o \`approve\`. A mesma regra vale com ou sem terminal interativo.)

3. Question bd88b165146c42128d47f136a9140ffe
   - question: Em que momento o novo \`--green\` deve reexecutar os Checks das linhas \`done\`? Ele executa comandos escritos no checkpoint, e alguns rodam uma suíte inteira.&#10;&#10;A) Na REVIEW, antes de atribuir a nota de cada rodada (recomendada). Com o checkpoint da missão já inspecionado, o revisor roda \`--green\` no HEAD avaliado. Se o resultado divergir, o sensor nomeia a linha, o esperado e o obtido. O revisor registra o achado, e o executor corrige a regressão ou demonstra, no commit do R, por que a nova contagem preserva a prova anterior.&#10;&#10;B) Ao fechar cada incremento, inclusive os de fix. O executor roda \`--green\` para todas as linhas já concluídas e para a linha que está fechando. Isso localiza a primeira divergência mais cedo, ao custo de repetir os Checks anteriores a cada commit.
   - answer: (other: A) Na REVIEW, antes de atribuir a nota de cada rodada (recomendada). Com o checkpoint da missão já inspecionado, o revisor roda \`--green\` no HEAD avaliado. Se o resultado divergir, o sensor nomeia a linha, o esperado e o obtido. O revisor registra o achado, e o executor corrige a regressão ou demonstra, no commit do R, por que a nova contagem preserva a prova anterior.)

4. Question fd95850055ce4be6ae5f4bd794ceec16
   - question: Que prova o aceite deve exigir para cada mitigação de risco nos novos planos? O template atual aceita texto livre. O plano já aprovado do L5b usa esse formato, então a regra precisa preservar as missões em voo.&#10;&#10;A) Exigir o ID de um incremento e usar o Check da linha correspondente no checkpoint; para um risco adiado, exigir a missão de destino (recomendada). O PLAN-AUTO aponta a linha quando o vínculo falta ou o ID não existe. Na REVIEW, o revisor verifica se o Check realmente cobre o risco descrito. A regra passa a valer nos planos criados com o novo template.&#10;&#10;B) Exigir que a tabela de riscos também reproduza o comando e o resultado esperado do Check. O aceite compara a cópia com o checkpoint. Isso permite ler a prova inteira no plano, mas exige atualizar os dois lugares quando o Check muda. O adiamento e a compatibilidade com planos anteriores seguem a opção A.
   - answer: (other: A) Exigir o ID de um incremento e usar o Check da linha correspondente no checkpoint; para um risco adiado, exigir a missão de destino (recomendada). O PLAN-AUTO aponta a linha quando o vínculo falta ou o ID não existe. Na REVIEW, o revisor verifica se o Check realmente cobre o risco descrito. A regra passa a valer nos planos criados com o novo template.)

5. Question a9d805e82e90489ab9220410755955cf
   - question: Até que momento deve valer a prova de que o TODO continua íntegro na mescla? Hoje o publisher roda a suíte no HEAD da missão. Dois commits podem passar isoladamente e, juntos, deixar uma âncora deslocada ou dois itens com o mesmo número.&#10;&#10;A) Exigir a prova antes do push e identificar os dois commits verificados (recomendada). O publisher atualiza a referência da base, verifica as âncoras e os números na árvore da mescla projetada e grava \`status: blocked\` se encontrar um defeito ou não conseguir concluir a medição. Se a base avançar depois, quem fizer o merge repete a verificação sobre o novo par de commits.&#10;&#10;B) Exigir também que o \`pr-ready\` do worker confira se a prova ainda corresponde à base e ao HEAD atuais. Uma mudança em qualquer um deles suspende a prontidão até haver nova medição. Isso acrescenta uma dependência de integração com o L5b no fluxo do worker.
   - answer: (other: A) Exigir a prova antes do push e identificar os dois commits verificados (recomendada). O publisher atualiza a referência da base, verifica as âncoras e os números na árvore da mescla projetada e grava \`status: blocked\` se encontrar um defeito ou não conseguir concluir a medição. Se a base avançar depois, quem fizer o merge repete a verificação sobre o novo par de commits.)

6. Question 6ce0b78d32174f18b2d3af7279754a82
   - question: Se a integração do L5b já resolver um dos nove achados, que evidência o L5c deve exigir para dar esse item por atendido? Em cfed016, o TODO e a catraca registram 77 achados abertos. O commit 62fc1f7 mostra o precedente de retirar os itens e ajustar a catraca no pós-merge.&#10;&#10;A) Aceitar o commit já integrado quando o teste distinguir o defeito da correção (recomendada). Registrar no plano o SHA e o resultado, retirar do checkpoint o trabalho já coberto e manter o achado entre os nove na prestação de contas. Se a prova cobrir apenas o worker, por exemplo, o L5c ainda entrega a prova do runner e da paridade. A limpeza do TODO segue a regra de pós-merge, com contagem medida na base daquele dia.&#10;&#10;B) Exigir um novo teste de aceitação no L5c para cada achado que o L5b já tiver resolvido, mesmo quando o commit integrado já contiver uma prova discriminante. O registro cita os dois commits e segue a mesma regra de pós-merge.
   - answer: (other: A) Aceitar o commit já integrado quando o teste distinguir o defeito da correção (recomendada). Registrar no plano o SHA e o resultado, retirar do checkpoint o trabalho já coberto e manter o achado entre os nove na prestação de contas. Se a prova cobrir apenas o worker, por exemplo, o L5c ainda entrega a prova do runner e da paridade. A limpeza do TODO segue a regra de pós-merge, com contagem medida na base daquele dia.)

## Pendências para o humano

Nenhuma pergunta nova de escopo ficou aberta. Os seis aceites recomendados foram preservados. A autorização assinada permite o aceite delegado pelos Checks verdes da preparação, no fluxo normal de sdd approve. Ao responsável pelo merge cabe repetir a prova se a base avançar. Ao pós-merge cabe retirar só o que tiver prova de resolução.
