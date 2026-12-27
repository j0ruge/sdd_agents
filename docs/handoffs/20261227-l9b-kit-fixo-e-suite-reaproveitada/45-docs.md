---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: DOCS
status: done
sessao: 01a2b6bc-5938-7ad0-9131-7b04cd0cb657
data: 2026-12-27 06:05
gate: "No commit d7dfbadf, bash tests/check-lang.sh, bash tests/check-todo.sh --check TODO.md e bash bin/sdd adr check --mission 20261227-l9b-kit-fixo-e-suite-reaproveitada devolveram rc 0."
---

# Handoff — DOCS — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Manual, recuperação e F11 alinhados com a ADR 0040. KAIZEN_LOG registra a redução de três
execuções de gate para uma e a queda de uma parada por edição da origem para zero nas fixtures.
Os trechos da regra protegida seguem para aplicação pelo mantenedor no PR.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`, sem upstream configurado neste checkout.
- **Commit da documentação viva** `d7dfbadf`.
- **Árvore de trabalho** limpa após os commits de DOCS.
- **Suíte** QA registrou `tests/run-all.sh` pelo gate de EXEC com rc 0 em
  `b5d59bc39407819cb544103b175d49c41a310973`. A DOCS verificou idioma, TODO, ADR e o próprio gate.
- **E2E** `E2E_CMD` vazio. As jornadas de QA usaram stubs no terminal.

## O que foi feito

- `d7dfbadf` — O manual descreve a seleção da cópia e os limites do reúso. O guia de
  falhas explica como recuperar a corrida, e a F11 registra a entrega. O README e o CLAUDE
  encaminham para o manual.
- `d7dfbadf` — O KAIZEN_LOG registra as medidas pareadas. O TODO marca o conserto da
  interrupção pelo journal e conserva a evidência para a limpeza pós-merge.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Manual dos gates](../../pipeline.md#when-gates-reuse-a-green-suite) | Condições do reúso e provas que exigem o HEAD medido. |
| [Operação da cópia](../../pipeline.md#the-kit-a-project-runs) | Seleção, agentes ligados, inspeção e remoção. |
| [Modos de falha](../../failure-modes.md#the-project-cannot-start-with-the-selected-kit-or-linked-agent) | Diagnóstico e recuperação na admissão. |
| [KAIZEN_LOG](../../../KAIZEN_LOG.md) | Antes e depois de I1 e I2. |
| [QA](30-handoff-qa.md) | Cinco Checks verdes, publicação e delegação simuladas. |

## Checklist de deriva documental (Drift checklist)

<!-- sdd:docs-checklist -->
| Área do diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| `bin/sdd` · suíte verde de EXEC, QA e REVIEW e chave de E2E | `docs/pipeline.md`, `README.md` | ✅ | Condições e alcance da prova, em `d7dfbadf`. |
| `bin/sdd` · seleção em `run`, `retry` e `close`, guarda, agentes ligados e aviso da origem | `docs/pipeline.md`, `docs/failure-modes.md`, `README.md`, `CLAUDE.md` | ✅ | Operação, recuperação e ponto de observação da guarda, em `d7dfbadf`. |
| `bin/sdd` · diagnóstico legado da recusa de KAIZEN | `docs/failure-modes.md` | ✅ | O manual identifica a justificativa histórica e a restrição que continua em vigor, em `d7dfbadf`. |
| Fixação por chamada, reúso e fronteiras de sessão | `.claude/rules/anatomia-do-agente.md` | ⛔ | Seções 2, 3, 4, 6 e 7. Aplicado pelo worker em `e9df77b8`, na redação e nos locais abaixo. Na seção 3, no lugar dos dois parágrafos antigos sobre a nota verde. |
| F11 · execução simultânea com versões distintas | `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md` | ✅ | Linha do índice e seção F11, em `d7dfbadf`. |
| Medidas de I1 e I2 | `KAIZEN_LOG.md` | ✅ | Entrada própria com o ID inteiro da missão, em `d7dfbadf`. |
| Decisão arquitetural sobre cópia gerenciada e prova verde | `docs/adr/0040-pin-project-kit-and-reuse-mission-only-gate-suite.md` | ✅ | Decisão registrada em `4739322b` e aceita em `5edb7e3b`. |
| `TODO.md` · âncoras, achado da REVIEW e interrupção pelo journal | `TODO.md` | ✅ | Registro da REVIEW em `1210b722` e marcador de resolução em `d7dfbadf`. |
| `tests/check-autonomy.sh`, `tests/check-worker-admission.py`, `tests/check-mutation.sh` | `docs/pipeline.md`, `KAIZEN_LOG.md` | ✅ | Comportamento provado pelos sensores e medições em `d7dfbadf`. O ajuste do mutante preserva o teste da condição de saída verde. |
| `tests/isolate-git.sh`, `tests/check-adr.sh`, `tests/check-coordination.sh`, `tests/check-dry-run.sh`, `tests/check-gates.sh`, `tests/check-kaizen.sh`, `tests/check-operator-increment.sh`, `tests/check-preflight.sh`, `tests/check-worker-headless.py`, `tests/check-worker.sh`, `tests/test_planner_contract.py` | — | n/a | A preparação das fixtures exercita os arquivos sob teste e evita selecionar um commit anterior. Os procedimentos do operador estão nas linhas do runner. |
| Missão, plano, leitura independente, recibos de aprovação, EXEC, QA, REVIEW, proposta e checkpoint com notas | — | n/a | Registros e provas da missão. A documentação viva descreve o comportamento entregue. |

## Boot da próxima fase

Leia a lista de deriva, os cinco trechos propostos abaixo e o [handoff de QA](30-handoff-qa.md).
Consulte `bash bin/sdd why 20261227-l9b-kit-fixo-e-suite-reaproveitada DOCS` para verificar a admissão da DOCS.
Leve para o PR a proposta de anatomia e a exceção dos agentes Claude ligados. Editar o alvo do
link ainda pode impedir a próxima sessão quando o conteúdo diverge do kit fixo. A prova do
publisher deve identificar o SHA medido, e `sdd-worker review-ci <pasta-da-missão> <pr>` deve
medir o próprio HEAD publicado antes da integração. A trilha L8b deve reconhecer o conserto do
journal já entregue em `66d9ef91`.

## Pendências / Decisions for a Human

- Aplicar os cinco trechos na regra de anatomia protegida e conferir os termos do aceite sobre
  agentes ligados e retenção manual. A autorização de merge permanece um ato separado.

## Riscos e não-feitos

- Um checkpoint malformado pode aparecer só na próxima suíte integral. A validação de limpeza
  segue o Git e omite arquivos ignorados.
- A medição de ganho em projetos reais depende da atualização do kit. As jornadas controladas
  não mediram o PR publicado em produção.
- O diff anterior à DOCS já traz uma linha de frontmatter com espaço final em
  `03-leitura-independente.md:4`. A checagem do diff da DOCS passou.

## Achados fora de escopo

- **O reteste focal de QA perde a duração impressa** → `TODO.md`, em Comentário e registro.
  A REVIEW registrou o achado e a DOCS conferiu a entrada e a âncora.

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `só o executor edita código. Ferramenta a mais é superfície de erro que nenhum gate mede.`:
>
> Em `sdd run`, `sdd retry` e `sdd close` reais de projeto, o executável,
> os agentes lidos pelo runner e os templates vêm do commit escolhido ao
> iniciar a chamada. Na preparação da cópia, o runner anuncia o SHA e o
> caminho e informa que as alterações locais da origem foram ignoradas.
> Instalações sem Git mantêm o aviso e registram `kit_sha` nulo.

In `.claude/rules/anatomia-do-agente.md`, after `transfere para a fase (US$ 0,045 para descobrir).`:
>
> A EXEC, a QA e a REVIEW recebem no boot o SHA e o log da última execução de
> `TEST_CMD` que passou com a árvore limpa, desde que o HEAD ainda seja o SHA
> medido e `git status --porcelain --untracked-files=all --ignore-submodules=none`
> retorne vazio. O revisor também pode obter esse aviso de `sdd-worker review-suite`
> quando o Git ignora o diretório de logs. Cada sessão sem aviso válido executa
> sua própria suíte integral. O Git omite arquivos ignorados nessa verificação.

In `.claude/rules/anatomia-do-agente.md`, after ``TODO_FILE`, não compra rodada.`:
>
> Em um `sdd run` real de uma missão do próprio kit, EXEC, QA e REVIEW podem usar
> a última execução verde do mesmo processo. A instalação precisa ter o próprio
> marcador `.git`, e o runner compara o diretório Git comum dela com o do checkout da missão. A execução que servirá de
> prova precisa ter encerrado com rc 0 e com o mesmo HEAD limpo antes e depois.
> O reaproveitamento exige o mesmo comando e perfil de execução, o log legível e
> um HEAD limpo descendente com diferença não vazia restrita à pasta da missão.
> O aviso do gate indica o SHA medido, o HEAD atendido e o log original. A
> comparação seguinte continua partindo do SHA medido.
>
> A próxima execução real de `TEST_CMD` invalida a prova anterior. Interpretação
> inconclusiva do Git exige execução. E2E conserva resultado e log próprios, mesmo
> com texto de comando idêntico. Projetos externos, outras chamadas, o publisher
> e o `review-ci` continuam medindo seus respectivos comandos. A suíte integral
> seguinte volta a conferir a forma dos arquivos de missão, inclusive o checkpoint.

In `.claude/rules/anatomia-do-agente.md`, after `PR no `gh`).`:
>
> A cópia automática ocupa aproximadamente 20 MB por versão usada e fica em
> `~/.cache/sdd/kits/<identidade-do-clone>/<sha-completo>`. O runner verifica
> o vínculo Git com o clone, o HEAD destacado, a limpeza do índice e da árvore
> e os caminhos dos templates. A regra de leitura aponta para os templates
> da cópia. Permissões de escrita do chapéu continuam sendo as do projeto.
> O checkout principal usa a cópia automática mesmo com o HEAD destacado.
> Um worktree vinculado e destacado, escolhido manualmente, é usado no lugar.
> Alterações locais detectadas pelo Git ou falha na leitura do estado desse
> worktree impedem a admissão da corrida e geram um diagnóstico com seu caminho.
> O Claude pode usar um agente regular do projeto. Para um agente instalado
> por symlink, o runner confere o conteúdo antes de cada sessão com `--agent`,
> inclusive no retry interno. Uma diferença ou falha de leitura impede a
> abertura da sessão e indica o link a corrigir.
>
> Para inspecionar as versões, use `git -C <kit-principal> worktree list --porcelain`
> e `git -C <cópia> status --porcelain --untracked-files=all`. Depois de confirmar
> que a cópia está limpa e sem corridas em uso, remova-a com
> `git -C <kit-principal> worktree remove <cópia>`.

In `.claude/rules/anatomia-do-agente.md`, after `não pode sobreviver indefinidamente. A semântica geral de órfãos da execução é preservada.`:
>
> A troca para o kit escolhido ocorre antes de `coordination_enter`. O
> `flock` da cópia protege sua preparação e é liberado antes da admissão no
> checkout do projeto. Chamadas para projetos distintos podem usar a mesma
> cópia. Uma disputa pelo mesmo checkout continua devolvendo
> `CHECKOUT-BUSY` com rc 75, e alterar a cópia ativa aciona a guarda do kit.

## Entradas do TODO conferidas

- **O reteste focal de QA perde a duração impressa**. A âncora `check-worker-admission.py`
  está na linha 141 do handoff de QA. O item tem direção, fonte na REVIEW r2 e atribuição.
- **A campanha do próprio kit para os `sdd run` dos alvos a cada linha do journal**.
  O item manteve o título e recebeu `RESOLVED by 66d9ef91` em `d7dfbadf`. O sensor
  `bash tests/check-todo.sh --resolved TODO.md` reconheceu o SHA, ancestral da ponta desta
  branch. A remoção fica para o pós-merge. A futura L8b cobre a mesma causa.
- As âncoras reindexadas durante a missão passaram em `bash tests/check-todo.sh --anchors TODO.md`,
  com 44 entradas medidas e zero fora do alvo.
