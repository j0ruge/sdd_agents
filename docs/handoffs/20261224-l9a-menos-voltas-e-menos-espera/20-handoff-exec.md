---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2ad1e-2f5e-7d33-8394-438cedae151a
data: 2026-12-25 09:23
gate: "SDD_TEST_JOBS=6 SDD_TEST_SLOTS=/tmp/sdd-f5.48GU0SLy/slots bash tests/run-all.sh na árvore 1b72a8667e6618a200810b3e697a927bba0a61bd do commit 93b70039713dbfe8a7f8b0f2ed601b248c02f6e8 deu rc 0, suite green em 23 passos e 1080 âncoras válidas. O Check de F5 imprimiu 1. Saída em /tmp/sdd-f5.48GU0SLy/suite-green.log."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

F5 permite incluir um conserto com uma nova linha em branco após a separação já aprovada.
O reteste da QA deu os códigos `0 0 0 1 1` e a suíte completa passou.
A QA deve repetir a jornada de F5 e registrar o SHA avaliado.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- Último commit de implementação `93b70039`.
- Suíte `tests/run-all.sh` → `suite green`, 23 passos e 1080 âncoras válidas.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Seis incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto para avaliação no PR, sujeito à decisão 11 da missão. |
| `tests/check-codex-runner.sh` | Regressão de F5 e controles do recibo com `snapshot`, `record` e `check`. |
| `/tmp/sdd-f5.48GU0SLy/sensor-red.log` e `/tmp/sdd-f5.48GU0SLy/qa-red.log` | Falha do sensor e reprodução antes do conserto. |
| `/tmp/sdd-f5.48GU0SLy/qa-green.log` e `/tmp/sdd-f5.48GU0SLy/suite-green.log` | Reteste da jornada e suíte após o conserto. |

## Boot da próxima fase

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md).
Na raiz do kit, repita o [bloco de F5](30-handoff-qa.md#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada)
e compare os códigos `0 0 0 1 1`. Rode `bash tests/check-codex-runner.sh` para confirmar
a asserção de F5 e registre o SHA avaliado no handoff da QA. A jornada usa uma pasta temporária
e dispensa subir uma aplicação. Para o escopo ativo dos Checks, siga a decisão 11 de
[00-missao.md](00-missao.md#decisões-do-grill-não-re-litigar).

## Pendências / Decisions for a Human

- As decisões para aceite no PR estão em [Pendências para o humano](00-missao.md#pendências-para-o-humano). A DOCS leva [a proposta](proposta-anatomia-do-agente.md) a `45-docs.md` para aplicação pelo worker ou pelo dono no PR.

## Riscos e não-feitos

- Combinações em que blocos de consertos diferentes exigem tratamentos distintos de espaçamento
  ainda podem exigir a retirada da linha acrescentada ou uma nova leitura independente.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo identificado no retorno da QA para F5.
