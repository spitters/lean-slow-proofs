import Mathlib.Tactic.Ring
import Mathlib.Util.CountHeartbeats

/-! Slow form: both proofs stop with "maximum recursion depth has been reached". A recursive
definition evaluated at a literal argument. -/

/-- Two per step. -/
def f : Nat → Nat
  | 0 => 0
  | n + 1 => f n + 2

#count_heartbeats in
example : f 200 = 400 := by simp only [f]

#count_heartbeats in
example : f 200 = 400 := by decide
