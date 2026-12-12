import Mathlib.Analysis.Convex.Caratheodory
import Mathlib.Analysis.Convex.Join
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Tactic.FinCases

-- In dimension at most three, group the at most four points supplied by
-- Carathéodory into two pairs, repeating vertices if necessary.
private theorem hull_by_two_joins {d : ℕ} (hd : d ≤ 3) (s : Set (Fin d → ℝ)) :
    convexHull ℝ s ⊆ convexJoin ℝ (convexJoin ℝ s s) (convexJoin ℝ s s) := by
  classical
  intro x hx
  let t := Caratheodory.minCardFinsetOfMemConvexHull hx
  have hsub : (t : Set (Fin d → ℝ)) ⊆ s :=
    Caratheodory.minCardFinsetOfMemConvexHull_subseteq hx
  have hi := Caratheodory.affineIndependent_minCardFinsetOfMemConvexHull hx
  have hc : Fintype.card t ≤ Fintype.card (Fin 4) := by
    refine hi.card_le_finrank_succ.trans ((Nat.add_le_add_right
      (Submodule.finrank_le _) 1).trans ?_)
    rw [Module.finrank_pi, Fintype.card_fin, Fintype.card_fin]
    exact Nat.succ_le_succ hd
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le hc
  obtain ⟨a, ha⟩ := Caratheodory.minCardFinsetOfMemConvexHull_nonempty hx
  letI : Nonempty t := ⟨⟨a, ha⟩⟩
  let p : Fin 4 → Fin d → ℝ := fun i => (Function.invFun e i).val
  have hp (i : Fin 4) : p i ∈ s := hsub (Function.invFun e i).property
  have cover : (t : Set (Fin d → ℝ)) ⊆ {p 0, p 1} ∪ {p 2, p 3} := by
    intro y hy
    obtain ⟨i, hi'⟩ := Function.invFun_surjective e.injective (⟨y, hy⟩ : t)
    have he : p i = y := congrArg Subtype.val hi'
    rw [← he]
    fin_cases i <;> simp
  have hx' := convexHull_mono (𝕜 := ℝ) cover
    (Caratheodory.mem_minCardFinsetOfMemConvexHull hx)
  rw [convexHull_union (Set.insert_nonempty _ _) (Set.insert_nonempty _ _),
    convexHull_pair, convexHull_pair] at hx'
  exact convexJoin_mono (segment_subset_convexJoin (hp 0) (hp 1))
    (segment_subset_convexJoin (hp 2) (hp 3)) hx'

theorem putnam_1963_b6 (d : ℕ)
    (S : Set (Fin d → ℝ) → Set (Fin d → ℝ))
    (hS : S = fun A : Set (Fin d → ℝ) => ⋃ p ∈ A, ⋃ q ∈ A, segment ℝ p q)
    (A : ℕ → Set (Fin d → ℝ))
    (ddim : 1 ≤ d ∧ d ≤ 3)
    (hA0 : Nonempty (A 0))
    (hAn : ∀ n ≥ 1, A n = S (A (n - 1))) :
    ∀ n ≥ 2, A n = A (n + 1) := by
  have step (n : ℕ) : A (n + 1) = convexJoin ℝ (A n) (A n) := by
    rw [hAn (n + 1) (Nat.succ_pos n), hS, Nat.add_sub_cancel]
    rfl
  have hne : (A 0).Nonempty := Set.nonempty_coe_sort.mp hA0
  have hc := convex_convexHull ℝ (A 0)
  have stable (n : ℕ) (hn : 2 ≤ n) : A n = convexHull ℝ (A 0) := by
    induction n, hn using Nat.le_induction with
    | base =>
      rw [step 1, step 0]
      have h1 := convexJoin_subset (subset_convexHull ℝ (A 0)) (subset_convexHull ℝ (A 0)) hc
      exact (convexJoin_subset h1 h1 hc).antisymm (hull_by_two_joins ddim.2 (A 0))
    | succ n _ ih =>
      rw [step n, ih]
      exact (convexJoin_subset (Set.Subset.refl _) (Set.Subset.refl _) hc).antisymm
        (subset_convexJoin_left hne.convexHull)
  intro n hn
  exact (stable n hn).trans (stable (n + 1) (Nat.le_succ_of_le hn)).symm
