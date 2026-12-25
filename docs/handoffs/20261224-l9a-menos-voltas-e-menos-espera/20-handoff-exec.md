---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2aefb-2847-7952-b233-e1103dc488ee
data: 2026-12-25 18:10
gate: "tests/run-all.sh em 5a88ff6b154588f0e7cd9bc8db8c56cc67bb033e com as duas referências do TODO.md corrigidas deu rc 0 (suite green) em 23 passos, com 1080 âncoras de mutação válidas. Evidências em /tmp/sdd-l9a-anchors.I6dJzW/."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R11 está feito em `f2c5de1f`, que também substitui o conserto do F6 (`822105a1`).
O dono mandou parar a corrida e trocar pela versão de uma linha em 2026-12-25.
`run_check_cmd` voltou ao que era antes do F6, e a guarda do `review-suite` confere o nome atual do log.
A suíte do gate EXEC passou em 23 passos após a correção das duas referências no `TODO.md`.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- HEAD do reteste do gate EXEC `5a88ff6b`, com as duas referências do `TODO.md` corrigidas.
- `tests/run-all.sh` deu rc 0 (`suite green`) em 23 passos, com 1080 âncoras de mutação válidas.
- `E2E_CMD` está vazio. A jornada desta missão usa a linha de comando.

## O que foi feito

- `85e840c1` — I1. A REVIEW recebe o aviso da suíte e o worker espera os bots antes do `review-ci`.
- `d97fe224` — I2. O recibo aceita a linha em branco antes do conserto e o teto do Codex vira configuração.
- `ff563bf3` — I3, revertido por R8. Os registros de F1 a F4 e R1 a R7 nesta seção são históricos.
- `c67c3b67` — I4. O boot indica consertos repetidos e o gerador verifica a checklist da DOCS.
- `4eff86fd` — I5. A QA preserva o veredito para os registros listados. Código novo, mudanças em subpastas de `docs/` e arquivos dentro de `README.md/` reabrem a QA.

### Retorno da QA — F1

- `5f0bd15b` — Quando sobra um caminho de sensor na célula após a substituição, o leitor recusa
  o reúso do log e executa a célula. Na regressão, a contagem entre A e B interrompe o prefixo
  que o leitor consegue substituir. A sonda falhou com rc 90 antes do conserto, com testemunha
  `b` e decisão `suite`. Depois do conserto, o reteste com o log parcial imprimiu `1 1`,
  registrou `executed` e deixou a testemunha `a b`. O controle com os dois sensores contíguos
  e cobertos continuou usando o log.

### Retorno da REVIEW — rodada r1

- `c9ffc12c` — R1 vincula os trechos reutilizáveis a um recibo do produtor compatível. A sonda
  confirma que um comando diferente com cabeçalho igual executa o sensor correto e preserva as
  duas invocações válidas do produtor.
- `7ec3d723` — R2 valida o prefixo e todas as contagens antes de preparar a projeção. A contagem
  de arquivo vê o estado deixado pelas linhas anteriores em execução serial. O caso dependente
  de ordem e o fallback imprimiram `1 0`, rc 1. O fallback deixou a testemunha `a fim`.
  O caminho indireto com log parcial imprimiu `1 1` como `executed`, com testemunha `a b`.
  O controle com dois sensores cobertos imprimiu `1 1` como `suite`, sem executar A nem B.

### Retorno da QA — F2

