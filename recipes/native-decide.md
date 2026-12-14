# Evaluation by native_decide, #guard and #eval

**Symptom.** A module whose checks evaluate code (`native_decide`, `#guard`, `#eval`) builds
slowly. The profiler reports the time under `interpretation`.

**Cause.** Elaboration evaluates code with the interpreter, both for definitions in the same module
and for definitions imported from a library that is not precompiled. Code from a library built with
`precompileModules := true` runs as native code, loaded from the library's shared object.

**Repair.** Move the evaluated definitions into a library with `precompileModules := true` in the
lakefile, and import it. A definition in the checking module itself stays interpreted. A check that
nothing refers to can be `#guard e == v` instead of `theorem : e = v := by native_decide`; it costs
the same and adds no theorem and no axiom. A `native_decide` theorem depends on an auxiliary axiom
(in v4.36.0 named `<theorem>._native.native_decide.ax_…`, shown by `#print axioms`). A check of a
whole pipeline belongs in an executable or a test harness, not in the build of a library.

**Reproduction.** [`examples/native-decide`](../examples/native-decide), a project without
dependencies. `bash run.sh A` builds it with an ordinary library `Heavy`, `bash run.sh B` with
`precompileModules := true` for `Heavy`. Each check evaluates a loop of 2·10⁷ steps over `UInt64`.

| Module (wall time, two runs each) | Plain library | Precompiled library |
|---|---|---|
| `native_decide` on an imported definition | 6.74 s, 6.75 s | 0.32 s, 0.34 s |
| `native_decide` on a definition in the module | 6.84 s, 6.75 s | 6.75 s, 6.75 s |
| `#guard` on an imported definition | 6.74 s, 6.74 s | 0.23 s, 0.24 s |

The profiler run on the first module (plain library) reports `interpretation 6.5s` of 6.94 s wall.
`Axioms.lean` prints the axioms of a `native_decide` theorem.
