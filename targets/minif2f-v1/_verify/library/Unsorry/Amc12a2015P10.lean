import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12a_2015_p10 (x y : ℤ) (h₀ : 0 < y) (h₁ : y < x) (h₂ : x + y + x * y = 80) : x = 26 := by
  have hy : y < 8 := by
    by_contra! hh
    have hx : 9 ≤ x := by omega
    nlinarith [mul_nonneg (show 0 ≤ x-9 by omega) (show 0 ≤ y-8 by omega)]
  interval_cases y <;> norm_num at h₂ <;> omega
