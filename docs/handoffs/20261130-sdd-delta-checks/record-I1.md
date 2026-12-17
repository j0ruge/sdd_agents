---
missao: 20261130-sdd-delta-checks
data: 2026-12-06 17:49
---

# Registro de I1 — Piloto histórico do replay seletivo

No mesmo HEAD reconstruído, o controle executou dez Checks e o seletivo executou nove.
O I2 histórico foi reaproveitado. R1 e R2 executaram e os dez vereditos coincidiram.
Cada modo executou uma suíte integral verde.

Os arquivos do piloto e os passos para repetir o par estão no [guia de reprodução](pilots/README.md#i1).

## Reconstrução e controle

| Marco | SHA original | SHA medido |
|---|---|---|
| Primeira rodada | `004c06c65290ca024722ce0aea6e48466f2b663d` | `dfb71a30d130f9693bf44803fbbd40baa2d62cee` |
| Segunda rodada | `5c3cf923d5271f91c485bd41a3501415aa381521` | `6de9a41eefe34bb2951a7f3b9904113c07767d9c` |

A prova fresca da primeira rodada entrou em `adb2bf77484f54ea2c2ebb489359093cc1abd497`, descendente do primeiro HEAD medido.
A segunda árvore foi reconstruída a partir da árvore original de B e anexada à prova da primeira.
Em A, a diferença é a declaração no checkpoint. Em B, são essa declaração e o relatório da
primeira rodada com a prova fresca. As células I1–I8 e R1–R2 foram preservadas byte a byte
em seus HEADs históricos e `git diff --exit-code` confirmou os arquivos de produto.
`bin/sdd review-base` na cópia do instrumento retornou a base do primeiro HEAD medido.
O bundle incremental está em `/tmp/sdd-i1-pilot.0FQmPK/historical-pair.bundle`, com SHA-256
`fd1049ebfe2276838114ff7ef94ad68dc4652f33c08b5d7855bafa0b06dd622f`.
O pré-requisito do bundle é o primeiro SHA histórico, já presente na base integrada.

## Insumos e decisão no segundo HEAD

Todos os Checks executaram na primeira rodada quando presentes. Os arquivos abaixo descrevem
os insumos diretos e os pontos que decidiriam uma eventual autorização de reúso.

| ID | Comando principal | Esperado | Insumos e decisão no seletivo |
|---|---|---|---|
| I1 | `bash tests/check-worker.sh` | `0 1` | Executado. Worker, runner e fixtures de transporte. O teste também lê o `bin/sdd` histórico, que mudou. |
| I2 | `bash tests/check-checkpoint.sh --selftest` | `0 1` | Reaproveitado. Sensor histórico, `tests/isolate-git.sh` e `templates/risk-links.pt-BR.txt` inteiros iguais. |
| I3 | `bash tests/check-todo.sh --selftest` | `0 1` | Executado. Sensor, isolamento Git, fixtures de mescla e comportamento de Git, com fechamento fora do piloto. |
| I4 | `bash tests/check-templates.sh` | `0 1` | Executado. Teste e artefatos do publicador mudaram. |
| I5 | `bash tests/check-gates.sh` | `0 1` | Executado. Gate de aprovação, `bin/sdd` e fixtures de app e Git. O runner mudou. |
| I6 | `bash tests/check-gates.sh` | `0 1` | Executado. Gate de riscos, `bin/sdd` e fixtures de app e Git. O runner mudou. |
| I7 | `bash tests/check-dry-run.sh` | `0 1 1` | Executado. Runner, configuração e chapéus de fase. O runner mudou. |
| I8 | `bash tests/check-preflight.sh` | `0 1` | Executado. Teste e `bin/sdd` mudaram. |
| R1 | `bash tests/check-preflight.sh` e `bash tests/check-templates.sh` | `0 1 0 1` | Executado. Célula nova, dependente dos testes de preflight e publicação. |
| R2 | `bash tests/check-templates.sh` e teste nominal do planner Python | `0 1 1 0 1` | Executado. Célula nova, dependente dos templates e do planner alterado. |

### Fechamento verificado para o I2 histórico

O selftest constrói as próprias árvores descartáveis e chama o sensor histórico nessas
árvores. A leitura histórica fora das fixtures alcança o isolamento Git e a gramática de
vínculos de risco. Nenhuma função do `bin/sdd` histórico é executada pelo selftest do I2.
Quem decide a base é o `bin/sdd` da cópia separada do instrumento, igual nos três replays.
A configuração `.sdd/config.sh` do alvo entra na identidade do instrumento e também
permaneceu igual entre A e B.

A inspeção do fluxo e um traço de diagnóstico identificaram as chamadas externas em
`PATH`. O traço alterou opções herdadas de Bash, portanto serviu à inspeção e a célula
foi confirmada com rc 0 em execução separada, sem traço. A relação de caminhos e SHA-256
efetivamente usados está na prova transcrita abaixo. A execução controlada usou o mesmo host,
`PATH=/home/joruge/.local/bin:/usr/local/bin:/usr/bin:/bin`, `LANG=C.UTF-8`,
`TZ=America/Sao_Paulo`, HOME descartável, configuração Git de sistema desabilitada e global
apontada para `/dev/null`. Os arquivos da configuração local e as variáveis efetivas foram
verificados por hash. Versões do ambiente medido: `git version 2.43.0`, Bash `5.2.21(1)-release` e `jq-1.7`.
Os executáveis e a data local aparecem na prova.

## Medições

| Etapa | Checks executados | Checks reaproveitados | Invocações de suíte | Duração (s) | rc |
|---|---:|---:|---:|---:|---:|
| A, replay integral da primeira REVIEW | 8 | 0 | 0 | 704,485 | 0 |
| B, controle integral dos Checks | 10 | 0 | 0 | 818,479 | 0 |
| B, replay seletivo | 9 | 1 | 0 | 804,850 | 0 |
| B, suíte associada ao controle | 0 | 0 | 1 | 1005,841 | 0 |
| B, suíte associada ao seletivo | 0 | 0 | 1 | 1006,977 | 0 |

Soma das etapas do controle 1824,320 s e do seletivo 1811,827 s.
Diferença seletivo menos controle de -13,629 s nos Checks e
-12,493 s na soma de Checks e suíte. A janela observada de cada rodada
foi de 1005,841 s no controle e
1007,025 s no seletivo.
As durações e as janelas usam relógio monotônico.
Os replays e as suítes de B rodaram em cópias limpas equivalentes, com sobreposição entre
processos. A ordem de início está abaixo. Efeitos de aquecimento e contenção permanecem no
tempo medido. O critério é a execução real que deixou de ocorrer.

Uma calibração descartada sob `/tmp` falhou nos controles do ledger e de snapshot do
worker. Esses testes precisam de um checkout ou raiz de fixture gravável fora de `/tmp`.
A medição da tabela usou cópias descartáveis em uma área ignorada do workspace.

## Comandos e saídas

- `a-proof` · `/tmp/sdd-i1-pilot.0FQmPK/red/tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md --review 20261126-l5c-o-runner-as-notas-e-o-turno` em `dfb71a30d130f9693bf44803fbbd40baa2d62cee`.
  Checkout `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-pilot.9JPMhD/replay`. Log bruto `/tmp/sdd-i1-pilot.0FQmPK/a-proof.log`, SHA-256 `1aa9f4948491ebd5b7fd20b89dd3e8c088e8513e5ba260756304b766f5e0c670`.
- `b-selective` · `timeout -k 10 1430 /tmp/sdd-i1-pilot.0FQmPK/red/tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md --review 20261126-l5c-o-runner-as-notas-e-o-turno` em `6de9a41eefe34bb2951a7f3b9904113c07767d9c`.
  Checkout `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-pilot.9JPMhD/replay`. Log bruto `/tmp/sdd-i1-pilot.0FQmPK/b-selective.log`, SHA-256 `0b5a9827636b466603525e038ccd7d39e1efab40c76e9766e055c8485c13e82d`.
- `b-full-suite` · `timeout -k 10 1430 bash tests/run-all.sh` em `6de9a41eefe34bb2951a7f3b9904113c07767d9c`.
  Checkout `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-pilot.9JPMhD/b-full-suite`. Log bruto `/tmp/sdd-i1-pilot.0FQmPK/b-full-suite.log`, SHA-256 `5363f182d8072e5054905e6484927430ce28bc30c6990943bb727badd5a25347`.
- `b-selective-suite` · `timeout -k 10 1430 bash tests/run-all.sh` em `6de9a41eefe34bb2951a7f3b9904113c07767d9c`.
  Checkout `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-pilot.9JPMhD/b-selective-suite`. Log bruto `/tmp/sdd-i1-pilot.0FQmPK/b-selective-suite.log`, SHA-256 `b1c4cad93d0ea473cc8917eb735a989e3b91ad2413b2421f3eccad8143bfff2f`.
- `b-full` · `timeout -k 10 1430 /tmp/sdd-i1-pilot.0FQmPK/red/tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md` em `6de9a41eefe34bb2951a7f3b9904113c07767d9c`.
  Checkout `/home/joruge/.wt/sdd-agents-delta-checks/.sdd-tmpguard-pilot.9JPMhD/b-full`. Log bruto `/tmp/sdd-i1-pilot.0FQmPK/b-full.log`, SHA-256 `2ea7eb54aab73446c4240e626567f662cb046e5cf56176dbda7ac721fff8e509`.

O instrumento da medição e o da entrega têm os mesmos hashes SHA-256.

- `tests/check-checkpoint.sh` · `141a3e9bb62ca6d511d93fd965c2c64064ded40b31123e043a7e6d76a171630a`
- `tests/isolate-git.sh` · `265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e`
- `bin/sdd` · `a67c0a6fc99011c13e1972e8bb7b1f77b19022ba1309de5bb693e77c2df7c94a`
- `bin/sdd-coordination.py` · `e0d430ac68b0310dbf595dbaa95435f3b23231e4f51f4d8509fc196b5b3795ff`

### Replay original e comparação no segundo HEAD

#### `a-proof`

~~~text
  I1 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I1","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I1 is green (prints '0 1', rc 0)
  I2 executed: full review
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I2","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"full review","identity":"f472c031910c8bdb0e47b92ca3f02cc8ab8880c7caee31f7564b467933958799","inputs":"environment\tc4458c368a62e27dcf7ea8b81f640173131d9766dd55344c249324fd0d206580\neaa14942a96c7d651060aedf6e5d8767015a0f4c18915d0dba2af7d316510c64  -\nLinux 7.0.0-42-generic x86_64\n2026-12-06\n0077\n.sdd/config.sh\t600\t10124ff1686aefee135ad8792a0f67f4b605994a9ff69b1b9976556d2ecf7cbb\n/tmp/sdd-i1-pilot.0FQmPK/red/tests/check-checkpoint.sh\t700\t141a3e9bb62ca6d511d93fd965c2c64064ded40b31123e043a7e6d76a171630a\n/tmp/sdd-i1-pilot.0FQmPK/red/tests/isolate-git.sh\t600\t265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e\n/tmp/sdd-i1-pilot.0FQmPK/red/bin/sdd\t700\ta67c0a6fc99011c13e1972e8bb7b1f77b19022ba1309de5bb693e77c2df7c94a\n/tmp/sdd-i1-pilot.0FQmPK/red/bin/sdd-coordination.py\t600\te0d430ac68b0310dbf595dbaa95435f3b23231e4f51f4d8509fc196b5b3795ff\ntests/check-checkpoint.sh tests/isolate-git.sh templates/risk-links.pt-BR.txt @cat @chmod @cp @cut @find @grep @head @id @mkdir @mktemp @mv @rm @seq @tail @touch @tr @wc\n`o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    review replays completed checks and reports drift$' <<< \"$o\"); echo \"$r $a\"` → `0 1`\nbash\t/usr/bin/bash\n/usr/bin/bash\t755\tbc5945feb8bd26203ebfafea5ce1878bb2e32cb8fb50ab7ae395cfb1e1aaaef1\ngit\t/usr/bin/git\n/usr/bin/git\t755\t2aec6b5c6b431d8d8dee3ef02158dc01547392f57c6255a27c6d77ecacd2308a\nawk\t/usr/bin/awk\n/usr/bin/mawk\t755\t3850bf893d3f4f8ec462c8b59d6d66fdbbe8ddc0715b3d404d9cc574526b781c\nbasename\t/usr/bin/basename\n/usr/bin/basename\t755\tfc455c57afe3afb1772c097c6be408725ece261be9182840a490bbe1545992c8\ndirname\t/usr/bin/dirname\n/usr/bin/dirname\t755\t0c6767fd8f78935fef72524709bf57e147498a077eaf47ad29eacf8f8e8d4413\nenv\t/usr/bin/env\n/usr/bin/env\t755\t886e5fa8be716b03eeda48856e0f04493f2969fc148fb7812594ffac647fa050\nsort\t/usr/bin/sort\n/usr/bin/sort\t755\t0052ad741146f4c344e61a9606b37209df7113ae9d569c620d1640e176d982d3\nsha256sum\t/usr/bin/sha256sum\n/usr/bin/sha256sum\t755\t4d2db56c867e5324e0084c9e897f6360d37517de77ac96f2bd31494223d69a60\nstat\t/usr/bin/stat\n/usr/bin/stat\t755\t166809d4415b69e598e9ad20539e85223394cb7db38903b0b0a9104a13434739\ndate\t/usr/bin/date\n/usr/bin/date\t755\t7d870c845fe650dffb1f55f3db9233a1815213de3f4d1db5d0c2af06c2d22752\nuname\t/usr/bin/uname\n/usr/bin/uname\t755\tc6e023b172383fae5318c600e6f2f3a153513df62bf06ad6c9269296d2a78e89\njq\t/usr/bin/jq\n/usr/bin/jq\t755\tdb2438d431415bf932146d36a202e89a1d34650b383dfa86bd5a9e7189dfcdd5\nsed\t/usr/bin/sed\n/usr/bin/sed\t755\t23f70dd6496d75419823039e1cebf95a2fd0508c6dfec72ac2352f7e08391dd5\nls\t/usr/bin/ls\n/usr/bin/ls\t755\t2726eb35864608ff34969fbf45ef4afcbba95eefed5ce5653c9c0124c4cd26cf\ntail\t/usr/bin/tail\n/usr/bin/tail\t755\t03806be6481b4232405b9a16cb6d2a615977f12b2fd49fc6eabcefc6c6abbbdc\nreadlink\t/usr/bin/readlink\n/usr/bin/readlink\t755\t4c6117ae99adf14e90ee49c860ca6f827db657423d0d0b3e4f6eb29d39daebe0\ntests/check-checkpoint.sh\t700\te6d73859e134571ccc7913cdd1f5d4c705110b6077a962d14b777a3fc178e051\ntests/isolate-git.sh\t600\t265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e\ntemplates/risk-links.pt-BR.txt\t600\t8fc6bd5295131f2951b9fbff9208128a614a59ef9040e8c2f8ccf6fdf9dd5cdc\n@cat\t/usr/bin/cat\n/usr/bin/cat\t755\t0d5c6788b9e87eb2f6672ae7dd1fb1fc9e4d13b930d988f28e4c040ff5b79c19\n@chmod\t/usr/bin/chmod\n/usr/bin/chmod\t755\t636dc2e0792244a537121ec10b6e140797cb8d27d231f5c1d025148d1b0c6fc8\n@cp\t/usr/bin/cp\n/usr/bin/cp\t755\t95cdd604fdf0a292e349d27d1a80170ca0913bd3bbd9d2c0fcfc6c8adaebe2f0\n@cut\t/usr/bin/cut\n/usr/bin/cut\t755\t74e458a2da3a338c2b9e9a9180c300ed344f214d5f9de79dc39f7fa050d9c476\n@find\t/usr/bin/find\n/usr/bin/find\t755\tac1ea1c5391de921aca1572f1bf25d03707beb3887b27c16a5b4948fd553941b\n@grep\t/usr/bin/grep\n/usr/bin/grep\t755\t20a35a4c18f2fe9e6305c1cbf866b9c0fcc3f957132ae66028c99ec353bb0a80\n@head\t/usr/bin/head\n/usr/bin/head\t755\t2f990e7472d0c4dc6826c4afd827c61288d8a7f5e12debe8b116a99eeab7b83e\n@id\t/usr/bin/id\n/usr/bin/id\t755\t0e967a87e22a60b330c6dbdc7affe1dda41f342f14d20877725f0486d8777df2\n@mkdir\t/usr/bin/mkdir\n/usr/bin/mkdir\t755\t430c3f949d7d328cd835722f5bbddeac0956fbdfbbb6a197e0abb1def3ed27e2\n@mktemp\t/usr/bin/mktemp\n/usr/bin/mktemp\t755\t7e4b5260cd8eebb68c28c66dd279394aee9139ff6e3b7023d21c875821bc3110\n@mv\t/usr/bin/mv\n/usr/bin/mv\t755\tc5ef5f09e99844e7c49049d78ed26e23ff0e8b65a04da9ac2d62164882b9945e\n@rm\t/usr/bin/rm\n/usr/bin/rm\t755\t78721a1709e77e74163f73067cef7049496463325adb300f4b7fd6155fca1c62\n@seq\t/usr/bin/seq\n/usr/bin/seq\t755\t1382e6983a5e69b202a5941483b5208157eda15aace592c7ee75497cb7123ee1\n@tail\t/usr/bin/tail\n/usr/bin/tail\t755\t03806be6481b4232405b9a16cb6d2a615977f12b2fd49fc6eabcefc6c6abbbdc\n@touch\t/usr/bin/touch\n/usr/bin/touch\t755\t7b8215bcfe35218b0c084d89a2e0c42d921b94a7d92af525e72bbb460c68b9dc\n@tr\t/usr/bin/tr\n/usr/bin/tr\t755\t35ee22fe3bc5387017902f243d19f5d967e74d9f682b10d1c25fe0bce2b03733\n@wc\t/usr/bin/wc\n/usr/bin/wc\t755\t9005273a966c875547a4317288bdd92e7b2aa49ad86bc9978121242106405e6b","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I2 is green (prints '0 1', rc 0)
  I3 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I3","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I3 is green (prints '0 1', rc 0)
  I4 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I4","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I4 is green (prints '0 1', rc 0)
  I5 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I5","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I5 is green (prints '0 1', rc 0)
  I6 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I6","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I6 is green (prints '0 1', rc 0)
  I7 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I7","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
  ok    checkpoint.md: I7 is green (prints '0 1 1', rc 0)
  I8 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I8","head":"dfb71a30d130f9693bf44803fbbd40baa2d62cee","round":1,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I8 is green (prints '0 1', rc 0)
  ok    checkpoint.md: 8 done Check(s), every one green
~~~

#### `b-full`

~~~text
  ok    checkpoint.md: I1 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I2 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I3 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I4 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I5 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I6 is green (prints '0 1', rc 0)
  ok    checkpoint.md: I7 is green (prints '0 1 1', rc 0)
  ok    checkpoint.md: I8 is green (prints '0 1', rc 0)
  ok    checkpoint.md: R1 is green (prints '0 1 0 1', rc 0)
  ok    checkpoint.md: R2 is green (prints '0 1 1 0 1', rc 0)
  ok    checkpoint.md: 10 done Check(s), every one green
~~~

#### `b-selective`

~~~text
  I1 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I1","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I1 is green (prints '0 1', rc 0)
  I2 reused: green evidence from 40-review-r1.md at dfb71a30d130f9693bf44803fbbd40baa2d62cee
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I2","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"reused","reason":"green evidence from 40-review-r1.md at dfb71a30d130f9693bf44803fbbd40baa2d62cee","identity":"f472c031910c8bdb0e47b92ca3f02cc8ab8880c7caee31f7564b467933958799","inputs":"environment\tc4458c368a62e27dcf7ea8b81f640173131d9766dd55344c249324fd0d206580\neaa14942a96c7d651060aedf6e5d8767015a0f4c18915d0dba2af7d316510c64  -\nLinux 7.0.0-42-generic x86_64\n2026-12-06\n0077\n.sdd/config.sh\t600\t10124ff1686aefee135ad8792a0f67f4b605994a9ff69b1b9976556d2ecf7cbb\n/tmp/sdd-i1-pilot.0FQmPK/red/tests/check-checkpoint.sh\t700\t141a3e9bb62ca6d511d93fd965c2c64064ded40b31123e043a7e6d76a171630a\n/tmp/sdd-i1-pilot.0FQmPK/red/tests/isolate-git.sh\t600\t265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e\n/tmp/sdd-i1-pilot.0FQmPK/red/bin/sdd\t700\ta67c0a6fc99011c13e1972e8bb7b1f77b19022ba1309de5bb693e77c2df7c94a\n/tmp/sdd-i1-pilot.0FQmPK/red/bin/sdd-coordination.py\t600\te0d430ac68b0310dbf595dbaa95435f3b23231e4f51f4d8509fc196b5b3795ff\ntests/check-checkpoint.sh tests/isolate-git.sh templates/risk-links.pt-BR.txt @cat @chmod @cp @cut @find @grep @head @id @mkdir @mktemp @mv @rm @seq @tail @touch @tr @wc\n`o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    review replays completed checks and reports drift$' <<< \"$o\"); echo \"$r $a\"` → `0 1`\nbash\t/usr/bin/bash\n/usr/bin/bash\t755\tbc5945feb8bd26203ebfafea5ce1878bb2e32cb8fb50ab7ae395cfb1e1aaaef1\ngit\t/usr/bin/git\n/usr/bin/git\t755\t2aec6b5c6b431d8d8dee3ef02158dc01547392f57c6255a27c6d77ecacd2308a\nawk\t/usr/bin/awk\n/usr/bin/mawk\t755\t3850bf893d3f4f8ec462c8b59d6d66fdbbe8ddc0715b3d404d9cc574526b781c\nbasename\t/usr/bin/basename\n/usr/bin/basename\t755\tfc455c57afe3afb1772c097c6be408725ece261be9182840a490bbe1545992c8\ndirname\t/usr/bin/dirname\n/usr/bin/dirname\t755\t0c6767fd8f78935fef72524709bf57e147498a077eaf47ad29eacf8f8e8d4413\nenv\t/usr/bin/env\n/usr/bin/env\t755\t886e5fa8be716b03eeda48856e0f04493f2969fc148fb7812594ffac647fa050\nsort\t/usr/bin/sort\n/usr/bin/sort\t755\t0052ad741146f4c344e61a9606b37209df7113ae9d569c620d1640e176d982d3\nsha256sum\t/usr/bin/sha256sum\n/usr/bin/sha256sum\t755\t4d2db56c867e5324e0084c9e897f6360d37517de77ac96f2bd31494223d69a60\nstat\t/usr/bin/stat\n/usr/bin/stat\t755\t166809d4415b69e598e9ad20539e85223394cb7db38903b0b0a9104a13434739\ndate\t/usr/bin/date\n/usr/bin/date\t755\t7d870c845fe650dffb1f55f3db9233a1815213de3f4d1db5d0c2af06c2d22752\nuname\t/usr/bin/uname\n/usr/bin/uname\t755\tc6e023b172383fae5318c600e6f2f3a153513df62bf06ad6c9269296d2a78e89\njq\t/usr/bin/jq\n/usr/bin/jq\t755\tdb2438d431415bf932146d36a202e89a1d34650b383dfa86bd5a9e7189dfcdd5\nsed\t/usr/bin/sed\n/usr/bin/sed\t755\t23f70dd6496d75419823039e1cebf95a2fd0508c6dfec72ac2352f7e08391dd5\nls\t/usr/bin/ls\n/usr/bin/ls\t755\t2726eb35864608ff34969fbf45ef4afcbba95eefed5ce5653c9c0124c4cd26cf\ntail\t/usr/bin/tail\n/usr/bin/tail\t755\t03806be6481b4232405b9a16cb6d2a615977f12b2fd49fc6eabcefc6c6abbbdc\nreadlink\t/usr/bin/readlink\n/usr/bin/readlink\t755\t4c6117ae99adf14e90ee49c860ca6f827db657423d0d0b3e4f6eb29d39daebe0\ntests/check-checkpoint.sh\t700\te6d73859e134571ccc7913cdd1f5d4c705110b6077a962d14b777a3fc178e051\ntests/isolate-git.sh\t600\t265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e\ntemplates/risk-links.pt-BR.txt\t600\t8fc6bd5295131f2951b9fbff9208128a614a59ef9040e8c2f8ccf6fdf9dd5cdc\n@cat\t/usr/bin/cat\n/usr/bin/cat\t755\t0d5c6788b9e87eb2f6672ae7dd1fb1fc9e4d13b930d988f28e4c040ff5b79c19\n@chmod\t/usr/bin/chmod\n/usr/bin/chmod\t755\t636dc2e0792244a537121ec10b6e140797cb8d27d231f5c1d025148d1b0c6fc8\n@cp\t/usr/bin/cp\n/usr/bin/cp\t755\t95cdd604fdf0a292e349d27d1a80170ca0913bd3bbd9d2c0fcfc6c8adaebe2f0\n@cut\t/usr/bin/cut\n/usr/bin/cut\t755\t74e458a2da3a338c2b9e9a9180c300ed344f214d5f9de79dc39f7fa050d9c476\n@find\t/usr/bin/find\n/usr/bin/find\t755\tac1ea1c5391de921aca1572f1bf25d03707beb3887b27c16a5b4948fd553941b\n@grep\t/usr/bin/grep\n/usr/bin/grep\t755\t20a35a4c18f2fe9e6305c1cbf866b9c0fcc3f957132ae66028c99ec353bb0a80\n@head\t/usr/bin/head\n/usr/bin/head\t755\t2f990e7472d0c4dc6826c4afd827c61288d8a7f5e12debe8b116a99eeab7b83e\n@id\t/usr/bin/id\n/usr/bin/id\t755\t0e967a87e22a60b330c6dbdc7affe1dda41f342f14d20877725f0486d8777df2\n@mkdir\t/usr/bin/mkdir\n/usr/bin/mkdir\t755\t430c3f949d7d328cd835722f5bbddeac0956fbdfbbb6a197e0abb1def3ed27e2\n@mktemp\t/usr/bin/mktemp\n/usr/bin/mktemp\t755\t7e4b5260cd8eebb68c28c66dd279394aee9139ff6e3b7023d21c875821bc3110\n@mv\t/usr/bin/mv\n/usr/bin/mv\t755\tc5ef5f09e99844e7c49049d78ed26e23ff0e8b65a04da9ac2d62164882b9945e\n@rm\t/usr/bin/rm\n/usr/bin/rm\t755\t78721a1709e77e74163f73067cef7049496463325adb300f4b7fd6155fca1c62\n@seq\t/usr/bin/seq\n/usr/bin/seq\t755\t1382e6983a5e69b202a5941483b5208157eda15aace592c7ee75497cb7123ee1\n@tail\t/usr/bin/tail\n/usr/bin/tail\t755\t03806be6481b4232405b9a16cb6d2a615977f12b2fd49fc6eabcefc6c6abbbdc\n@touch\t/usr/bin/touch\n/usr/bin/touch\t755\t7b8215bcfe35218b0c084d89a2e0c42d921b94a7d92af525e72bbb460c68b9dc\n@tr\t/usr/bin/tr\n/usr/bin/tr\t755\t35ee22fe3bc5387017902f243d19f5d967e74d9f682b10d1c25fe0bce2b03733\n@wc\t/usr/bin/wc\n/usr/bin/wc\t755\t9005273a966c875547a4317288bdd92e7b2aa49ad86bc9978121242106405e6b","want":"0 1","got":"0 1","rc":0} -->
  I3 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I3","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I3 is green (prints '0 1', rc 0)
  I4 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I4","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I4 is green (prints '0 1', rc 0)
  I5 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I5","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I5 is green (prints '0 1', rc 0)
  I6 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I6","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I6 is green (prints '0 1', rc 0)
  I7 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I7","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
  ok    checkpoint.md: I7 is green (prints '0 1 1', rc 0)
  I8 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"I8","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
  ok    checkpoint.md: I8 is green (prints '0 1', rc 0)
  R1 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"R1","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
  ok    checkpoint.md: R1 is green (prints '0 1 0 1', rc 0)
  R2 executed: no eligible declaration
