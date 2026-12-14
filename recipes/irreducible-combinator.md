# An iteration combinator evaluated by a failing unification

**Symptom.** An `exact`, an `apply` or a type ascription near an application of an iteration
combinator (`loop n f x`, a `foldRange`, `Nat.iterate` over a large body) takes long before it
fails, or stops with "maximum recursion depth has been reached". The time grows with the iteration
count.

**Cause.** When two applications of the combinator differ in an argument, unification does not stop at
the mismatch: it unfolds both sides and evaluates them, and fails only when the values differ. A
successful proof can contain such failures, for example in `first | exact h | ...`, in instance search
or in a tactic that tries several lemmas.

**Repair.** `attribute [irreducible] loop` after the definition. The failing check then fails at once.
Generated code (an extracted program, a translation of loops into a combinator) contains many call sites
of such a combinator. Before the change, search for proofs that rely on the
combinator reducing; `attribute [local irreducible] loop` limits the change to a section or file.

**Reproduction.** [`examples/irreducible-combinator`](../examples/irreducible-combinator): a failing
`exact h` with `h : P (loop n body 1)` against the goal `P (loop n body 2)`, inside
`fail_if_success`.

| Iterations `n` | 200 | 400 | 3,000 |
|---|---|---|---|
| Reducible (`Slow.lean`), heartbeats | 921 | 1,820 | error: maximum recursion depth |
| Irreducible (`Fast.lean`), heartbeats | 23 | 22 | 22 |

The recursion-depth error at 3,000 iterations is not caught by `fail_if_success`: it aborts the proof.
