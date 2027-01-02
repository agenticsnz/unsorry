import Mathlib

private lemma blocks_cover {n : ℕ} (b : Fin n → ℝ) (hb : ∀ i, 1 ≤ b i)
    (s : Finset (Fin n)) :
    (∑ i ∈ s, b i) ≤ 2 * (s.card : ℝ) →
    ∀ r : ℝ, 0 ≤ r → r ≤ ∑ i ∈ s, b i →
      ∃ t ⊆ s, r ≤ (∑ i ∈ t, b i) ∧ (∑ i ∈ t, b i) ≤ r + 2 := by
  induction s using Finset.strongInductionOn with
  | _ s ih =>
    intro hcap r hr htot
    by_cases hs : s.Nonempty
    · obtain ⟨x, hx, hmax⟩ := s.exists_max_image b hs
      let u := s.erase x
      have hu : u ⊂ s := Finset.erase_ssubset hx
      have hsum : (∑ i ∈ u, b i) + b x = ∑ i ∈ s, b i :=
        Finset.sum_erase_add _ _ hx
      have hcard : (u.card : ℝ) + 1 = s.card := by
        exact_mod_cast Finset.card_erase_add_one hx
      have hlow : (u.card : ℝ) ≤ ∑ i ∈ u, b i := by
        simpa using u.card_nsmul_le_sum b 1 (fun i _ => hb i)
      have hcap' : (∑ i ∈ u, b i) ≤ 2 * (u.card : ℝ) := by
        by_cases h : 2 ≤ b x
        · linarith
        · have h' := u.sum_le_card_nsmul b 2 (fun i hi => (hmax i (hu.1 hi)).trans (le_of_not_ge h))
          rwa [nsmul_eq_mul, mul_comm] at h'
      by_cases hsmall : r ≤ ∑ i ∈ u, b i
      · obtain ⟨t, ht, lo, up⟩ := ih u hu hcap' r hr hsmall
        exact ⟨t, ht.trans hu.1, lo, up⟩
      by_cases hsingle : r ≤ b x
      · refine ⟨{x}, Finset.singleton_subset_iff.mpr hx, ?_⟩
        rw [Finset.sum_singleton]
        exact ⟨hsingle, by linarith⟩
      obtain ⟨t, ht, lo, up⟩ := ih u hu hcap' (r - b x) (by linarith) (by linarith)
      have hxt : x ∉ t := fun h => Finset.notMem_erase x s (ht h)
      refine ⟨insert x t, Finset.insert_subset hx (ht.trans hu.1), ?_⟩
      rw [Finset.sum_insert hxt]
      constructor <;> linarith
    · rw [Finset.not_nonempty_iff_eq_empty.mp hs] at htot
      rw [Finset.sum_empty] at htot
      exact ⟨∅, Finset.empty_subset _, by simpa using And.intro htot (by linarith : 0 ≤ r + 2)⟩

theorem imosl_2019_c2 (n : ℕ) (blocks : Fin n → ℝ) (h1 : ∀ i, blocks i ≥ 1)
    (h2 : ∑ i, blocks i = 2 * n) :
    ∀ r : ℝ, 0 ≤ r ∧ r ≤ 2 * n - 2 →
      ∃ (s : Finset (Fin n)), (∑ i ∈ s, blocks i) ≥ r ∧ (∑ i ∈ s, blocks i) ≤ r + 2 := by
  intro r hr
  have hcap : (∑ i ∈ Finset.univ, blocks i) ≤
      2 * ((Finset.univ : Finset (Fin n)).card : ℝ) := by
    simp [h2]
  obtain ⟨s, _, lo, up⟩ := blocks_cover blocks h1 Finset.univ hcap r hr.1
    (by rw [h2]; linarith [hr.2])
  exact ⟨s, lo, up⟩
