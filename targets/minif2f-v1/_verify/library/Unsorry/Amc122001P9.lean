import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12_2001_p9 (f : ℝ → ℝ) (h₀ : ∀ x > 0, ∀ y > 0, f (x * y) = f x / y) (h₁ : f 500 = 3) :
    f 600 = 5 / 2 := by
  have h2 := h₀ 500 (by norm_num) ((6 : ℝ) / 5) (by norm_num)
  rw [show (500 : ℝ) * ((6 : ℝ) / 5) = 600 by norm_num] at h2
  rw [h₁] at h2
  norm_num at h2
  exact h2
