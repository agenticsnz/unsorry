import Mathlib

open Topology Filter

theorem putnam_2000_b1 (N : ℕ)
(a b c : Fin N → ℤ)
(Nge1 : N ≥ 1)
(hodd : ∀ j : Fin N, Odd (a j) ∨ Odd (b j) ∨ Odd (c j))
: (∃ r s t : ℤ, {j : Fin N | Odd (r * a j + s * b j + t * c j)}.ncard ≥ (4 * N : ℝ) / 7) := by
  classical
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show N ≠ 0 by omega)
  let w : Fin 7 → ℤ × ℤ × ℤ := ![(1,0,0), (0,1,0), (0,0,1),
    (1,1,0), (1,0,1), (0,1,1), (1,1,1)]
  let P (i : Fin 7) (j : Fin (m + 1)) :=
    Odd ((w i).1 * a j + (w i).2.1 * b j + (w i).2.2 * c j)
  let F (i : Fin 7) := Finset.univ.filter (P i)
  have h (j : Fin (m + 1)) : (∑ i, if P i j then (1 : ℕ) else 0) = 4 := by
    have hj := hodd j
    simp only [P, w, Fin.sum_univ_succ, Matrix.cons_val_zero, Matrix.cons_val_succ,
      Fin.sum_univ_zero, zero_mul, one_mul, add_zero, Int.odd_add,
      ← Int.not_odd_iff_even]
    by_cases ha : Odd (a j) <;> by_cases hb : Odd (b j) <;> by_cases hc : Odd (c j) <;>
      simp [ha, hb, hc] at hj ⊢
  have ht : ∑ i, (F i).card = (m + 1) * 4 := by
    unfold F
    simp_rw [Finset.card_filter]
    rw [Finset.sum_comm]
    simp [h]
  obtain ⟨i, _, hi⟩ := Finset.univ.exists_max_image (fun i => (F i).card) Finset.univ_nonempty
  have hle := Finset.sum_le_card_nsmul Finset.univ (fun i => (F i).card) (F i).card hi
  rw [ht, Finset.card_univ, Fintype.card_fin, smul_eq_mul] at hle
  refine ⟨(w i).1, (w i).2.1, (w i).2.2, ?_⟩
  have he : {j | P i j} = (F i : Set (Fin (m + 1))) := by ext; simp [F]
  change (4 * (↑(m + 1 : ℕ) : ℝ)) / 7 ≤ ({j | P i j}.ncard : ℝ)
  rw [he, Set.ncard_coe_finset, div_le_iff₀ (by norm_num)]
  exact_mod_cast (show 4 * (m + 1) ≤ (F i).card * 7 by omega)
