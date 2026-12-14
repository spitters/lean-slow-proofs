# Unverified recipes

These repairs are reported for large developments. Small examples on Lean v4.36.0 did not reproduce the
symptom, so their figures are not given here. Each is a hypothesis to measure on the case at hand.

- **A large literal modulus.** A file over `ZMod p` with `p` a several-hundred-bit literal is reported
  to exhaust memory while elaborating statements, repaired by `attribute [local irreducible] p` or
  `irreducible_def p`. Tried: `ring`, `norm_num`, `rfl` and `decide` on `ZMod p` with a 381-bit
  literal; each took under 200 heartbeats.
- **An irreducible evaluator under `simp`.** Symbolic execution of a long instruction list with
  `@[simp]` stepping lemmas is reported to slow down when `simp` reduces the evaluator, repaired by
  `attribute [local irreducible]` on the evaluator. Tried: a register machine with 16 and 32
  instructions; the heartbeat counts were the same with and without the attribute.
- **`simp` and `match` discriminants.** `simp only [f, h]` on `f n`, where `f` matches on a
  recursive call, is reported to evaluate the whole function before using `h`. Tried: a recursive
  function whose match discriminant is the recursive call; `simp` used `h` first.
- **`omega` on carry chains.** A linear system of carry equations with `2^64` literals is reported not
  to terminate. Not tried here.
- **Stack size.** A compiled executable that overflows its stack is reported to be repaired by
  `ulimit -s`. Not reproduced: `examples/native-decide/Deep.lean` (`lake build deep`), non-tail recursion
  on aarch64 Linux, passed at depth 3·10⁷ and overflowed at 6·10⁷ with every `ulimit -s` setting (8 MB,
  64 MB, unlimited), at about 1 GB of memory. Its stack was not bounded by `ulimit -s`, so the test did not
  exercise the limit.
- **`LEAN_NUM_THREADS`.** A lower thread count is reported to reduce the memory of a build. Not measured:
  one file with eight independent slow theorems gave the same time and peak memory with 1, 4 and 16
  threads, which does not show that the setting took effect.
