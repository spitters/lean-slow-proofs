# lean-slow-proofs

A skill for coding agents and a guide for people on slow Lean 4 proofs: a diagnosis order, and repairs
for proofs that evaluate terms they could reason about symbolically. Each repair comes with a pair of
files, the slow form and the repaired form, and the heartbeat counts measured on both.

[SKILL.md](SKILL.md) is the entry point; the repairs are in [recipes/](recipes) and the reproductions
in [examples/](examples). The examples other than `examples/native-decide` import Mathlib only and run
with `lake env lean <file>` in any project that depends on Mathlib.

An agent that reads skills from a directory installs it by copying this repository into that
directory.
