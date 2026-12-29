import Mathlib

open Nat

private lemma manyFactorialPartitions (N : ℕ) (hN : 36 ≤ N) :
    ((Finset.univ : Finset N.Partition).filter
      (fun p => ∀ i ∈ p.parts, ∃ k ∈ Finset.Icc 1 99, i = Nat.factorial k)).card ≥ N := by
  let parts (x : Fin N) :=
    Multiset.replicate (x.val / 4) 2 + Multiset.replicate (x.val % 4) 6 +
    Multiset.replicate (N - 2 * (x.val / 4) - 6 * (x.val % 4)) 1
  have types (x : Fin N) {i : ℕ} (hi : i ∈ parts x) : i = 2 ∨ i = 6 ∨ i = 1 := by
    simp only [parts, Multiset.mem_add, Multiset.mem_replicate] at hi
    tauto
  let encode (x : Fin N) : N.Partition := {
    parts := parts x
    parts_pos := by
      intro i hi
      rcases types x hi with rfl | rfl | rfl <;> decide
    parts_sum := by
      simp only [parts, Multiset.sum_add, Multiset.sum_replicate, smul_eq_mul, mul_one]
      omega
  }
  calc
    N = (Finset.univ : Finset (Fin N)).card := by simp
    _ ≤ _ := by
      apply Finset.card_le_card_of_injOn encode
      · intro x _
        refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩
        intro i hi
        rcases types x hi with rfl | rfl | rfl
        · exact ⟨2, by decide, rfl⟩
        · exact ⟨3, by decide, rfl⟩
        · exact ⟨1, by decide, rfl⟩
      · intro x _ y _ he
        have h₂ := congrArg (fun p : N.Partition => p.parts.count 2) he
        have h₆ := congrArg (fun p : N.Partition => p.parts.count 6) he
        simp [encode, parts, Multiset.count_replicate] at h₂ h₆
        exact Fin.ext (by omega)

theorem izho_2019_p1 : ((@Finset.univ 100!.Partition).filter
    (fun p => ∀ i ∈ p.parts, ∃ k ∈ Finset.Icc 1 99, i = Nat.factorial k)).card ≥ 100! := by
  apply manyFactorialPartitions
  exact le_trans (show 36 ≤ 5! by decide) (Nat.factorial_le (by decide))
