import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_110 (q e : ℂ) (h₀ : q = 2 - 2 * Complex.I) (h₁ : e = 5 + 5 * Complex.I) :
    q * e = 20 := by
  rw [h₀, h₁]
  linear_combination -10 * Complex.I_sq
