# Leitura independente

plan_sha256: f3c71b330dd7c84d128b1f4269f559d58184999540c457fc0fc4ab25c3051804
approved_fixes: 
verdict: APTO

**Starting point:** `tests/check-todo.sh`, beginning with the self-test for `anchor_scan` (line 3167). Review the existing Git object reader (3264), `baseline_file` (3414) and `ANCHOR_BASE_OVERRIDE` (3437).

**Change:** First reproduce the defect in a temporary repository by moving a valid symbol more than ten lines without changing the TODO. Correct `--baseline` to read historical targets from the same Git commit as the historical TODO, while preserving working-tree reads for current validation. A newly displaced anchor must be classified as a new violation. Resolved items must retain valid anchors pointing to replacement symbols.

**Check** from I1 in `checkpoint.md`

```bash
o=$(bash tests/check-todo.sh 2>&1); r0=$?; n0=$(grep -c '^  ok    rule: anchors use the relevant tree (' <<< "$o"); echo "$r0 $n0"
```

**Expected output**

```text
0 1
```

This requires a successful sensor exit and exactly one passing result for the new test group.

All four required facts are present in the supplied artifacts. This is an independent document review. No files were edited or tests executed.
