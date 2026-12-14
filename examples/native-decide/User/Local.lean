/-- A copy of `Heavy.Core`, defined in this module. -/
def mix' (x : UInt64) : UInt64 :=
  let y := x ^^^ (x >>> 13)
  let z := y * 0x9E3779B97F4A7C15
  z ^^^ (z >>> 29)

/-- Apply `mix'` `n` times. -/
def run' : Nat → UInt64 → UInt64
  | 0, acc => acc
  | n + 1, acc => run' n (mix' acc)

/-- Evaluates a function defined in this module. -/
theorem t_local : run' 20000000 1 = 7273938933102721452 := by native_decide
