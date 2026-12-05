# Evidências históricas da R6 à R8 do worker headless

Consulta complementar à [R6](40-review-r6.md#escopo-e-evidência), à [R7](40-review-r7.md#revisão-independente-r7-do-worker-sdd-headless) e à [R8](40-review-r8.md#revisão-de-código-r8-do-worker-sdd-headless). Os SHAs e os códigos de saída abaixo vêm dos recibos de `publish-l5d.mIzafC` (R6 e R7) e `resume-l5d-r8.LX0ic0` (R8). As versões originais da [R6](https://github.com/j0ruge/sdd_agents/blob/453ddfce59999154ab7b58aa31e3929033bd1afd/docs/handoffs/20261127-sdd-worker-headless/40-review-r6.md) e da [R7](https://github.com/j0ruge/sdd_agents/blob/5f93ff75f3a9a9212bf7564052364a06685eeffa/docs/handoffs/20261127-sdd-worker-headless/40-review-r7.md) conservam os links usados na época. Os logs completos, o diário operacional e o registro de sessão ficam no armazenamento local da campanha. Esta página publica os resultados relevantes e os comandos para conferência a partir de um checkout.

## R6

- O recibo `r6.scope` seleciona o head `775afa7b1d451f0d7e2c2b6200f221a4d3146b96` e a base do delta `8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a`, revisada na [R5](40-review-r5.md). `r6-select.log` contém a mesma seleção. O arquivo `r6-scope.log` citado na R6 tem zero bytes.
- A leitura do [PR #549](https://github.com/j0ruge/sdd_agents/pull/549) no recibo `r6-selected-pr.json` registra `OPEN`, `MERGEABLE` e base `9e2f1bf2fef1e636e64744ef3b36edc1e3e28c0c`.
- Os recibos `r6-preflight.head` e `r6-replay.head` identificam esse head. Ambos os arquivos `.rc` registram `0`. O pré-voo emite `TEST_CMD ran green (tests/run-all.sh)`. O replay emite `8 done Check(s), every one green`.

### Recibos da R6

Seleção do escopo, transcrita do recibo `r6.scope`.

```text
775afa7b1d451f0d7e2c2b6200f221a4d3146b96
base=8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a — 40-review-r5.md reviewed this head; its findings are the open ones
```

Resultado do pré-voo e SHA-256 da saída de `tests/run-all.sh`.

```text
ok   TEST_CMD ran green (tests/run-all.sh)
f4570b5cce9eddd0e947bcbab3a21e9a977691771ca6403087d186f9b37cb932  r6-suite.log
```

Saída do replay dos oito Checks.

```text
ok    checkpoint.md: I1 is green (prints 'green', rc 0)
  ok    checkpoint.md: I2 is green (prints 'green', rc 0)
  ok    checkpoint.md: R1 is green (prints 'green', rc 0)
  ok    checkpoint.md: R2 is green (prints 'green', rc 0)
  ok    checkpoint.md: R3 is green (prints 'green', rc 0)
  ok    checkpoint.md: R4 is green (prints 'green', rc 0)
  ok    checkpoint.md: R5 is green (prints 'green', rc 0)
  ok    checkpoint.md: R6 is green (prints 'green', rc 0)
  ok    checkpoint.md: 8 done Check(s), every one green
```

## R7

- O recibo `r7.scope` seleciona o head `453ddfce59999154ab7b58aa31e3929033bd1afd` e a base do delta `775afa7b1d451f0d7e2c2b6200f221a4d3146b96`, revisada na R6.
- A leitura do [PR #549](https://github.com/j0ruge/sdd_agents/pull/549) no recibo `r7-selected-pr.json` registra `OPEN`, `MERGEABLE` e a mesma base do PR.
- Os recibos `r7-preflight.head` e `r7-replay.head` identificam o head da R7. Ambos os arquivos `.rc` registram `0`. O pré-voo emite `TEST_CMD ran green (tests/run-all.sh)` e o replay emite `8 done Check(s), every one green`.
- `r7-tmpdir-control.rc` e `r7-locale-red.rc` registram `1`. A execução com caminho não ASCII falhou na asserção de exibição do log. `r7-locale-green.rc` registra `0` no controle com a comparação ajustada. A [R8](40-review-r8.md) revisou o reparo em outro head e preservou a avaliação da R7.

### Recibos da R7

Seleção do escopo, transcrita do recibo `r7.scope`.

```text
453ddfce59999154ab7b58aa31e3929033bd1afd
base=775afa7b1d451f0d7e2c2b6200f221a4d3146b96 — 40-review-r6.md reviewed this head; its findings are the open ones
```

Resultado do pré-voo e SHA-256 da saída de `tests/run-all.sh`.

```text
ok   TEST_CMD ran green (tests/run-all.sh)
b4ab31f612a3dbfcb97af71820dc517ec960816f836ce1e53f4c27276caeee60  r7-suite.log
```

Saída do replay dos oito Checks.

```text
ok    checkpoint.md: I1 is green (prints 'green', rc 0)
  ok    checkpoint.md: I2 is green (prints 'green', rc 0)
  ok    checkpoint.md: R1 is green (prints 'green', rc 0)
  ok    checkpoint.md: R2 is green (prints 'green', rc 0)
  ok    checkpoint.md: R3 is green (prints 'green', rc 0)
  ok    checkpoint.md: R4 is green (prints 'green', rc 0)
  ok    checkpoint.md: R5 is green (prints 'green', rc 0)
  ok    checkpoint.md: R6 is green (prints 'green', rc 0)
  ok    checkpoint.md: 8 done Check(s), every one green
```

## Aceite delegado e varredura citados na R7

- O diário da campanha registrou o ato `approve` da L5d em 2026-12-03 às 15:20. O plano foi revalidado em `46d053d3bcc9485fca2f786ba776d674dd943789` sobre a base integrada `1b1d1d07ae65815e23ce1015389d2bcd70227ac9`, com rc 0 na verificação de integração da L5b e dois Checks pendentes vermelhos. O aceite delegado foi gravado em `facaf28cb88294464095384e8577ff70b734f0bf` e a seleção do ato `run` foi confirmada. [Revalidação](https://github.com/j0ruge/sdd_agents/commit/46d053d3bcc9485fca2f786ba776d674dd943789) · [Aceite](https://github.com/j0ruge/sdd_agents/commit/facaf28cb88294464095384e8577ff70b734f0bf)
- O registro nativo da revisão contém o recibo `call_43c104c4026c48a58214651293afe85d` com 10 arquivos e 272 adições, e `call_8cb47165c0424370a5183bb77d3e4dbb` com 27 arquivos e 3.062 adições. Cada execução registrou zero achados e zero erros. O primeiro recorte mede o delta da R6 entre `8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a` e `775afa7b1d451f0d7e2c2b6200f221a4d3146b96`. O segundo reproduz a varredura integral do conteúdo revisto na R5, entre a base do PR `9e2f1bf2fef1e636e64744ef3b36edc1e3e28c0c` e `8dc8fd9a3ff6a19eaaca0e12d4882003f8b91f8a`.

## R8

- [A R8](40-review-r8.md#revisão-de-código-r8-do-worker-sdd-headless) mediu o head `69d85a4271f7d28990b441fc849d10a82ce19f9b`, com base do delta `453ddfce59999154ab7b58aa31e3929033bd1afd`. Os recibos de pré-voo, replay e Check focado de `resume-l5d-r8.LX0ic0` registram rc 0. O pré-voo emite `TEST_CMD ran green (tests/run-all.sh)`, e o replay emite `8 done Check(s), every one green`.
- Os recibos `r8-focused.head` e `r8-replay.head` registram o SHA revisado. `r8-focused.log` registra `area green` e `área green`. Reproduza o controle em um checkout desse SHA com `LC_ALL=C.UTF-8` e `TMPDIR` apontando para um diretório vazio existente chamado `area`. Execute `python3 -B tests/check-worker-headless.py lifecycle` e confira os diagnósticos de ausência de dono e falha de metadados do Check R6. Repita com um diretório chamado `área`. A fixture executa o subprocesso de admissão em locale C.
- O relatório R8 foi publicado no head `b2848f462874cf0189f8ead4e51b18adfadbd377`. A validação independente publicou `local/ci success` nesse head, com status 60744203604 de `j0ruge`. [Commit publicado](https://github.com/j0ruge/sdd_agents/commit/b2848f462874cf0189f8ead4e51b18adfadbd377)

## Conferência em checkout

Use o SHA da rodada indicada em um checkout isolado. Execute `bash tests/run-all.sh` e `tests/check-checkpoint.sh --green docs/handoffs/20261127-sdd-worker-headless/checkpoint.md`. O pré-voo completo usa `PHASE_ENGINE=codex sdd preflight` no ambiente Codex do kit. Para o controle da R7, execute `python3 -B tests/check-worker-headless.py lifecycle` com `TMPDIR` apontando para um diretório existente cujo nome contenha `á`. A correção desse controle está no [commit 69d85a42](https://github.com/j0ruge/sdd_agents/commit/69d85a4271f7d28990b441fc849d10a82ce19f9b).

| Recibo original | SHA-256 |
|---|---|
| `r6.scope` | `b8bc221a52c2a82f81a3cd2100c8613afbeaad994119aac7011bbdcb8e020548` |
| `r7.scope` | `5026842fe0182a2a0aa83edda7974a8dec58d714e72918fd16fd78238642715a` |
| `r6-preflight.log` e `r7-preflight.log` | `ad5f1ebedc62dbaaf94a10adc5fdaf375db7b22c6e25637a6bf936d59bab19c9` |
| `r6-replay.log` e `r7-replay.log` | `c8fa6236dfe49ba877dd9c03f7e286d5d13a274b202ac61752c8d9307043b892` |
| `r7-tmpdir-control.log` | `1fa07aaf3ddf025efd1dc26a4fb36401ba2a79737848de9ef0a8696c2c5aa8d5` |
| `r8-focused.log` | `b344a7ee0c99a8b5c181b0c563bc485dd2276db46ef1464986f820c7d5c7fb8f` |