<!-- sdd:check-evidence {"v":1,"mission":"20261126-l5c-o-runner-as-notas-e-o-turno","id":"R2","head":"6de9a41eefe34bb2951a7f3b9904113c07767d9c","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 0 1","got":"0 1 1 0 1","rc":0} -->
  ok    checkpoint.md: R2 is green (prints '0 1 1 0 1', rc 0)
  ok    checkpoint.md: 10 done Check(s), every one green
~~~

#### `b-full-suite`

21 etapas medidas e rc 0.

~~~text
suite green
~~~

#### `b-selective-suite`

21 etapas medidas e rc 0.

~~~text
suite green
~~~

## Validação no workspace da missão

A suíte de base passou no HEAD aprovado `02b734a5`. A fixture nova ficou vermelha
com rc 90 antes da implementação, quando o sensor recusou o argumento `--review`.
Depois da implementação, o Check do checkpoint retornou `0 1`.
A suíte integral do workspace passou com o isolamento da função do linter restrito
à própria etapa. O controle com a função herdada reproduziu o vermelho da fixture.
ShellCheck e as âncoras do TODO passaram.

## Continuidade

I2 integra a invocação ao revisor e testa o reúso em rodadas consecutivas.
I3 mede separadamente o reúso de TEST_CMD. A integração conserva a prova própria da suíte.
