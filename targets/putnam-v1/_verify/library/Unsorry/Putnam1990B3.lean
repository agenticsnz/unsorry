import Mathlib

open Filter Topology Nat

theorem putnam_1990_b3 (S : Set (Matrix (Fin 2) (Fin 2) ℕ))
(hS : ∀ A ∈ S, ∀ i j : Fin 2, (∃ x : ℤ, A i j = x ^ 2) ∧ A i j ≤ 200)
: (S.encard > 50387) → (∃ A ∈ S, ∃ B ∈ S, A ≠ B ∧ A * B = B * A) := by
  intro hs
  by_contra! bad
  let make (f : Fin 2 → Fin 2 → Fin 15) : Matrix (Fin 2) (Fin 2) ℕ :=
    Matrix.of (fun i j => (f i j).val ^ 2)
  have small : S ⊆ Set.range make := by
    intro A hA
    have bound (i j) : Nat.sqrt (A i j) < 15 :=
      Nat.sqrt_lt'.mpr (by have := (hS A hA i j).2; omega)
    refine ⟨fun i j => ⟨Nat.sqrt (A i j), bound i j⟩, ?_⟩
    ext i j
    obtain ⟨z, hz⟩ := (hS A hA i j).1
    change Nat.sqrt (A i j) ^ 2 = A i j
    rw [sq, ← Nat.exists_mul_self]
    exact ⟨z.natAbs, by simpa [sq, Int.natAbs_mul] using (congrArg Int.natAbs hz).symm⟩
  -- The 225 diagonal matrices commute pairwise. So do the 15 translates
  -- of a fixed off-diagonal matrix by square multiples of the identity.
  let D (p : Fin 15 × Fin 15) := make !![p.1, 0; 0, p.2]
  let F (i : Fin 15) := make !![i, 1; 0, i]
  have sqinj (i j : Fin 15) (e : i.val ^ 2 = j.val ^ 2) : i = j :=
    Fin.ext ((Nat.pow_left_injective (by decide : (2 : ℕ) ≠ 0)) e)
  have di : Function.Injective D := by
    intro p q e
    exact Prod.ext (sqinj _ _ (congrArg (fun A : Matrix (Fin 2) (Fin 2) ℕ => A 0 0) e))
      (sqinj _ _ (congrArg (fun A : Matrix (Fin 2) (Fin 2) ℕ => A 1 1) e))
  have fi : Function.Injective F := by
    intro i j e
    exact sqinj _ _ (congrArg (fun A : Matrix (Fin 2) (Fin 2) ℕ => A 0 0) e)
  have dc (p q) : D p * D q = D q * D p := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [D, make, Matrix.mul_apply, Fin.sum_univ_two, mul_comm]
  have fc (p q) : F p * F q = F q * F p := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [F, make, Matrix.mul_apply, Fin.sum_univ_two, mul_comm, add_comm]
  have dis : Disjoint (Set.range D) (Set.range F) := by
    rw [Set.disjoint_left]
    rintro _ ⟨p, rfl⟩ ⟨q, he⟩
    have he' : (1 : ℕ) ^ 2 = 0 ^ 2 := congrArg (fun A : Matrix (Fin 2) (Fin 2) ℕ => A 0 1) he
    norm_num at he'
  have one {α : Type} (f : α → Matrix (Fin 2) (Fin 2) ℕ) (comm : ∀ p q, f p * f q = f q * f p) :
      (S ∩ Set.range f).encard ≤ 1 := by
    apply Set.encard_le_one_iff.mpr
    rintro _ _ ⟨hp, p, rfl⟩ ⟨hq, q, rfl⟩
    by_contra hn
    exact bad _ hp _ hq hn (comm p q)
  let W := Set.range D ∪ Set.range F
  have inter : (S ∩ W).encard ≤ 1 + 1 := by
    unfold W
    rw [Set.inter_union_distrib_left]
    exact (Set.encard_union_le _ _).trans (add_le_add (one D dc) (one F fc))
  have cardW : W.encard = 240 := by
    unfold W
    rw [Set.encard_union_eq dis, ← Set.image_univ, ← Set.image_univ (f := F),
      di.encard_image, fi.encard_image]
    simp only [Set.encard_eq_coe_toFinset_card, Set.toFinset_univ, Finset.card_univ,
      Fintype.card_prod, Fintype.card_fin]
    norm_num
  have upper : (S ∪ W).encard ≤ 50625 := by
    have sub : S ∪ W ⊆ Set.range make := by
      rintro A (ha | ⟨p, rfl⟩ | ⟨q, rfl⟩)
      · exact small ha
      · exact ⟨!![p.1, 0; 0, p.2], rfl⟩
      · exact ⟨!![q, 1; 0, q], rfl⟩
    apply (Set.encard_le_encard sub).trans
    rw [← Set.image_univ]
    apply (Set.encard_image_le _ _).trans
    simp only [Set.encard_eq_coe_toFinset_card, Set.toFinset_univ, Finset.card_univ,
      Fintype.card_fun, Fintype.card_fin]
    norm_num
  have bound := add_le_add upper inter
  rw [Set.encard_union_add_encard_inter, cardW] at bound
  have hlt : (50387 : ℕ∞) + 240 < S.encard + 240 :=
    (ENat.add_lt_add_iff_right (by norm_num : (240 : ℕ∞) ≠ ⊤)).mpr hs
  exact (not_lt_of_ge bound) (by convert hlt using 1)
