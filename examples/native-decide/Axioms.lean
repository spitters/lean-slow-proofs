import Heavy.Core

theorem t_check : run 1000 1 = run 1000 1 := by native_decide

#print axioms t_check
