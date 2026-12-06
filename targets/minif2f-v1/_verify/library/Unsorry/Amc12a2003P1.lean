import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12a_2003_p1 (u v : ℕ → ℕ) (h₀ : ∀ n, u n = 2 * n + 2) (h₁ : ∀ n, v n = 2 * n + 1) :
    ((∑ k ∈ Finset.range 2003, u k) - ∑ k ∈ Finset.range 2003, v k) = 2003 := by
  have hstep : ∀ k ∈ Finset.range 2003, u k - v k = 1 := by
    intro k hk
    rw [h₀, h₁]; omega
  have hle : ∀ k ∈ Finset.range 2003, v k ≤ u k := by
    intro k hk
    rw [h₀, h₁]; omega
  rw [← Finset.sum_tsub_distrib (Finset.range 2003) hle, Finset.sum_congr rfl hstep]
  simp [Finset.sum_const, Finset.card_range, mul_one]
