import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_181 (n : ℝ) (h₀ : n ≠ 3) (h₁ : (n + 5) / (n - 3) = 2) : n = 11 := by
  rw [div_eq_iff (sub_ne_zero.mpr h₀)] at h₁
  linarith
