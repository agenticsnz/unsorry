import Mathlib

private lemma countPositions {n : ℕ} (f : Fin n → Fin 2) (k : Fin 2) :
    (List.ofFn f).count k = (Finset.univ.filter (fun i => f i = k)).card := by
  rw [List.count_eq_countP, List.ofFn_eq_map, List.countP_map, List.countP_eq_length_filter,
    ← List.toFinset_card_of_nodup ((List.nodup_finRange n).filter _),
    List.toFinset_filter, List.toFinset_finRange]
  simp

theorem hackmath_8 (sols : Finset ((Fin 13 → Fin 2) × (Fin 7 → Fin 2)))
    (h_sols : ∀ f, f ∈ sols ↔ (∀ i, f.2 i = 0) ∧ ∀ k, ((List.ofFn f.1).count k  + (List.ofFn f.2).count k = 10)) :
    sols.card = ((286) : ℕ ) := by
  let sets := Finset.powersetCard 3 (Finset.univ : Finset (Fin 13))
  let encode (s : Finset (Fin 13)) : (Fin 13 → Fin 2) × (Fin 7 → Fin 2) :=
    (fun i => if i ∈ s then 0 else 1, fun _ => 0)
  have hzero (s : Finset (Fin 13)) :
      (Finset.univ.filter fun i => (encode s).1 i = 0) = s := by
    ext i
    simp [encode]
  have hc : sets.card = 286 := by
    dsimp only [sets]
    rw [Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]
    decide
  rw [← hc, eq_comm]
  refine Finset.card_bij (fun s _ => encode s) ?_ ?_ ?_
  · intro s hs
    have hs' := (Finset.mem_powersetCard.mp hs).2
    refine (h_sols _).mpr ⟨fun _ => rfl, ?_⟩
    intro k
    rw [countPositions, countPositions]
    fin_cases k
    · change (Finset.univ.filter (fun i => (encode s).1 i = 0)).card + _ = _
      rw [hzero, hs']
      simp [encode]
    · have ho : (Finset.univ.filter fun i => (encode s).1 i = 1) = sᶜ := by
        ext i
        simp [encode]
      change (Finset.univ.filter (fun i => (encode s).1 i = 1)).card + _ = _
      rw [ho, Finset.card_compl, hs']
      simp [encode]
  · intro s _ t _ h
    change encode s = encode t at h
    rw [← hzero s, ← hzero t, h]
  · intro f hf
    obtain ⟨hz, hall⟩ := (h_sols f).mp hf
    let s := Finset.univ.filter fun i => f.1 i = 0
    have hc0 := hall 0
    rw [countPositions, countPositions] at hc0
    have hcard : s.card = 3 := by
      simp only [hz, Finset.filter_true, Finset.card_univ, Fintype.card_fin] at hc0
      change s.card + 7 = 10 at hc0
      omega
    refine ⟨s, Finset.mem_powersetCard.mpr ⟨Finset.subset_univ _, hcard⟩, ?_⟩
    apply Prod.ext
    · funext i
      simp only [encode, s, Finset.mem_filter, Finset.mem_univ, true_and]
      split_ifs with hi
      · exact hi.symm
      · omega
    · exact funext fun i => (hz i).symm
