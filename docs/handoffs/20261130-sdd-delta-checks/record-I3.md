---
missao: 20261130-sdd-delta-checks
data: 2026-12-06 21:01
---

# Registro de I3 — Reúso da suíte integral na REVIEW

O bundle, o script e os recibos do ensaio concluído estão no [guia de reprodução](pilots/README.md#i3).

## Linha de base e TDD

- Em `4cb15156cd8b4d0c2d59887de47244791d851ce3`, `bash tests/run-all.sh` retornou 0
  nas 21 etapas em 1.665 s. Saída em `/tmp/sdd-i3.RjmJa3/baseline.log`.
- Com o runner anterior, a fixture chegou à REVIEW e testemunhou duas invocações da suíte no
  mesmo SHA. Com o worker anterior, a tentativa de produzir a prova da rodada encontrou o verbo
  ausente. Saídas em `/tmp/sdd-i3.RjmJa3/red-codex.log` e `/tmp/sdd-i3.RjmJa3/red-worker-clone.log`.
- O código principal entrou em `da5c58bbcffc7c92036708ea20ecc5fdedc3dbd1`.
  O Check I3 deu `0 1 0 1`. `bash tests/check-codex-runner.sh` e
  `bash tests/check-worker.sh` retornaram 0 e emitiram uma marca nominal cada. A prova do runner
  poupou uma chamada no SHA `5f3411671d3ebc7c76a182df80d0bbc7eedd6158`.
  Valeram dois controles com a seleção de Checks fixa, um com prova e outro com a prova omitida.
  O gate após a rodada mediu a suíte de novo no commit do relatório.
- As fixtures exercitaram ausência de prova, log truncado, mudança de modo, comando, SHA,
  sujeira na árvore e alteração da ferramenta ativa. A rejeição provocou execução integral pelo
  revisor. Um Check divergente conservou rc 1 com a suíte verde, tanto com reúso quanto com
  execução. A fixture do worker observou rc 7 de um produtor vermelho e nenhuma prova emitida.
- Os sensores de templates e idioma passaram. `bash tests/check-todo.sh --anchors TODO.md`
  mediu 67 anchors e zero fora do alvo. O checkpoint passou na validação de forma.

## Publicação simulada

`bash tests/check-worker.sh` mediu a suíte da rodada e a chamada independente de
`sdd-worker review-ci` no SHA publicado. O `pr-ready` recusou a divergência do Check
apesar de `local/ci` verde. No controle verde, status e recibo de outro SHA foram recusados
separadamente. Saída bruta em `/tmp/sdd-i3.RjmJa3/official-worker-pass.log`.

| Cenário | SHA da REVIEW | SHA publicado | rc dos Checks | Chamadas REVIEW + CI | Produtor | Tempo do CI |
|---|---|---|---|---|---|---|
| failing | `56027e4719f8baa857db5d28e54f61d1e23ed187` | `555ebd5b8ce1250181b0c213825f9eb7c79c8932` | 1 | 1 + 1 | 42 | 0 s |
| passing | `a8044df40f5f27f11dacdb64d8e2c81923c1fc57` | `8bf9122390f6a2826f5c121f54e67e250a65e37c` | 0 | 1 + 1 | 42 | 0 s |
| reuse | `9cc47d853ac8b894a2b40a38cf72dff303687e7a` | `38864d290746be8c25f7be9f9527a056a9023b63` | 0 | 1 + 1 | 42 | 0 s |

## Piloto com o TEST_CMD real

O worker abriu a rodada em `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh` com
`bin/sdd-worker review-suite docs/handoffs/20261206-piloto-i3 778373a8633e9904fb7a8d8cab690ca335e18095`.
O início e o fim registraram o mesmo SHA. A suíte nativa `tests/run-all.sh` percorreu
21 etapas, levou 1321 s e devolveu rc 1. A fixture do runner herdou o marcador de
processo do `TEST_CMD` pai, atribuiu a execução do revisor ao produtor e falhou em
`missing: reviewer ran its own full suite`. O worker recusou a prova.
A tentativa preliminar sobrepôs parte da suíte após a interrupção do invólucro.
Essa tentativa foi descartada e ambas as suítes foram acompanhadas até o resultado.
O tempo do ensaio inclui a concorrência observada.

A correção isola o marcador externo na fixture. Reprodução observada com
`SDD_CHECK_TAG=sdd-worker-review-test-fixture bash tests/check-codex-runner.sh`.
O recorte sobre `778373a8633e9904fb7a8d8cab690ca335e18095` deu rc 1 e o recorte corrigido deu rc 0,
com uma marca nominal. Saídas em `/tmp/sdd-i3.RjmJa3/codex-tag-red.log` e `/tmp/sdd-i3.RjmJa3/codex-tag.log`.
Saída integral do ensaio em `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh/.sdd/logs/20261206-piloto-i3/worker-review-test-20261206-203842-pWqufm.log`.

## Próxima janela de medição

A cópia acima foi preparada em `eb472acf676865bfccffb0989c61cfb9fa5ef972` com a correção e permanece no ref
`feat/sdd-delta-checks`. A seleção fixa contém apenas `I1`, que mede a presença do ponto de
entrada executável da suíte. A calibração do shell nativo deu a identidade
`520d8a1bed52bd80e55370802b2a9ce7af13ca04573dc26ce2062038f0a06ef6`. O script comum é `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh/.sdd/logs/pilot-paired.sh`.

Em janelas separadas, repetir o modo com reúso e executar o controle integral na mesma cópia e
no mesmo SHA. A ordem prevista é reúso e depois controle. Usar o mesmo ambiente nos dois modos,
com os identificadores variáveis do harness retirados. Antes de cada trecho, confirmar
`git status --porcelain`, `git rev-parse HEAD` e a identidade da calibração. O worker precisa
rodar e concluir a suíte do modo com reúso dentro da própria invocação que a consome.
Calibrar com `bin/sdd _review-suite-context claude` na cópia e com as mesmas exclusões de
variáveis dos comandos abaixo. Repetir os trechos pertinentes se o contexto divergir.
Redirecionar a saída de cada trecho para um log distinto em `.sdd/logs/` da cópia.

```bash
env -u CODEX_TOOL_CALL_ID -u CODEX_SESSION_ID -u CODEX_THREAD_ID \
  bash /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh/.sdd/logs/pilot-paired.sh /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh reused 520d8a1bed52bd80e55370802b2a9ce7af13ca04573dc26ce2062038f0a06ef6

env -u CODEX_TOOL_CALL_ID -u CODEX_SESSION_ID -u CODEX_THREAD_ID \
  bash /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh/.sdd/logs/pilot-paired.sh /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh control-producer 520d8a1bed52bd80e55370802b2a9ce7af13ca04573dc26ce2062038f0a06ef6

env -u CODEX_TOOL_CALL_ID -u CODEX_SESSION_ID -u CODEX_THREAD_ID \
  bash /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh/.sdd/logs/pilot-paired.sh /home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-i3-NK9tHh control-reviewer 520d8a1bed52bd80e55370802b2a9ce7af13ca04573dc26ce2062038f0a06ef6
```

O modo `reused` executa a suíte antes da rodada e valida a prova após medir `I1`.
Os modos `control-producer` e `control-reviewer` medem as duas invocações integrais
do controle. É possível executá-los em janelas distintas com a mesma identidade verificada.
Comparar rc, contagem, tempo por produtor, tempo total, HEAD inicial e final e efeito da ordem. O plano exige a comparação real antes de
fechar I3. A linha segue `pending`.

## Comparação real após isolar a fixture

Os três trechos passaram no mesmo HEAD **`eb472acf676865bfccffb0989c61cfb9fa5ef972`** e com a mesma
identidade efetiva **`3e46107eab607f7ed4c9c3dc9a2f7fe8a42ca38f67e7b9625fa3b7ba3e348245`**. Os arquivos do runner, do worker,
dos testes e da configuração conferem com a entrega. A escolha fixa de Checks foi
I1 e o veredito foi verde tanto no modo integral quanto no que consumiu a prova.

| Trecho | Suíte do produtor (ms) | Ação do revisor (ms) | Tempo do trecho (ms) | SHA-256 do log |
|---|---:|---:|---:|---|
| reused | 1799370 | 472 | 1800504 | `0080f10a5093aed180d9e2336f5328f9424c7c756018a350aad09c417e196ce6` |
| control-producer | 1796955 | — | 1797397 | `68a6d1df101bc0a8b7a37684462f79cca5e047a34f875f199dad7323603e2db9` |
| control-reviewer | — | 1698925 | 1699352 | `41f30be8ac26cc90712840c11ddeddedcdaba52a23de41e0c5713a288653d3c2` |

O controle atual executou duas suítes integrais. No modo reutilizado, o produtor
executou uma e o revisor validou e leu os mesmos bytes desse log, com resultado verde.
O veredito e a seleção de Checks permaneceram iguais. O tempo observado foi
3496749 ms somando os controles e 1800504 ms com reúso. As três execuções foram
sequenciais, em ordem reúso, produtor de controle e revisor de controle.
As fixtures preservaram a suíte de integração independente no HEAD publicado.

Logs brutos e recibos em `/home/joruge/.local/state/sdd-worker/20261117-zerar-as-issues/resume-l5e-i3-pilot.5daWsm`.

O Check I3 no checkout da missão mediu `0 1 0 1`. Recibos em `/home/joruge/.local/state/sdd-worker/20261117-zerar-as-issues/resume-l5e-i3-pilot.5daWsm/i3-runner.log` e `/home/joruge/.local/state/sdd-worker/20261117-zerar-as-issues/resume-l5e-i3-pilot.5daWsm/i3-worker.log`.

## Isolamento da fixture no pré-voo

O pré-voo Codex de 07/12 recusou `valid: selected suite source`. O sensor focal passou em um
sandbox limpo e reproduziu a mesma falha depois de criar um arquivo no `HOME` externo da fixture.
Com um `HOME` vazio próprio, o sensor passou sob a mesma condição e contou uma única execução no
SHA revisado. Os casos de evidência inválida continuaram exigindo reexecução. A mudança está
restrita à fixture. A regra de elegibilidade e os dados do piloto real seguem aplicáveis.

Recibos em `/home/joruge/.local/state/sdd-worker/20261117-zerar-as-issues/l5e-i3-preflight-focal.yd9cN02c`.
