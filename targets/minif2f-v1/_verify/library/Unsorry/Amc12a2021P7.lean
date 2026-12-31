import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2021_p7 (x y : ℝ) : 1 ≤ (x * y - 1) ^ 2 + (x + y) ^ 2 := by
  linarith only [sq_nonneg x, sq_nonneg y, sq_nonneg (x * y)]
