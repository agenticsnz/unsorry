import Mathlib

open Filter Topology Nat
abbrev putnam_1990_a6_solution : ℕ := 17711

theorem putnam_1990_a6 :
    ((Finset.univ : Finset <| Finset (Set.Icc 1 10) × Finset (Set.Icc 1 10)).filter
      fun ⟨S, T⟩ ↦ (∀ s ∈ S, T.card < s) ∧ (∀ t ∈ T, S.card < t)).card =
    putnam_1990_a6_solution := by
  let allowed (k : ℕ) := Finset.univ.filter fun x : Set.Icc 1 10 => k < x.val
  have count (k : ℕ) : (allowed k).card = 10 - k := by
    rw [← Nat.card_Ioc]
    refine Finset.card_bij (fun x _ => x.val) ?_ ?_ ?_
    · intro x hx
      exact Finset.mem_Ioc.mpr ⟨(Finset.mem_filter.mp hx).2,x.property.2⟩
    · exact fun _ _ _ _ h => Subtype.ext h
    · intro i hi
      obtain ⟨hki,hi⟩ := Finset.mem_Ioc.mp hi
      exact ⟨⟨i,by constructor <;> omega⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _,hki⟩,rfl⟩
  let pairs := (Finset.univ : Finset <| Finset (Set.Icc 1 10) × Finset (Set.Icc 1 10)).filter
    fun ⟨S, T⟩ ↦ (∀ s ∈ S, T.card < s) ∧ (∀ t ∈ T, S.card < t)
  let size (p : Finset (Set.Icc 1 10) × Finset (Set.Icc 1 10)) := (p.1.card, p.2.card)
  have le (S : Finset (Set.Icc 1 10)) : S.card < 11 := by
    have sub : S ⊆ allowed 0 := fun x _ =>
      Finset.mem_filter.mpr ⟨Finset.mem_univ _, x.property.1⟩
    have h := Finset.card_le_card sub
    rw [count] at h
    omega
  have bound : (pairs : Set _).MapsTo size ((Finset.range 11 ×ˢ Finset.range 11) : Finset (ℕ × ℕ)) := by
    intro p _
    simpa only [Finset.mem_coe, Finset.mem_product, Finset.mem_range, size] using And.intro (le p.1) (le p.2)
  -- After fixing both sizes the choices of the two subsets are independent.
  have fiber (i j : ℕ) : (pairs.filter fun p => size p = (i,j)) =
      (Finset.powersetCard i (allowed j)) ×ˢ (Finset.powersetCard j (allowed i)) := by
    ext ⟨S,T⟩
    simp only [pairs, size, allowed, Finset.mem_filter, Finset.mem_univ, true_and,
      Prod.mk.injEq, Finset.mem_product, Finset.mem_powersetCard, Finset.subset_iff]
    grind
  change pairs.card = 17711
  rw [Finset.card_eq_sum_card_fiberwise bound, Finset.sum_product]
  simp only [fiber, Finset.card_product, Finset.card_powersetCard, count]
  decide
