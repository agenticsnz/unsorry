import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_35 (S : Finset ℕ) (h₀ : ∀ n : ℕ, n ∈ S ↔ n ∣ Nat.sqrt 196) :
    (∑ k ∈ S, k) = 24 := by
  have hs : S = Nat.divisors 14 := by
    ext n
    rw [h₀, Nat.mem_divisors, show Nat.sqrt 196 = 14 by norm_num]
    simp
  rw [hs]
  decide +kernel
