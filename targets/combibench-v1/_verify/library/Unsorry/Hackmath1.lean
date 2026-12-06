import Mathlib

private lemma count_ofFn_eq_card_filter {n : ℕ} {α : Type*} [DecidableEq α]
    (f : Fin n → α) (a : α) :
    (List.ofFn f).count a = (Finset.univ.filter fun i : Fin n => f i = a).card := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.ofFn_succ, List.count_cons, ih (fun i => f i.succ)]
    have hsum : (Finset.univ.filter fun i : Fin (n + 1) => f i = a).card =
        (if f 0 = a then 1 else 0) + (Finset.univ.filter fun i : Fin n => f i.succ = a).card := by
      simp only [Finset.card_filter, Fin.sum_univ_succ]
    rw [hsum]
    by_cases h0 : f 0 = a <;> simp [h0, add_comm]

theorem hackmath_1 (sols : Finset (Fin 13 → Fin 2))
    (h_sols : ∀ f, f ∈ sols ↔ ((List.ofFn f).count 0 = 6)) :
    sols.card = ((1716) : ℕ) := by
  have hbij : sols.card = ((Finset.univ : Finset (Fin 13)).powersetCard 6).card := by
    refine Finset.card_bij (fun f _ => Finset.univ.filter fun i : Fin 13 => f i = 0) ?_ ?_ ?_
    · intro f hf
      rw [Finset.mem_powersetCard]
      refine ⟨Finset.subset_univ _, ?_⟩
      rw [← count_ofFn_eq_card_filter]
      exact (h_sols f).mp hf
    · intro f _ g _ heq
      dsimp only at heq
      funext i
      have hi : f i = 0 ↔ g i = 0 := by
        simpa using congr_arg (fun s : Finset (Fin 13) => i ∈ s) heq
      by_cases hf0 : f i = 0
      · rw [hf0, hi.mp hf0]
      · have hg0 : g i ≠ 0 := fun h => hf0 (hi.mpr h)
        have hfv : (f i).val ≠ 0 := fun h => hf0 (Fin.ext h)
        have hgv : (g i).val ≠ 0 := fun h => hg0 (Fin.ext h)
        exact Fin.ext (by omega)
    · intro S hS
      rw [Finset.mem_powersetCard] at hS
      let f : Fin 13 → Fin 2 := fun i => if i ∈ S then 0 else 1
      have hfilt : (Finset.univ.filter fun i : Fin 13 => f i = 0) = S := by
        ext i; by_cases hi : i ∈ S <;> simp [f, hi]
      refine ⟨f, (h_sols f).mpr ?_, hfilt⟩
      rw [count_ofFn_eq_card_filter, hfilt, hS.2]
  rw [hbij, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]
  decide
