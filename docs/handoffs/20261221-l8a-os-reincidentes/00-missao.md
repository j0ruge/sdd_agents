---
missao: 20261221-l8a-os-reincidentes
titulo: Corrigir as reincidências e tornar verificável o que cada rodada entrega
data: 2026-12-21
versao:
branch: codex/l8a-os-reincidentes
aprovacao: humano-2026-12-22
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0037-review-scope-and-merge-evidence.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L8a
---

# Missão — Os reincidentes

## Problema (Gemba)

Na base `3a439c4af31623848e6f5883d77c94146f652b29`, `latest_matching` expande o caminho inteiro como padrão de shell. O runner pede rodada integral para qualquer merge posterior ao HEAD revisado. O worker classifica corpos de review por uma lista de mensagens informativas que deixa de fora o aviso de cota do Copilot. No PR #628, a revisão 6450909798 recebeu uma disposição só para explicar a falta de cota. A prontidão do merge tampouco confere o texto das propostas da DOCS no documento de destino.

O comando do worker contém parâmetros posicionais que o carregador pode substituir antes de o Bash ou o awk recebê-los. O manual mantém o guia do worker dentro de `docs/pipeline.md`, e testes ativos procuram o guia nesse caminho. As notas da R8 da L5b enumeram 50 sabotagens. O handoff resume seus resultados sem conduzir o leitor à saída individual. Por fim, a instrução do planner para Checks sobre o TODO cobre o registro de um item, mas deixa sem receita o fechamento cuja linha será retirada no pós-merge.

## Métrica

Cada um dos oito itens terá um resultado identificável por issue, commit e prova. Sete têm como aceite uma regressão funcional verde. Para a #533, a entrega do lote é o inventário conferível dos 50 casos e dos controles. Só há fechamento dessa issue com prova completa. A #567 exige duas provas independentes, uma delas para o título sobre `sdd run` também presente na L7e.

## Resultado esperado

O runner encontra a rodada no checkout literal e entrega a base correta da revisão com a junção identificada. O worker conserva os argumentos de execução, reconhece o aviso de cota e informa quais documentos impedem o merge. O operador chega ao guia pelos links do kit. Quem retomar a campanha consegue verificar tanto o histórico da R8 quanto um fechamento legítimo depois da limpeza do TODO.

## Fora de escopo

L7e–L7g e L8b–L8g. A única sobreposição tratada é a mesma correção física do item de `sdd run` da L7e. Mutação, carimbo, retirada de itens, ajuste da catraca e sincronização do espelho ficam nas etapas da campanha designadas para eles. A gramática geral do `gate_DOCS` para substituir um ⛔ por outro status continua no lote L7f.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas | ✅ | Quatro respostas registradas abaixo. |
| b | Kaizen e DDD | ✅ | As duas tabelas identificam artefatos, responsáveis e critérios. |
| c | Autocontenção verificada em sessão independente | ✅ | Parecer APTO em `03-leitura-independente.md`, de sessão nova e só de leitura. |
| d | Checks vermelhos na base e vínculos de risco válidos | ✅ | No HEAD `3a439c4a`, `--check`, `--red` e `--risks` retornaram 0. De I1 a I8, as células imprimiram `0`, `2`, `0`, `0 0`, `0`, `0`, `0 0` e `1`, todas diferentes do esperado. |
| e | Versão confirmada ou Jira desligado | ✅ | `JIRA_ENABLED=false` em `.sdd/config.sh`. |
| f | ADR decidida e alocada | ✅ | ADR 0037 alocada e ligada nos dois sentidos. `sdd adr check --mission 20261221-l8a-os-reincidentes --phase plan` → rc 0. Aceite junto com o plano. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Fila principal, blobs da base, notas da R8 e disposição do PR #628 consultados. |
| K2 | Métrica | ✅ | Oito resultados, duas provas da colisão e fechamento condicional da #533. |
| K3 | Desperdícios | ✅ | Uma decisão de base compartilhada, uma classificação de review e uma edição do comando para os dois títulos. |
| K4 | Fatiamento | ✅ | Cada linha do checkpoint tem produto e reversão próprios. |
| K5 | Artefato | ✅ | Os testes leem checkout, grafo Git, resposta dos verbos, blobs publicados, destinos de links ou evidência por caso. |
| K6 | Jidoka | ✅ | Falha funcional impede fechar o incremento. Lacuna histórica impede marcar a #533 como resolvida. |
| K7 | SDCA | ✅ | Testes nas suítes existentes, guia ligado ao manual e receita executável do planner. |
| K8 | Registro | ✅ | DOCS registrará no `KAIZEN_LOG.md` desta missão o antes, o depois e as lacunas efetivamente medidas. |

## Checklist DDD (`ddd`) — condicional

