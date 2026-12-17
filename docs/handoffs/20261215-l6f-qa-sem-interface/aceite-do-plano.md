# Aceite delegado do plano · L6f

O lote resolve a [#354](https://github.com/j0ruge/sdd_agents/issues/354)
na base `6bc180ff6bfc8f0bcbfe9e2b763324616e2c5980`. A QA registra a reprodução do defeito sanável em
um F<n>. Em projeto sem interface, a referência aponta para o handoff
da QA. O EXEC escreve o teste da suíte e corrige o defeito. A QA
preserva sua escrita de specs de jornada no navegador e o reteste.

Um incremento reúne as duas instruções, a regra do boot, a documentação
e a prova funcional. A célula Check executa o sensor de chapéus para
medir as mitigações do plano. A revisão de fatiamento segue o
[Ponytail original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md).

- `tests/check-checkpoint.sh --check checkpoint.md` aceitou a tabela.
- `tests/check-checkpoint.sh --risks-required <missão>` aceitou os vínculos de risco.
- `tests/check-checkpoint.sh --red checkpoint.md` mediu I1 em `0`, com alvo `1`.
- Os recibos estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-plan-check.log`,
  `l6f-plan-risks.log` e `l6f-plan-red.log`.
