import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_13 (a b : ℝ)
  (h₀ : ∀ x, x - 3 ≠ 0 ∧ x - 5 ≠ 0 → 4 * x / (x ^ 2 - 8 * x + 15) = a / (x - 3) + b / (x - 5)) :
  a = -6 ∧ b = 10 := by
  have hzero := h₀ 0 (by norm_num)
  have hfour := h₀ 4 (by norm_num)
  norm_num at hzero hfour
  constructor <;> linarith
