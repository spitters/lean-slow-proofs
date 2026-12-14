import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
import Mathlib.Util.CountHeartbeats

/-! Repaired form: one bound replaces the case split, and the search tactic runs once. -/

#count_heartbeats in
example (n : ℕ) (x : ℝ) (hn : n < 16) (hx : 0 ≤ x) (h : x ^ 2 = n) : x < 4 := by
  have h16 : x ^ 2 < 16 := by rw [h]; exact_mod_cast hn
  nlinarith
