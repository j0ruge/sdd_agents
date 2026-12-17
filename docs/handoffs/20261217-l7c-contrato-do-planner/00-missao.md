---
missao: 20261217-l7c-contrato-do-planner
titulo: O relay e o executor conseguem conferir o plano que receberam
data: 2026-12-17
versao:
branch: codex/l7c-contrato-do-planner
aprovacao: humano-2026-12-17
risk_links: v1
adr: docs/adr/0036-plan-anchor-validation.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7c
---

# Missão — Contrato do planner

## Problema (Gemba)

O passo inicial do `/sdd-plan` procura processos na máquina quando ainda não há pasta de missão. O próximo passo anunciado após instalar o kit leva o operador a um comando que para diante das próprias mudanças da instalação. Durante o grill, uma marca com nota pode desaparecer das duas contagens e o procedimento de retomada manda expor o identificador do planner. No Codex, `status()` também imprime o identificador em estados diferentes de `question`.

No aceite, a releitura do autor pode passar por leitura independente, uma medição externa pode vencer quando um ramo avança e um Check composto pode ficar vermelho mesmo que seu termo de presença identifique outro registro. Depois do aceite, uma referência numérica pode apontar para outra linha quando a EXEC começar. O plano associa cada defeito a uma prova funcional.

## Métrica

Oito issues autorizadas, oito Checks verdes no mesmo HEAD técnico e um SHA de implementação identificável por issue. A leitura fria demonstra que uma sessão consegue iniciar I1. O teste de deriva demonstra zero sessões EXEC abertas enquanto houver uma âncora divergente. A baixa da fila requer nova medição depois do merge.

## Resultado esperado

O operador consegue preparar o primeiro plano preservando o índice e identificar quem ocupa aquele checkout. O relay conta todas as marcas de resposta, aponta as inválidas e retoma o grill sem divulgar o identificador privado. O aceite exige leitura independente da versão apresentada e evidências que continuem verificáveis. Antes da primeira EXEC de um plano novo, o runner confere as âncoras na árvore efetiva e dá ao operador informação suficiente para corrigir a deriva.

## Fora de escopo

Somente #481, #486, #488, #496, #499, #500, #523 e #524. A missão não estende a retomada a outros chapéus, cria um interpretador de Bash, migra planos já aprovados ou muda a autorização da campanha. O PR técnico conserva os títulos abertos do TODO e `tests/health-baseline.txt`. Reancoragens necessárias preservam os títulos. Catálogo integral, baixa da catraca e fechamento das issues pertencem ao fechamento da campanha conforme a fila assinada.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem decisão material pendente | ✅ | Escolhas recebidas abaixo. O insumo da campanha já fixa o predicado para #500. |
| b | Kaizen e DDD | ✅ | K1–K8 e fronteiras abaixo, com responsáveis pelo registro. |
| c | Autocontenção | ✅ | A leitura inédita deu APTO para I1. O parecer e os três hashes conferidos estão em `aceite-do-plano.md`. |
| d | Checks vermelhos e riscos válidos | ✅ | `--check`, `--red` e `--risks-required` retornaram 0. Oito Checks vermelhos no HEAD inicial em `aceite-do-plano.md`. |
| e | Versão | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR decidida e alocada | ✅ | ADR 0036 proposta e vinculada. `sdd adr check --phase plan` confirmou a ligação de volta à missão. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Evidência ou compromisso |
|---|---|---|---|
| K1 | Gemba | ✅ | Fila canônica, instantâneo de issues, fontes, espelho, coordenação, relays e sensores consultados. |
| K2 | Métrica | ✅ | Uma prova por issue e nenhuma EXEC aberta no caso divergente. |
| K3 | Desperdício | ✅ | Reuso do lock por worktree, do estado Codex e do leitor de checkpoint. |
| K4 | Incrementos | ✅ | Cada commit reúne comportamento e sua prova. |
| K5 | Check por artefato | ✅ | Os fixtures exercitam entrada pública, estado em disco, saída ou índice Git. |
| K6 | Jidoka | ✅ | Marca inválida, posse incerta, leitura fria insuficiente e deriva têm parada e responsável pela recuperação. |
| K7 | Padronização | ✅ | Contrato no chapéu, instrução no relay e regressões na suíte. |
| K8 | Registro | ✅ | DOCS registra em `KAIZEN_LOG.md` o antes, o resultado medido e os SHAs, citando esta missão. |

## Checklist DDD (`ddd`) — condicional

Aplicado pelo contrato escrito ao domínio do kit. A sessão não lista a skill `ddd:ddd`.

| # | Decisão verificada |
|---|---|
| D1 | Checkout designa a árvore de trabalho específica. Worktrees irmãs compartilham objetos Git e têm donos independentes. |
| D2 | Missão e checkout identificam o estado privado de retomada. |
| D3 | A resposta pertence ao humano. O relay preserva o recibo e o planner documenta a decisão. |
| D4 | O relay é dono da evidência de leitura fria. A sessão independente é dona do parecer. |
| D5 | O aceite identifica a referência medida. O runner compara a expectativa aprovada com os bytes da árvore efetiva. |
| D6 | A proposta de ADR registra a fronteira entre aceite e primeira EXEC e a compatibilidade dos planos anteriores. |

