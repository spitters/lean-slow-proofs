import Heavy.Core

/-- Evaluates a function defined in the imported library `Heavy`. -/
theorem t_imported : run 20000000 1 = 7273938933102721452 := by native_decide
