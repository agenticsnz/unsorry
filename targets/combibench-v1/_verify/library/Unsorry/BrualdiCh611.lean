import Mathlib

/-!
Goal `brualdi-ch6-11` (Brualdi, Chapter 6, Exercise 11):
The number of permutations of `{1, ..., 8}` having no even fixed points is
`∑ j = 0..4, (-1)^j * C(4, j) * (8 - j)! = 24024`.
Proven via inclusion-exclusion over the 4-element subset of even entries and
identifying permutations fixing `T` with `Equiv.Perm {x // x ∉ T}`.
-/

private lemma sum_powerset_neg_one {α : Type*} [DecidableEq α] (S : Finset α) :
    (∑ T ∈ S.powerset, (-1 : ℤ) ^ T.card) = if S = ∅ then 1 else 0 := by
  induction S using Finset.induction_on with
  | empty => simp
  | @insert x s hx ih =>
    rw [Finset.powerset_insert, Finset.sum_union]
    · rw [Finset.sum_image]
      · have hneg : ∑ T ∈ s.powerset, (-1 : ℤ) ^ (insert x T).card =
            -(∑ T ∈ s.powerset, (-1 : ℤ) ^ T.card) := by
          rw [← Finset.sum_neg_distrib]
          refine Finset.sum_congr rfl fun T hT => ?_
          have hxT : x ∉ T := fun h => hx (Finset.mem_powerset.mp hT h)
          rw [Finset.card_insert_of_notMem hxT, pow_succ]
          ring
        rw [hneg, add_neg_cancel, if_neg (Finset.insert_ne_empty x s)]
      · intro T₁ hT₁ T₂ hT₂ heq
        have hx1 : x ∉ T₁ := fun h => hx (Finset.mem_powerset.mp hT₁ h)
        have hx2 : x ∉ T₂ := fun h => hx (Finset.mem_powerset.mp hT₂ h)
        have := congrArg (fun u => Finset.erase u x) heq
        simpa [Finset.erase_insert hx1, Finset.erase_insert hx2] using this
    · rw [Finset.disjoint_left]
      intro U hU1 hU2
      rw [Finset.mem_image] at hU2
      obtain ⟨T, _, rfl⟩ := hU2
      exact hx (Finset.mem_powerset.mp hU1 (Finset.mem_insert_self x T))

