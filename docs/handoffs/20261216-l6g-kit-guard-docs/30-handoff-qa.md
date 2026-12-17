---
missao: 20261216-l6g-kit-guard-docs
fase: QA
status: done
data: 2026-12-16 02:46
gate: "O reteste R1 confirmou os cinco controles e a matriz de 32 cenários em 1f3f2742d66728fcbe5c8a43b9e587854b11e074. Saída em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-rabbit-final-matrix.log."
qa_tested_head: b0e419b80e688b6bedbdddedb4033f644f8fe448
---

# Handoff QA · L6g

## TL;DR

O alvo prossegue depois de um fast-forward de documentação comprovado.
O runner encerra a sessão com KIT-TOUCHED se faltar prova, aparecer uma
mudança protegida ou houver mudança local na árvore do kit.

## Jornada de terminal

Comando da jornada no commit de código `26c07e52862dffe1a4fa0152f76a5ff41d4702c9`:

```bash
bash tests/check-autonomy.sh
```

O sensor iniciou o runner do kit com um alvo em outro repositório.
A sessão simulada aplicou integrações por Git e os controles leram o
journal, o ledger, a saída e o número de sessões.

1. Com árvore limpa, sujeira preexistente estável ou merge de
   sincronização comprovado, o journal trouxe um KIT-DOCS-FF com a fase
   e as duas pontas. O alerta apareceu uma vez e a corrida teve outra
   sessão.
2. Com edição local do diário junto ao avanço permitido, a corrida
   parou com rc 3 e ledger `kit-touched`. O controle confirmou o caminho
   alterado. Uma edição posterior ao aviso também produziu a parada.
3. Na mesma ponta de HEAD, o sensor injetou falha na leitura de status
   e na descoberta da raiz do checkout. Cada cenário testemunhou a
   falha e manteve a parada. Reflog incompleto, alterações intermediárias
   de código e o merge com resolução fora dos caminhos permitidos
   também mantiveram o bloqueio.

A jornada devolveu rc 0 e a matriz de 26 cenários. A inspeção de
`daaae727beef30df19834e0bd7d0554edb91647a` conferiu que o diff desde o código testado contém
checkpoint, handoff, registro de kaizen e a marca de resolução no TODO.
A evidência integral está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-final-autonomy.log`.

## Reteste do filtro de caminhos

No cenário `docs-root`, a integração real trocou a árvore `docs/`
por um arquivo `docs` na raiz. O sensor conferiu a mudança de tipo
de `tree` para `blob` e a parada do alvo com uma sessão. A matriz
final de 27 cenários passou em `a0f5c76d792206d42825fad2a9fbfd3cd0912521`.

A jornada final foi extraída do mesmo sensor para rodar a matriz de
fast-forward. O comando `bash tests/check-autonomy.sh` também a
executa pela entrada normal da suíte. Os logs do cenário anterior e da
matriz final estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-docs-root-red.log` e
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6g-docs-root-matrix.log`.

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

A leitura de `b0e419b80e688b6bedbdddedb4033f644f8fe448` conferiu a árvore do reteste. Fora
do handoff da missão, o delta desde o código do teste contém apenas os
dois registros de resolução e kaizen.
