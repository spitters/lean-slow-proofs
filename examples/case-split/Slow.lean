import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
import Mathlib.Util.CountHeartbeats

/-! Slow form: a case split followed by a search tactic in every case. -/

#count_heartbeats in
example (n : ℕ) (x : ℝ) (hn : n < 16) (_hx : 0 ≤ x) (h : x ^ 2 = n) : x < 4 := by
  interval_cases n <;> push_cast at h <;> nlinarith [sq_nonneg (x - 4), sq_nonneg (x + 4)]
