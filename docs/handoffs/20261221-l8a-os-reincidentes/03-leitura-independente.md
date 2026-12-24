# Leitura independente

plan_sha256: a69f5fb36720585fa579a9d12501dae0973f7067037825bb7beaa95cea107745
verdict: APTO

**Onde começar.** Na raiz do kit, adapte a fixture de `review-base` em `tests/check-gates.sh`. Crie as rodadas commitadas r2 e r10 em `kit [a]` e uma rodada com SHA distinto no diretório vizinho `kit a`. Invoque o `bin/sdd review-base` real e exija que a decisão use o `reviewed_head` da r10 de `kit [a]`. Demonstre a falha antes de corrigir o leitor.

**Mudança.** Em `latest_matching`, ancorada em `bin/sdd:1201`, trate o diretório como caminho literal e aplique o padrão apenas ao nome do arquivo. Confira os chamadores e preserve `sort -V`, os padrões com colchetes no nome, a exclusão do handoff refutado e o retorno vazio quando não houver candidato.

**Check de I1**, conforme `checkpoint.md`:

```bash
o=$(bash tests/check-gates.sh) && grep -Fxc '  ok    latest round uses the literal checkout directory' <<< "$o"
```

**Saída esperada após a correção:** `1`. A suíte deve terminar com sucesso e emitir a linha exata uma única vez.
