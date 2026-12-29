import Mathlib

open Nat Metric
open scoped InnerProductSpace

theorem putnam_2002_a2 (unit_sphere : Set (EuclideanSpace ℝ (Fin 3)))
(hsphere : unit_sphere = sphere 0 1)
(hemi : EuclideanSpace ℝ (Fin 3) → Set (EuclideanSpace ℝ (Fin 3)))
(hhemi : hemi = fun V ↦ {P : EuclideanSpace ℝ (Fin 3) | ⟪P, V⟫_ℝ ≥ 0})
: (∀ (S : Set (EuclideanSpace ℝ (Fin 3))), S ⊆ unit_sphere ∧ S.encard = 5 → ∃ V : EuclideanSpace ℝ (Fin 3), V ≠ 0 ∧ (S ∩ hemi V).encard ≥ 4) := by
  classical
  subst unit_sphere
  rintro S ⟨_, hS⟩
  obtain ⟨P, Q, hPQ, hsub⟩ := Set.nontrivial_iff_pair_subset.mp
    (Set.one_lt_encard_iff_nontrivial.mp (show 1 < S.encard by rw [hS]; norm_num))
  let K := Submodule.span ℝ ({P, Q} : Set (EuclideanSpace ℝ (Fin 3)))
  have hdim : Module.finrank ℝ K ≤ 2 := by
    refine (finrank_span_le_card _).trans ?_
    simp [hPQ]
  have hk : Kᗮ ≠ ⊥ := by
    intro h
    have e := K.finrank_add_finrank_orthogonal
    rw [h, finrank_euclideanSpace_fin] at e
    simp at e
    omega
  obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hk
  let A := S ∩ hemi v
  let B := S ∩ hemi (-v)
  have hu : S ⊆ A ∪ B := by
    intro x hx
    rcases le_total 0 ⟪x, v⟫_ℝ with h | h
    · exact Or.inl ⟨hx, by rw [hhemi]; exact h⟩
    · exact Or.inr ⟨hx, by simp [hhemi, inner_neg_right, h]⟩
  have hi : ({P, Q} : Set _) ⊆ A ∩ B := by
    intro x hx
    have hx0 := (K.mem_orthogonal v).mp hv x (Submodule.subset_span hx)
    exact ⟨⟨hsub hx, by simp [hhemi, hx0]⟩, ⟨hsub hx, by simp [hhemi, inner_neg_right, hx0]⟩⟩
  have ht := add_le_add (Set.encard_mono hu) (Set.encard_mono hi)
  rw [hS, Set.encard_pair hPQ, Set.encard_union_add_encard_inter] at ht
  by_cases ha : 4 ≤ A.encard
  · exact ⟨v, hv0, ha⟩
  refine ⟨-v, neg_ne_zero.mpr hv0, ?_⟩
  change 4 ≤ B.encard
  by_contra! hb
  have bound {m : ℕ∞} (h : m < 4) : m ≤ 3 :=
    (ENat.lt_add_one_iff (by norm_num : (3 : ℕ∞) ≠ ⊤)).mp h
  have hbad := ht.trans (add_le_add (bound (lt_of_not_ge ha)) (bound hb))
  norm_num at hbad
