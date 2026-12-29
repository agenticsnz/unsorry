import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12b_2002_p6 (a b : ℝ) (h₀ : a ≠ 0 ∧ b ≠ 0)
  (h₁ : ∀ x, x ^ 2 + a * x + b = (x - a) * (x - b)) : a = 1 ∧ b = -2 := by
  have ha : a = 1 := by
    apply mul_right_cancel₀ h₀.2
    linarith only [h₁ 0]
  subst a
  exact ⟨rfl, by linarith only [h₁ 1]⟩