## Decisões do grill (não re-litigar)

1. Question e87666be12a94bd6addd7bfaeae038eb
   - question: Como o primeiro \`/sdd-plan\` deve lidar com as mudanças deixadas por \`sdd install\` em um projeto novo (#496)?&#10;&#10;A) Recomendada. Orientar o operador a registrar a instalação em um commit próprio antes de planejar. Ele compara o estado anterior com o diff da instalação, revisa o que entrou no índice e confirma que o trabalho preexistente ficou de fora. Isso preserva a regra atual de parar diante de uma árvore suja.&#10;&#10;B) Permitir o plano sem esse commit quando o relay conseguir comprovar, pelo estado anterior e posterior, que todas as mudanças vieram da instalação e que o índice foi preservado. Se a autoria de algum trecho ficar incerta, o relay para e consulta o dono.
   - escolha delegada: A) Recomendada. Orientar o operador a registrar a instalação em um commit próprio antes de planejar. Ele compara o estado anterior com o diff da instalação, revisa o que entrou no índice e confirma que o trabalho preexistente ficou de fora. Isso preserva a regra atual de parar diante de uma árvore suja.
   - answer: (recommended)

2. Question afe88f19e2c24c7a9ac25f54c1fea493
   - question: Se uma âncora do contexto verificado passar de \`arquivo:97\` para \`arquivo:99\` entre o aceite e o primeiro \`sdd run\`, o runner pode iniciar a execução (#524)?&#10;&#10;A) Recomendada. Parar antes da primeira sessão de EXEC. O diagnóstico mostra o caminho, a linha prevista, o texto esperado e o encontrado. Se o texto esperado aparecer uma única vez em outra linha, o runner também informa essa posição. O relay corrige a referência e revalida o plano. Assim, o executor recebe a mesma referência que o gate verificou.&#10;&#10;B) Prosseguir com aviso quando o texto esperado aparecer uma única vez em outra linha do mesmo arquivo. O runner registra a posição antiga e a nova para o executor. Se o texto tiver mudado, desaparecido ou aparecer em várias linhas, a execução para.
   - escolha delegada: A) Recomendada. Parar antes da primeira sessão de EXEC. O diagnóstico mostra o caminho, a linha prevista, o texto esperado e o encontrado. Se o texto esperado aparecer uma única vez em outra linha, o runner também informa essa posição. O relay corrige a referência e revalida o plano. Assim, o executor recebe a mesma referência que o gate verificou.
   - answer: (recommended)

3. Question a9d50b52b7ac44129e690c9877a643a4
   - question: Quem deve obter a evidência de leitura independente do primeiro incremento para marcar o critério \`c\` de autocontenção (#499)?&#10;&#10;A) Recomendada. O relay abre uma sessão de leitura antes de apresentar o plano para aceite. Ela recebe os três rascunhos e acesso de leitura ao checkout, sem o histórico do grill. Deve localizar onde começar o I1, explicar qual mudança fará e indicar o comando do Check e a saída esperada. Se precisar adivinhar algo, o planner corrige o rascunho e outra sessão repete a leitura. O critério \`c\` só recebe ✅ com evidência referente à versão apresentada.&#10;&#10;B) O operador fornece ao relay uma revisão independente feita nas mesmas condições. O aceite exige a mesma evidência e fica pendente até o operador entregá-la.
   - escolha delegada: A) Recomendada. O relay abre uma sessão de leitura antes de apresentar o plano para aceite. Ela recebe os três rascunhos e acesso de leitura ao checkout, sem o histórico do grill. Deve localizar onde começar o I1, explicar qual mudança fará e indicar o comando do Check e a saída esperada. Se precisar adivinhar algo, o planner corrige o rascunho e outra sessão repete a leitura. O critério \`c\` só recebe ✅ com evidência referente à versão apresentada.
   - answer: (recommended)

4. Question 1a2a94e240af4431a2adead7d5950cf6
   - question: Quando o leitor D22 encontra \`- answer: (recommended) — nota\`, em que momento o relay deve interromper o grill para corrigir a marca (#481)?&#10;&#10;A) Recomendada. Na própria devolução em que a marca aparece. O leitor inclui a linha no total \`M\`, reserva \`N\` para recomendações com a grafia válida e informa o número da linha e o motivo. O planner move a nota para a prosa da decisão e o relay repete a contagem. A resposta já recebida continua valendo.&#10;&#10;B) Registrar o diagnóstico e permitir que o grill prossiga enquanto \`M\` corresponder às respostas recebidas. Antes do aceite, o relay exige a correção de todas as marcas inválidas e repete a contagem. Isso permite corrigir a formatação em lote.
   - escolha delegada: A) Recomendada. Na própria devolução em que a marca aparece. O leitor inclui a linha no total \`M\`, reserva \`N\` para recomendações com a grafia válida e informa o número da linha e o motivo. O planner move a nota para a prosa da decisão e o relay repete a contagem. A resposta já recebida continua valendo.
   - answer: (recommended)

5. Question a94d83c440704566809a01857a814dfd
   - question: Se a sessão do relay cair durante o grill, como o dono deve localizar a retomada sem que o identificador interno do planner apareça na conversa (#488)?&#10;&#10;A) Recomendada. Usar um registro local por checkout e missão, fora do Git. O relay grava o identificador ao abrir a sessão e informa ao dono a missão, o estado do grill e como retomar. No Codex, aproveita os comandos \`status\` e \`recover\` já existentes. Isso também funciona para missões avulsas.&#10;&#10;B) Usar o mesmo registro local e, nas campanhas, exigir também uma entrada no diário indicando a missão e onde consultar a retomada. O identificador fica apenas no registro local. O diário facilita a passagem de turno entre operadores e exige manter essa referência atualizada.
   - escolha delegada: A) Recomendada. Usar um registro local por checkout e missão, fora do Git. O relay grava o identificador ao abrir a sessão e informa ao dono a missão, o estado do grill e como retomar. No Codex, aproveita os comandos \`status\` e \`recover\` já existentes. Isso também funciona para missões avulsas.
   - answer: (recommended)

6. Question 353691201ab64928b378c8e6a107258c
   - question: Quando ainda não há pasta de missão e o relay não consegue determinar quem detém o lock deste checkout, como deve prosseguir (#486)? A coordenação do kit já consulta o diretório Git próprio de cada worktree, o que permite distinguir uma execução local de outra em um worktree irmão.&#10;&#10;A) Recomendada. Parar antes de delegar ao planner, mostrar o checkout e o motivo da dúvida e pedir ao operador que esclareça a situação. Se a consulta confirmar que o checkout está livre, o fluxo normal prossegue. Uma execução em outro worktree, por si só, não exige intervenção.&#10;&#10;B) Se a consulta for inconclusiva, seguir em um worktree isolado a partir da base confirmada e informar o caminho ao operador. Isso permite iniciar o plano de imediato, ao custo de criar um worktree mesmo quando o original estiver livre.
   - escolha delegada: A) Recomendada. Parar antes de delegar ao planner, mostrar o checkout e o motivo da dúvida e pedir ao operador que esclareça a situação. Se a consulta confirmar que o checkout está livre, o fluxo normal prossegue. Uma execução em outro worktree, por si só, não exige intervenção.
   - answer: (recommended)

7. Question cb792fa2cf284a5e93d3cd6685c30476
   - question: Para um Check que procura um ID como \`D13\`, que prova deve ser exigida antes do aceite (#523)? Hoje o \`--red\` mede o resultado do comando inteiro. Se outra condição falhar, ela pode esconder que o ID já casou com o registro errado.&#10;&#10;A) Recomendada. Exigir que o Check identifique o artefato, o ID e o conteúdo esperado. Na prova negativa, todas as outras condições já estão satisfeitas e o mesmo ID existe em outro artefato ou com outro texto. O Check precisa continuar vermelho e só ficar verde ao receber o registro correto. O teste exercita o comando completo.&#10;&#10;B) Exigir a mesma prova e ampliar o \`--red\` para também avaliar e diagnosticar cada termo nas expressões compostas que ele reconhecer. Isso localiza qual termo passou pelo motivo errado e acrescenta ao kit a manutenção desse leitor de expressões shell.
   - escolha delegada: A) Recomendada. Exigir que o Check identifique o artefato, o ID e o conteúdo esperado. Na prova negativa, todas as outras condições já estão satisfeitas e o mesmo ID existe em outro artefato ou com outro texto. O Check precisa continuar vermelho e só ficar verde ao receber o registro correto. O teste exercita o comando completo.
   - answer: (recommended)

8. Question e06be1fa8a0243c8824b66bc9a898e4a
   - question: A verificação de âncoras antes da primeira EXEC deve alcançar planos aprovados antes da atualização do kit (#524)?&#10;&#10;A) Recomendada. Exigir a verificação nos novos aceites. O aceite registra a referência Git usada para medir as âncoras, e o runner confere cada uma na árvore que vai executar. Missões já aprovadas seguem o contrato sob o qual receberam aprovação. Isso evita atribuir a um plano antigo uma referência que o relay nunca mediu.&#10;&#10;B) Aplicar a verificação também às missões já aprovadas que ainda não iniciaram EXEC. O operador identifica a referência original e revalida as âncoras antes de prosseguir. Isso amplia a cobertura e pode exigir intervenção em missões que já aguardam execução.
   - escolha delegada: A) Recomendada. Exigir a verificação nos novos aceites. O aceite registra a referência Git usada para medir as âncoras, e o runner confere cada uma na árvore que vai executar. Missões já aprovadas seguem o contrato sob o qual receberam aprovação. Isso evita atribuir a um plano antigo uma referência que o relay nunca mediu.
   - answer: (recommended)

## Pendências para o humano

O aceite regular ocorre após leitura independente, validações da pasta materializada e alocação da ADR. Ao operador da campanha cabe conferir a delegação vigente antes de cada ato. Após o merge, o responsável pelo pós-merge confere os oito pares issue–SHA contra a `main` integrada, preserva as provas e só então baixa os itens correspondentes segundo a campanha.
