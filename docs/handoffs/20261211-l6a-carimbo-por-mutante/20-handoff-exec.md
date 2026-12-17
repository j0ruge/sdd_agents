---
missao: 20261211-l6a-carimbo-por-mutante
fase: EXEC
status: done
data: 2026-12-15 12:15
gate: "tests/run-all.sh em 006fc4bab72b3b33b69f75042bbe7d534f116071 teve rc 0 e 21 etapas verdes"
---

# Handoff EXEC · L6a

## TL;DR

O piloto exige `SDD_MUTATION_REUSE=1`. A suíte funcional passou nas 21 etapas. A issue #340 acompanha a medição final.

## Evidências

- I1 e I2 entregaram os recibos e a integração do catálogo. As execuções anteriores estão em [checkpoint-notas.md](checkpoint-notas.md).
- I3 confirmou a configuração padrão integral e a opção explícita em `fac880bc`. O cenário de saúde usa uma suíte simulada. O programa real recebe 0 no padrão, 0 no modo forçado, 1 no piloto explícito e 0 com chave já medida.
- A suíte funcional foi executada na árvore limpa de `006fc4bab72b3b33b69f75042bbe7d534f116071`. Log em `/home/joruge/.local/state/sdd-l6a/merge-functional.jixMYqK5/suite.log` com SHA-256 `08bcd30b95e1818c982490b7ca9cd98c0ac3692db9a424279621fadd331c86ec`.

## Boot da próxima fase

Use o Check funcional do I3 e valide o modo padrão, o piloto, a opção forçada e a chave já medida. A comparação de mutantes fica na rodada final da campanha.
