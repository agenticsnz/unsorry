import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_323 (σ : Equiv ℝ ℝ) (h : ∀ x, σ.1 x = x ^ 3 - 8) : σ.2 (σ.1 (σ.2 19)) = 3 := by
  have h3 : σ.1 3 = 19 := by
    rw [h]
    norm_num
  rw [σ.right_inv 19, ← h3, σ.left_inv 3]
