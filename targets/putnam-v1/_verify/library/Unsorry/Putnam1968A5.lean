import Mathlib

open Finset Polynomial
abbrev putnam_1968_a5_solution : ℝ := 8

theorem putnam_1968_a5 (V : Set ℝ[X])
(V_def : V = {P : ℝ[X] | P.degree = 2 ∧ ∀ x ∈ Set.Icc 0 1, |P.eval x| ≤ 1})
: sSup {|(derivative P).eval 0| | P ∈ V} = putnam_1968_a5_solution := by
  subst V_def
  apply IsGreatest.csSup_eq
  constructor
  · refine ⟨8 * X ^ 2 - 8 * X + 1, ⟨?_, ?_⟩, ?_⟩
    · compute_degree!
    · intro x hx
      simp only [Set.mem_Icc] at hx
      simp only [eval_add, eval_sub, eval_mul, eval_pow, eval_X, eval_ofNat, eval_one]
      rw [abs_le]
      constructor
      · nlinarith only [sq_nonneg (2 * x - 1)]
      · nlinarith only [hx.1, hx.2]
    · have hd : derivative (8 * X ^ 2 - 8 * X + 1 : ℝ[X]) = 16 * X - 8 := by
        simp [derivative_add, derivative_sub, derivative_mul, derivative_pow, map_ofNat]
        ring
      rw [hd]
      norm_num
  · rintro y ⟨P, ⟨hdeg, hbound⟩, rfl⟩
    have hnatdeg : P.natDegree = 2 := natDegree_eq_of_degree_eq_some hdeg
    have hP_eq : P = C (P.coeff 0) + C (P.coeff 1) * X + C (P.coeff 2) * X ^ 2 := by
      have h := P.as_sum_range_C_mul_X_pow
      rw [hnatdeg] at h
      simpa [Finset.sum_range_succ, pow_zero, pow_one, mul_one] using h
    have heval : ∀ x : ℝ, P.eval x = P.coeff 2 * x ^ 2 + P.coeff 1 * x + P.coeff 0 := by
      intro x
      conv_lhs => rw [hP_eq]
      simp [eval_add, eval_mul, eval_pow, eval_C, eval_X]
      ring
    have hderiv0 : (derivative P).eval 0 = P.coeff 1 := by
      conv_lhs => rw [hP_eq]
      simp [derivative_add, derivative_mul, derivative_C, derivative_X, derivative_pow]
    rw [hderiv0]
    have hident : P.coeff 1 =
        -3 * P.eval 0 + 4 * P.eval (1 / 2) - P.eval 1 := by
      rw [heval 0, heval (1 / 2), heval 1]
      ring
    have h0 : |P.eval 0| ≤ 1 := hbound 0 ⟨by norm_num, by norm_num⟩
    have hhalf : |P.eval (1 / 2)| ≤ 1 := hbound (1 / 2) ⟨by norm_num, by norm_num⟩
    have h1 : |P.eval 1| ≤ 1 := hbound 1 ⟨by norm_num, by norm_num⟩
    rw [hident]
    show |-3 * P.eval 0 + 4 * P.eval (1 / 2) - P.eval 1| ≤ 8
    rw [abs_le] at h0 hhalf h1 ⊢
    constructor <;> linarith
