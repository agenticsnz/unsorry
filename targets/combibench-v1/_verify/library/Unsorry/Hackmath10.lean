import Mathlib

private def simplex2 (k : ℕ) : Finset (ℕ × ℕ) :=
  ((Finset.range (k + 1)) ×ˢ (Finset.range (k + 1))).filter fun p => p.1 + p.2 ≤ k

private lemma card_simplex2_7 : (simplex2 7).card = 36 := by decide

private lemma card_simplex2_5 : (simplex2 5).card = 21 := by decide

theorem hackmath_10 (sols : Finset (Fin 3 → (ℕ × ℕ)))
    (h_sols : ∀ f, f ∈ sols ↔ (∑ i, (f i).1 = 7 ∧ ∑ i, (f i).2 = 5)) :
    sols.card = ((756) : ℕ) := by
  have hbij : sols.card = (simplex2 7 ×ˢ simplex2 5).card := by
    refine Finset.card_bij
      (fun f _ => (((f 0).1, (f 1).1), ((f 0).2, (f 1).2))) ?_ ?_ ?_
    · intro f hf
      rcases (h_sols f).mp hf with ⟨h1, h2⟩
      rw [Fin.sum_univ_three] at h1 h2
      refine Finset.mem_product.mpr ⟨?_, ?_⟩ <;>
        simp only [simplex2, Finset.mem_filter, Finset.mem_product, Finset.mem_range] <;>
        omega
    · intro f hf g hg heq
      rcases (h_sols f).mp hf with ⟨hf1, hf2⟩
      rcases (h_sols g).mp hg with ⟨hg1, hg2⟩
      rw [Fin.sum_univ_three] at hf1 hf2 hg1 hg2
      dsimp only at heq
      simp only [Prod.mk.injEq] at heq
      funext i
      match i with
      | 0 => exact Prod.ext heq.1.1 heq.2.1
      | 1 => exact Prod.ext heq.1.2 heq.2.2
      | 2 => exact Prod.ext (by omega) (by omega)
    · intro p hp
      rcases Finset.mem_product.mp hp with ⟨hp1, hp2⟩
      simp only [simplex2, Finset.mem_filter, Finset.mem_product, Finset.mem_range] at hp1 hp2
      let f : Fin 3 → ℕ × ℕ := fun i => match i with
        | 0 => (p.1.1, p.2.1)
        | 1 => (p.1.2, p.2.2)
        | 2 => (7 - p.1.1 - p.1.2, 5 - p.2.1 - p.2.2)
      refine ⟨f, (h_sols f).mpr ⟨?_, ?_⟩, rfl⟩
      · rw [Fin.sum_univ_three]; dsimp only [f]; omega
      · rw [Fin.sum_univ_three]; dsimp only [f]; omega
  rw [hbij, Finset.card_product, card_simplex2_7, card_simplex2_5]
