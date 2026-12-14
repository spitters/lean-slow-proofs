/-- Non-tail recursion: one stack frame per step. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

def main (args : List String) : IO Unit := do
  let n := (args.head? >>= String.toNat?).getD 10000000
  IO.println (sumTo n)
