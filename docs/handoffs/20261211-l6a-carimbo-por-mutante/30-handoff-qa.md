---
missao: 20261211-l6a-carimbo-por-mutante
fase: QA
status: done
data: 2026-12-15 12:15
gate: "tests/run-all.sh em 006fc4bab72b3b33b69f75042bbe7d534f116071 teve rc 0 e 21 etapas verdes"
---

# Handoff QA · L6a

## TL;DR

O fluxo é de CLI. A fixture de saúde conferiu os modos do catálogo e a suíte funcional terminou verde.

## Jornada verificada

O cenário de saúde usa uma suíte simulada. O programa real recebe 0 no padrão, 0 no modo forçado, 1 no piloto explícito e 0 com chave já medida. As quatro chamadas terminaram com rc 0. O Check antes do ajuste acusou rc 1 no padrão que habilitava o reúso automaticamente. O sensor de saúde da suíte confirma que um resultado com sobrevivente recusa o carimbo.

Log em `/home/joruge/.local/state/sdd-l6a/merge-functional.jixMYqK5/suite.log` com SHA-256 `08bcd30b95e1818c982490b7ca9cd98c0ac3692db9a424279621fadd331c86ec`.

A medição da velocidade do catálogo fica para a rodada final da campanha.
