import Mathlib

open Topology Filter Set Polynomial Function
abbrev putnam_1981_b4_solution : Prop := False

theorem putnam_1981_b4 (VAB : Set (Matrix (Fin 5) (Fin 7) ℝ) → Prop)
    (Vrank : Set (Matrix (Fin 5) (Fin 7) ℝ) → ℕ → Prop)
    (hVAB : ∀ V, VAB V = (∀ A ∈ V, ∀ B ∈ V, ∀ r s : ℝ, r • A + s • B ∈ V))
    (hVrank : ∀ V k, Vrank V k = ∃ A ∈ V, A.rank = k) :
    putnam_1981_b4_solution ↔
    (∀ V,
      VAB V → Vrank V 0 → Vrank V 1 →
      Vrank V 2 → Vrank V 4 → Vrank V 5 →
    Vrank V 3) := by
  classical
  let M (a b c : ℝ) : Matrix (Fin 5) (Fin 7) ℝ := fun i j =>
    if i.val = j.val then (if i.val = 4 then b else a)
    else if i.val = 0 ∧ j.val = 5 then c else 0
  let V := {X | ∃ a b c, X = M a b c}
  have closed : VAB V := by
    rw [hVAB]
    rintro _ ⟨a,b,c,rfl⟩ _ ⟨a',b',c',rfl⟩ r s
    refine ⟨r*a+s*a', r*b+s*b', r*c+s*c', ?_⟩
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, M]
    split_ifs <;> simp
  -- The five rows have disjoint supports, so the Gram matrix is diagonal.
  have gram (a b c : ℝ) : M a b c * (M a b c).transpose =
      Matrix.diagonal ![a^2+c^2, a^2, a^2, a^2, b^2] := by
    ext i j
    rw [Matrix.mul_apply, Matrix.diagonal_apply]
    fin_cases i <;> fin_cases j <;>
      norm_num [Fin.sum_univ_succ, Matrix.transpose_apply, M, sq]
  have rank (a b c : ℝ) : (M a b c).rank =
      (if a^2+c^2 ≠ 0 then 1 else 0) + (if a ≠ 0 then 3 else 0) +
      (if b ≠ 0 then 1 else 0) := by
    rw [← Matrix.rank_self_mul_transpose, gram, Matrix.rank_diagonal,
      Fintype.card_subtype, Finset.card_filter]
    simp [Fin.sum_univ_succ]
    split_ifs <;> omega
  have witnesses (a b c : ℝ) : Vrank V (M a b c).rank := by
    rw [hVrank]
    exact ⟨_,⟨a,b,c,rfl⟩,rfl⟩
  refine iff_of_false id ?_
  intro h
  have r0 : Vrank V 0 := by simpa [rank] using witnesses 0 0 0
  have r1 : Vrank V 1 := by simpa [rank] using witnesses 0 1 0
  have r2 : Vrank V 2 := by simpa [rank] using witnesses 0 1 1
  have r4 : Vrank V 4 := by simpa [rank] using witnesses 1 0 0
  have r5 : Vrank V 5 := by simpa [rank] using witnesses 1 1 0
  have r3 := h V closed r0 r1 r2 r4 r5
  rw [hVrank] at r3
  obtain ⟨_,⟨a,b,c,rfl⟩,e⟩ := r3
  rw [rank] at e
  by_cases ha : a = 0
  · simp only [ha,ne_eq,not_true_eq_false, if_false] at e
    split_ifs at e <;> omega
  · have hn : a^2+c^2 ≠ 0 := by positivity
    simp only [if_pos hn, if_pos ha] at e
    split_ifs at e <;> omega
