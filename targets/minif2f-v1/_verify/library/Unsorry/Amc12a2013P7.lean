import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12a_2013_p7 (s : ℕ → ℝ) (h₀ : ∀ n, s (n + 2) = s (n + 1) + s n) (h₁ : s 9 = 110)
    (h₂ : s 7 = 42) : s 4 = 10 := by
  have h4 := h₀ 4
  have h5 := h₀ 5
  have h6 := h₀ 6
  have h7 := h₀ 7
  norm_num at h4 h5 h6 h7
  linarith
