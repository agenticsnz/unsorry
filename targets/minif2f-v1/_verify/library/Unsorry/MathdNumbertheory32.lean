import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_32 (S : Finset ℕ) (h₀ : ∀ n : ℕ, n ∈ S ↔ n ∣ 36) : (∑ k ∈ S, k) = 91 := by
  have hS : S = Nat.divisors 36 := by
    ext n
    rw [h₀, Nat.mem_divisors]
    simp
  rw [hS]
  decide
