---
name: lean-slow-proofs
description: >-
  Use when a Lean 4 proof, statement or module is slow, stops at a heartbeat or recursion limit, runs out of
  memory, or when evaluation by native_decide, #guard or #eval dominates a build. Gives the diagnosis order
  and repairs for evaluation hidden in unfolding: a definition that uses its argument twice, an iteration
  combinator evaluated by a failing unification, a recursive definition unfolded at a literal, a case split
  followed by a search tactic, and interpreted evaluation of imported code. Each repair has a reproduction
  measured with Lean v4.36.0 and Mathlib.
---

# Slow Lean proofs

A proof that needs a raised `maxHeartbeats` or `maxRecDepth` almost always evaluates a term that it
could reason about symbolically. The repair removes the evaluation; a raised limit only postpones it,
and it is kept, if at all, with a comment that names the term being evaluated. A cause is reported only
after it has been measured.

The figures below come from the reproductions in `examples/`, run with Lean v4.36.0 and Mathlib at
commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. Heartbeat counts (from Mathlib's `#count_heartbeats in`) do not depend on the
machine; wall times are from one Linux machine and serve as ratios.

## Diagnosis order

1. **Name the phase.** Elaboration of the statement, elaboration of the proof, the kernel check,
   evaluation (`native_decide`, `#eval`, `#guard`), compilation of definitions, or loading
   imports. A failure before the first tactic runs belongs to the statement.
2. **Count.** Put `#count_heartbeats in` before the declaration. The count is deterministic, so a
   repair is judged by it and not by wall time on a loaded machine. Vary one size parameter (the
   number of unfoldings, iterations or cases) and read the growth: linear, exponential, or a fixed cost.
3. **Profile.** `lean -Dprofiler=true -Dprofiler.threshold=100 File.lean` (or `set_option profiler
   true`) lists time by category: `simp`, `tactic execution`, `type checking`, `interpretation`
   and others. Evaluation by `native_decide`, `#eval` and `#guard` appears as `interpretation`
   (6.5 s of a 6.9 s run in `examples/native-decide`). Wall time that no category accounts for
   belongs to work outside the elaborator; `lean -c out.c File.lean` writes the module's generated C,
   whose size is the first measure of compilation cost.
4. **Remove the suspect and count again.** Comment out the checks, make the suspected definition
   irreducible, or replace the tactic, and compare. The name of a slow declaration does not identify
   the term it evaluates.
5. **Memory.** `lean -M <MB> File.lean` sets a memory limit for one elaboration, so a file that
   exhausts memory can be studied without taking the machine down.

## Repairs by symptom

| Symptom | Cause | Repair |
|---|---|---|
| Cost grows by a constant factor per unfolding of a definition (4 times per two unfoldings below) | The body uses its argument twice; unfolding `k` times and simplifying both copies makes `2^k` leaves | A one-step lemma over a generic argument, used by `simp only` ([recipe](recipes/duplicated-argument.md)) |
| A type mismatch or failing `exact` takes long, or stops at the recursion limit, near an iteration combinator | A failing unification evaluates the combinator before it gives up | `attribute [irreducible]` on the combinator ([recipe](recipes/irreducible-combinator.md)) |
| `simp only [f]` or `decide` on `f <literal>` stops at "maximum recursion depth has been reached" | The recursive definition is unfolded once per unit of the literal | A closed-form lemma proved by induction ([recipe](recipes/literal-unfolding.md)) |
| `interval_cases` or `rcases` followed by `nlinarith`, `simp_all` or `omega` | The search runs once per case | One bound that makes the split unnecessary, or a direct proof per case ([recipe](recipes/case-split.md)) |
| A module with `native_decide`, `#guard` or `#eval` builds slowly; the profiler shows `interpretation` | Code from the same module and from libraries without `precompileModules` is interpreted | Put the evaluated code in a library built with `precompileModules := true` ([recipe](recipes/native-decide.md)) |

## Further rules

- A file under construction is elaborated as a whole on every change. Enclose the unfinished tail in a
  comment (`/- ... -/`) and move the opening marker down one section at a time.
- `attribute [local irreducible] f` inside a `section` limits the change to that section; use it when
  later declarations need `f` to reduce.
- Before making a definition irreducible, search for proofs that use its reduction (`rfl`, `decide`,
  `simp [f]`, `unfold f`): they stop working.

## Unverified recipes

Some repairs reported for large developments did not reproduce in small examples on this toolchain;
[recipes/unverified.md](recipes/unverified.md) lists them with what was tried. Treat them as hypotheses
to measure.

## Repairs that belong to Lean

Some symptoms come from the elaborator, the kernel or the compiler, and a change there would remove them
for every user; [recipes/lean-side.md](recipes/lean-side.md) classifies the symptoms by where a repair
could live. The classification is unmeasured.
