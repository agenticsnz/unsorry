import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_206 (a b : ℝ) (f : ℝ → ℝ) (h₀ : ∀ x, f x = x ^ 2 + a * x + b) (h₁ : 2 * a ≠ b)
  (h₂ : f (2 * a) = 0) (h₃ : f b = 0) : a + b = -1 := by
  rw [h₀] at h₂ h₃
  have hb : b ≠ 0 := by
    intro hz
    rw [hz] at h₂
    apply h₁
    rw [hz]
    nlinarith only [h₂]
  have he : b * (a + b + 1) = 0 := by linarith only [h₃]
  linarith only [(mul_eq_zero.mp he).resolve_left hb]
