---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: EXEC
status: done
sessao: 01a2b603-f0fc-7cb2-a318-0f48386ba563
data: 2026-12-27 03:15
gate: `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 470 s sobre o conteúdo de `66d9ef91`, com a sonda de I2 aprovada e 1.080 âncoras de mutação válidas.
---

# Handoff — EXEC — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os gates do próprio kit reaproveitam uma suíte verde elegível sobre registros da missão.
Em projetos, `run`, `retry` e `close` usam uma cópia destacada do commit selecionado para a chamada.
A suíte integral passou. A QA começa pelos controles de alteração da origem, do agente ligado e da cópia ativa.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`.
- **Último commit de implementação** `66d9ef91`.
- **Árvore de trabalho** limpa após o commit de registro de EXEC.
- **Suíte** `nice -n 10 bash tests/run-all.sh` com rc 0 em 470 s sobre o conteúdo de `66d9ef91`.
- **E2E** vazio na configuração deste repositório. As jornadas de integração usam provedores simulados.

## O que foi feito

- `cab0ca90` — I1 reduziu de três execuções reais para uma a jornada elegível de EXEC, QA e REVIEW. Os dois avisos apontaram para o SHA e o log da execução original.
- `66d9ef91` — I2 isolou a versão executada em projetos e conferiu os links de agentes antes das sessões Claude com `--agent`. A guarda da cópia ativa e a posse do checkout do projeto continuam em vigor.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Checks e commits de I1 e I2. |
| `tests/check-autonomy.sh` | Jornadas de reúso, fixação, concorrência e recusas. |
| `anatomy-proposal.md` | Trechos para o mantenedor aplicar na regra protegida durante DOCS. |

## Boot da próxima fase

Leia `00-missao.md`, a seção de I2 de `01-plano.md` e o checkpoint. Rode
`nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md`.
A fixture cria um kit Git e projetos descartáveis, usa um ledger privado e simula Claude, GitHub e Jira.
O repositório configura a suíte em `tests/run-all.sh`. A reprodução independente dispensa um
servidor de aplicação e credenciais.

- **Origem em edição**. A sonda funcional vermelha rodou no conteúdo de `cc108b6f` e observou rc 3, uma sessão e uma parada `KIT-TOUCHED` em 1 s, com HEAD da fixture em `5e57cfca890830b12d31e7eea2a4408aee89594b`. Com `66d9ef91`, a jornada devolveu rc 3 em 1 s após duas sessões e a parada usual por falta de progresso. A execução manteve `94d17c3084c0dca1e3b890c8a3211241ba8e6149` e registrou zero paradas por alteração da origem.
- **Admissão e nova versão**. A origem avançou durante a corrida. Duas chamadas posteriores usaram uma única cópia limpa em `3024e39f6fc57b33d9466b72c4cb7852a9bcd459`. `retry` e `run` devolveram rc 3 pelos resultados esperados da fixture, e a disputa pelo mesmo checkout devolveu `CHECKOUT-BUSY` com rc 75.
- **Recusas**. A fixture observou zero sessões após as recusas por agente divergente ou link quebrado, cópia suja ou destino redirecionado. A modificação da cópia durante uma sessão devolveu rc 3 com `KIT-TOUCHED`.
- **Fechamento e ledger**. O caminho com Jira desligado devolveu rc 0 sem sessão. O caminho com Jira simulado devolveu rc 0 com uma sessão em `f10c6a3a53c5319fc849756cc6e6e79e687ca1f0`. O ledger registrou o SHA do runner, o SHA da cópia, o eixo de comportamento e a identidade do projeto.
- **Campanha**. A prova de I2 em `66d9ef91` cobre o achado **A campanha do próprio kit para os `sdd run` dos alvos a cada linha do journal**, em `TODO.md`. A fila futura L8b referencia a mesma causa. A remoção do item pertence ao pós-merge.

## Pendências / Decisions for a Human

- Conferir as decisões de aceite registradas em `00-missao.md`, inclusive a interrupção por divergência de agente ligado e a retenção manual das cópias.
- Aplicar os trechos de anatomia no destino protegido após DOCS. A autorização de merge permanece um ato separado.

## Riscos e não-feitos

- A comparação do agente ligado é pontual, antes de lançar o Claude. Uma alteração posterior no alvo do symlink ainda depende do sistema de arquivos.
- A validação da árvore segue o Git, que omite arquivos ignorados. Cópias fixas ficam em disco até a remoção manual com a corrida desocupada.
- O reúso dos gates do próprio kit adia a validação de forma do checkpoint até a próxima suíte integral. O publisher e o `review-ci` fazem suas medições próprias.
- A comprovação desta fase usou repositórios descartáveis e provedores simulados. O catálogo completo de mutação fica para o fechamento da campanha.

## Achados fora de escopo

Nenhum achado admitido. As alterações em `TODO.md` atualizam as âncoras deslocadas.
