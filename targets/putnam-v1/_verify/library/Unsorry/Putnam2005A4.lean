import Mathlib

open Nat Set

theorem putnam_2005_a4 (n : ℕ)
(H : Matrix (Fin n) (Fin n) ℝ)
(a b : ℕ)
(S : Matrix (Fin a) (Fin b) ℝ)
(npos : n ≥ 1)
(Hentries : ∀ i j : Fin n, H i j = 1 ∨ H i j = -1)
(Hortho : H.HasOrthogonalRows)
(hab : 1 ≤ a ∧ a ≤ n ∧ 1 ≤ b ∧ b ≤ n)
(Ssub : ∃ (rri : Fin a → Fin n) (cri : Fin b → Fin n), rri.Injective ∧ cri.Injective ∧ S = H.submatrix rri cri)
(Sentries : ∀ (i : Fin a) (j : Fin b), S i j = 1)
: a * b ≤ n := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt npos)
  let n := m + 1
  obtain ⟨r, c, hr, hc, rfl⟩ := Ssub
  let v : Fin n → ℝ := ∑ i : Fin a, H (r i)
  have cross (i k : Fin a) :
      dotProduct (H (r i)) (H (r k)) = if i = k then (n : ℝ) else 0 := by
    split
    · next h =>
        subst k
        unfold dotProduct
        calc
          _ = ∑ _ : Fin n, (1 : ℝ) := by
            refine Finset.sum_congr rfl fun j _ => ?_
            rcases Hentries (r i) j with e | e <;> simp [e]
          _ = _ := by simp
    · next h => exact Hortho (hr.ne h)
  have total : ∑ j : Fin n, v j ^ 2 = (a : ℝ) * n := by
    simp only [sq]
    change dotProduct v v = _
    simp [v, sum_dotProduct, dotProduct_sum, cross]
  have entry (i : Fin a) (j : Fin b) : H (r i) (c j) = 1 := Sentries i j
  have col (j : Fin b) : v (c j) = a := by simp [v, Finset.sum_apply, entry]
  have part : ∑ j ∈ Finset.univ.image c, v j ^ 2 = (b : ℝ) * a ^ 2 := by
    rw [Finset.sum_image hc.injOn]
    simp [col]
  have bound : ∑ j ∈ Finset.univ.image c, v j ^ 2 ≤ ∑ j : Fin n, v j ^ 2 :=
    Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) (fun _ _ _ => sq_nonneg _)
  rw [part, total] at bound
  have ha : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a from hab.1)
  have le : (a : ℝ) * b ≤ n := by
    apply le_of_mul_le_mul_left _ ha
    linarith
  exact_mod_cast le
