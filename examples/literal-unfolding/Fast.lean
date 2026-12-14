import Mathlib.Tactic.Ring
import Mathlib.Util.CountHeartbeats

/-! Repaired form. A recursive
definition evaluated at a literal argument. -/

/-- Two per step. -/
def f : Nat → Nat
  | 0 => 0
  | n + 1 => f n + 2

/-- The closed form, proved once by induction over a generic argument. -/
theorem f_eq (n : Nat) : f n = 2 * n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [f, ih]; ring

#count_heartbeats in
example : f 200 = 400 := by simp only [f_eq]

#count_heartbeats in
example : f 100000 = 200000 := by simp only [f_eq]
