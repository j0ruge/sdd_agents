---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2ac59-5ce4-75c3-9dee-c2cf89074d7f
data: 2026-12-25 05:59
gate: "SDD_TEST_JOBS=6 tests/run-all.sh na árvore de 36ce44fe66dee46e59b1b50955c61f90da489a2f deu rc 0, suite green, 23 passos e 1081 âncoras válidas. Os Checks de R3, R4 e R5 imprimiram 1 cada. Saídas em /tmp/sdd-r5.zDI1KZ/suite-final.log e /tmp/sdd-r5.zDI1KZ/checks-final.log."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R5 exige que várias capturas comecem no primeiro passo registrado da suíte serial.
Com preparo anterior, o replay pelo recibo agora devolve o veredito da execução ao vivo.
A suíte passou. A QA deve conferir o preparo anterior e o controle que reutiliza o log.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- Último commit de implementação `36ce44fe`.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Doze incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto dos cinco incrementos para aplicação no PR. |
| `tests/check-gates.sh` | Controles de preservação e reabertura do veredito, incluindo a volta após reverter cada mudança. |
| `tests/check-mutation.sh` | Mutantes que retiram as exceções e ampliam a exclusão para toda a árvore de `docs/`. |

## Boot da próxima fase

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md). Comece
pelo [cenário de preparo da r3](40-review-r3.md#reprodução), que documenta a divergência
antes do conserto. Rode `bash tests/check-checkpoint.sh` e confira os Checks de R3, R4 e R5.
As sondas criam os repositórios e os logs locais.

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
  Células que também contam linhas de arquivos executam os sensores ao vivo, inclusive
  os Checks I1 a I5 deste checkpoint que conferem registros versionados.
  Células com várias capturas também executam ao vivo quando começam depois do primeiro
  passo declarado ou registrado na suíte serial.
- Um comando errado em um documento da lista pode passar após o veredito da QA. Os gates continuam executando a suíte.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo neste retorno da REVIEW.
