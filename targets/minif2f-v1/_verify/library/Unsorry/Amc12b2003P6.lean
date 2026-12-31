import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12b_2003_p6 (a r : ℝ) (u : ℕ → ℝ) (h₀ : ∀ k, u k = a * r ^ k) (h₁ : u 1 = 2)
  (h₂ : u 3 = 6) : u 0 = 2 / Real.sqrt 3 ∨ u 0 = -(2 / Real.sqrt 3) := by
  rw [h₀, pow_one] at h₁
  rw [h₀] at h₂ ⊢
  rw [pow_zero,mul_one]
  have hr : r^2 = 3 := by
    have h : (a*r)*r^2 = 6 := by rw [← h₂]; ring
    rw [h₁] at h
    linarith
  have ha : a^2*3 = 4 := by
    rw [← hr,← mul_pow,h₁]
    norm_num
  apply sq_eq_sq_iff_eq_or_eq_neg.mp
  rw [div_pow,Real.sq_sqrt (by norm_num)]
  linarith
