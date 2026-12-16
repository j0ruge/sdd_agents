---
missao: 20261215-l6f-qa-sem-interface
fase: EXEC
status: done
data: 2026-12-15 22:31
gate: "tests/check-hat.sh passou após o conserto. A saída está em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-green-hat-final.log e os controles em l6f-hat-controls.log e l6f-boot-status-green.log."
---

# Handoff EXEC · L6f

## TL;DR

A QA registra uma reprodução e abre F<n> para o defeito sanável de
lógica. O EXEC escreve a regressão da suíte. Sem interface, a referência
do F<n> aponta para a entrada de mesmo ID no handoff da QA.

## Provas

- `tests/check-hat.sh` produziu quatro falhas ao medir o contrato anterior.
  Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-red-hat.log`.
- O sensor, os templates, a projeção da CLI, o lint e as 1.028 âncoras
  passaram com a alteração. A cópia dos dois chapéus foi sincronizada
  pelo instalador. Saídas `l6f-green-hat-final.log`, `l6f-green-templates.log`,
  `l6f-green-qa-projection.log` e `l6f-green-anchors.log` em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74`.
- Os três controles em cópia isolada voltaram ao vermelho ao retirar a
  atribuição ao EXEC, restaurar o BUG universal ou restaurar a frase do
  boot. Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-hat-controls.log`.
- A revisão do sensor encontrou um falso verde quando o boot imprimia a
  tarefa e saía com rc 42. Em `ffcda50d7193661d791ae8addcfc56b4b87bb31f`, o controle
  reproduziu a recusa. Saídas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-boot-status-red.log` e
  `l6f-boot-status-green.log`.
- O pré-voo do runner Codex retornou rc 1 porque o bwrap recusou a
  configuração da interface de loopback. A execução direta no host
  registrou o vermelho, o verde e os controles. O erro integral está
  em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-preflight.log`.

## Boot da próxima fase

Conferir a jornada com o boot da QA sem interface, o reteste pelo terminal
e as duas fontes de reprodução que o EXEC recebe. As rotas de lógica e
de jornada do navegador têm asserções distintas no sensor de chapéus.

## Conserto R1

O EXEC usa o Check para escrever o vermelho de uma funcionalidade nova.
Para corrigir um defeito, usa a reprodução registrada. O F<n> que
aponta ao handoff é válido com ou sem interface. QA:exec lê a entrada
para retestar a jornada quando o BUG não existe.

- Antes da correção, o sensor dos chapéus falhou na distinção no Red e
  na origem da reprodução. A projeção também falhou por faltar a
  instrução do reteste com interface. Saídas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-r1-hat-red.log`
  e `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-r1-projection-red.log`.
- As duas rotas foram exercitadas em `6b26212f1b92ebd084c09e7c833a7fe98a4c3892`. Saídas
  `l6f-r1-terminal-final.log` e `l6f-r1-interface-final.log` em
  `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74`.
- A condição de consulta ao BUG passou no sensor em `6b26212f1b92ebd084c09e7c833a7fe98a4c3892`.
  A prova está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-r1-registry-condition-green.log`.
- O registro de publicação distingue o SHA da jornada inicial do SHA
  das suítes de gate e de revisão.
