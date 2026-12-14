# A definition that uses its argument twice

**Symptom.** A proof that unfolds a definition `k` times costs a constant factor more for each
unfolding, although the value it computes grows linearly in `k`.

**Cause.** The body of `step V := V.sum :: V` mentions `V` twice. After `k` unfoldings the term has
`2^k` occurrences of the starting value. `simp only [step, List.sum_cons]` builds it cheaply, because
the copies are shared in memory (138 heartbeats at `k = 14`, 129 at `k = 16`), but `ring` then
normalises a sum with `2^k` summands one by one; it carries the whole cost in the table below.

**Repair.** Prove what one step does to the quantity of interest, over a generic argument, and rewrite
with that lemma only:

```lean
theorem sum_step (V : List Nat) : (step V).sum = 2 * V.sum := by
  simp only [step, List.sum_cons]; ring
```

`simp only [sum_step]` then walks the nest once, from the inside, and never unfolds `step`.

**Reproduction.** [`examples/duplicated-argument`](../examples/duplicated-argument): the goal
`(step (step ... V)).sum = 2^k * V.sum` for `k` nested steps.

| Steps `k` | 6 | 8 | 10 | 12 | 14 | 16 | 18 | 24 |
|---|---|---|---|---|---|---|---|---|
| Unfolding (`Slow.lean`), heartbeats | 262 | 647 | 2,256 | 8,646 | 34,171 | 136,198 | 544,299 | |
| Step lemma (`Fast.lean`), heartbeats | 94 | 105 | 117 | 129 | 140 | 152 | | 200 |

At `k = 18` the slow form exceeds the default limit of 200,000 heartbeats; that one proof took 35 s and 5.3 GB.

The same structure arises in the semantics of a sequence of phases where each phase extends an
environment with a value computed from the environment (`env.extend (e.eval env)`): state the effect of
one phase on a generic environment and step through the sequence with that lemma.
