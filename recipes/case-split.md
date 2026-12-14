# A case split followed by a search tactic

**Symptom.** `interval_cases n <;> nlinarith` (or `<;> simp_all`, `<;> omega`, `rcases ... <;>`)
is slow, and the cost grows with the number of cases.

**Cause.** The search tactic runs once per case, and `nlinarith` searches products of all hypothesis
pairs in each run, so the cost is the case count times a search that grows with the hypotheses.

**Repair.** Look for a bound that makes the split unnecessary, and run the search once. When the split
is needed, close each case by computation (`norm_num` with the value substituted) or give
`nlinarith`/`linarith` the product term it needs, and count heartbeats before and after.

**Reproduction.** [`examples/case-split`](../examples/case-split): from `n < 16`, `0 ≤ x` and
`x ^ 2 = n`, prove `x < 4`.

| Proof | Heartbeats |
|---|---|
| `interval_cases n <;> push_cast at h <;> nlinarith [...]` (`Slow.lean`) | 12,583 |
| `have : x ^ 2 < 16`, then one `nlinarith` (`Fast.lean`) | 992 |
