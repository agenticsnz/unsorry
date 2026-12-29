import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_73 (p q r x : ℂ) (h₀ : (x - p) * (x - q) = (r - p) * (r - q)) (h₁ : x ≠ r) :
  x = p + q - r := by
  have h : (x - r) * (x - (p + q - r)) = 0 := by
    linear_combination h₀
  exact sub_eq_zero.mp ((mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr h₁))
