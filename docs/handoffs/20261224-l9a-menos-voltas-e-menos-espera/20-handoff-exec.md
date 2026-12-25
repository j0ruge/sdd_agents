---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2ace2-8999-70a3-beda-f63414e39c9d
data: 2026-12-25 08:19
gate: "SDD_TEST_JOBS=6 SDD_TEST_SLOTS=/tmp/sdd-f4.acobE2FG/final-slots bash tests/run-all.sh na árvore d4e6e7c2ae1386cd6d667e7b9b53a74aa69770e1 do commit 553e967f10e899c6913eaab24cda74c20d482fc3 deu rc 0, suite green, 23 passos e 1081 âncoras válidas. Os Checks de R5, F3, R6, R7 e F4 imprimiram 1 cada na saída da suíte. Saída em /tmp/sdd-f4.acobE2FG/suite-green.log."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

F4 impede que uma linha emitida pelo produtor após o sensor conte como saída do sensor.
Os dois casos da QA passaram a executar o sensor ao vivo e os dois controles mantiveram o reúso.
A suíte passou. A QA deve repetir a jornada de F4 com e sem o log.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- Último commit de implementação `553e967f`.
- Árvore de trabalho limpa ao fechar o EXEC.
- Suíte `tests/run-all.sh` → `suite green`, 23 passos.
- `E2E_CMD` está vazio. A jornada desta missão é de linha de comando.

## O que foi feito

- `85e840c1` — I1. A REVIEW recebe o aviso da suíte e o worker espera os bots antes do `review-ci`.
- `d97fe224` — I2. O recibo aceita a linha em branco antes do conserto e o teto do Codex vira configuração.
- `ff563bf3` — I3. O log da suíte verde pode responder aos Checks compatíveis do mesmo commit.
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
  testemunha vazia. [Percurso da QA](30-handoff-qa.md#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza).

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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Dezesseis incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto dos cinco incrementos para aplicação no PR. |
| `tests/check-gates.sh` | Controles de preservação e reabertura do veredito, incluindo a volta após reverter cada mudança. |
| `tests/check-mutation.sh` | Mutantes que retiram as exceções e ampliam a exclusão para toda a árvore de `docs/`. |
| `/tmp/sdd-f4.acobE2FG/qa-red.log` e `/tmp/sdd-f4.acobE2FG/sensor-red.log` | Reprodução e regressão de F4 antes do conserto. |
| `/tmp/sdd-f4.acobE2FG/qa-green.log` e `/tmp/sdd-f4.acobE2FG/suite-green.log` | Reteste de F4 e suíte após o conserto. |

## Boot da próxima fase

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md). Comece
pelo [bloco de F4](30-handoff-qa.md#f4--falso-verde-ao-contar-saída-do-produtor-depois-do-sensor)
na raiz do kit. Compare a decisão, a contagem, o rc e a testemunha dos quatro cenários com
e sem o recibo genuíno de `sdd-worker review-suite`. Confira o Check de F4 na saída de
`bash tests/check-checkpoint.sh`.

Para retestar as regras de ordem e preparo anterior, use a [reprodução de F3](30-handoff-qa.md#f3--falso-verde-com-uma-captura-após-preparo-da-suíte).
Execute o bloco da jornada na raiz do kit. Em `prep-one`, confira `0`, rc agregado 1,
`executed` e testemunha `b` com e sem o log. Em `clean-one`, confira `1` e rc 0 nos
dois percursos. Com o log, a decisão deve ser `suite` e a testemunha deve ficar vazia.
Rode `bash tests/check-checkpoint.sh` e confira os Checks de F3, R5, R6 e R7.
A sonda `suite_gate_preflight_fixture` usa `sdd-worker review-suite` para obter recibo
genuíno da suíte serial e compara a decisão, a contagem e a testemunha. Compare o
controle serial com os cenários paralelo e de preparo anterior. A mudança é visível
no replay por linha de comando e na ordem da lista de passos em `tests/run-all.sh --list`.

- R5. Com e sem o log no cenário `prep`, confira `1 0`, rc agregado 1, `executed` e
  testemunha `a b`. No cenário `control`, confira `1 1`, rc agregado 0, `suite` e
  testemunha vazia com o log.

- R3. Use a célula com sensores dependentes. Confira `1 0`, rc 1, `executed` e testemunha
  `a b` quando a ordem difere ou existe um passo intermediário. O controle em ordem serial
  compatível deve dar `1 1`, rc 0 e `suite` com testemunha vazia.
- R4. Com `SDD_TEST_JOBS=2`, confira as duas células com `0`, rc agregado 1, `executed`
  e uma chamada a A com e sem `--suite-log`. O controle serial usa `SDD_TEST_JOBS=1`
  e faz uma chamada por célula divergente.

O percurso anterior de F2 está no [handoff de QA](30-handoff-qa.md#f2--falso-verde-ao-contar-a-prova-que-o-sensor-atualiza).
Siga a seção Verificação end-to-end do plano com o `./bin/sdd` deste worktree. O kit usa
fixtures locais e dispensa subir uma aplicação.

## Pendências / Decisions for a Human

- As decisões para aceite no PR estão em [Pendências para o humano](00-missao.md#pendências-para-o-humano). A DOCS leva [a proposta](proposta-anatomia-do-agente.md) a `45-docs.md` para aplicação pelo worker ou pelo dono no PR.

## Riscos e não-feitos

- A projeção aceita capturas contíguas e contagens literais sobre a saída capturada.
  Um comando do produtor que o leitor desconhece invalida o trecho aberto e os passos seguintes.
  Células que também contam linhas de arquivos executam os sensores ao vivo, inclusive
  os Checks I1 a I5 deste checkpoint que conferem registros versionados.
  A exceção do kit cobre o sensor de checkpoint imediatamente após as duas checagens
  de sintaxe. Suítes paralelas e versões divergentes dos arquivos auditados seguem pela
  execução ao vivo. Mudanças nesses arquivos exigem revisar o prefixo antes de atualizar
  os hashes do leitor.
- Um comando errado em um documento da lista pode passar após o veredito da QA. Os gates continuam executando a suíte.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo identificado no retorno da QA para F4.
