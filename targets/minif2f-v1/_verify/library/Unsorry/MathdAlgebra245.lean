import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_245 (x : ℝ) (h₀ : x ≠ 0) :
  (4 / x)⁻¹ * (3 * x ^ 3 / x) ^ 2 * (1 / (2 * x))⁻¹ ^ 3 = 18 * x ^ 8 := by
  have h : 3 * x ^ 3 / x = 3 * x ^ 2 := (div_eq_iff h₀).mpr (by ring)
  rw [h, inv_div, inv_div, div_one]
  ring
