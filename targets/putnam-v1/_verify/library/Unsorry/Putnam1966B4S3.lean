import Mathlib.Data.Finset.Card

/-- Extend the chain for a proper divisor by adjoining its larger successor. -/
theorem putnam_1966_b4_chain (S : Finset ℕ) (hS : ∀ i ∈ S, 0 < i) (g : ℕ → ℕ)
    (hstep : ∀ i ∈ S, g i = 1 ∨ ∃ j ∈ S, j ∣ i ∧ j ≠ i ∧ g i = g j + 1) :
    ∀ i ∈ S, ∃ T ⊆ S, i ∈ T ∧ T.card = g i ∧ (∀ b ∈ T, b ∣ i) ∧
      (∀ a ∈ T, ∀ b ∈ T, b < a → b ∣ a) := by
  intro i
  induction i using Nat.strong_induction_on with
  | h i ih =>
    intro hi
    rcases hstep i hi with hone | ⟨j, hj, hji, hne, hsucc⟩
    · exact ⟨{i}, Finset.singleton_subset_iff.mpr hi, by simp, by simp [hone], by simp, by simp⟩
    · have hjlt : j < i := lt_of_le_of_ne (Nat.le_of_dvd (hS i hi) hji) hne
      obtain ⟨T, hTS, _, hcard, hdiv, hchain⟩ := ih j hjlt hj
      have hbelow (b) (hb : b ∈ T) : b < i :=
        lt_of_le_of_lt (Nat.le_of_dvd (hS j hj) (hdiv b hb)) hjlt
      have hfresh : i ∉ T := fun h => (lt_irrefl i) (hbelow i h)
      have hall (b) (hb : b ∈ insert i T) : b ∣ i := by
        rcases Finset.mem_insert.mp hb with rfl | hbT
        · exact Nat.dvd_refl _
        · exact Nat.dvd_trans (hdiv b hbT) hji
      refine ⟨insert i T, Finset.insert_subset_iff.mpr ⟨hi, hTS⟩, Finset.mem_insert_self _ _,
        by rw [Finset.card_insert_of_notMem hfresh, hcard, hsucc], hall, ?_⟩
      intro a ha b hb hba
      rcases Finset.mem_insert.mp ha with rfl | haT
      · exact hall b hb
      · rcases Finset.mem_insert.mp hb with rfl | hbT
        · exact (not_lt_of_ge (hbelow a haT).le hba).elim
        · exact hchain a haT b hbT hba