- `7d058128` — O reúso aceita contagens sobre a saída capturada. A célula que conta linhas
  de um arquivo segue a execução normal para ler a prova depois da atualização pelo sensor.
  A regressão sobre a implementação de `c350ab9a` encontrou `1 1`, rc 0, com decisão `suite`
  e testemunha vazia. Depois do conserto, o percurso da QA com recibo genuíno do mesmo HEAD
  deu `1 0`, rc 1, com decisão `executed`, testemunha `a` e conteúdo `stale` em `proof.txt`.
  O controle integral do F1, com A e B cobertos, deu `1 1`, rc 0, como `suite`, com a
  testemunha vazia. [Percurso da QA](https://github.com/j0ruge/sdd_agents/blob/c350ab9a87a5da3c3b4b7b213ab5d975916f8bc1/docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/30-handoff-qa.md#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza).

### Retorno da REVIEW — rodada r2

- `15f4f006` — R3 confere a ordem serial efetiva e exige passos consecutivos. Com ordem invertida,
  cabeçalhos impressos ao fim ou um passo intermediário, o Check deu `1 0`, rc 1, decisão
  `executed` e testemunha `a b`. O controle serial compatível deu `1 1`, rc 0, decisão
  `suite` e testemunha vazia.
- `60398543` — R4 avalia as projeções antes de agendar os Checks ao vivo. Na reprodução da r2,
  as duas células deram `0` e decisão `executed`, com rc agregado 1. Com `SDD_TEST_JOBS=2`,
  houve uma chamada ao sensor com ou sem o log. A sonda também conferiu uma terceira célula
  respondida pelo log como `suite` e duas chamadas ao vivo com `SDD_TEST_JOBS=1`.

### Retorno da REVIEW — rodada r3

- `36ce44fe` — R5 exige que o primeiro sensor de uma célula com várias capturas seja o
  primeiro passo declarado e registrado na suíte serial. O caso com preparo anterior deu
  `1 0`, rc agregado 1 e decisão `executed` com ou sem recibo. A testemunha foi `a b`.
  O controle com A e B abrindo a suíte deu `1 1`, rc agregado 0, decisão `suite` e
  testemunha vazia com o log. A sonda também mede o preparo omitido na declaração
  reconhecida pelo leitor e o preparo omitido nos cabeçalhos do log.

### Retorno da QA — F3

- `523baa6e` — A primeira captura precisa corresponder ao primeiro passo declarado e
  registrado da suíte serial. Em TDD, `bash tests/check-checkpoint.sh` deu rc 90 antes
  do conserto. A sonda viu a projeção indevida de `1`, decisão `suite` e testemunha vazia.
  Após o conserto, `prep-one` deu `0`, rc agregado 1, `executed` e testemunha `b`
  com e sem recibo. Com o log, `clean-one` deu `1`, rc 0, `suite` e testemunha vazia.
  O reteste percorreu também `prep-two` e `clean-two`, os controles de R5.

### Retorno da REVIEW — rodada r4

- `f4875715` — R6 recusa o reúso se houver preparo fora dos passos declarados ou registrados.
  Os controles do produtor com preparo invisível dão `1 0` ou `0`, rc agregado 1,
  decisão `executed` e testemunha dos sensores. A suíte serial sem preparo preserva
  `suite`, as contagens esperadas e a testemunha vazia.
- `5b8fe362` — R7 posiciona o sensor de checkpoint depois de `bash -n` e da análise
  sintática do Python. O leitor só abre essa exceção para o conteúdo auditado do
  produtor e dos dois auxiliares, com os dois cabeçalhos presentes uma vez e na ordem
  esperada. Antes do conserto o replay genuíno deu `1`, rc 0, `executed` e testemunha
  `checkpoint`. Depois deu `1`, rc 0, `suite` e testemunha vazia. A suíte paralela
  e os controles com cabeçalho ausente, duplicado ou extra dão `1`, `executed` e
  testemunha `checkpoint`. Preparo introduzido em cada arquivo auditado dá `0`, rc 1
  e `executed` com a mesma testemunha. A fixture usa o worker e os três arquivos do
  produtor reais, com substitutos para os sensores da suíte.

### Retorno da QA — F4

- `553e967f` — O leitor descarta o trecho aberto quando encontra um comando do produtor
  cuja saída pode se misturar à do sensor. A sonda falhou com rc 90 antes do conserto.
  Após o conserto, `produtor-final` e `produtor-entre` deram `0`, rc 1, decisão
  `executed` e testemunha `a` com e sem log genuíno. Nos controles `sensor-final`
  e `sensor-entre`, o resultado foi `1` e rc 0 nos dois percursos. Com o log, a
  decisão foi `suite` e a testemunha ficou vazia. Sem o log, os controles deram
  `executed` e testemunha `a`. Os testes anteriores reinicializam suas entradas
  fora do produtor para que continuem medindo as regras de ordem e de leitura de arquivos.

### Retorno da REVIEW — R8

- `0839c968` — Retirou I3 e seus consertos conforme a decisão 11 da missão. Os Checks voltaram
  a executar os sensores e o leitor voltou a recusar `--suite-log`.

### Retorno da QA — F5

- `93b70039` — A verificação do recibo também tenta retirar uma única linha em branco por
  bloco de consertos. A sonda `bash tests/check-codex-runner.sh` deu rc 1 antes do conserto
  por recusar a entrada de F5. Na suíte final, a asserção passou e o Check imprimiu `1`.
  A jornada em [F5](30-handoff-qa.md#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)
  deu `0 0 0 1 1` para o recibo original, F5 após a linha aprovada, F5 após as duas linhas,
  a edição do Check e a linha em branco acrescentada sozinha, respectivamente.

### Retorno da REVIEW — rodada r5

- `1f539c8d` — Os novos recibos de aprovação registram os IDs dos consertos já presentes. O leitor protege os separadores desses consertos ao normalizar o checkpoint, inclusive quando há outro conserto logo depois.
  A reprodução de R9 passou de `0 0` a `0 1` para cada tipo de conserto, com o recibo original aceito primeiro. F5 manteve `0 0 0 1 1`.
  Das 36 sabotações de código, 35 deram vermelho. A reposição isolada da atribuição antiga de cabeçalho ficou sem uso. Reativar a emissão pelo cabeçalho antigo fez a sonda de R9 falhar.

### Reteste do gate EXEC após R9

- `c0da4c4f` — A fixture de aprovação delegada inclui o arquivo da missão e faz o
  substituto de `sdd approve` ler e validar o `y` recebido pela entrada padrão. O log do
  gate registrou um pipe quebrado quando o substituto encerrou antes da escrita. A prova
  isolada reproduziu a falha no caso estável também na base `27063132`. Com a correção,
  o caso estável aprovou e os casos com base ou HEAD alterado continuaram recusados.
  A suíte inicial passou no commit `d117ea03`, confirmando a intermitência. A suíte
  após o conserto deu suite green em 23 passos, com 1080 âncoras válidas. A alteração ficou no sensor.

### Retorno da REVIEW — rodada r6

- `17fc305b` — R10. A suíte copia os três artefatos e o recibo da reprodução para uma pasta temporária.
  O recibo foi emitido pelo leitor de `1cb63dc0`. A linha em branco final do checkpoint integra a amostra.
  As quatro sondas da versão anterior passaram mesmo com a alteração de formatação da r6. Com a
  entrada fixa, essa alteração fez a verificação original falhar com rc 1. O leitor em execução na
  suíte aceitou a entrada e também a versão com uma linha de conserto precedida por um separador.
  Os Checks F5, R9 e R10 imprimiram `1` cada.

### Retorno da QA — F6

- `822105a1` — O worker consulta o Git sobre o caminho reservado antes de gravar a saída.
  Quando o caminho aparece no status, descarta o arquivo vazio e encaminha a saída da suíte para stderr.
  A sonda isolada falhou com rc 1 antes do conserto e passou depois. O reteste pelo verbo público deu
  rc 0 e checkout limpo com a pasta ignorada e com a regra restrita a `review-test.log`.
  O primeiro alvo publicou o aviso com o SHA e um log que contém `SUITE_OK`. O segundo imprimiu
  `SUITE_OK` em stderr, com stdout vazia. A sonda também passou com uma regra só para
  `worker-review-test-*.log`. Na execução sem log, uma suíte com rc 7 preservou esse código
  e uma suíte que criou arquivo não rastreado foi recusada com rc 1.
  A primeira corrida da suíte completa registrou `kit-touched` durante o ajuste das âncoras do TODO.
  A corrida com a árvore estabilizada passou em 23 passos e validou as 1080 âncoras.

### Bloqueio do gate EXEC após F6

O passo `the worker answers from artifacts` reprovou no log
`gate-exec-test-20261225-121706-327DA4.log`. A função `review_suite_log_paths` em
`tests/check-worker.sh:2736` tenta criar o commit no repositório temporário.
O Git devolveu `Author identity unknown` antes de a sonda chamar `review-suite`.

A mesma função, extraída para `/tmp/sdd-f6-gate.JvH0GzbM/probe.sh`, deu rc 1 com
`GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` e sem identidade de autor ou committer
no ambiente. A repetição com identidade fictícia fornecida só ao processo deu rc 0 nos três
cenários. A repetição local da suíte também aprovou a asserção de F6.
Os logs e códigos de saída estão em `/tmp/sdd-f6-gate.JvH0GzbM/`.

**Desbloqueado.** `6958b9ef` passou a identidade de fixture ao commit da sonda. Com
`GIT_CONFIG_GLOBAL=/dev/null` e `GIT_CONFIG_NOSYSTEM=1`, `tests/check-worker.sh` deu rc 1 antes e
rc 0 depois, e `tests/run-all.sh` deu rc 0.

### Retorno da REVIEW, rodada r7, R11

- `f2c5de1f` tira do `run_check_cmd` a reserva do log e troca, na guarda de `review_suite_produce`, o nome
  conferido (`review-test.log` por `worker-review-test-probe.log`). Nada é criado antes da resposta do Git.
  A matriz e a sobreposição da r7 deram rc 0 em todos os alvos de suíte verde.

### Revalidação do gate EXEC após DOCS

O gate registrou uma falha no passo `lint: the runner and the whole suite` ao atingir o
limite de 680 segundos. Em `12be613c`, com a árvore limpa, `tests/run-all.sh` rodou com o
mesmo limite e encerrou com rc 0. A falha de lint não se repetiu e sua causa segue
indeterminada. O reteste verificou os 23 passos e 1080 âncoras. Os dez incrementos
já estavam concluídos e o registro desta execução se limita ao handoff e às notas.

- Log do gate em `.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/gate-exec-test-20261225-171224-5KSRdx.log`.
- Saída e código de retorno do reteste em `/tmp/sdd-l9a-exec.GdYwwLDN/`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Dez incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto para avaliação no PR, sujeito à decisão 11 da missão. |
| `tests/check-codex-runner.sh` | Regressões de F5, R9 e R10 e controles do recibo com `snapshot`, `record` e `check`. |
| `/tmp/sdd-f5.48GU0SLy/sensor-red.log` e `/tmp/sdd-f5.48GU0SLy/qa-red.log` | Falha do sensor e reprodução antes do conserto. |
| `/tmp/sdd-f5.48GU0SLy/qa-green.log` e `/tmp/sdd-f5.48GU0SLy/suite-green.log` | Reteste da jornada e suíte após o conserto. |
| `/tmp/sdd-r9.WPurmgtY/probe-red.log` e `/tmp/sdd-r9.WPurmgtY/suite-green.log` | Sonda de R9 antes do conserto e suíte após o conserto. |
| `/tmp/sdd-r9.WPurmgtY/review-green.log`, `/tmp/sdd-r9.WPurmgtY/f5-green.log` e `/tmp/sdd-r9.WPurmgtY/sabotage.log` | Retestes de R9 e F5 e resultados das sabotações. |
| `/tmp/sdd-l9a-gate.SaqOJ9Bp/red.log`, `/tmp/sdd-l9a-gate.SaqOJ9Bp/red-base.log` e `/tmp/sdd-l9a-gate.SaqOJ9Bp/green.log` | Reprodução da aprovação estável e controles antes e depois da correção. |
| `/tmp/sdd-l9a-gate.SaqOJ9Bp/suite-fixed.log` | Suíte completa após a correção da fixture. |
| `tests/fixtures/plan-readback-before-inventory/` | Os quatro arquivos históricos usados por R10. |
| `/tmp/sdd-r10.2tiQBcJi/suite.log` | Suíte com os três Checks de recibo verdes. |
| `/tmp/sdd-r10.2tiQBcJi/probe-mutant.log` e `/tmp/sdd-r10.2tiQBcJi/sabotage.log` | Controle de formatação da r6 e sabotações por linha. |
| `tests/check-worker.sh` | Regressão de F6 com três regras de exclusão do Git. |
| `/tmp/sdd-f6.k2jJgvzb/probe-red.log`, `/tmp/sdd-f6.k2jJgvzb/qa-red.log` e `/tmp/sdd-f6.k2jJgvzb/qa-green.log` | Falha da sonda e percurso público antes e depois do conserto. |
| `/tmp/sdd-f6.k2jJgvzb/suite-final.log` | Suíte completa na árvore estabilizada. |

## Boot da próxima fase

Após o reteste do gate EXEC, retome pelo [checklist da DOCS](45-docs.md#boot-da-próxima-fase).

Reteste R11 e F6 pelo verbo público. Para R11, use `.sdd/logs` como arquivo versionado e espere rc 0
com `SUITE_OK` em stderr. Num alvo que não ignora o log, mantenha a primeira chamada na consulta
de exclusão e execute uma segunda chamada independente. Espere rc 75 com `CHECKOUT-BUSY` na segunda
e árvore limpa durante a sobreposição. Após a primeira terminar com rc 0, repita a segunda e
espere rc 0. A sonda automatizada também cobre a chamada aninhada sob a mesma admissão, com rc 0
nas duas. Veja o [reteste de QA](30-handoff-qa.md#r11--destino-do-log-e-concorrência).

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md).
Rode `bash tests/check-worker.sh` na raiz do kit e confira a asserção do Check F6. Repita o
[percurso de F6](30-handoff-qa.md#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde) pelo verbo público em alvos temporários.
Espere rc 0 e checkout limpo nos dois alvos. Com a pasta ignorada, confira o aviso com SHA e log.
Com só `review-test.log` ignorado, confira `SUITE_OK` em stderr e stdout vazia.

Na raiz do kit, rode `bash tests/check-codex-runner.sh` e confirme as três asserções dos Checks F5, R9 e R10.
Para percorrer R10 pelo terminal, copie `tests/fixtures/plan-readback-before-inventory/` para uma pasta
temporária e rode `python3 -B bin/sdd-plan-readback.py check <cópia>`. Espere rc 0. Acrescente ao
`checkpoint.md` da cópia uma linha em branco seguida de `| F1 | repair | true | pending | — |`
e rode o mesmo comando. Espere rc 0. Para R9, repita a
[reprodução da r5](40-review-r5.md#reprodução-de-r9) com F5 e R8 e espere rc 0 no original e rc 1 com
o separador extra antes do conserto já aprovado. Para F5, repita a
[jornada de QA](30-handoff-qa.md#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)
e espere `0 0 0 1 1`. Registre o SHA avaliado no handoff da QA. Para o escopo ativo, siga a
decisão 11 de [00-missao.md](00-missao.md#decisões-do-grill-não-re-litigar).

## Pendências / Decisions for a Human

- As decisões para aceite no PR estão em [Pendências para o humano](00-missao.md#pendências-para-o-humano). A DOCS leva [a proposta](proposta-anatomia-do-agente.md) a `45-docs.md` para aplicação pelo worker ou pelo dono no PR.

## Riscos e não-feitos

- Recibos antigos conservam a regra de espaçamento anterior. Uma nova leitura grava os IDs dos consertos e aplica a regra de R9.
- Combinações em que blocos de consertos diferentes exigem tratamentos distintos de espaçamento
  ainda podem exigir a retirada da linha acrescentada ou uma nova leitura independente.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo identificado no retorno da QA para F5.
