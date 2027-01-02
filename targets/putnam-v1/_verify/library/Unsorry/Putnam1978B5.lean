import Mathlib

open Set Real Filter Topology Polynomial
noncomputable abbrev putnam_1978_b5_solution : Polynomial ℝ := 4 * X ^ 4 - 4 * X ^ 2 + 1

theorem putnam_1978_b5 (S : Set (Polynomial ℝ))
(hS : S = {p : Polynomial ℝ | p.degree = 4 ∧ ∀ x ∈ Icc (-1) 1, p.eval x ∈ Icc 0 1})
: (putnam_1978_b5_solution ∈ S ∧ (∀ p ∈ S, p.coeff 4 ≤ putnam_1978_b5_solution.coeff 4)) := by
  rw [hS]
  have hc : putnam_1978_b5_solution.coeff 4 = 4 := by
    norm_num [putnam_1978_b5_solution, coeff_mul_X_pow', coeff_one]
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · unfold putnam_1978_b5_solution
    compute_degree!
  · intro x hx
    have hb : 0 ≤ 1 - x ^ 2 := by
      nlinarith [mul_nonneg (sub_nonneg.mpr hx.2) (sub_nonneg.mpr hx.1)]
    simp only [putnam_1978_b5_solution, eval_add, eval_sub, eval_mul, eval_pow, eval_X,
      eval_ofNat, eval_one, mem_Icc]
    constructor
    · nlinarith [sq_nonneg (2 * x ^ 2 - 1)]
    · nlinarith [mul_nonneg (sq_nonneg x) hb]
  · rintro p ⟨hd,hp⟩
    rw [hc]
    have hdeg : p.natDegree = 4 := natDegree_eq_of_degree_eq_some hd
    -- Pair opposite inputs to cancel all the odd powers.
    have pair (x : ℝ) : p.eval x + p.eval (-x) =
        2 * (p.coeff 0 + p.coeff 2 * x^2 + p.coeff 4 * (x^2)^2) := by
      rw [eval_eq_sum_range, eval_eq_sum_range, hdeg]
      simp only [Finset.sum_range_succ, Finset.sum_range_zero]
      ring
    let a : ℝ := √(1 / 2)
    have ha : a ^ 2 = 1 / 2 := Real.sq_sqrt (by norm_num)
    have ha' : a ∈ Icc (-1) 1 := by constructor <;> nlinarith
    have hna : -a ∈ Icc (-1) 1 := by constructor <;> nlinarith
    have mid := pair a
    rw [ha] at mid
    have h0 := pair 0
    rw [neg_zero] at h0
    linarith only [mid, pair 1, h0, (hp 0 (by norm_num)).2, (hp 1 (by norm_num)).2,
      (hp (-1) (by norm_num)).2, (hp a ha').1, (hp (-a) hna).1]
