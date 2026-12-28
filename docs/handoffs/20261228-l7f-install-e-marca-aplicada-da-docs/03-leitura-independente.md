# Leitura independente

plan_sha256: f5b647cafa0556cc78c3ead1486aee79c8197e0423998c8e2f48c1c844f7efb7
approved_fixes: 
verdict: APTO

**Ponto de partida de I1**  
Em `tests/check-preflight.sh`, reutilizar `node_target` (linha 2893) e as fixtures de `RXF`. Criar a asserção agrupada `install uses declared Node gates and seeds preflight reads` e confirmar o vermelho comportamental antes de alterar `bin/sdd`.

**Mudança**  
- Ajustar `node_test_cmd` em `bin/sdd:7390` para gerar `TEST_CMD` somente com scripts declarados, respeitando o gerenciador detectado. Sem scripts utilizáveis ou manifesto confiável, gravar `TODO` e avisar.
- Ajustar `cmd_install` em `bin/sdd:7700`, reutilizando `phase_skills_check` em `bin/sdd:7283`, para preencher `READ_EXTRA` somente com entradas válidas, necessárias e únicas das fases habilitadas. Preservar configurações existentes byte a byte.

**Check de I1**, conforme `checkpoint.md`

```bash
o=$(bash tests/check-preflight.sh 2>&1); r=$?; n=$(grep -c '^  ok    install uses declared Node gates and seeds preflight reads$' <<< "$o"); echo "$r $n"
```

**Saída esperada**

```text
0 1
```

O primeiro valor comprova o sucesso da suíte de preflight. O segundo comprova exatamente uma aprovação da asserção agrupada.

Os três artefatos fornecem todas as informações solicitadas para iniciar e verificar I1.
