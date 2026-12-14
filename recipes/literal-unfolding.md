# A recursive definition unfolded at a literal

**Symptom.** `simp only [f]` or `decide` on a goal about `f 200` stops with "maximum recursion
depth has been reached".
**Cause.** Each unfolding of `f (n + 1)` exposes `f n`; the literal is taken apart one unit at a
time and every step adds a level of recursion.

**Repair.** State the closed form over a generic argument and prove it by induction; rewrite with it.

```lean
theorem f_eq (n : Nat) : f n = 2 * n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [f, ih]; ring
```

When no closed form exists, a lemma for one step at a generic argument (`f (n + 1) = g (f n)`) together
with a lemma for a known prefix plays the same role.

**Reproduction.** [`examples/literal-unfolding`](../examples/literal-unfolding).

| Proof of `f 200 = 400` | Result |
|---|---|
| `simp only [f]` (`Slow.lean`) | error: maximum recursion depth |
| `decide` (`Slow.lean`) | error: maximum recursion depth |
| `simp only [f_eq]` (`Fast.lean`) | 17 heartbeats; also 17 for `f 100000` |
