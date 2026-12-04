# Notas de execução — Operar a campanha SDD sem terminal

> **Append-only.** Uma linha por evento; nunca reescreva o arquivo, nunca o releia inteiro.
>
> Este arquivo nasceu em `20260904-a-dieta-de-contexto`, separado do `checkpoint.md` por medição:
> as notas eram **69% daquele arquivo** (67 166 B de 97 865 B em `20260901-o-revisor-so-acha`), e
> aquele arquivo era **44,7% de tudo que a missão releu** — 160 leituras, 1 114 571 B. Enquanto
> tabela e notas dividiam o arquivo havia um piso mecânico: em sessão headless o `Edit` exige um
> `Read` prévio, então toda sessão que atualizasse a tabela pagava o arquivo inteiro. Separadas,
> escrever nota é `>>` e custa **zero leitura**.
>
> O prompt de boot **inlina as últimas 10 notas** (`BOOT_NOTES_TAIL` no `bin/sdd`) e manda
> explicitamente **não abrir este arquivo**. Se você precisa de uma nota mais antiga, ela é
> história — e história se lê no `git log`, não no boot de toda sessão.

## Notas de execução

> Uma linha por evento relevante: bloqueio, decisão tomada, desvio do plano com justificativa.
> É o que a próxima sessão lê para não repetir um erro que já custou caro.

