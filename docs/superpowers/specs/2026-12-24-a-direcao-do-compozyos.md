# A direção do CompozyOS — o que ele resolve, o que nos falta e por onde começar (2026-12-24)

> Pedido do dono em 2026-12-24: ver como o CompozyOS resolve os problemas que o kit tem hoje e avançar na direção
> dele. A regra que nasceu daqui é [`.claude/rules/fonte-de-inspiracao.md`](../../../.claude/rules/fonte-de-inspiracao.md).
>
> Só leitura: nada do projeto deles foi executado. **Li** é o que está no código, no Git ou na API; **inferência**
> está marcada. Os links apontam para o commit lido.

## O projeto

- **CompozyOS**, <https://github.com/compozy/compozy>. Organização `compozy`; Pedro Nauck tem 1.837 commits, e o segundo
  colaborador, 40. MIT, com a parte de nuvem em FSL-1.1-MIT. Go no motor, TypeScript na interface.
- Commit lido: `0807f002219452a1cb14dfe6de02f2f3ba2012fa` (2026-12-24). Último release: `v0.8.16` (2026-12-23).
- Outros nomes que aparecem na busca: `compozy/agh`, arquivado, e a linha v0.2 do próprio repositório, uma ferramenta de
  linha de comando que rodava tarefas em markdown (lida em `8f8908af`). É a mais parecida com o nosso kit, e acabou.
- As skills `qa-report` e `qa-execution` que as nossas fases usam são de Pedro Nauck, pelo cabeçalho delas.

