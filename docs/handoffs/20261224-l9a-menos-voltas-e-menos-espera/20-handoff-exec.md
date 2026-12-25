---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2abb9-641b-70e1-a138-ced8beaf4a07
data: 2026-12-25 03:10
gate: "`tests/run-all.sh` na árvore de `7ec3d723` concluiu com `suite green` em 23 passos e 1081 âncoras de mutação válidas. O Check do R2 deu `1 1`."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R1 vincula o log ao produtor compatível. R2 valida a célula inteira antes do reúso e avalia as
contagens na vez da linha. As três reproduções da r1 foram retestadas e a suíte passou.
A próxima rodada confirma os Checks de R1 e R2 e o controle de reúso integral.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- Último commit de implementação `7ec3d723`.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Oito incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto dos cinco incrementos para aplicação no PR. |
| `tests/check-gates.sh` | Controles de preservação e reabertura do veredito, incluindo a volta após reverter cada mudança. |
| `tests/check-mutation.sh` | Mutantes que retiram as exceções e ampliam a exclusão para toda a árvore de `docs/`. |

## Boot da próxima fase

Comece pelo achado 2 e pelos controles da [rodada r1](40-review-r1.md#reprodução-dos-achados).
Rode `bash tests/check-checkpoint.sh` e confirme as duas asserções do Check R2 e a asserção do R1.
As fixtures criam repositórios locais e verificam o valor, a decisão e os sensores executados.

O caso literal do F1 está na mesma execução do sensor. A comparação de tempo com a chamada
sem log fica na REVIEW, conforme o plano.

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md). Siga a seção Verificação end-to-end com o `./bin/sdd` deste worktree. O kit usa fixtures locais e dispensa subir uma aplicação.

Rode `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` em árvore limpa e confira o aviso, o log da suíte e o recibo `<log>.head`. Meça `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log <log>` com o caminho recebido no aviso. Se o boot responder `CHECKOUT-BUSY`, registre o resultado e use as sondas dos sensores como evidência.

No I5, `bash tests/check-gates.sh` com apenas as novas sondas sobre `9fba652a` saiu com rc 1. Na árvore de `4eff86fd`, os seis registros preservaram o veredito e `docs/adr/x.md`, `agents/x.md`, `review-behavior.txt`, `CHANGELOG.md` e `README.md/nested.sh` reabriram a QA. O catálogo detectou os dois mutantes do incremento com os controles verdes.

## Pendências / Decisions for a Human

- As decisões para aceite no PR estão em [Pendências para o humano](00-missao.md#pendências-para-o-humano). A DOCS leva [a proposta](proposta-anatomia-do-agente.md) a `45-docs.md` para aplicação pelo worker ou pelo dono no PR.

## Riscos e não-feitos

- A projeção aceita capturas contíguas e contagens literais. Células com lógica de shell fora
  dessa forma usam a execução normal do Check.
- Um comando errado em um documento da lista pode passar após o veredito da QA. Os gates continuam executando a suíte.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo no I5.
