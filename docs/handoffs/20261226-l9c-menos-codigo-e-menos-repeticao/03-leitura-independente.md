# Leitura independente

plan_sha256: 3cddc1ae6f113f15a412fbbc5facc4a892f616b2eaf5ec791da733c7a238fdfc
approved_fixes: 
verdict: APTO

**Starting point:** `tests/check-health.sh:2015`, in the `POOL` fixture near `pool_run` at line 2053. Add the behavioral test first and confirm it fails because the eligible sensor runs again.

**Change:** Apply the verified prototype to `tests/pool.sh`, `tests/run-all.sh` and `tests/check-checkpoint.sh`. Reuse individual sensor output from the last green suite on the same clean checkout and HEAD. Preserve Check evaluation and rerun the sensor whenever eligibility cannot be established.

**Check** from `checkpoint.md`, I1:

```bash
o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: green suite reuse passes one hit and four fallbacks$' <<< "$o"); echo "$r $n"
```

**Expected output:** `0 1`

The five controls must produce additional invocation counts of `0 1 1 1 1` for eligible reuse, changed commit, dirty tree, failed suite and missing output, respectively.

All required facts are present in the supplied artifacts.
