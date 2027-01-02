import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_77 (a b : ℝ) (f : ℝ → ℝ) (h₀ : a ≠ 0 ∧ b ≠ 0) (h₁ : a ≠ b)
  (h₂ : ∀ x, f x = x ^ 2 + a * x + b) (h₃ : f a = 0) (h₄ : f b = 0) : a = 1 ∧ b = -2 := by
  rw [h₂] at h₃ h₄
  have hdiff : (a - b) * (2 * a + b) = 0 := by
    linear_combination h₃ - h₄
  have hprod : b * (b + a + 1) = 0 := by
    linear_combination h₄
  have hs := (mul_eq_zero.mp hdiff).resolve_left (sub_ne_zero.mpr h₁)
  have ht := (mul_eq_zero.mp hprod).resolve_left h₀.2
  constructor <;> linarith only [hs, ht]
