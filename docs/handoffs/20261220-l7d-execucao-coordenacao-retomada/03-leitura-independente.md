# Leitura independente

plan_sha256: 6cadae2b20cd5ff85d94948f38315948d557e6fb06b8c5216d179d28090e31aa
verdict: APTO

**Início de I1 (#472).** Começar por `blocked_shape` em `tests/check-autonomy.sh`. O fixture já grava `status: blocked` antes de `run`, mas espera uma sessão. Escrever primeiro a regressão com casos independentes para `run` e `retry`. O caso mínimo usa TICKET com JIRA ligado. A suíte também deve cobrir QA, a REVIEW mais recente e PR.

**Mudança.** Em `bin/sdd`, depois de identificar a fase efetivamente selecionada e antes da admissão, da intervenção ou da abertura de sessão, consultar o handoff dessa fase. Se já estiver bloqueado, `run` e `retry` devem usar `handoff_blocked_escalation` e retornar `3`. Se a própria sessão produzir o bloqueio, a contagem esperada continua sendo uma sessão. Atualizar a descrição em `CLAUDE.md` e `docs/failure-modes.md`.

**Check de I1.** Executar em Bash, na raiz do checkout da missão.

```bash
python3 -I -B - I1 < <(sed -n '/^# BEGIN L7D$/,/^# END L7D$/p' docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/01-plano.md)
```

**Saída esperada pelo plano**

```text
1 1 1 1 1 1 1 1
```

Os primeiros quatro valores correspondem a `run` e os quatro seguintes a `retry`. Cada grupo verifica, em ordem, retorno `3`, zero chamadas ao stub e zero eventos de sessão, exatamente um evento `handoff-blocked` para TICKET e diagnóstico contendo `BLOCKED in TICKET` e `10-ticket.md`.
