# Leitura independente

plan_sha256: 265945aa0dd833e321f52bd26093ed53de767fe1aa1824664163476e879747e0
approved_fixes: 
verdict: APTO

**Início de I1**

Na raiz `/home/joruge/repos/sdd_agents-l7e`, começar pelo TDD em `tests/check-worker.sh:3410`, na `thread_fixture` e nos auxiliares `serve`, `ready_is`, `finding_worker`, `record_finding` e `land`. Ajustar o dublê de `gh` e demonstrar o vermelho antes da correção.

**Mudança**

Em `bin/sdd-worker`, partir de `gh_review_threads:1796` e `review_findings_ready:1968` para obter a autoria do PR e `resolvedBy`, exigindo resolução pelo próprio autor ou resposta verificável dele após o comentário inicial. Sem essa prova, `pr-ready` deve retornar rc 1 com `not-ready threads:` e `thread_A`.

Ajustar `review_thread_stage`, `review_resolve_thread` e `cmd_review_findings` para permitir uma única resposta autorizada ao bot já encerrado, sem reabertura, nova resolução ou duplicação. Preservar as provas anteriores e atualizar o procedimento e a documentação correspondentes.

**Check de I1 — `checkpoint.md`**

```bash
o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    resolved threads require PR author evidence$' <<< "$o"); echo "$r $n"
```

**Saída esperada**

```text
0 1
```

O sensor deve terminar com rc 0 e produzir exatamente uma ocorrência da asserção agrupada.

Os três artefatos fornecem todos os elementos solicitados. Revisão documental independente, sem execução de testes ou edição de arquivos.
