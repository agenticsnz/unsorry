import Mathlib.Algebra.Group.Hom.Instances
import Mathlib.Algebra.Group.Prod
import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.ZMod.Basic

/-- The two coordinate kernels and the diagonal cover the Klein four-group. -/
theorem exists_three_proper_subgroups_cover_univ :
    ∃ H : Fin 3 → Subgroup (Multiplicative (ZMod 2 × ZMod 2)),
      (∀ i, H i < ⊤) ∧ ⋃ i, (H i : Set (Multiplicative (ZMod 2 × ZMod 2))) = Set.univ := by
  let x := AddMonoidHom.fst (ZMod 2) (ZMod 2)
  let y := AddMonoidHom.snd (ZMod 2) (ZMod 2)
  let f : Fin 3 → (ZMod 2 × ZMod 2 →+ ZMod 2) := ![x, y, x + y]
  have proper : ∀ i, ∃ p : ZMod 2 × ZMod 2, f i p ≠ 0 := by
    dsimp only [f, x, y]
    decide
  have cover : ∀ p : ZMod 2 × ZMod 2, ∃ i, f i p = 0 := by
    dsimp only [f, x, y]
    decide
  refine ⟨fun i => (f i).ker.toSubgroup, ?_, Set.iUnion_eq_univ_iff.mpr ?_⟩
  · intro i
    apply lt_top_iff_ne_top.mpr
    intro h
    obtain ⟨p, hp⟩ := proper i
    apply hp
    change Multiplicative.ofAdd p ∈ (f i).ker.toSubgroup
    exact h.ge (Subgroup.mem_top _)
  · intro g
    obtain ⟨i, hi⟩ := cover g.toAdd
    exact ⟨i, hi⟩
