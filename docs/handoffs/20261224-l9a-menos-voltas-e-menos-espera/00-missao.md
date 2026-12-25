---
missao: 20261224-l9a-menos-voltas-e-menos-espera
titulo: Uma volta de conserto custa menos suítes e menos espera, sem afrouxar nenhuma prova
data: 2026-12-24
versao:
branch: feat/l9a-menos-voltas-e-menos-espera
aprovacao: humano-2026-12-24
risk_links: v1
plan_readback: v1
plan_anchors: v1
adr: docs/adr/0038-the-gate-suite-answers-review-and-checks.md
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L9a
---

# Missão — Menos voltas e menos espera

> Escrito pelo `sdd-planner` com o humano presente. É a única fonte da **intenção**; o `01-plano.md`
> é a fonte do **como**. Toda sessão headless começa lendo estes dois.
>
> Nesta missão o humano não estava na sala: o dono delegou as respostas do grill por escrito
> (delegação `full` da campanha `20261117-zerar-as-issues`), e o relay respondeu cada pergunta pela
> opção recomendada. Cada decisão abaixo diz isso, e o que toca uma regra do dono está listado nas
> pendências para o PR.

## Problema (Gemba)

Uma volta de conserto do kit custa caro, e a missão anterior deu muitas voltas. Medido na missão
`20261221-l8a-os-reincidentes` (L8a):

- **A volta.** A volta do R8 levou 1h31, com 7 suítes e 4 levas de Checks: EXEC 43 min (3 suítes e
  2 levas de Checks), gate do EXEC 7,5 min, QA 11 min, gate da QA 8 min, REVIEW 21 min. Fonte: o
  pedido do lote e o handoff de 2026-12-23 sobre a lentidão da QA, guardados pelo worker fora do
  repositório.
- **As voltas.** O checkpoint do L8a fechou 16 itens de conserto (`F<n>` e `R<n>`), e 11 deles
  mexeram na mesma função, a `docs_checklist_rows` do `bin/sdd`. Cada conserto fechou uma forma do
  defeito, e a rodada seguinte achou outra forma na mesma função.
