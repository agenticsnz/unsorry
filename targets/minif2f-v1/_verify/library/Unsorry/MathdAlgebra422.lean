import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_422 (x : ℝ) (σ : Equiv ℝ ℝ) (h₀ : ∀ x, σ.1 x = 5 * x - 12)
  (h₁ : σ.1 (x + 1) = σ.2 x) : x = 47 / 24 := by
  have h : σ.1 (σ.1 (x + 1)) = x := by
    rw [h₁]
    exact σ.right_inv x
  rw [h₀, h₀] at h
  linarith