- 2026-12-03 16:22 · `I1` · O Check ficou vermelho com rc 2 pela ausência do verbo. Em `dcd826c2`, `python3 -B tests/check-worker-headless.py lifecycle` confirmou posse exclusiva, retomada e aviso local. `tests/run-all.sh` passou na base `facaf28c` e na cópia isolada com a mesma árvore do incremento. O controle de ledger usou o diretório de fixture fora de `/tmp`.
- 2026-12-03 17:11 · `I2` · O cenário `full` falhou com rc 1 pela ausência dos verbos no PATH. Na árvore de `3f2b1a8e`, `tests/run-all.sh` terminou com `suite green` em 21 etapas. O cenário confirmou a sobreposição, dois PRs de missão e um de acompanhamento, além de dois avisos com zero mutações posteriores. Os controles ficaram vermelhos sem sobreposição e com uma mutação injetada após o bloqueio.
- 2026-12-03 18:48 · `R1` · A r1 reproduziu a perda da identificação do dono após a queda do supervisor. O Check exige posse verificável, parada e retomada seguras.
- 2026-12-03 18:48 · `R2` · A r1 agrupou os achados 2–4 sobre a recusa tardia, a reconciliação inconclusiva e o relatório de custos. Os Checks atuais de I1 e I2 passaram e os dois novos ficaram vermelhos.
- 2026-12-03 19:19 · `R1` · R1 sabotage: assinatura antiga de holds_lock recolocada em `bin/sdd-coordination.py:112` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: supervisor padrão trocado pelo worker em `bin/sdd-coordination.py:112` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: escolha do processo sempre usa o supervisor em `bin/sdd-coordination.py:119` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: verificação da identidade do processo ignorada em `bin/sdd-coordination.py:120` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: verificação antiga exclusiva do supervisor recolocada em `bin/sdd-coordination.py:120` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: PID do supervisor usado no lugar do detentor em `bin/sdd-coordination.py:122` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: caminho do FD do supervisor recolocado em `bin/sdd-coordination.py:123` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: fdinfo do supervisor recolocado em `bin/sdd-coordination.py:127` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: verificador de campanha desconectado em `bin/sdd-coordination.py:133` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: identidade da inicialização do host substituída em `bin/sdd-coordination.py:134` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: vínculo do boot removido em `bin/sdd-coordination.py:135` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: vínculo da raiz canônica removido em `bin/sdd-coordination.py:135` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: registro da raiz ou boot divergente aceito em `bin/sdd-coordination.py:136` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: preferência pelo supervisor vivo removida em `bin/sdd-coordination.py:137` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: campo owner do registro aceito sem normalização em `bin/sdd-coordination.py:138` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: prova do flock no worker ignorada em `bin/sdd-coordination.py:139` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: dono órfão reportado com o supervisor antigo em `bin/sdd-coordination.py:140` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: registro sem detentor verificável aceito em `bin/sdd-coordination.py:141` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: parada da campanha desconectada em `bin/sdd-coordination.py:144` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: seleção do dono sem verificação em `bin/sdd-coordination.py:145` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: parada continua sem dono eleito em `bin/sdd-coordination.py:146` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: pidfd aberto para o PID zero em `bin/sdd-coordination.py:147` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: falha na operação protegida da parada em `bin/sdd-coordination.py:148` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: revalidação após abrir pidfd ignorada em `bin/sdd-coordination.py:149` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: envio de TERM retirado em `bin/sdd-coordination.py:150` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: pedido entregue reportado como falha em `bin/sdd-coordination.py:151` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: limpeza passa a depender de exceção em `bin/sdd-coordination.py:152` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: fechamento do pidfd retirado em `bin/sdd-coordination.py:153` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: diagnóstico de recusa retirado em `bin/sdd-coordination.py:154` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: recusa retorna sucesso em `bin/sdd-coordination.py:155` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: uso geral antigo sem stop recolocado em `bin/sdd-coordination.py:627` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: validação do tipo da parada retirada em `bin/sdd-coordination.py:631` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: diagnóstico de uso inválido retirado em `bin/sdd-coordination.py:632` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: uso inválido retorna sucesso em `bin/sdd-coordination.py:633` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: stop pode criar diretório de coordenação em `bin/sdd-coordination.py:637` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: stop pode criar arquivo de trava em `bin/sdd-coordination.py:642` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: despacho da parada ignorado em `bin/sdd-coordination.py:648` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: parada retorna antes de conferir e sinalizar em `bin/sdd-coordination.py:649` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta de campanha não usa o verificador em `bin/sdd-coordination.py:652` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta de campanha confia no metadado cru em `bin/sdd-coordination.py:653` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta comum pula a prova do flock em `bin/sdd-coordination.py:654` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta comum sem dono retorna erro em `bin/sdd-coordination.py:655` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta exige o supervisor como antes em `bin/sdd-coordination.py:656` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: consulta imprime dono desconhecido em `bin/sdd-coordination.py:656` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: metadado da recusa não é lido em `bin/sdd-coordination.py:671` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: recusa de relançamento pula verificação em `bin/sdd-coordination.py:672` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: recusa de relançamento usa dono registrado em `bin/sdd-coordination.py:673` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · R1 sabotage: recusa antiga volta a listar o PID morto em `bin/sdd-coordination.py:674` → `lifecycle` vermelho com rc 1.
- 2026-12-03 19:19 · `R1` · As 48 sabotagens executáveis rodaram em cópias isoladas sob grupo de processos próprio, prazo de 36 s com 2 s de tolerância e 512 MiB de memória virtual por processo. O cenário intacto passou antes e depois. As linhas de documentação foram conferidas no procedimento de parada e retomada e nas referências do pipeline. As linhas do sensor descrevem a prova e foram exercitadas pelo vermelho inicial e pelas sabotagens do código.
- 2026-12-03 19:19 · `R1` · Em `c65478eb`, `lifecycle` saiu com rc 1 após matar só o supervisor, com a sessão viva e `show` vazio. Em `d6eb0e39`, o Check confirmou posse pelo flock herdado, recusa com rc 75, parada verificada por pidfd e retomada. `tests/run-all.sh` terminou com `suite green` na base e nas 21 etapas da cópia isolada com os mesmos arquivos da correção.
- 2026-12-04 00:03 · `R2` · R2 sabotage: recusa-sem-aviso → lifecycle vermelho com rc 1 em 6.9 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sucesso-falso → lifecycle vermelho com rc 1 em 7.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: recusa-duplicada → lifecycle vermelho com rc 1 em 7.2 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: falha-de-entrega-pulada → lifecycle vermelho com rc 1 em 2.5 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: expira-antes-da-posse → lifecycle vermelho com rc 1 em 6.5 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: falha-de-entrega-vaza → lifecycle vermelho com rc 1 em 7.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: status-engolido → ambiguous vermelho com rc 1 em 32.1 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: consulta-inconclusiva-removida → ambiguous vermelho com rc 1 em 65.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: erro-ignorado → ambiguous vermelho com rc 1 em 31.6 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: custo-semeado-zerado → positive vermelho com rc 1 em 66.9 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: diagnostico-perdido → ambiguous vermelho com rc 1 em 32.6 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sem-parada → ambiguous vermelho com rc 1 em 32.8 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: continua-apos-parada → ambiguous vermelho com rc 1 em 32.3 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: ato-errado → ambiguous vermelho com rc 1 em 31.9 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: codigo-errado → ambiguous vermelho com rc 1 em 31.8 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: assinatura-antiga-da-parada → ambiguous vermelho com rc 1 em 31.9 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: resposta-positiva-incorreta → positive vermelho com rc 1 em 34.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: retorno-antigo-da-consulta → ambiguous vermelho com rc 1 em 33.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: intencao-descartada → ambiguous vermelho com rc 1 em 35.2 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sha-merge-trocado → positive vermelho com rc 1 em 37.8 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: head-trocado → positive vermelho com rc 1 em 69.8 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: mutacao-apos-bloqueio → ambiguous vermelho com rc 1 em 32.8 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: comentario-apos-bloqueio → ambiguous vermelho com rc 1 em 33.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: relatorio-sem-medicao → positive vermelho com rc 1 em 67.0 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sem-detalhe-cobranca → positive vermelho com rc 1 em 67.6 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sem-subtotal-conhecido → positive vermelho com rc 1 em 68.3 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sem-excecao-assinada → positive vermelho com rc 1 em 66.4 s.
- 2026-12-04 00:03 · `R2` · R2 sabotage: sem-itens-fora-da-fila → positive vermelho com rc 1 em 66.2 s.
- 2026-12-04 00:03 · `R2` · Em `c6bd2bd7`, o diff preservado passou em lifecycle e full com as três linhas do Check. O controle aos 550 s expirou com rc 124 em the worker answers from artifacts. Com 650 s, suite-650.log registrou suite green. O pré-voo Codex e os gates da retomada são medições independentes no checkout limpo.
- 2026-12-04 01:29 · REVIEW r2 · R3 registra o achado 1 sobre escopo da parada e R4 registra o achado 2 sobre saída concorrente do dono. Quatro Checks concluídos e suíte verdes em b460eda6.
- 2026-12-04 02:26 · `R3` · R3 sabotage: removida a exigência de escopo → `lifecycle` vermelho na recusa do runner, rc 1 em 2,7 s.
- 2026-12-04 02:26 · `R3` · R3 sabotage: removida a marca no registro → `lifecycle` vermelho na consulta positiva da campanha, rc 1 em 1,2 s.
- 2026-12-04 02:26 · `R3` · R3 sabotage: runner marcado como campanha → `lifecycle` vermelho na recusa do runner, rc 1 em 2,7 s.
- 2026-12-04 02:26 · `R3` · R3 sabotage: marca textual aceita como verdadeira → `lifecycle` vermelho na recusa do registro adulterado, rc 1 em 4,9 s.
- 2026-12-04 02:26 · `R3` · R3 sabotage: escopo inválido no pedido positivo de parada → `lifecycle` vermelho no rc da parada.
- 2026-12-04 02:26 · `R3` · R3 sabotage: retirada a asserção do rc positivo → `lifecycle` verde com a implementação íntegra. A sabotagem do pedido positivo mede essa asserção e a entrega de `TERM` é verificada à parte.
- 2026-12-04 02:26 · `R3` · R3 sabotage: reposto o envio direto de `TERM` na fixture → `lifecycle` verde. O sinal adicional ao mesmo processo não tem efeito distinto garantido e o pedido público continuou presente.
- 2026-12-04 02:26 · `R3` · R3 sabotage: diretório da campanha passado à consulta do runner → `lifecycle` vermelho na testemunha de posse.
- 2026-12-04 02:26 · `R3` · R3 sabotage: consulta de campanha usada como testemunha do runner → `lifecycle` vermelho na testemunha de posse.
- 2026-12-04 02:26 · `R3` · R3 sabotage: retirada a asserção do prefixo da posse comum → `lifecycle` verde. A retomada mede o mesmo prefixo pelo `sdd status --no-gates`.
- 2026-12-04 02:26 · `R3` · R3 sabotage: retirada a asserção da missão da posse comum → `lifecycle` verde. A retomada mede a missão pelo `sdd status --no-gates`.
- 2026-12-04 02:26 · `R3` · R3 sabotage: consulta de runner usada no pedido de campanha → `lifecycle` vermelho na saída da consulta.
- 2026-12-04 02:26 · `R3` · R3 sabotage: pedido de parada direcionado a estado inexistente → `lifecycle` vermelho no diagnóstico da recusa.
- 2026-12-04 02:26 · `R3` · R3 sabotage: comparada a saída de runner no lugar da consulta de campanha → `lifecycle` vermelho na comparação.
- 2026-12-04 02:26 · `R3` · R3 sabotage: rc de sucesso aceito como valor esperado na recusa → `lifecycle` vermelho na comparação.
- 2026-12-04 02:26 · `R3` · R3 sabotage: removido o detalhe da asserção → `lifecycle` verde. O detalhe só aparece em falha e a condição da asserção continua medida.
- 2026-12-04 02:26 · `R3` · R3 sabotage: retirada a observação imediata do processo vivo → `lifecycle` verde. A barreira e a saída rc 0 do runner ainda medem sua continuidade.
- 2026-12-04 02:26 · `R3` · R3 sabotage: alterada a linha de sucesso → Check de R3 vermelho com `lifecycle` em rc 0.
- 2026-12-04 02:26 · `R3` · R3 sabotage: retirada a variante de registro adulterado → `lifecycle` verde com a implementação íntegra. A sabotagem que aceita a marca textual mede a variante.
- 2026-12-04 02:26 · `R3` · O diff preservado em `d5bfeea4` passou no Check e em `tests/run-all.sh` → `suite green` em 21 etapas, rc 0. A base `8b2307cf` passou na suíte. Antes da correção, `lifecycle` publicou o runner comum e aceitou `stop` sobre ele, rc 1 no teste. Controle das sabotagens verde em 6,8 s com grupos isolados, teto de 45 s e 512 MiB de espaço virtual por processo. A documentação cobre a exigência de escopo e a próxima inicialização para registros antigos. Evidências em `/tmp/sdd-r3.VwnaRE`.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:147` (`fd = os.pidfd_open(value['owner']['pid'])`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:148` (`fd = os.pidfd_open(value['owner']['pid'])`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:149` (`try:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:150` (`if campaign_owner(metadata(meta_path), root, lock) == value:`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:151` (`signal.pidfd_send_signal(fd, signal.SIGTERM)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:152` (`return 0`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:153` (`finally:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:154` (`os.close(fd)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:155` (`except ProcessLookupError:`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `bin/sdd-coordination.py:156` (`pass`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:149` (`if campaign_owner(metadata(meta_path), root, lock) == value:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:150` (`signal.pidfd_send_signal(fd, signal.SIGTERM)`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:151` (`return 0`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:152` (`finally:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha reposta em `bin/sdd-coordination.py:153` (`os.close(fd)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:56` (`def stop_probe(args):`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:57` (`operation, outcome, helper, campaign, scope = args`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:58` (`runpy.run_path(helper)["subreaper"]()`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:59` (`detached = call(sys.executable, "-I", helper, "detach", campaign, scope, "campaign",`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:60` (`sys.executable, Path(__file__).resolve(), "fixture-runner")`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:61` (`pid = int(re.search(r"\bsupervisor=(\d+)", detached.stdout).group(1))`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:62` (`scope = Path(scope)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:63` (`reaped = False`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:65` (`def finish_owner():`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:66` (`nonlocal reaped`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:67` (`if not reaped:`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:68` (`(scope / "runner-release").touch()`) → teto de 45 s.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:69` (`wait_for(lambda: os.waitpid(pid, os.WNOHANG)[0], "campaign owner to be reaped")`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:70` (`reaped = True`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:72` (`module = os if operation == "pidfd_open" else signal`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:73` (`syscall = getattr(module, operation)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:75` (`def request(*args):`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:76` (`if outcome == "denied":`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:77` (`raise PermissionError(errno.EPERM, "fixture pidfd denied")`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:78` (`finish_owner()`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:79` (`syscall(*args)`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:80` (`raise AssertionError(f"{operation} accepted the exited owner")`) → `lifecycle` verde. A linha só denuncia uma syscall que aceitou o dono já recolhido e o caso saudável recebe ESRCH do kernel. Omitir a syscall fez essa asserção falhar.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:82` (`stop_args = [helper, "stop", campaign, str(scope), "campaign"]`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:83` (`try:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:84` (`wait_for((scope / "runner-ready").exists, "campaign ready for stop")`) → `lifecycle` verde. O recibo de detach já prova a posse. A espera mantém a fixture no ponto de liberação e o controle de remoção da liberação atingiu o teto.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:85` (`with patch.object(module, operation, request), patch.object(sys, "argv", stop_args):`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:86` (`runpy.run_path(helper, run_name="__main__")`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:87` (`finally:`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:88` (`finish_owner()`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:470` (`helper = ROOT / "bin/sdd-coordination.py"`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:471` (`refusals = {}`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:472` (`for operation in ("pidfd_open", "pidfd_send_signal"):`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:473` (`for outcome in ("denied", "exit"):`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:474` (`attempt = box / f"{operation}-{outcome}"`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:475` (`attempt.mkdir()`) → `lifecycle` verde. Detach também cria o diretório de coordenação. A preparação explícita do diretório de teste carece de efeito comportamental próprio.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:476` (`result = call(sys.executable, "-I", "-B", Path(__file__).resolve(), "fixture-stop",`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:477` (`operation, outcome, helper, campaign, attempt, check=False,`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:478` (`env=dict(env, HEADLESS_FIXTURE=str(attempt)))`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:479` (`assert result.returncode == 1, (operation, outcome, result)`) → `lifecycle` verde. O código saudável devolve rc 1. O mutante que devolve rc 0 com a mesma mensagem prova essa asserção.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:480` (`if outcome == "denied":`) → `lifecycle` verde. A variante salta as asserções de permissão com o código saudável. Os mutantes que capturam EPERM ou alteram o diagnóstico provam o ramo intacto.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:481` (`assert result.stderr.startswith("CHECKOUT-UNAVAILABLE:"), result`) → `lifecycle` verde. O prefixo correto ainda sai com o código saudável. O mutante que preserva o motivo e retira CHECKOUT-UNAVAILABLE prova essa asserção.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:482` (`assert "fixture pidfd denied" in result.stderr, result`) → `lifecycle` verde. O motivo correto ainda sai com o código saudável. O mutante que conserva CHECKOUT-UNAVAILABLE e apaga o motivo prova essa asserção.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:483` (`else:`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:484` (`refusals[operation] = result.stderr.strip()`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:485` (`refusal = "headless stop refused — no verified campaign owner"`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:486` (`assert refusals == dict.fromkeys(("pidfd_open", "pidfd_send_signal"), refusal), refusals`) → `lifecycle` verde. A comparação só acusa diagnósticos incorretos. O vermelho inicial e os mutantes sem tratamento em cada syscall provam essa comparação.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:487` (`print("  ok    campaign stop handles owner exit before pidfd open and before signal")`) → Check de R4 vermelho com `lifecycle` em rc 0.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:1340` (`elif mode == "fixture-stop":`) → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: linha degradada em `tests/check-worker-headless.py:1341` (`stop_probe(arguments)`) → `lifecycle` vermelho por sintaxe Python.
- 2026-12-04 03:16 · `R4` · R4 sabotage: captura de qualquer OSError no tratamento de saída → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: tratamento de saída com diagnóstico correto e rc 0 → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: diagnóstico de permissão sem o prefixo CHECKOUT-UNAVAILABLE → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: diagnóstico de permissão sem o erro original → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: ESRCH deixa de receber tratamento apenas no envio de sinal → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · R4 sabotage: ESRCH deixa de receber tratamento apenas na abertura do pidfd → `lifecycle` vermelho.
- 2026-12-04 03:16 · `R4` · A base `851453ff` passou na suíte. Antes da correção, `lifecycle` retornou rc 1 após reproduzir `CHECKOUT-UNAVAILABLE` com ESRCH nas duas chamadas. O diff preservado em `a40f1444` passou no Check de R4 e em `tests/run-all.sh` com `suite green` em 21 etapas, rc 0. O controle das sabotagens ficou verde em 7,71 s sob sessão isolada, teto de 45 s e 512 MiB de espaço virtual por processo. Evidências em `/tmp/sdd-r4.jMjwM6`.
- 2026-12-04 04:10 · `R5` · A r3 reproduziu a perda do supervisor nas duas chamadas de pidfd com a sessão ainda dona do lock. O primeiro stop recusou com diagnóstico de ausência, e o segundo entregou TERM à sessão verificada. Evidência em `/tmp/sdd-review-r3.xio8e3/stop-handover.log`.
