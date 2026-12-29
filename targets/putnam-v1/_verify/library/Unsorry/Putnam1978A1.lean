import Mathlib

theorem putnam_1978_a1 (S T : Set ℤ)
(hS : S = {k | ∃ j : ℤ, 0 ≤ j ∧ j ≤ 33 ∧ k = 3 * j + 1})
(hT : T ⊆ S ∧ T.ncard = 20)
: (∃ m ∈ T, ∃ n ∈ T, m ≠ n ∧ m + n = 104) := by
  subst S
  by_contra h
  let bucket (a : ℤ) := (min a (104 - a) / 3).toNat
  have small : T.ncard ≤ ((Finset.range 18 : Finset ℕ) : Set ℕ).ncard := by
    apply Set.ncard_le_ncard_of_injOn bucket
    · intro a _
      change bucket a ∈ Finset.range 18
      rw [Finset.mem_range]
      dsimp [bucket]
      omega
    · intro a ha b hb he
      by_contra hne
      refine h ⟨a, ha, b, hb, hne, ?_⟩
      obtain ⟨i, hi, hi', ha'⟩ := hT.1 ha
      obtain ⟨j, hj, hj', hb'⟩ := hT.1 hb
      dsimp [bucket] at he
      omega
  rw [Set.ncard_coe_finset, Finset.card_range, hT.2] at small
  omega
