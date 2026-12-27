---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: EXEC
status: done
sessao: 01a2b6d4-571f-7922-90a7-ab27ad861265
data: 2026-12-27 06:45
gate: `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 468 s sobre o conteúdo de `43ee0328fe74c44642552f3e51e453beb64d503a`. Check F2 `0 1 1` e 1.080 âncoras de mutação válidas.
---

# Handoff — EXEC — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Em F2, instalações sem Git dentro ou fora do projeto executam a suíte nos três gates.
A jornada elegível do kit manteve uma execução e dois reúsos. A suíte integral passou.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`.
- **Último commit de implementação** `43ee0328`.
- **Árvore de trabalho** limpa após o commit de registro de EXEC.
- **Suíte** `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 468 s sobre o conteúdo de `43ee0328fe74c44642552f3e51e453beb64d503a`. Check F2 `0 1 1` e 1.080 âncoras de mutação válidas.
- **E2E** vazio na configuração deste repositório. As jornadas de integração usam provedores simulados.

## O que foi feito

- `cab0ca90` — I1 reduziu de três execuções reais para uma a jornada elegível de EXEC, QA e REVIEW. Os dois avisos apontaram para o SHA e o log da execução original.
- `66d9ef91` — I2 isolou a versão executada em projetos e conferiu os links de agentes antes das sessões Claude com `--agent`. A guarda da cópia ativa e a posse do checkout do projeto continuam em vigor.

### Ciclo de QA — F1

- `61538a05` — O runner confere a limpeza do worktree vinculado e destacado escolhido manualmente antes da admissão. Uma edição local gera um diagnóstico com o caminho da cópia.
- **Vermelho**. Com `25ff9995` e a nova sonda em `bash tests/check-autonomy.sh`, o sensor devolveu rc 1. O worktree limpo abriu uma sessão com rc 0 em menos de 1 s. A edição de `TODO.md` no mesmo worktree também permitiu uma chamada ao provedor e uma sessão no ledger com rc 0 em 1 s. HEAD da cópia `f5b1d2958736ed0638ae4f32662405fde0997df2`.
- **Verde**. Na suíte sobre o conteúdo de `61538a05`, o worktree limpo abriu uma sessão com rc 0 em 1 s, com os templates da instalação selecionada e a lista de worktrees intacta. A cópia suja devolveu rc 1 em menos de 1 s, com zero chamadas ao provedor, zero sessões no ledger e a edição local preservada. HEAD da cópia `468e911b26a43dd099b73890b2284edee3db3407`.

### Rodada de REVIEW r1 — R1 e R2

- `05a8119d` — A origem principal com HEAD destacado usa a cópia gerenciada limpa. A jornada com edições antes e durante o run abriu duas sessões com zero paradas `KIT-TOUCHED`.
- `28fce735` — R2 fez o Check de I1 exigir a medição do HEAD publicado pelo worker simulado e o Check de I2 exigir a prova de admissão com a autorização delegada.
- **Vermelho de R2**. No HEAD `b53b5c40`, a suíte passou em 467 s com I1 e I2 verdes e zero ocorrências das duas marcas de R2. O Check deu `0 0 0`.
- **Publicação simulada**. Os gates reutilizaram duas vezes a medição em `116e9c9b82e2fb55a96854b6f693af2d1b60f056`. A sessão de REVIEW executou a suíte em `b101857b3911b0d4d36e27807dc171a690dbe994`. O `review-ci` fez uma nova execução em `c61a25de845e1897013ad031a560e8c77ed1d98c` entre `local/ci pending` e `local/ci success`, com rc 0.
- **Admissão delegada**. `run` e `retry` receberam o teto autorizado de US$ 60. Após o gate reduzir o teto para US$ 40, cada comando abriu uma sessão com esse valor. O stub verificou os templates da cópia gerenciada e a posse do checkout. A troca da delegação e o teto divergente ou ausente devolveram rc 1 com zero sessões. O `retry` admitido devolveu rc 3 porque a fixture termina sem fechar o gate de QA.

### Ciclo de QA — F2

- `43ee0328` — O reúso passa a exigir o marcador Git da instalação antes de comparar o diretório comum com o da missão. O teste cobre cópias simples dentro e fora do projeto e confere o SHA e o rótulo de cada execução real.
- **Vermelho**. Em `3fcc650d` com a nova sonda, `nice -n 10 bash tests/check-autonomy.sh` devolveu rc 1 em 420 s. Ambas as corridas passaram em EXEC, QA e REVIEW com rc 0 em 2 s cada. A externa fez três execuções e zero reúsos. Em `.sdd/local-kit`, a suíte rodou em `ca8d0d9c853af7cea2cc53883f377116d239ca58` e foi reaproveitada nos dois gates seguintes. O Check deu `1 0 1`.
- **Verde**. Na suíte de `43ee0328`, ambas as corridas devolveram rc 0 com EXEC, QA e REVIEW verdes, três execuções e zero reúsos. A corrida externa levou 2 s. A interna levou 1 s, com medições em `2a7ded305e1c4618cbc2d9db88315a24b5d218c3`, `c43e375d6ee04a84c849a3e7c37caf25d10a3162` e `ce9a82a8b0d37e987ae80d53c9ed24a2fe2153a3`. O ledger registrou os SHAs de kit e runner nulos nas sessões das duas instalações.
- **Controle I1**. A missão elegível do kit levou 1 s com rc 0 e três gates verdes. Os dois reúsos citaram a execução real em `2cbba62937433a9ca3cf9e39bc322a1a8d2befa6`. O Check de F2 deu `0 1 1`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Checks e commits de I1, I2, F1, R1, R2 e F2. |
| `30-handoff-qa.md` | Reproduções independentes nas entradas F1 e F2. |
| `tests/check-autonomy.sh` | Jornadas de reúso, fixação, concorrência, publicação simulada e recusas. |
| `tests/check-worker-admission.py` | Prova da autorização delegada com a cópia gerenciada e o coordenador. |
| `anatomy-proposal.md` | Trechos para o mantenedor aplicar na regra protegida durante DOCS. |

## Boot da próxima fase

Leia F2 neste handoff e na entrada correspondente de [30-handoff-qa.md](30-handoff-qa.md). Rode
`nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md`.
O reteste deve ver três execuções e zero reúsos nas duas instalações sem Git, e uma execução com dois
reúsos na missão elegível do kit. As jornadas usam repositórios descartáveis e simulam Claude, GitHub
e Jira. O reteste dispensa servidor de aplicação e credenciais.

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