| # | Item | Status | Aplicação |
|---|---|---|---|
| D1 | Linguagem | ✅ | Rodada, `reviewed_head`, achado, disposição e proposta mantêm os sentidos do kit. |
| D2 | Identidade | ✅ | A rodada referencia um commit. Cada prova da DOCS identifica destino, local e trecho no HEAD do PR. |
| D3 | Fronteiras | ✅ | O runner define o alcance da rodada. O worker decide a prontidão. A DOCS fornece o texto. |
| D4 | Invariantes | ✅ | Origem incerta exige revisão integral. Todos os trechos devem conferir no mesmo HEAD. |
| D5 | Donos | ✅ | O revisor examina a junção. O responsável autorizado aplica a proposta. O worker lê a prova. |
| D6 | Compatibilidade | ✅ | Mantidos os tokens públicos e as recusas anteriores. Uma proposta antiga ambígua tem rota de regularização antes do merge. |

## Decisões do grill (não re-litigar)

1. Question e413c5ff3e1440c4b7de46560b780088
   - question: Na #555, qual regra o \`pr-ready\` deve aplicar quando o \`45-docs.md\` traz uma proposta marcada com ⛔? Hoje o gate confere que a proposta chegou ao corpo do PR. No caso registrado, o dono autorizou aplicá-la depois do merge.&#10;&#10;A) \[recommended\] Bloquear o merge, listar cada documento pendente e liberar quando houver prova de aplicação no HEAD do PR.&#10;B) Bloquear por padrão e permitir que o dono adie uma proposta específica, registrando no PR o documento, o responsável e a ação de pós-merge.&#10;C) Permitir o merge e levar automaticamente cada proposta pendente ao pós-merge, onde o worker cobra a aplicação.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: Bloquear o merge, listar cada documento pendente e liberar quando houver prova de aplicação no HEAD do PR.
   - answer: (recommended)

2. Question 76f7bed12cbd431098186c4b6ca8e237
   - question: Na #533, se a saída original de algum caso da R8 não for recuperada, qual critério deve valer para fechar o item? O handoff da L5b registra 16 sabotagens do leitor e 34 dos sensores. As notas identificam casos individuais, mas a revisão r6 apontou que o resumo não permite conferir a saída de cada um.&#10;&#10;A) \[recommended\] Vincular os registros recuperados e manter a #533 aberta enquanto faltar prova de algum caso ou controle. Levar as lacunas identificadas à rodada final de mutação e registrar qualquer reexecução como evidência nova.&#10;B) Fechar a #533 quando o handoff identificar, para cada caso e controle, a fonte disponível ou a saída que se perdeu. Aceitar esse inventário como entrega documental, mesmo com lacunas na prova histórica.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: Vincular os registros recuperados e manter a #533 aberta enquanto faltar prova de algum caso ou controle. Levar as lacunas identificadas à rodada final de mutação e registrar qualquer reexecução como evidência nova.
   - answer: (recommended)

3. Question 8aa65aa4b312407d98cb6d54d1f23d0f
   - question: Na #553, quando a branch recebe tanto um merge da base oficial quanto um merge de outra branch desde a última revisão, qual deve ser o alcance da rodada? A ADR 0023 e o teste atual exigem rodada integral para qualquer merge. A preferência já registrada cobre o merge da base, com revisão do delta e foco na junção.&#10;&#10;A) \[recommended\] Usar o delta quando todos os merges feitos na branch da missão vierem comprovadamente da base oficial. Se algum vier de outra branch ou tiver origem incerta, fazer rodada integral e indicar qual merge motivou a decisão.&#10;B) Usar o delta também para merges de outras branches, desde que o HEAD revisado seja ancestral do HEAD atual. Examinar a junção de cada merge na rodada.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: Usar o delta quando todos os merges feitos na branch da missão vierem comprovadamente da base oficial. Se algum vier de outra branch ou tiver origem incerta, fazer rodada integral e indicar qual merge motivou a decisão.
   - answer: (recommended)

4. Question 4354799507d14a20a24024b0a324f98c
   - question: Para a #555, se o responsável aplicar no HEAD do PR uma redação diferente da proposta em \`45-docs.md\`, mas considerar que ela atende ao pedido, que prova libera o merge? Há handoffs com vários trechos propostos para o mesmo documento.&#10;&#10;A) \[recommended\] Exigir que cada trecho proposto seja verificável no local indicado do documento no HEAD do PR. Se a redação aprovada mudar, atualizar a proposta para que o gate possa conferi-la.&#10;B) Aceitar também uma redação equivalente quando o responsável registrar no PR o trecho aprovado, o caminho e o commit. O gate confere o conteúdo no HEAD, e o responsável julga a equivalência.&#10;&#10;Pode responder pela letra, pelo texto exato da opção ou em texto livre.
   - response: Exigir que cada trecho proposto seja verificável no local indicado do documento no HEAD do PR. Se a redação aprovada mudar, atualizar a proposta para que o gate possa conferi-la.
   - answer: (recommended)

## Pendências para o humano

Antes do aceite, o relay aloca a ADR, materializa a versão final, registra os resultados dos sensores de PLAN e obtém o readback independente. A aprovação segue o gate regular. Depois do merge, o operador da campanha retira apenas itens com prova de integração, ajusta a catraca e sincroniza o espelho. Se a #533 conservar lacunas, o operador da rodada final de mutação recebe o inventário com os casos que ainda precisam de prova.
