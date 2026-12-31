import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_59 (b : ℝ) (h₀ : (4 : ℝ) ^ b + 2 ^ 3 = 12) : b = 1 := by
  apply (Real.rpow_right_inj (by norm_num : (0 : ℝ) < 4) (by norm_num)).mp
  rw [Real.rpow_one]
  linarith
