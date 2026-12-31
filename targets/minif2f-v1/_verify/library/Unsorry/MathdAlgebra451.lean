import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_451 (σ : Equiv ℝ ℝ) (h₀ : σ.2 (-15) = 0) (h₁ : σ.2 0 = 3) (h₂ : σ.2 3 = 9)
    (h₃ : σ.2 9 = 20) : σ.1 (σ.1 9) = 0 := by
  have chain : σ.1 20 = 9 ∧ σ.1 9 = 3 ∧ σ.1 3 = 0 ∧ σ.1 0 = -15 := by
    exact ⟨by rw [← h₃, σ.right_inv], by rw [← h₂, σ.right_inv],
      by rw [← h₁, σ.right_inv], by rw [← h₀, σ.right_inv]⟩
  rw [chain.2.1, chain.2.2.1]
