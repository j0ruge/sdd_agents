---
missao: 20261215-l6f-qa-sem-interface
data: 2026-12-15
---

# Plano — Encaminhar o teste de lógica ao EXEC do F<n>

## Contexto verificado (não re-descobrir)

- `git branch --show-current` → `codex/l6f-qa-sem-interface`. `git rev-parse --short HEAD` → `6bc180ff`. `rg -n 'DEFAULT_BRANCH|TEST_CMD|E2E_CMD' .sdd/config.sh` → `3:DEFAULT_BRANCH="main"`, `6:TEST_CMD="tests/run-all.sh"`, `7:E2E_CMD=""`. O kit declara `OUTPUT_LANG="pt-BR"` para os artefatos e inglês para a superfície instalada.
- `rg -n -A 8 'própria instrução de escrever' TODO.md` → item aberto em `TODO.md:184`, caminho `tests/test_replays.py`, erro de fronteira, rc 3 e intervenção via `HAT_WRITES_EXTRA`. A fila canônica, lida em `/home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`, atribui esse único item ao L6f e prevê `RESOLVED by <hash>` antes da retirada pós-merge.
- `nl -ba agents/sdd-qa.md` → linha 11 limita a escrita à missão, documentação de QA e E2E; 89–111 descrevem spec de navegador e teste de lógica; 115–140 pressupõem BUG, exigem regressão e nova caminhada e descrevem o retorno a `qa-execution`; 223–241 exigem `gate:`, `qa_tested_head` e reescrita do handoff. A regra final da linha 285 também generaliza a spec de jornada.
- `rg -n 'writes:|F<n>|Red.*write the test' agents/sdd-executor.md` → `9:writes: ""`, linha 53 procura o BUG indicado nas notas, linha 99 manda escrever o teste primeiro e observar a falha. A restrição atual do executor é a origem da reprodução, não sua capacidade de escrever o teste.
- `sed -n '3376,3413p' bin/sdd` → `qa_substep` retorna `close` quando `E2E_CMD` e `APP_URL` estão vazios. Com interface e jornada ativa, um relatório anterior ao fix devolve `exec`. `rg -n 'a confirmed finding becomes an e2e spec' bin/sdd` → linha 3772, a instrução de boot de `QA:close` ainda generaliza a spec para todo achado.
- `rg -n 'leaves the retest to the runner' tests/check-hat.sh` → linha 434, asserção existente do §4. `rg -n 'every hat declares its boundary' tests/run-all.sh` → linha 396, o sensor já participa da suíte funcional. `rg -n 'without an interface, the same handoff holds QA too' tests/check-gates.sh` → linha 2429, há cobertura de frescor do handoff sem interface.
- `rg -n 'sdd-qa.md:|sdd-executor.md:' TODO.md` → entre os itens abertos estão `writes:`, `delete this handoff` e `disallowedTools`. As mudanças planejadas começam depois dessas âncoras. Validar as posições reais após a edição.

## Arquitetura da mudança

O checkpoint continua comandando a transição. A QA grava a evidência e o F<n> `pending` no mesmo ciclo, antes de entregar ao EXEC. A descrição do incremento identifica onde ler a reprodução; sua célula Check exige a regressão verde e a jornada impactada verde. Uma reprodução curta no checkpoint pode apontar, por exemplo, para `30-handoff-qa.md`, entrada `F1`. O ID basta para localizar essa entrada depois de uma retomada. Nas notas permanece o vínculo breve exigido pelo layout em uso.

| Caso | Evidência que a QA entrega | Sensor e correção | Reteste após F<n> |
|---|---|---|---|
| Defeito sanável de lógica, sem interface | Entrada F<n> do handoff com comando, entrada, observado e esperado. O checkpoint aponta para ela. | EXEC cria teste unitário ou de integração em `TEST_CMD`, observa a falha e corrige. | `QA:close` repete a jornada pelo terminal, registra comando e resultado, saída de `TEST_CMD` e novo `qa_tested_head`. |
| Defeito sanável de lógica encontrado pelo navegador | BUG existente com reprodução e referência no F<n>. | O mesmo EXEC escreve a regressão de lógica. Encontrar o caso no navegador não muda o dono do teste. | `QA:exec` repete a jornada afetada e atualiza o relatório. `QA:close` usa o relatório e renova o handoff. |
| Defeito da própria jornada do navegador | BUG e percurso do usuário que expôs o defeito. | QA escreve a spec em `E2E_DIR` e observa o vermelho via `E2E_CMD`. O EXEC do F<n> sanável aplica a correção usando a spec existente. | Mesmo ciclo de relatório e handoff da rota com interface. |

Apenas achados sanáveis e em escopo abrem F<n>. Aplicam-se as rotas vigentes para julgamento humano, adiamento e achados fora de escopo. Na rota sem interface, criar F<n> não exige criar `docs/qa/`, inventar BUG nem declarar `status: blocked`. O handoff preserva o caso identificado e acrescenta a evidência posterior ao fix.

## Incrementos

### I1 — Alinhar a instrução que entrega o F<n> à instrução que o recebe

**O quê.** Corrigir em conjunto os dois contratos e a frase de boot que a QA recebe na execução normal. A escolha acordada concentra o teste de lógica no EXEC, que já pratica vermelho → correção → verde. A alternativa de dar a QA acesso à suíte duplicaria essa responsabilidade e exigiria conhecer os diretórios de testes de cada alvo.

