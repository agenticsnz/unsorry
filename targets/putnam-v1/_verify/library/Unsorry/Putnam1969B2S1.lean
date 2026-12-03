import Mathlib.Algebra.Group.Subgroup.Lattice

/-- Two proper subgroups cannot cover the whole group. -/
theorem subgroup_union_two_proper_lt_top {G : Type*} [Group G] (H K : Subgroup G)
    (hH : H < ⊤) (hK : K < ⊤) : (H : Set G) ∪ (K : Set G) < ⊤ := by
  refine lt_of_le_not_ge le_top fun h => ?_
  have cover : ((⊤ : Subgroup G) : Set G) ⊆ (H : Set G) ∪ K := h
  exact (SubgroupClass.subset_union.mp cover).elim hH.not_ge hK.not_ge
