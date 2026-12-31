import Mathlib

abbrev putnam_1996_a3_solution : Prop := False

theorem putnam_1996_a3 :
    (∀ choices : Fin 20 → Set (Fin 6),
      ∃ (students : Finset (Fin 20)) (courses : Finset (Fin 6)),
        students.card = 5 ∧
        courses.card = 2 ∧
        (↑courses ⊆ ⋂ s ∈ students, choices s ∨ ↑courses ⊆ ⋂ s ∈ students, (choices s)ᶜ))
    ↔ putnam_1996_a3_solution := by
  classical
  refine iff_false_intro ?_
  intro h
  -- Assign the twenty distinct triples of courses, one to each student.
  let triples := (Finset.univ : Finset (Fin 6)).powersetCard 3
  have hcard : triples.card = 20 := by
    rw [show triples = _ from rfl, Finset.card_powersetCard, Finset.card_univ,
      Fintype.card_fin]
    decide
  let e : Fin 20 ≃ triples := (Finset.equivFinOfCardEq hcard).symm
  let f (i : Fin 20) := (e i).val
  have finj : Function.Injective f := fun _ _ eq => e.injective (Subtype.ext eq)
  have fcard (i : Fin 20) : (f i).card = 3 := (Finset.mem_powersetCard.mp (e i).property).2
  obtain ⟨S,C,hS,hC,hcase⟩ := h (fun i => ↑(f i))
  have impossible (g : Fin 20 → Finset (Fin 6)) (gi : Function.Injective g)
      (gc : ∀ i, (g i).card = 3) (common : ∀ i ∈ S, C ⊆ g i) : False := by
    -- Removing the common pair injects these students into just four singletons.
    have hm (i : Fin 20) (hi : i ∈ S) : g i \ C ∈ (Cᶜ : Finset (Fin 6)).powersetCard 1 := by
      rw [Finset.mem_powersetCard, Finset.card_sdiff_of_subset (common i hi), gc, hC]
      exact ⟨fun x hx => Finset.mem_compl.mpr (Finset.mem_sdiff.mp hx).2, rfl⟩
    have hj : Set.InjOn (fun i => g i \ C) (S : Set (Fin 20)) := by
      intro i hi j hj he
      apply gi
      calc
        _ = C ∪ (g i \ C) := (Finset.union_sdiff_of_subset (common i hi)).symm
        _ = C ∪ (g j \ C) := by rw [show g i \ C = g j \ C from he]
        _ = _ := Finset.union_sdiff_of_subset (common j hj)
    have hc := Finset.card_le_card_of_injOn (fun i => g i \ C) hm hj
    rw [hS, Finset.card_powersetCard, Finset.card_compl, Fintype.card_fin, hC] at hc
    exact (by decide : ¬5 ≤ Nat.choose (6 - 2) 1) hc
  rcases hcase with yes | no
  · apply impossible f finj fcard
    intro i hi x hx
    exact Set.mem_iInter₂.mp (yes hx) i hi
  · apply impossible (fun i => (f i)ᶜ) (fun _ _ he => finj (compl_injective he))
      (fun i => by rw [Finset.card_compl, Fintype.card_fin, fcard])
    intro i hi x hx
    exact Finset.mem_compl.mpr (Set.mem_iInter₂.mp (no hx) i hi)
