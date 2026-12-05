import Mathlib

theorem amc12_2000_p11 (a b : ℝ) (h₀ : a ≠ 0 ∧ b ≠ 0) (h₁ : a * b = a - b) :
    a / b + b / a - a * b = 2 := by
  have hs := congrArg (fun t : ℝ => t ^ 2) h₁
  field_simp [h₀.1, h₀.2]
  linear_combination -hs
