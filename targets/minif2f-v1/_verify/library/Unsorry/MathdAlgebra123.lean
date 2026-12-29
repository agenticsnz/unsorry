import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_123 (a b : ℕ) (h₀ : 0 < a ∧ 0 < b) (h₁ : a + b = 20) (h₂ : a = 3 * b) :
  a - b = 10 := by
  have hlt : b < a := by
    rw [h₂]
    have hb := h₀.2
    omega
  omega
