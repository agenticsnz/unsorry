import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_192 (q e d : ℂ) (h₀ : q = 11 - 5 * Complex.I) (h₁ : e = 11 + 5 * Complex.I)
    (h₂ : d = 2 * Complex.I) : q * e * d = 292 * Complex.I := by
  have he : q * e = 146 := by
    rw [h₀, h₁]
    linear_combination (-25 : ℂ) * Complex.I_sq
  rw [he, h₂]
  ring
