---
missao: 20261211-l6a-carimbo-por-mutante
data: 2026-12-11
---

# Plano — O health repete somente os mutantes que precisam de medição

## Contexto verificado (não re-descobrir)

- Base `57d9d055fffc5cfac5466ee2b03db6ff8fa68db9`, medida com
  `git rev-parse HEAD origin/main` na abertura do worktree.
- `git diff --name-only cc026edc^1 cc026edc --` mostra .claude/agents/sdd-executor.md, TODO.md,
  agents/sdd-executor.md e tests/check-hat.sh. `git show cc026edc:agents/sdd-executor.md`
  localiza o texto depois do PR #337.
- `rg -n '^MUTATION_STAMP_PATHS|^mutation_stamp_key|^cmd_health' bin/sdd` localiza a chave e
  o consumidor. `rg -n '^sandbox|^apply_mutant|^run_mutant|^run_first_control|^rc_verdict' tests/check-mutation.sh`
  localiza materialização, aplicação, controles e classificação. `rg -n '^run "entry point' tests/run-all.sh`
  identifica o primeiro sensor de superfície curta. Ele lê o runner sem executá-lo na
  checagem de forma e usa scripts gerados na própria fixture na prova diferencial.
- O catálogo também lê arquivos de documentação e configuração copiados por `sandbox`.
  Use a fronteira efetiva do sensor demonstrada no piloto. Observe tipo, modo e conteúdo,
  além de arquivos novos, ferramentas e contexto. A chave global sozinha não prova
  a equivalência de um teste. `rg -n 'cp .*\$ROOT' tests/check-mutation.sh` localiza as cópias.
- `rg -n '^(DEFAULT_BRANCH|TEST_CMD|HANDOFF_DIR|OUTPUT_LANG|JIRA_ENABLED)=' .sdd/config.sh`
  confirma main, tests/run-all.sh, docs/handoffs, pt-BR e Jira desativado.

## Arquitetura da mudança

O catálogo aplica e valida o mutante primeiro. Uma morte observada sob controles válidos
pode ser reutilizada se o mutante materializado, o teste testemunha, a execução do teste e
suas dependências verificadas forem equivalentes. Começar pelo sensor de entrada que lê
somente o runner e a sua fixture. Cada outro sensor entra quando a fronteira for comprovada.
Incluir no conjunto qualquer leitura real de conteúdo ou metadado, e invalidar o perfil quando
seu instrumento mudar. Para um processo de dependências abertas, executar a suíte do mutante.
Aplicar a classificação do catálogo para cada slug, inclusive para vereditos reaproveitados.

A prova tem versão, slug, testemunha, identidade dos insumos e resultado de execução original.
Persiste no git-common-dir ao lado do carimbo, em arquivos publicados atomicamente e validados
antes da leitura. Use o mapa de matadores para ordenação. O controle sem sabotagem e os controles
por ordem de matador continuam sendo da rodada atual. Se um controle falhar, recusar o score e
a publicação de novas provas. Para um mesmo candidato e contexto, a queda da otimização custa
execução adicional. Não use stdout livre, uma linha do mapa ou um recorte de prosa como prova.

O health mede uma chave nova integralmente por padrão. `SDD_MUTATION_REUSE=1` habilita o piloto
quando a chave exige medição. `--full` executa todos os mutantes mesmo com o piloto habilitado
e pode alimentar o repositório com observações novas. `--only`, `--anchors` e `--touched`
conservam a finalidade atual. O score conserva formato e rigor. Uma árvore modificada durante
a medição exige nova medição. Protocolos de transplante, coleta automática de dependências e
coleta remota ficam fora.

## Incrementos

A [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md)
foi lida na instalação do Codex. O recorte reaproveita sandbox, classificação, carimbo,
controles e pool. Evita traçador novo, banco, cache remoto e revisão de todos os sensores
de uma vez. Se o primeiro perfil não provar ganho de tempo, medir outro perfil fechado antes
de ampliar a infraestrutura.

### I1 — Provar um veredito por mutante

Escrever primeiro o caso executável que distingue testemunha repetida e dependência alterada.
Montar duas cópias de teste para o mutante de entrada. Provar que o controle íntegro passa,
o mutante é pego pelo sensor esperado e o reúso evita a execução desse sensor quando só a
prosa muda. Variar runner, sensor, contexto, modo, prova ausente e registro malformado.
Um mutante vivo e um resultado inconclusivo voltam à execução. Montar os controles em
temporários, sem consultar caches de usuário. O Check durável exercita leitura e escrita pelo
caminho do catálogo. Reverter este incremento retira o armazenamento e a decisão de reúso.

### I2 — Ligar ao health e conservar o carimbo

Escrever primeiro o par que atravessa `bin/sdd health` com cópia fresca do kit e catálogo
mínimo de teste. Provar que default e `--with-mutation` usam a decisão do catálogo,
que `--full` executa todos os mutantes e que os modos consultivos mantêm seu contrato.
No par controle vermelho, sobrevivente e árvore móvel, provar que o carimbo não confere
uma medição verde. O Check durável soma uma prova de caminho a `tests/check-health.sh`.
Reverter o incremento restaura a chamada integral.

### I3 — Integrar com o piloto opt-in

Escrever primeiro um Check de `sdd health` com suíte simulada. A execução padrão deve passar
modo integral para a suíte em uma chave nova. A opção explícita deve habilitar seleção, e
`--full` e a chave já carimbada devem desabilitá-la mesmo com a opção. Documentar o piloto
e preservar a issue #340 e seu item no TODO.

### Validação final da campanha — medir o catálogo real

Usar duas cópias isoladas da mesma base com o mesmo número de jobs e ambiente. Medir uma
carga de prova e o par seletivo/integral no mesmo candidato, depois de uma alteração de prosa
representativa da issue #340. Guardar o mapa completo de slug e veredito, o score e os relógios.
Um segundo ensaio modifica insumos reais e confirma execução dos afetados. Registre qualquer
queda de elegibilidade. Aplique prova de sobrevivente em fixture, sem fabricar carimbo.
Atualizar README, falhas do health, ADR, índice da gaveta, KAIZEN_LOG e TODO após medir o
resultado. Para mudar o padrão ou fechar a issue, exigir prova pareada com paridade, menos
execuções e menor tempo no caso de prosa. Medir o ciclo de REVIEW pós-L5e separadamente.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Prova antiga, incompleta ou de outro ambiente pontua | média | Exigir testemunha original e fronteira comprovada, com diferencial para cada perda de identidade | I1 |
| Resultado de prova substitui controles ou o modo integral | média | Testar catálogo com controle vermelho e health integral com provas à disposição | I2 |
| Resultado verde carimba árvore que se moveu | baixa | Interromper publicação incoerente e provar no caminho real do health | I2 |
| Economia aparente perde para o custo de calcular provas | média | Manter o piloto opt-in até provar redução e paridade antes de fechar a issue | I3 |

## Verificação end-to-end

Executar o Check funcional do I3 e `tests/run-all.sh` no HEAD candidato. I1 e I2 preservam
as evidências já medidas antes da decisão de adiar os testes de mutação. A REVIEW verifica
o SHA e os insumos quando elegíveis ao delta, e o HEAD publicado recebe validação independente.
Os recibos pareados da L6a e a medição da L5e ficam para a validação final da campanha.
