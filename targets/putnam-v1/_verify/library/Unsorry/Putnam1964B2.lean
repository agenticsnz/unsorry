import Mathlib.Combinatorics.SetFamily.Intersecting
import Mathlib.Data.Fintype.Powerset

/-- A maximal intersecting family contains precisely half of all subsets. -/
theorem putnam_1964_b2 (S : Type*) [Fintype S] [Nonempty S]
    (P : Finset (Set S))
    (hPP : ∀ T ∈ P, ∀ U ∈ P, T ∩ U ≠ ∅)
    (hPS : ¬∃ T : Set S, T ∉ P ∧ (∀ U ∈ P, T ∩ U ≠ ∅)) :
    (P.card = 2 ^ (Fintype.card S - 1)) := by
  classical
  have hp : (P : Set (Set S)).Intersecting := by
    intro T hT U hU hdisj
    exact hPP T hT U hU (Set.disjoint_iff_inter_eq_empty.mp hdisj)
  have hcard := hp.is_max_iff_card_eq.mp (by
    intro Q hQ hPQ
    apply Finset.Subset.antisymm hPQ
    intro T hT
    by_contra houtside
    exact hPS ⟨T, houtside, fun U hU hTU =>
      hQ hT (hPQ hU) (Set.disjoint_iff_inter_eq_empty.mpr hTU)⟩)
  rw [Fintype.card_set] at hcard
  obtain ⟨k, hk⟩ := Nat.exists_eq_succ_of_ne_zero (Fintype.card_ne_zero (α := S))
  rw [hk, pow_succ] at hcard
  rw [hk, Nat.succ_sub_one]
  omega
