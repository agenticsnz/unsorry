import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_131 (a b : ℝ) (f : ℝ → ℝ) (h₀ : ∀ x, f x = 2 * x ^ 2 - 7 * x + 2)
  (h₁ : f a = 0) (h₂ : f b = 0) (h₃ : a ≠ b) : 1 / (a - 1) + 1 / (b - 1) = -1 := by
  rw [h₀] at h₁ h₂
  have hs : 2 * (a + b) = 7 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr h₃)
    linarith only [h₁, h₂]
  have inv (t : ℝ) (ht : 2 * t ^ 2 - 7 * t + 2 = 0) :
      1 / (t - 1) = (2 * t - 5) / 3 := by
    have hn : t - 1 ≠ 0 := by
      intro he
      rw [sub_eq_zero.mp he] at ht
      norm_num at ht
    rw [div_eq_iff hn]
    linarith only [ht]
  rw [inv a h₁, inv b h₂]
  linarith only [hs]
