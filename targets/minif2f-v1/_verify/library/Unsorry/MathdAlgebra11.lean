import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_11 (a b : ℝ) (h₀ : a ≠ b) (h₁ : a ≠ 2 * b)
    (h₂ : (4 * a + 3 * b) / (a - 2 * b) = 5) : (a + 11 * b) / (a - b) = 2 := by
  rw [div_eq_iff (sub_ne_zero.mpr h₁)] at h₂
  rw [div_eq_iff (sub_ne_zero.mpr h₀)]
  linarith
