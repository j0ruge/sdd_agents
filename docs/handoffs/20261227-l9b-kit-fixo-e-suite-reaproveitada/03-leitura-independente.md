# Leitura independente

plan_sha256: dfbb7b82e241de98b88abb399a2fa0af02ed4d8173e87df764b3e8246487650a
approved_fixes: 
verdict: APTO

**Where to start I1**

In `tests/check-autonomy.sh`, near `green_note` and `nowork_world` (line 7838). Begin with a failing functional test covering EXEC, QA and REVIEW, using an external execution counter and real mission-only commits.

**Change to make**

Modify `run_check_cmd` in `bin/sdd:1022` to reuse the last successful suite within the same kit run when the working tree is clean and the descendant commit differs exclusively within the current mission directory. Preserve the original SHA and log. Run the suite normally whenever eligibility is uncertain. Keep E2E, publisher and `review-ci` independent.

**Check**

```bash
o=$(bash tests/check-autonomy.sh 2>&1); r=$?; n=$(grep -c '^  ok    kit gates reuse only a clean mission delta in one run$' <<< "$o"); echo "$r $n"
```

**Expected output**

```text
0 1
```

The functional acceptance target is three real suite executions reduced to one, with two reuse notifications identifying the original SHA. Every ineligible control must trigger a fresh execution.
