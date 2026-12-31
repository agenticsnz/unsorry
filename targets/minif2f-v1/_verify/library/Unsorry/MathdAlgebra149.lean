import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_149 (f : ℝ → ℝ) (h₀ : ∀ x < -5, f x = x ^ 2 + 5)
  (h₁ : ∀ x ≥ -5, f x = 3 * x - 8) (h₂ : Fintype (f ⁻¹' {10})) :
  (∑ k ∈ (f ⁻¹' {10}).toFinset, k) = 6 := by
  have hs : (f ⁻¹' {10}).toFinset = {6} := by
    ext x
    simp only [Set.mem_toFinset, Set.mem_preimage, Set.mem_singleton_iff, Finset.mem_singleton]
    constructor
    · intro hx
      rcases lt_or_ge x (-5) with h|h
      · rw [h₀ x h] at hx
        nlinarith [sq_nonneg (x+5)]
      rw [h₁ x h] at hx
      linarith
    · rintro rfl
      rw [h₁ 6 (by norm_num)]
      norm_num
  rw [hs, Finset.sum_singleton]
