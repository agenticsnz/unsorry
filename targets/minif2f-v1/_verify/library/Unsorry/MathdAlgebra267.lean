import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_267 (x : ℝ) (h₀ : x ≠ 1) (h₁ : x ≠ -2)
  (h₂ : (x + 1) / (x - 1) = (x - 2) / (x + 2)) : x = 0 := by
  have h : x + 2 ≠ 0 := by
    intro he
    exact h₁ (by linarith)
  rw [div_eq_div_iff (sub_ne_zero.mpr h₀) h] at h₂
  linarith
