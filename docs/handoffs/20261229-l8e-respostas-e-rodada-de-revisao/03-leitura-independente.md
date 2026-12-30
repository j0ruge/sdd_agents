# Leitura independente

plan_sha256: 4c58cb2d51c8477cd32b91be4e70362d411dd9f79014cde955e9aaff72a3fbe7
approved_fixes: 
verdict: APTO

**Início de I1** — Na raiz da branch `feat/20261229-l8e-respostas-e-rodada-de-revisao`, após o baseline previsto pelo executor, começar pelas fixtures de `review-findings` em `tests/check-worker.sh`, especialmente linhas 3552–3599 e 3693–3719.

**Mudança** — Reproduzir em TDD a resposta incorreta para `deferred`, o diagnóstico equivocado de resposta divergente e o caso #674. Ajustar `bin/sdd-worker` para derivar a resposta da disposição verificada (`fixed`, `deferred`, `rejected`), preservar a compatibilidade antiga, distinguir as provas inválidas e recuperar o fingerprint original da confirmação terminal sem duplicar escritas.

**Check I1** — Conforme `checkpoint.md`.

```bash
o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    review replies match the verified disposition$' <<< "$o"); echo "$r $n"
```

**Saída esperada**

```text
0 1
```

Sensor com rc 0 e exatamente uma aprovação do grupo.

**Preparação** — Confirmei a branch declarada e o HEAD informado. A missão prevê aprovação regular, com `aprovacao:` vazio. Na modalidade automática, o kit exige registrar as âncoras com `sdd plan-anchors <mission>` e commitar os artefatos antes da execução. O escopo de escrita e as notas append-only estão cobertos pelo contrato fornecido.

O parecer APTO refere-se à autocontenção. A comprovação do vermelho e dos vínculos de risco permanece pendente no critério d. Nenhum arquivo foi alterado.
