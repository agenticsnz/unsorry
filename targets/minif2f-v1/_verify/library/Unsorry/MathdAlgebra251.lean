import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_251 (x : ℝ) (h₀ : x ≠ 0) (h₁ : 3 + 1 / x = 7 / x) : x = 2 := by
  field_simp [h₀] at h₁
  linarith
