import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_140 (a b c : ℝ) (h₀ : 0 < a ∧ 0 < b ∧ 0 < c)
  (h₁ : ∀ x, 24 * x ^ 2 - 19 * x - 35 = (a * x - 5) * (2 * (b * x) + c)) : a * b - 3 * c = -9 := by
  have hc : c = 7 := by linarith only [h₁ 0]
  subst c
  apply mul_right_cancel₀ (pow_ne_zero 2 h₀.1.ne')
  linarith only [h₁ a, h₁ (-a)]