- **A REVIEW repete a suíte.** O mecanismo que deveria passar à REVIEW a suíte que o gate acabou de
  rodar nunca gravou uma prova com o Codex: 38 suítes de gate do L7b ao L8a, nenhuma prova, e a
  REVIEW do L8a rodou a suíte cinco vezes a mais (item aberto do `TODO.md`, "O reaproveitamento da
  suíte na REVIEW nunca funcionou com o Codex"). Fora do kit o verbo `review-suite` nem oferece a
  prova (#614), e um comando do Claude Code no meio da suíte a apaga (item com `RECURRED 1`).
- **Os Checks repetem os sensores.** 20 das 24 linhas do checkpoint do L8a começam rodando um
  sensor inteiro (`check-worker.sh`, 456 s sozinho; `check-gates.sh`, 229 s), e a QA e a REVIEW
  rodam esses sensores de novo sobre o commit em que a suíte do gate acabou de rodá-los.
- **A QA reabre pelo registro.** O `qa_review_ahead_of` compara a árvore inteira fora da pasta da
  missão. No L8a, um achado escrito no `TODO.md` e os textos da fase DOCS reabriram a QA duas vezes
  (684 s e 1 629 s medidos no `pipeline.log`), sem nenhum código novo para testar.
- **O `review-ci` roda antes dos bots.** No PR #628 a resposta ao bot mudou o head e custou mais
  34 min de suíte (#640). No PR #647 a suíte do `local/ci` rodou em três commits, e só o último
  respondeu aos bots.
- **O Codex morre pelo relógio.** O teto de um turno é fixo em 3 600 s no `bin/sdd-codex` (#641).
  No ledger de autonomia, 12 de 551 sessões do Codex acabaram com rc 124. Nas 12 o último registro
  veio 0 s antes do corte e o maior intervalo sem evento foi de 1,7 min: estavam trabalhando, 11
  delas esperando uma segunda ou terceira suíte. No L8a o dono autorizou 7 200 s, e foi preciso
  editar a cópia do kit.
- **O recibo do plano para a corrida à toa.** No L8a a QA escreveu o `F1` depois de uma linha em
  branco, e o `sdd run` parou no PLAN com rc 2: o `normalized_checkpoint` descarta a linha `F` e
  conserva a linha em branco.

## Métrica

Fatos binários, um por incremento: os Checks do `checkpoint.md` imprimem o valor esperado.

Medida de campo, na **primeira missão que rodar sobre o kit já mergeado**, contra a tabela da volta
do R8 (esta missão não se beneficia das próprias mudanças: o `sdd` do PATH é o checkout principal,
que ela não edita):

| O que se conta | Antes (L8a) | Alvo |
|---|---|---|
| Suítes numa volta de conserto | 7 | 5 ou menos (a REVIEW não roda a sua; a QA já não roda desde o #645) |
| Levas de Checks que rodam sensor numa volta | 4 | sem alvo nesta missão: o reúso saiu (decisão 11) |
| Reaberturas da QA só por registro | 2 na missão | 0 |
| Corridas do `review-ci` por rodada de bots | até 3 | 1 |
| Consertos seguidos na mesma função depois do segundo | 9 | no máximo 2 (alvo do lote; o aviso não para a linha) |
| Relógio de uma volta de conserto | 1h31 | abaixo de 1h31, com o número medido |

## Resultado esperado

A REVIEW abre sabendo que a suíte já passou naquele commit, pelo mesmo aviso simples que a EXEC e a
QA leem, e o mecanismo antigo de prova deixa de existir. Os Checks continuam
rodando os sensores de verdade (decisão 11). A QA não é
reaberta por `TODO.md`, catraca, `README.md`, `CONTEXT.md`, `KAIZEN_LOG.md` nem pelos documentos do
primeiro nível de `docs/`. A REVIEW e a QA são avisadas quando dois consertos caíram no mesmo
lugar, e o leitor da checklist da DOCS ganha uma prova geradora. O ato `review` do worker roda o
`review-ci` uma vez, depois dos bots. O teto do turno do Codex vira chave de config, e o recibo do
plano aceita a linha em branco antes do `F<n>`.

## Fora de escopo

- **Vigiar silêncio no lugar de duração.** As 12 sessões mortas estavam trabalhando; o maior
  silêncio em 551 sessões foi de 6,5 min. Fica só o teto configurável. O vigia vai como entrada
  proposta do `TODO.md`, no `01-plano.md`.
- **A regra de entrada do `TODO.md` nos chapéus.** Fica para o lote L8g, como entrada proposta com
  os sete lugares, no `01-plano.md`.
- **Reaproveitar a suíte entre o commit do código e o commit da rodada.** Não cabe sem afrouxar
  prova: no kit, o arquivo da rodada é lido pela própria suíte. Fica a medida (443 s por corrida).
- **Reaproveitamento na EXEC.** O executor mede antes do commit, com a árvore suja.
- **Checks respondidos pelo log da suíte (era o I3).** Retirado em 2026-12-25 pela decisão 11. Volta em
  outra missão, com desenho mais simples; o item está no `TODO.md`.
- **Mudar `--review` e `--verified-inputs`** do `tests/check-checkpoint.sh` (ADR 0029, a parte dos
  Checks).
- **O L9b**: kit fixo por corrida e checklist da DOCS em formato fechado. É decidido com o dono.
- **O item aberto "Duas tabelas completas em itens seguidos de lista…"**: limite aceito pelo dono
  no L8a. A prova geradora o conta como recusa a mais, sem reprovar.

## Gate PLAN-AUTO

Preenchido pelo `sdd-planner` **com evidência**. Todos ✅ → `aprovacao` fica vazio do mesmo jeito: o
humano lê o plano no passo de aceite do `/sdd-plan` e aprova com `sdd approve`. O `auto` só entra
quando o humano o pediu no grill, e aí o pipeline segue sozinho até o PR (ADR 0018 §3 do kit sdd).
Qualquer ✗ → `aprovacao` fica vazio e o runner para pedindo aprovação humana explícita, nomeando o critério.

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas (🚩 vazia ou itens deferidos com dono) | ✅ | 7 perguntas, 7 respostas devolvidas pelo relay (decisões 2 a 8); nenhuma em aberto |
| b | Checklist kaizen 100% ✅ e checklist DDD 100% ✅ ou `n/a` justificado | ✅ | seções abaixo; DDD `n/a` |
| c | Plano passa no teste de autocontenção (sessão nova só com 00/01/checkpoint executa) | ✅ | Parecer APTO em `03-leitura-independente.md`, de sessão nova e só de leitura (a terceira) |
| d | Todo incremento do `checkpoint.md` tem Check executável (comando → esperado), vermelho no HEAD pelo `tests/check-checkpoint.sh --red` do kit | ✅ | `--check` rc 0 (`5 row(s), 5 under the anchor rule, none blind`); `--red` rc 0 (`5 pending Check(s), every one red at HEAD`: I1 `0 0 0 0`, I2 `0 0`, I3 `0 0 0 0`, I4 `0 0 0 0`, I5 `0 0`); `--risks` rc 0 |
| e | `versao:` confirmada pelo humano (ou `JIRA_ENABLED=false`) | ✅ | n/a: `JIRA_ENABLED=false` |
| f | `adr:` é uma decisão — um caminho, ou o literal `none` (alocado por `sdd adr new`) | ✅ | `docs/adr/0038-the-gate-suite-answers-review-and-checks.md`, alocado por `sdd adr new`; emenda a ADR 0029; `sdd adr check --phase plan` rc 0 |

## Checklist kaizen (`kaizen-software`)

> O K8 desta tabela é prosa: quem dispensa a entrada do KAIZEN_LOG.md é só o literal kaizen_log: skipped no frontmatter, decidido com o humano no grill.

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba — fui ver onde o trabalho acontece | ✅ | Li o código das cinco frentes, o ledger de autonomia (551 sessões do Codex), o `pipeline.log` e o checkpoint do L8a, um log real de suíte de gate, e medi os cabeçalhos de hunk dos 16 consertos do L8a |
| K2 | Problema declarado com métrica | ✅ | Tabela da volta do R8 como antes; um Check binário por incremento e a tabela de campo acima |
| K3 | Desperdícios identificados e cortados | ✅ | Sai um mecanismo de 37 linhas de referência no `bin/sdd` que nunca funcionou; o vigia de silêncio, o reúso entre dois commits e a regra do `TODO.md` ficaram fora; oito incrementos viraram cinco |
| K4 | Fatiamento incremental, cada fatia verificável | ✅ | Cinco incrementos, cada um com Check próprio e reversível sozinho; o que apaga vem primeiro |
| K5 | Check por artefato (rótulo ≠ artefato) | ✅ | Cada Check lê a linha `ok` de uma sonda durável, ancorada em `^  ok    `, nunca o "passou" da sessão |
| K6 | Jidoka — o que para a linha está definido | ✅ | Suíte vermelha, `check-mutation.sh --anchors` vermelho e âncora do `TODO.md` fora do alvo param o incremento; nada novo desta missão é parada, só aviso |
| K7 | SDCA — a melhoria vira padrão (doc/rule/teste) | ✅ | Sondas nos sensores, mutantes novos, a forma do Check nos três chapéus e no template, e o texto proposto da rule `anatomia-do-agente.md` |
| K8 | Registro no KAIZEN_LOG | ✅ | `kaizen_log:` fica vazio: a entrada é devida na DOCS, com o antes medido e as medidas unitárias; a medida de campo fica nas pendências, com dono |

## Checklist DDD (`ddd`) — condicional

> Acionado **só** quando a missão toca modelagem de domínio/arquitetura (aggregates, bounded
> contexts, eventos, entidades novas, contratos entre módulos). Missão mecânica/visual/trivial →
> marque `n/a — sem toque de domínio` com uma linha de justificativa. Em dúvida, acione.

`n/a — sem toque de domínio: a missão mexe em avisos de boot, num sensor de Checks, numa lista de caminhos e em duas chaves do runner; nenhum agregado, contexto ou evento do pipeline muda, e o único contrato novo (o recibo ao lado do log da suíte) está na ADR.`

## Decisões do grill (não re-litigar)

1. **Check pode reaproveitar o resultado da suíte, só nestas condições:** resultado verde, mesmo
   commit, árvore limpa. Vermelho, outro commit, árvore suja ou sensor fora da suíte → o Check roda
   de verdade. A prova é a saída do sensor, nunca o "passou" da sessão. Decisão do próprio dono, de
   2026-12-24 12:22, trazida no pedido do lote; não foi pergunta do grill.
2. **Do item "vigiar silêncio", entra só o teto configurável do turno do Codex (#641).** Chave
   `CODEX_MAX_TURN_SECONDS` no `.sdd/config.sh`, default 3 600 s, de 1 a 14 400 s, validada no
   `load_config`. Vale só o arquivo: a variável de mesmo nome no ambiente é ignorada, o runner
   entrega o valor ao adaptador por argumento, e o ambiente só baixa o teto
   (`SDD_CODEX_MAX_TURN_SECONDS`, como hoje).
   Por quê: as 12 sessões mortas pelo relógio estavam trabalhando (último registro
   0 s antes do corte, maior intervalo de 1,7 min), e o maior silêncio em 551 sessões foi de
   6,5 min; um vigia de 30 min não teria salvo nenhuma. Muda uma ideia que o dono aprovou
   (CompozyOS 4). Resposta delegada por escrito, não vista pelo dono na hora.
   - answer: (recommended)
3. **A QA deixa de ser reaberta por uma lista positiva curta de registros:** `$TODO_FILE`,
   `tests/health-baseline.txt`, `README.md`, `CONTEXT.md`, `KAIZEN_LOG.md` e `docs/*.md` só do
   primeiro nível. Continuam reabrindo: `CHANGELOG.md`, `CLAUDE.md`, `PRODUCT.md`, `agents/`,
   `templates/`, `config/`, `commands/`, `.claude/`, código, testes e toda subpasta de `docs/`. Por
   quê: é o caso que se repete em toda missão (o registro da própria QA, da REVIEW e da DOCS), e a
   lista é positiva para que caminho novo reabra por omissão. Emenda a decisão 1 do L6d. Risco: um
   documento que ensina um comando errado, ou um `README.md` que o alvo exibe, deixa de ser
   percorrido pela QA depois do veredito; a suíte continua rodando em todo gate. Resposta delegada
   por escrito, não vista pelo dono na hora.
   - answer: (recommended)
4. **A REVIEW recebe o mesmo aviso simples da EXEC e da QA, e o mecanismo antigo de prova da suíte
   é apagado.** O `sdd-worker review-suite` continua rodando a suíte e passa a imprimir o aviso em
   qualquer repositório (fecha a #614). Por quê: o mecanismo nunca gravou uma prova com o Codex, e
   o aviso do #645 diz a mesma coisa com uma linha. Emenda a ADR 0029, por ADR nova. Risco: a
   validade passa a ser só mesmo commit e árvore limpa; arquivo ignorado não é visto, nem mudança
   que o `git status` não mostra (modo de arquivo sob `core.filemode false`, fim de linha sob
   `core.autocrlf`), que a prova antiga comparava; o
   `gate_REVIEW` e o `review-ci` continuam rodando a suíte. Resposta delegada por escrito, não vista
   pelo dono na hora.
   - answer: (recommended)
5. **O aviso de mesmo lugar entra no boot da REVIEW e da QA, com nome de função e sem arquivo de
   teste.** Até 5 lugares com 2 ou mais itens de conserto feitos, cada um com os ids, tirados do
   cabeçalho de hunk do `git show -U0`; ficam fora `*.md`, a pasta da missão e arquivo de teste por
   padrão fixo de caminho. O kit ganha `.gitattributes` com `diff=bash` e `diff=python`. É aviso,
   nunca parada. Por quê: no L8a ele teria disparado depois do segundo conserto na
   `docs_checklist_rows`, nove consertos antes do último. Riscos: o padrão de teste é palpite e é
   mais uma lista fixa; o nome é aproximado (1 de 4 lugares do L8a saiu atribuído à função
   vizinha); o `.gitattributes` muda o cabeçalho do `git diff` para todos no kit; o ato `review` do
   worker não recebe o aviso. Resposta delegada por escrito, não vista pelo dono na hora.
   - answer: (recommended)
6. **O teste gerador do leitor da checklist da DOCS entra como prova opcional dentro da suíte.**
   Arquivo em `tests/`, semente fixa, 2 500 documentos, chamado pelo `tests/check-gates.sh`;
   vermelho só quando uma linha pendente escapa; recusa a mais é só contada; sem o `markdown_it`
   instalado imprime `skip` e segue verde. Por quê: em 18 500 documentos gerados nenhum pendente
   escapou e 386 foram recusados a mais, em 2 a 8 s por corrida. Riscos: a cobertura muda de
   máquina para máquina; um erro do oráculo deixaria a suíte vermelha para toda missão do kit em
   voo; cerca de 2 s e 11 s de CPU a mais por suíte; cobre só a `docs_checklist_rows`; o L9b pode
   aposentar o leitor. Resposta delegada por escrito, não vista pelo dono na hora.
   - answer: (recommended)
7. **Só o Check escrito com `2>&1` lê a suíte.** O runner grava o commit ao lado do log da suíte
   verde; `tests/check-checkpoint.sh --green … --suite-log <log>` usa o trecho do sensor quando o
   recibo nomeia o HEAD, a árvore está limpa e o log termina em `suite green`; o resto roda de
   verdade, e a saída diz quais itens a suíte respondeu; no replay da REVIEW o registro de um Check
   respondido pelo log diz `suite`, nunca `executed`, e a rodada seguinte não o reaproveita.
   Vale para a QA, a REVIEW e o ato `review`
   do worker, não para a EXEC. O chapéu do planner, o do revisor, o da QA e o
   `templates/checkpoint.md` pedem essa forma. Por quê: o log da suíte tem a saída mesclada de cada
   sensor, e só essa forma lê a mesma coisa. Riscos: a sessão é quem passa o caminho do log (um log
   forjado engana só a própria sessão; os gates continuam rodando a suíte); arquivo ignorado não é
   visto; o sensor rodou no ambiente da suíte; o ganho depende da prosa dos chapéus; e só há ganho
   onde os Checks rodam `bash tests/check-S.sh` e a suíte é um `tests/run-all.sh` com um cabeçalho
   por passo, que hoje é o kit (num alvo sem essa forma tudo roda de verdade). Resposta delegada por
   escrito, não vista pelo dono na hora.
   - answer: (recommended)
8. **Id e branch:** `20261224-l9a-menos-voltas-e-menos-espera` e
   `feat/l9a-menos-voltas-e-menos-espera`. Resposta delegada por escrito, não vista pelo dono na
   hora.
   - answer: (recommended)
9. **Escrito sem pergunta, sem objeção do relay:** ADR nova, porque a missão emenda a ADR 0029 e
   cria um contrato entre o runner e o sensor de Checks; `kaizen_log:` vazio, com a entrada devida;
   `qa:` vazio, porque a QA roda (o kit não tem interface, e a sessão da QA percorre a jornada por
   linha de comando); DDD `n/a`; a missão roda por `sdd run` no worktree ligado dela, então nenhum
   incremento escreve o `20-handoff-exec.md`.
10. **A ordem de publicação do ato `review` (#640):** depois do push da rodada, pedir e esperar os
    bots, dispor e resolver os achados, esperar a resposta, e só com o head parado rodar o
    `review-ci`, uma vez. Um commit que só registra a disposição também move o head, e há
    dois casos: o que muda só a pasta da missão é empurrado e ganha o seu `@codex review` antes do
    `review-ci`; o que toca qualquer caminho fora dela (o `TODO.md`, a catraca, o diário da
    campanha) volta ao começo da rodada, como um conserto de código, porque o `pr-ready` recusa todo
    commit posterior ao `reviewed_head` fora da pasta da missão.
    É a direção já escrita no item do `TODO.md`; a ordem antiga custou 34 min
    no #628 e três suítes no #647.

11. **O I3 sai desta missão (emenda de 2026-12-25; substitui as decisões 1 e 7 aqui).** O dono decidiu
    na conversa: "Pode tirar, depois ele o i3 volta mais simples". Por quê: os cinco incrementos
    ficaram prontos em 2 h, e as 7 h seguintes foram 11 consertos (`F1` a `F4`, `R1` a `R7`), todos no
    reúso do log pelo `tests/check-checkpoint.sh`; quase todo conserto abriu outro caso de verde
    indevido, e a r4 deu nota geral C. O `R8` reverte o I3 e os 11 consertos. As linhas deles saem do
    `checkpoint.md`, porque os Checks mediam código que não existe mais; os commits, as rodadas r1 a
    r4 e as notas ficam como histórico. O I1, o I2, o I4 e o I5 não mudam. Onde o texto desta pasta
    ainda citar o reúso do log, vale esta decisão.

## Pendências para o humano

Tudo abaixo vai para o corpo do PR, para o aceite do dono. Nada bloqueia o pipeline.

- **Ideia aprovada que mudou (CompozyOS 4).** Entra só o teto configurável; o vigia de silêncio não
  foi construído. Medida: as 12 sessões mortas estavam trabalhando, e o maior silêncio em 551
  sessões foi de 6,5 min (decisão 2).
- **Decisão 1 do L6d emendada.** A QA deixa de ser reaberta por seis caminhos de registro, com o
  risco escrito na decisão 3.
- **ADR 0029 emendada**, pela ADR nova desta missão: a REVIEW lê o aviso simples, e a prova antiga
  da suíte sai (decisão 4). Com ela sai a comparação dos insumos: uma mudança que o `git status` não
  mostra deixa de forçar a suíte na sessão da REVIEW. Os gates continuam rodando a suíte.
- **Aviso de mesmo lugar** e o `.gitattributes` novo do kit, com os riscos da decisão 5.
- **Prova geradora dentro da suíte** e o crédito ao `markdown-it-py` no `README.md`, com os riscos
  da decisão 6.
- **O I3 foi retirado** (decisão 11): os Checks seguem repetindo os sensores, uns 10 min na r4.
- **Rule protegida.** O texto novo de `.claude/rules/anatomia-do-agente.md` sai como proposta em
  `proposta-anatomia-do-agente.md`, nesta pasta; a DOCS o leva ao `45-docs.md`, e quem aplica é o
  worker ou o dono, no PR (ADR 0037 §3: o `pr-ready` espera a aplicação).
- **Medida de campo.** A tabela da seção Métrica é medida na primeira missão que rodar sobre o kit
  mergeado. Dono: o worker da campanha, que registra o resultado no diário dela e no
  `KAIZEN_LOG.md`.
- **Duas entradas propostas para o `TODO.md`** estão no `01-plano.md`: o vigia de silêncio, com a
  medida, e a regra de entrada do `TODO.md` nos chapéus, para o L8g. O relay decide se a primeira
  passa pela regra de entrada.
- **O PATH de quem lança a corrida.** Até o I1 entrar, a suíte tem um mundo que oscila quando o
  PATH traz a pasta `rm-guard` do Claude Code. Lançar a corrida sem ela.
- **O teto do turno nesta corrida.** O I1 mexe em três sensores grandes (o `check-worker.sh` leva
  456 s sozinho) e roda a suíte. Sob o Codex, com o turno de 3 600 s, a sessão pode morrer pelo
  relógio como as 12 do ledger, e a chave nova não vale para a corrida que a cria.
  Hoje o ambiente só baixa o teto (o adaptador recusa acima de 3 600), então o que o worker escolhe é
  o engine do lançamento.
