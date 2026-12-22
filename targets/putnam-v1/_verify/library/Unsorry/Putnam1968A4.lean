import Mathlib

open Finset

theorem putnam_1968_a4 (n : ℕ)
(S : Fin n → (EuclideanSpace ℝ (Fin 3)))
(hS : ∀ i : Fin n, dist 0 (S i) = 1)
: ∑ i : Fin n, ∑ j : Fin n, (if i < j then (dist (S i) (S j))^2 else (0 : ℝ)) ≤ n^2 := by
  have hnorm : ∀ i : Fin n, ‖S i‖ = 1 := by
    intro i
    have h := hS i
    rwa [dist_zero_left] at h
  have hdist_sq : ∀ i j : Fin n, (dist (S i) (S j)) ^ 2 = 2 - 2 * inner ℝ (S i) (S j) := by
    intro i j
    rw [dist_eq_norm, norm_sub_sq_real, hnorm i, hnorm j]
    ring
  have hfull : ∑ i : Fin n, ∑ j : Fin n, (dist (S i) (S j)) ^ 2 =
      2 * (n : ℝ) ^ 2 - 2 * ‖∑ i : Fin n, S i‖ ^ 2 := by
    simp_rw [hdist_sq, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, ← Finset.mul_sum]
    have hinner : ∑ i : Fin n, ∑ j : Fin n, inner ℝ (S i) (S j) = ‖∑ i : Fin n, S i‖ ^ 2 := by
      rw [← real_inner_self_eq_norm_sq, sum_inner]
      simp_rw [inner_sum]
    rw [hinner]
    ring
  have hsym : ∑ i : Fin n, ∑ j : Fin n, (if j < i then (dist (S i) (S j)) ^ 2 else (0 : ℝ)) =
      ∑ i : Fin n, ∑ j : Fin n, (if i < j then (dist (S i) (S j)) ^ 2 else (0 : ℝ)) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [dist_comm]
  have hsplit : ∑ i : Fin n, ∑ j : Fin n, (dist (S i) (S j)) ^ 2 =
      ∑ i : Fin n, ∑ j : Fin n, (if i < j then (dist (S i) (S j)) ^ 2 else (0 : ℝ)) +
      ∑ i : Fin n, ∑ j : Fin n, (if j < i then (dist (S i) (S j)) ^ 2 else (0 : ℝ)) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rcases lt_trichotomy i j with hlt | rfl | hgt
    · have h1 : ¬ (j < i) := not_lt.mpr hlt.le
      simp [hlt, h1]
    · simp
    · have h1 : ¬ (i < j) := not_lt.mpr hgt.le
      simp [hgt, h1]
  have hnn : 0 ≤ ‖∑ i : Fin n, S i‖ ^ 2 := sq_nonneg _
  linarith
