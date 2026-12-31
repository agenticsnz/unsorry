import Mathlib

open Set Filter Topology
abbrev putnam_1988_a6_solution : Prop := True

theorem putnam_1988_a6 : (∀ (F V : Type*) (_ : Field F) (_ : AddCommGroup V) (_ : Module F V) (_ : FiniteDimensional F V) (n : ℕ) (A : Module.End F V) (evecs : Set V), (n = Module.finrank F V ∧ evecs ⊆ {v : V | ∃ f : F, A.HasEigenvector f v} ∧ evecs.encard = n + 1 ∧ (∀ sevecs : Fin n → V, (Set.range sevecs ⊆ evecs ∧ (Set.range sevecs).encard = n) → LinearIndependent F sevecs)) → (∃ c : F, A = c • LinearMap.id)) ↔ putnam_1988_a6_solution := by
  classical
  refine iff_of_true ?_ trivial
  rintro F V _ _ _ _ n A S ⟨hn, hS, hc, hi⟩
  have size : S.encard = ((n+1 : ℕ):ENat) := by simpa using hc
  letI : Fintype S := (Set.finite_of_encard_eq_coe size).fintype
  have card : Fintype.card S = n+1 := by
    rw [← ENat.card_coe_set_eq, ENat.card_eq_coe_fintype_card] at size
    exact ENat.coe_inj.mp size
  let e := (Fintype.equivFinOfCardEq card).symm
  let v (i : Fin (n+1)) := (e i).val
  have hv : Function.Injective v := Subtype.val_injective.comp e.injective
  have eig (i) : ∃ μ : F, A.HasEigenvector μ (v i) := hS (e i).property
  choose μ hμ using eig
  have basis (k : Fin (n+1)) : LinearIndependent F (v ∘ k.succAbove) := by
    apply hi
    constructor
    · rintro _ ⟨i,rfl⟩
      exact (e _).property
    · have h : Function.Injective (v ∘ k.succAbove) := hv.comp (Fin.succAbove_right_injective)
      rw [← Set.image_univ, h.encard_image, Set.encard_univ, ENat.card_eq_coe_fintype_card,
        Fintype.card_fin]
  -- Deleting one position leaves an independent family. Hence a relation
  -- with a zero coefficient must vanish everywhere.
  have vanish (g : Fin (n+1) → F) (rel : ∑ i, g i • v i = 0)
      (k : Fin (n+1)) (hk : g k = 0) (j : Fin (n+1)) : g j = 0 := by
    by_cases h : j = k
    · rwa [h]
    obtain ⟨l,rfl⟩ := Fin.exists_succAbove_eq h
    rw [Fin.sum_univ_succAbove _ k, hk, zero_smul, zero_add] at rel
    exact Fintype.linearIndependent_iff.mp (basis k) (g ∘ k.succAbove) rel l
  have dep : ¬LinearIndependent F v := by
    intro h
    have b := h.fintype_card_le_finrank
    rw [Fintype.card_fin, ← hn] at b
    omega
  obtain ⟨g,rel,j,hj⟩ := Fintype.not_linearIndependent_iff.mp dep
  have nz (i) : g i ≠ 0 := fun h => hj (vanish g rel i h j)
  let D : Module.End F V := A - μ 0 • LinearMap.id
  have act (i) : D (v i) = (μ i - μ 0) • v i := by
    simp only [D, LinearMap.sub_apply, LinearMap.smul_apply, LinearMap.id_apply, sub_smul,
      (hμ i).apply_eq_smul]
  have rel' : ∑ i, (g i * (μ i - μ 0)) • v i = 0 := by
    have t := congrArg D rel
    simpa only [map_sum, map_smul, act, smul_smul, map_zero] using t
  have eq (i) : μ i - μ 0 = 0 :=
    (mul_eq_zero.mp (vanish _ rel' 0 (by simp) i)).resolve_left (nz i)
  have sp := (basis 0).span_eq_top_of_card_eq_finrank' (by rw [Fintype.card_fin, hn])
  have ker : ⊤ ≤ LinearMap.ker D := by
    rw [← sp]
    apply Submodule.span_le.mpr
    rintro _ ⟨i,rfl⟩
    change D (v ((0 : Fin (n+1)).succAbove i)) = 0
    rw [act, eq, zero_smul]
  refine ⟨μ 0, ?_⟩
  ext x
  exact sub_eq_zero.mp (show D x = 0 from ker (show x ∈ (⊤ : Submodule F V) from trivial))
