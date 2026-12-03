import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Card

/-- A dancer with the fewest partners and a dancer missing one of those partners
have incomparable partner sets. -/
theorem putnam_1965_a4 {G B : Type*} [Fintype G] [Nonempty G] [Fintype B] [Nonempty B]
    (dances : G → B → Prop)
    (h : (¬∃ b : B, ∀ g : G, dances g b) ∧ ∀ g : G, ∃ b : B, dances g b) :
    ∃ g h : G, ∃ b c : B, dances g b ∧ dances h c ∧ ¬dances h b ∧ ¬dances g c := by
  classical
  let partners (g : G) := Finset.univ.filter (dances g)
  have mem_partners (g : G) (b : B) : b ∈ partners g ↔ dances g b := by simp [partners]
  obtain ⟨g, _, hmin⟩ := Finset.univ.exists_min_image (fun g => (partners g).card)
    Finset.univ_nonempty
  obtain ⟨b, hgb⟩ := h.2 g
  obtain ⟨k, hkb⟩ : ∃ k, ¬dances k b := by
    by_contra! hall
    exact h.1 ⟨b, hall⟩
  have hnot : ¬partners k ⊆ partners g := by
    intro hsub
    have heq := Finset.eq_of_subset_of_card_le hsub (hmin k (Finset.mem_univ k))
    exact hkb ((mem_partners k b).mp (heq.symm ▸ (mem_partners g b).mpr hgb))
  obtain ⟨c, hkc, hgc⟩ := Finset.not_subset.mp hnot
  exact ⟨g, k, b, c, hgb, (mem_partners k c).mp hkc, hkb, fun h => hgc ((mem_partners g c).mpr h)⟩
