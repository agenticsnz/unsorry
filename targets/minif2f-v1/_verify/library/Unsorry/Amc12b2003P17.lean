import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12b_2003_p17 (x y : ℝ) (h₀ : 0 < x ∧ 0 < y) (h₁ : Real.log (x * y ^ 3) = 1)
  (h₂ : Real.log (x ^ 2 * y) = 1) : Real.log (x * y) = 3 / 5 := by
  obtain ⟨hx,hy⟩ := h₀
  rw [Real.log_mul hx.ne' (pow_ne_zero _ hy.ne'),Real.log_pow] at h₁
  rw [Real.log_mul (pow_ne_zero _ hx.ne') hy.ne',Real.log_pow] at h₂
  rw [Real.log_mul hx.ne' hy.ne']
  norm_num at h₁ h₂
  linarith
