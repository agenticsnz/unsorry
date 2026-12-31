import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_410 (x y : ℝ) (h₀ : y = x ^ 2 - 6 * x + 13) : 4 ≤ y := by
  linarith only [h₀, sq_nonneg (x - 3)]
