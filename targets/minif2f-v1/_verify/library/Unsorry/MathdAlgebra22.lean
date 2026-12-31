import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_22 : Real.logb (5 ^ 2) (5 ^ 4) = 2 := by
  rw [Real.logb, Real.log_pow, Real.log_pow]
  have h : Real.log 5 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  push_cast
  field_simp
  ring
