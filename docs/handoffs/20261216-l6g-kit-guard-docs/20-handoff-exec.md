---
missao: 20261216-l6g-kit-guard-docs
fase: EXEC
status: done
data: 2026-12-16 01:55
gate: "A matriz final da guarda passou em a0f5c76d792206d42825fad2a9fbfd3cd0912521 com 27 cenários. Saída em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-docs-root-matrix.log."
---

# Handoff EXEC · L6g

## TL;DR

A guarda admite um fast-forward externo só dos caminhos autorizados
quando o reflog, o histórico e a árvore provam a mudança. A corrida
continua com um aviso. Divergências fora da prova seguem pela parada
KIT-TOUCHED.

## Provas

- Antes da alteração, o sensor mediu o fast-forward de documentação
  real no fixture e observou a parada indevida. Saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-autonomy-red.log`.
- Em `26c07e52862dffe1a4fa0152f76a5ff41d4702c9`, `tests/check-autonomy.sh` devolveu rc 0 e a matriz de
  26 casos. O log é `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-final-autonomy.log`. Os cenários
  confirmam o aviso único, as duas rotas de histórico e a parada
  após um aviso quando a sujeira muda.
- Os históricos dos PRs #246 e #254 foram aceitos pelo classificador
  no mesmo SHA. Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-historical-final.log`.
- Os controles de leitura incompleta reproduziram o falso verde de
  amostras vazias com HEAD estável. As provas de recusa estão em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-stationary-read-green.log` e `l6g-root-read-green.log`.
- O pré-voo Codex passou no plano aprovado em `e083dcf2` e executou
  TEST_CMD. O log está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-preflight.log`.
- A inspeção das 1.028 âncoras passou em `26c07e52862dffe1a4fa0152f76a5ff41d4702c9`. Saída em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-final-anchors.log`.

- A revisão do filtro de caminhos reproduziu a troca de uma árvore
  por um arquivo chamado `docs` no HEAD anterior. A guarda antes
  registrava um aviso e abria duas sessões. Em `a0f5c76d792206d42825fad2a9fbfd3cd0912521` o alvo abriu
  uma sessão e parou. A matriz em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-docs-root-matrix.log`
  confirmou 27 cenários. Os dois históricos reais voltaram a passar
  em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-docs-root-historical.log`.

## Boot da próxima fase

Verificar a jornada do alvo durante o fast-forward comprovado e a
parada quando muda uma entrada local ou quando falta prova. O Check
I1 usa o sensor de autonomia e o journal produzido pelo runner.

## Reteste R1 · revisão externa

A matriz em `1f3f2742d66728fcbe5c8a43b9e587854b11e074` passou com 32 cenários.
Os cinco controles novos confirmaram que:

- um diretório chamado `TODO.md` ou `tests/health-baseline.txt`
  produz KIT-TOUCHED, mesmo com um único fast-forward externo;
- trocar a origem de um rename staged e editar um arquivo protegido
  durante a leitura da referência produzem a parada na primeira sessão;
- com o journal do alvo sem escrita, o avanço permitido mantém as duas
  pontas no aviso do terminal. O alvo prosseguiu na fixture.

Os logs `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-red.log` e
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-final-matrix.log` guardam o Red dos cinco
controles e a matriz final. Os dois históricos reais passaram de novo,
em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-historical.log`.