private lemma card_perm_fixing {α : Type*} [Fintype α] [DecidableEq α] (T : Finset α) :
    (Finset.univ.filter (fun σ : Equiv.Perm α => ∀ i ∈ T, σ i = i)).card =
      (Fintype.card α - T.card).factorial := by
  let P := {σ : Equiv.Perm α // ∀ i ∈ T, σ i = i}
  let Q := Equiv.Perm {x : α // x ∉ T}
  let e : P ≃ Q :=
    { toFun := fun ⟨σ, hσ⟩ =>
        { toFun := fun ⟨x, hx⟩ => ⟨σ x, fun h => hx (σ.injective (hσ (σ x) h) ▸ h)⟩
          invFun := fun ⟨y, hy⟩ => ⟨σ⁻¹ y, fun h => hy (by
            have := hσ (σ⁻¹ y) h
            simp at this
            exact this ▸ h)⟩
          left_inv := fun ⟨x, _⟩ => Subtype.ext (σ.symm_apply_apply x)
          right_inv := fun ⟨y, _⟩ => Subtype.ext (σ.apply_symm_apply y) }
      invFun := fun τ =>
        ⟨Equiv.Perm.ofSubtype τ, fun i hi => Equiv.Perm.ofSubtype_apply_of_not_mem τ (not_not.mpr hi)⟩
      left_inv := fun ⟨σ, hσ⟩ => by
        apply Subtype.ext
        ext x
        by_cases hx : x ∈ T
        · have hnot : ¬ x ∉ T := not_not.mpr hx
          rw [Equiv.Perm.ofSubtype_apply_of_not_mem
            (p := fun y : α => y ∉ T) _ hnot, hσ x hx]
        · exact Equiv.Perm.ofSubtype_apply_coe _ ⟨x, hx⟩
      right_inv := fun τ => by
        ext ⟨x, hx⟩
        exact Equiv.Perm.ofSubtype_apply_coe τ ⟨x, hx⟩ }
  have h1 : (Finset.univ.filter (fun σ : Equiv.Perm α => ∀ i ∈ T, σ i = i)).card =
      Fintype.card P := (Fintype.card_subtype _).symm
  have hcard_sub : Fintype.card {x : α // x ∉ T} = Fintype.card α - T.card := by
    classical
    rw [Fintype.card_subtype_compl, Fintype.card_coe]
  rw [h1, Fintype.card_congr e, Fintype.card_perm, hcard_sub]

theorem brualdi_ch6_11 (sols : Finset (Equiv.Perm (Finset.Icc 1 8)))
    (h_sols : ∀ σ, σ ∈ sols ↔ (∀ i, Even i.1 → σ i ≠ i)) :
    sols.card = ((24024) : ℕ) := by
  let E : Finset (Finset.Icc 1 8) := Finset.univ.filter (fun i => Even i.1)
  have hcard_a : Fintype.card (Finset.Icc 1 8) = 8 := by decide
  have hcard_E : E.card = 4 := by decide
  have hsols_eq : (sols.card : ℤ) =
      ∑ σ : Equiv.Perm (Finset.Icc 1 8),
        if E.filter (fun i => σ i = i) = ∅ then (1 : ℤ) else 0 := by
    have hs : sols = Finset.univ.filter
        (fun σ : Equiv.Perm (Finset.Icc 1 8) => E.filter (fun i => σ i = i) = ∅) := by
      ext σ
      rw [h_sols, Finset.mem_filter, Finset.eq_empty_iff_forall_notMem]
      simp only [Finset.mem_univ, true_and, Finset.mem_filter, E, not_and, ne_eq]
    rw [hs, Finset.card_filter, Nat.cast_sum]
    refine Finset.sum_congr rfl fun σ _ => by split_ifs <;> simp
  have hswap : (sols.card : ℤ) =
      ∑ T ∈ E.powerset, (-1 : ℤ) ^ T.card *
        (((Finset.univ.filter (fun σ : Equiv.Perm (Finset.Icc 1 8) => ∀ i ∈ T, σ i = i)).card : ℕ) : ℤ) := by
    rw [hsols_eq]
    have hinner : ∀ σ : Equiv.Perm (Finset.Icc 1 8),
        (if E.filter (fun i => σ i = i) = ∅ then (1 : ℤ) else 0) =
          ∑ T ∈ E.powerset, if ∀ i ∈ T, σ i = i then (-1 : ℤ) ^ T.card else 0 := by
      intro σ
      rw [← sum_powerset_neg_one (E.filter (fun i => σ i = i)), ← Finset.sum_filter]
      refine Finset.sum_congr ?_ (fun _ _ => rfl)
      ext T
      simp only [Finset.mem_powerset, Finset.mem_filter, Finset.subset_iff]
      exact ⟨fun h => ⟨fun x hx => (h hx).1, fun x hx => (h hx).2⟩,
        fun ⟨h1, h2⟩ x hx => ⟨h1 hx, h2 x hx⟩⟩
    simp_rw [hinner]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun T _ => ?_
    rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_comm]
  have heval : (sols.card : ℤ) =
      ∑ j ∈ Finset.range 5,
        (-1 : ℤ) ^ j * (Nat.choose 4 j : ℤ) * ((8 - j).factorial : ℤ) := by
    rw [hswap]
    have hpow : E.powerset = (Finset.range 5).biUnion (fun j => E.powersetCard j) := by
      ext T
      simp only [Finset.mem_powerset, Finset.mem_biUnion, Finset.mem_range, Finset.mem_powersetCard]
      constructor
      · intro hT
        exact ⟨T.card, by have := Finset.card_le_card hT; omega, hT, rfl⟩
      · rintro ⟨_, _, hT, _⟩; exact hT
    rw [hpow, Finset.sum_biUnion]
    · refine Finset.sum_congr rfl fun j _ => ?_
      have hc : ∀ T ∈ E.powersetCard j,
          (-1 : ℤ) ^ T.card *
            (((Finset.univ.filter (fun σ : Equiv.Perm (Finset.Icc 1 8) => ∀ i ∈ T, σ i = i)).card : ℕ) : ℤ) =
          (-1 : ℤ) ^ j * ((8 - j).factorial : ℤ) := by
        intro T hT
        rw [card_perm_fixing, hcard_a, (Finset.mem_powersetCard.mp hT).2]
      rw [Finset.sum_congr rfl hc, Finset.sum_const, Finset.card_powersetCard, hcard_E,
        nsmul_eq_mul]
      ring
    · intro j₁ _ j₂ _ hne
      change Disjoint _ _
      rw [Finset.disjoint_left]
      intro T h1 h2
      exact hne ((Finset.mem_powersetCard.mp h1).2.symm.trans (Finset.mem_powersetCard.mp h2).2)
  have hnum : (∑ j ∈ Finset.range 5,
      (-1 : ℤ) ^ j * (Nat.choose 4 j : ℤ) * ((8 - j).factorial : ℤ)) = 24024 := by
    decide
  rw [hnum] at heval
  exact_mod_cast heval
