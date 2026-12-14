import Mathlib.Tactic.Ring
import Mathlib.Util.CountHeartbeats

/-! Slow form. A definition whose body uses its argument twice. Unfolding it `k` times and simplifying both
copies produces a term with `2^k` leaves, although the value is linear in `k`. -/

/-- One phase: the new entry depends on the whole list, and the list is kept. -/
def step (V : List Nat) : List Nat := V.sum :: V

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (V))))))).sum = 64 * V.sum := by
  simp only [step, List.sum_cons]; ring

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (step (step (V))))))))).sum = 256 * V.sum := by
  simp only [step, List.sum_cons]; ring

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (step (step (step (step (V))))))))))).sum = 1024 * V.sum := by
  simp only [step, List.sum_cons]; ring

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (step (step (step (step (step (step (V))))))))))))).sum = 4096 * V.sum := by
  simp only [step, List.sum_cons]; ring

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (step (step (step (step (step (step (step (step (V))))))))))))))).sum = 16384 * V.sum := by
  simp only [step, List.sum_cons]; ring

#count_heartbeats in
example (V : List Nat) : (step (step (step (step (step (step (step (step (step (step (step (step (step (step (step (step (V))))))))))))))))).sum = 65536 * V.sum := by
  simp only [step, List.sum_cons]; ring

