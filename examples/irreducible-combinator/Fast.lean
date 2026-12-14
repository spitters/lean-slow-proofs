import Mathlib.Util.CountHeartbeats

/-! Repaired form: the iteration combinator is irreducible. A unification problem between two applications
of an iteration combinator that differ in one argument. When the combinator is reducible, the failing
check evaluates it before giving up. -/

/-- Apply `f` to `x` `n` times. -/
def loop (n : Nat) (f : Nat → Nat) (x : Nat) : Nat :=
  match n with
  | 0 => x
  | k + 1 => loop k f (f x)

/-- A loop body. -/
def body (x : Nat) : Nat := (x * 7 + 3) % 1000003

attribute [irreducible] loop

#count_heartbeats in
example (P : Nat → Prop) (h : P (loop 200 body 1)) (e : loop 200 body 2 = loop 200 body 1) :
    P (loop 200 body 2) := by
  fail_if_success exact h
  rw [e]; exact h

#count_heartbeats in
example (P : Nat → Prop) (h : P (loop 400 body 1)) (e : loop 400 body 2 = loop 400 body 1) :
    P (loop 400 body 2) := by
  fail_if_success exact h
  rw [e]; exact h

#count_heartbeats in
example (P : Nat → Prop) (h : P (loop 3000 body 1)) (e : loop 3000 body 2 = loop 3000 body 1) :
    P (loop 3000 body 2) := by
  fail_if_success exact h
  rw [e]; exact h