**Onde e quem.** EXEC edita as fontes `agents/sdd-qa.md`, `agents/sdd-executor.md`, o texto de boot de `QA:close` em `bin/sdd`, a descrição correspondente de QA em `docs/pipeline.md` e o sensor existente `tests/check-hat.sh`. Manter a prosa dessas fontes em inglês. O EXEC registra o commit e a linha concluída no checkpoint. DOCS registra a melhoria medida no `KAIZEN_LOG.md` e vincula o item de `TODO.md` ao hash real da correção segundo o ciclo da campanha. A baixa do item e a reconciliação da catraca seguem o pós-merge.

**Como (TDD).**

1. Antes da implementação, rodar a célula I1 de `checkpoint.md` em Bash na raiz. A execução inicial imprime `0`. Para imprimir `1`, a célula verifica o §3 da QA e o contrato do EXEC e executa o sensor de chapéus. Os textos procurados são instruções positivas a incorporar nas seções correspondentes. Em seguida, estender as asserções de contrato de `tests/check-hat.sh`, seguindo o leitor por seção já usado para §4. Rodar o sensor ainda contra os agentes antigos e registrar a falha que nomeia o dono ausente ou a fonte de reprodução errada. Só então alterar as instruções.
2. Na QA, alinhar descrição, §3, §4, §6 e regras finais. Explicitar no §3 `The executor writes the regression test in the TEST_CMD suite` para defeitos sanáveis de lógica nas duas rotas. Preservar a spec da QA para defeito de jornada do navegador, seu vermelho e as regras atuais de `test.fail()`. No §4 distinguir BUG existente de entrada F<n> no handoff, abrir a linha `pending` com referência na descrição e manter as duas partes do Check. No §6 descrever a entrada sem interface e o reteste por rota. Conservar o `writes:` original. No boot, qualificar a frase que hoje manda todo achado virar E2E. Ajustar apenas esse texto em `bin/sdd`.
3. Na fonte do executor, corrigir a linha que hoje pressupõe BUG universal. Na alternativa sem interface incluir `read the matching F<n> entry in 30-handoff-qa.md`; com interface apontar para o BUG. O EXEC lê a reprodução indicada para aquele ID, escreve o teste de lógica, verifica a falha esperada com o defeito presente, aplica a correção, roda a regressão e verifica a jornada do Check. Depois do F<n> concluído, a QA fornece sua própria evidência do reteste conforme a tabela. Documentar o fluxo no trecho de QA de `docs/pipeline.md`.
4. O sensor durável lê as seções efetivas e a instrução de boot. Cobrir os três casos da tabela, a referência que o EXEC deve abrir, a fronteira da QA e a exigência conjunta de regressão e jornada. Reaproveitar a cobertura existente de retorno a `QA:exec`, do frescor do handoff e da fronteira. Demonstrar que retirar a atribuição ao EXEC ou restaurar a exigência universal do BUG faz a asserção correspondente falhar. Executar `bash tests/check-hat.sh` e a suíte funcional. Validar `tests/check-todo.sh --anchors TODO.md`; se uma edição deslocar uma âncora aberta além da tolerância, corrigir a referência no mesmo incremento.

**Check.** A célula executável e seu resultado esperado estão em `checkpoint.md`. A referência inicial é `0`. Para chegar a `1`, o Check exige as duas instruções e o resultado verde do `check-hat`. O sensor verifica o contrato completo e detecta ordens que contradigam a nova atribuição.

**Fatiamento.** Revisão com o [Ponytail original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido na instalação da sessão. Um único commit entrega o produtor do F<n>, seu consumidor e a prova. Dividir por chapéu deixaria um estado intermediário em que a QA indicaria um handoff e o EXEC procuraria um BUG. O checkpoint, o handoff, o leitor por seção e a rota de reteste já existem. A mudança dispensa chave, diretório, script de teste ou fase adicional.

**Reversível por.** Reverter o commit de I1 como unidade, incluindo instruções, documentação e asserções correspondentes.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| A QA ainda escreve na suíte porque uma instrução de boot ou regra final contradiz o §3. | alta | Cobrir o texto instalado e o boot no sensor do chapéu e preservar os caminhos de escrita atuais. | I1 |
| O EXEC perde a reprodução sem interface ou abre o BUG errado depois de uma retomada. | alta | Exigir referência ao mesmo F<n> na descrição e no handoff, com comando, entrada, observado e esperado. Manter a referência ao BUG na rota com interface. | I1 |
| A descoberta pelo navegador desvia lógica para Playwright ou uma regressão verde encobre uma jornada quebrada. | média | Exercitar separadamente lógica e jornada no contrato e conferir o reteste e a atualização do handoff nas duas rotas. | I1 |

## Verificação end-to-end

Antes de implementar, após o relay materializar os rascunhos, definir `m=docs/handoffs/20261215-l6f-qa-sem-interface`. Executar `bash tests/check-checkpoint.sh --check "$m/checkpoint.md"`, `bash tests/check-checkpoint.sh --red "$m/checkpoint.md"` e `bash tests/check-checkpoint.sh --risks "$m"`. Exigir rc 0 nos três, uma linha `I1 is red at HEAD` com `0` contra `1` e todos os vínculos em I1. O diretório real é necessário para validar a relação entre os três arquivos. Atualizar a evidência do critério d no aceite regular.

Depois do commit, exigir `1` no Check, que chama `tests/check-hat.sh`, e `tests/run-all.sh` com rc 0 e CI independente verde no SHA do PR. A REVIEW verifica o Check concluído com `bash tests/check-checkpoint.sh --green "$m/checkpoint.md"` e confere no diff a separação entre lógica e jornada. DOCS registra as medidas efetivamente obtidas e o PR referencia a #354 e as escolhas do grill. O catálogo integral de mutação será executado no fechamento da campanha.
