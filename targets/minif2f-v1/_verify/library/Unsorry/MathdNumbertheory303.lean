import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_303 (S : Finset ℕ)
  (h₀ : ∀ n : ℕ, n ∈ S ↔ 2 ≤ n ∧ 171 ≡ 80 [MOD n] ∧ 468 ≡ 13 [MOD n]) : (∑ k ∈ S, k) = 111 := by
  have he : S = (Nat.divisors 91).erase 1 := by
    ext n
    rw [h₀, Finset.mem_erase, Nat.mem_divisors]
    have h₁ : 171 ≡ 80 [MOD n] ↔ n ∣ 91 := by
      rw [Nat.ModEq.comm, Nat.modEq_iff_dvd' (by decide)]
    have h₂ : 468 ≡ 13 [MOD n] ↔ n ∣ 455 := by
      rw [Nat.ModEq.comm, Nat.modEq_iff_dvd' (by decide)]
    rw [h₁,h₂]
    constructor
    · rintro ⟨hn,h,_⟩
      exact ⟨by omega,h,by decide⟩
    · rintro ⟨hn,h,_⟩
      have hp := Nat.pos_of_dvd_of_pos h (by decide)
      exact ⟨by omega,h,dvd_trans h (by decide)⟩
  rw [he]
  decide +kernel
