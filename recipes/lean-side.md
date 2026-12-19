# Repairs that belong to Lean

The recipes in this repository repair slow proofs in the proof or the definition. Some of the symptoms
come from the behaviour of the elaborator, the kernel or the compiler, and a change there would remove
them for every user. The table classifies the symptoms by where a repair could live. It is a hypothesis
list: none of its entries has been checked against the Lean issue tracker or measured as a change.

| Symptom | Component | A change that would remove it |
|---|---|---|
| `simp only [f, h]` on `f n` evaluates `f` before it uses `h` (reported, see [unverified](unverified.md)) | `simp` | Congruence on a matcher that tries the given rewrite before it normalises the discriminant |
| Interpreted evaluation of imported code by `native_decide`, `#eval`, `#guard` ([recipe](native-decide.md)) | compiler, Lake | Loading the native code of imported libraries by default, as `precompileModules := true` does |
| A stack overflow that appears only with `--no-cache` | kernel | Expression equality that does not recurse on the native stack |
| A large literal modulus exhausts memory (reported, see [unverified](unverified.md)) | type checker, Mathlib | Unfolding heuristics that do not reduce a large literal; a seal repairs it in the file |
| An iteration combinator evaluated by a failing unification ([recipe](irreducible-combinator.md)) | type checker, code generators | Unfolding heuristics in failing unifications; a generator of Lean code can emit `@[irreducible]` on its combinators |
| A case split followed by a search tactic ([recipe](case-split.md)) | proof | None: the search runs once per case |
| A definition that uses its argument twice ([recipe](duplicated-argument.md)) | definition | None in Lean; sharing by `let` in the definition, or a one-step lemma |
| `omega` on carry chains (reported, see [unverified](unverified.md)) | decision procedure | None: the linear system is too large for `omega`; `bv_decide` or a check outside Lean |