**O desenho.** Um programa que fica rodando na máquina, com banco SQLite, API e telas. Ele abre Claude Code, Codex e
outros como sessões que sobrevivem ao terminal. Para entregar código, um agente condutor lê a spec e uma lista de fatias
com dependências, abre uma sessão por fatia, cada uma no seu worktree, junta tudo e chama revisores que só leem
([`spec_conductor/AGENT.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/extensions/spec-cycle/agents/spec_conductor/AGENT.md#L21-L73)).

**O fato que mais importa para nós.** Eles tinham um motor determinístico para essa entrega e o removeram em
2026-11-02 ([#1152](https://github.com/compozy/compozy/pull/1152), +4.169 e −18.939 linhas): o histórico de 19/10 a
02/11 mostrou zero execuções dele. Ir na direção deles não é construir o que eles já jogaram fora.

## Os nove problemas

| # | Como eles resolvem | Como nós fazemos | Decisão |
|---|---|---|---|
| 1. Tempo | Prova do teste guardada por conteúdo, e o que já passou é pulado: [`gate.sh`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate.sh#L218-L276), chave em [`gate_runtime.sh`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate_runtime.sh#L61-L102) | O reúso só existe na REVIEW (`review_suite_*`). As vagas por máquina existem desde o #643 | **Adaptar** |
| 2. Um defeito por volta | "Um push por rodada, nunca um por achado" ([`eng-delivery`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/.agents/skills/eng/eng-delivery/SKILL.md#L129)), e o motor para quando os mesmos bloqueios se repetem ([`coordinator_terminal_helpers.go`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/internal/loop/coordinator_terminal_helpers.go#L161-L209)) | Nada percebe que o conserto cai sempre no mesmo lugar. A parada deles não pegaria o nosso caso, porque cada volta traz um achado diferente (inferência) | **Adaptar** com outra chave: a função mexida |
| 3. Contrato em markdown | No motor, JSON Schema conferido antes de aceitar ([`action_result_validation.go`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/internal/loop/action_result_validation.go#L12-L33)). **Na entrega de hoje não resolvem:** voltaram ao markdown | Gates leem tabelas em markdown com `awk` | **Adaptar** o formato fechado; `jq` basta |
| 4. Sessão que morre | Vigia por **silêncio**, não por duração: avisa com 30 min parados e encerra 10 min depois ([`runtime-operations.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/skills/compozy/references/runtime-operations.md#L1943-L1951)) | Teto fixo por turno do Codex (`MAX_TURN_SECONDS`) | **Adaptar** |
| 5. Paralelo | Um worktree por fatia, só com a dependência já integrada | Um incremento por vez | **Não agora**: pede desenho próprio (Y2 do `CONTEXT.md`) |
| 6. Custo e contexto | Orçamento em tokens e segundos; o teto diário ainda é issue aberta | Orçamento em dólar por fase, missão e campanha | **Não copiar**: estamos na frente |
| 7. Autonomia | Agente que mergeia com `approve-all`; em parte dos casos, com CI pendente ou vermelho ([`merge-gate/AGENT.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/.compozy/agents/merge-gate/AGENT.md#L34-L88)) | Delegação assinada e `pr-ready` com cinco provas no mesmo sha | **Não copiar**: a nossa régua é mais estrita |
| 8. O kit em si mesmo | Toda edição acontece em worktree e o checkout principal fica limpo ([`CLAUDE.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/CLAUDE.md#L18)). O programa é compilado, então editar o fonte não muda o que está rodando (inferência) | O `sdd` do PATH é o checkout do kit, e a guarda para a corrida quando ele muda | **Adaptar** (F11 da gaveta) |
| 9. Lições e backlog | 42 lições, uma por arquivo, com a seção "quando não acrescentar" ([`lessons/README.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/docs/_memory/lessons/README.md#L56-L62)); backlog só em issues | `CONTEXT.md`, `CLAUDE.md` e `TODO.md` espelhado em issues | **Adaptar aos poucos**; trocar o `TODO.md` por issues é decisão do dono |

## O que medimos do nosso lado

Fonte das três primeiras linhas: `~/.sdd/autonomy-log.jsonl`, lido em 2026-12-24.

| Medida | Valor |
|---|---|
| Paradas `kit-touched` | 29 desde setembro; **21 em dezembro** (de 02 a 16), todas no `expiry_guardian` |
| Dessas 21, com o mesmo commit do kit antes e depois | 20: só a árvore não commitada mudou |
| Sessões do Codex mortas pelo relógio (rc 124) | **12, somando 13 h**, todas no kit; em 10 o disco não andou |
| Consertos seguidos no mesmo leitor, no L8a | 5 voltas (R5, R6, F3, R7, F4) |
| Suíte no L8a | ao menos 67 execuções em dois dias (`KAIZEN_LOG.md`, #643) |

O ledger corta o motivo da parada em 200 caracteres, então **não se sabe quais arquivos do kit causaram as 21**.

## As cinco adoções, em ordem de ganho

**Aprovadas pelo dono em 2026-12-24**, com o kit sem programa sempre ligado, sem banco e sem telas. Cada uma entra
sozinha, medida contra o número que ela promete mudar. A ordem é inferência, sobre as medidas acima. As cinco cabem em
bash, `jq`, Git e no `bin/sdd-codex` que já existe.

1. **Fechar a classe, não o caso.** Antes de cada REVIEW e QA, o runner lista as funções que os commits dos `R<n>` e
   `F<n>` fechados mexeram (o Git dá o nome no cabeçalho do trecho). Com dois consertos ou mais na mesma função, o prompt
   diz que o próximo achado ali vira **um** item que fecha todas as formas.
   - Mede: consertos seguidos na mesma função por missão. Antes: 5. Alvo: no máximo 2.
   - Risco: o nome da função é aproximado. Começa como aviso ao revisor, nunca como parada.
2. **Reaproveitar a prova da suíte.** Começa pela EXEC e pela QA, que repetem a suíte que o gate acabou de rodar no
   mesmo commit ([#645](https://github.com/j0ruge/sdd_agents/pull/645)).
   - Mede: suítes por missão. Antes: 67.
   - Risco: entre fases a árvore muda, porque cada uma commita handoff. Estender o reúso para lá exige provar antes quais
     etapas da suíte leem `docs/`. Só verde vale como prova, nunca vermelho.
3. **Kit fixo por corrida.** Cada corrida sai de um worktree destacado do kit, no sha escolhido. O L8a já roda assim,
   montado à mão. É a frente F11 da gaveta: a direção está aprovada, e o desenho é planejado com o dono.
   - Mede: paradas `kit-touched` por mês. Antes: 21.
   - Risco: o ledger e a janela do juiz precisam registrar o sha fixado.
   - Passo menor, que não espera o desenho: gravar no ledger, em campo próprio, os caminhos que mudaram.
4. **Vigiar silêncio, não duração.** O `bin/sdd-codex` guarda a hora do último evento e só encerra depois de 30 min sem
   evento **e** sem comando em andamento. O teto total continua, mais alto, como último recurso.
   - Mede: horas perdidas em sessão morta pelo relógio. Antes: 13.
   - Risco: suíte longa parecer silêncio. Conferir num registro real antes de escrever código. Não se sabe se as 12
     sessões estavam travadas ou trabalhando.
5. **Contrato em formato fechado.** A checklist da DOCS vira um `45-docs.json` lido por um `jq` só; o texto para gente
   segue em markdown, sem gate. Vale para missão nova.
   - Mede: formas que passam como completas com pendência. Antes: as 6 do R8 do L8a.
   - Risco: dois formatos convivendo enquanto houver missão antiga. Depende de como o R8 ficar.

## O que não copiar

- **Banco, API e telas.** O programa sempre ligado fica para depois: o dono o pôs no roadmap em 2026-12-24 (F13 da
  [gaveta](2026-09-23-a-gaveta-do-kit.md)). A sessão que sobrevive ao terminal, a retomada fina e o painel vêm dessas peças. O
  preço está escrito lá: reinício com mediana de 50 s e máximo de 874 s
  ([`L-041`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/docs/_memory/lessons/L-041-restart-cost-scales-with-change-and-every-phase-is-bounded.md)).
- **Agente como juiz no lugar do gate**, e merge com `approve-all`.
- **A linguagem de fluxos (Loops) para entregar código.** Nem eles a usavam.
- **A skill `deep-review` inteira:** 3.629 linhas de Python, sem medida publicada de que reduza voltas.

## O que não foi verificado

- Quanto tempo eles levam da spec ao merge, e quanto economizam em dinheiro ou tokens.
- O programa em execução: só o código foi lido.
- Quais etapas pesadas da nossa suíte leem `docs/`.
