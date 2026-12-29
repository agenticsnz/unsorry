import Mathlib

open Polynomial Real

private lemma polynomial_primitives (m : ℕ) (p : ℝ[X]) (hm : p.natDegree ≤ m) :
    ∃ q : ℝ[X], q + derivative (derivative q) = p := by
  induction m generalizing p with
  | zero =>
    refine ⟨p, ?_⟩
    simp [derivative_of_natDegree_zero (Nat.eq_zero_of_le_zero hm)]
  | succ m ih =>
    have deg : (derivative (derivative p)).natDegree ≤ m := by
      have a := natDegree_derivative_le p
      have b := natDegree_derivative_le (derivative p)
      omega
    obtain ⟨r, hr⟩ := ih _ deg
    refine ⟨p - r, ?_⟩
    rw [map_sub, map_sub, ← hr]
    ring

private lemma radial_nonconstant (q : ℝ[X]) (hq : q.natDegree ≠ 0) (c : ℝ) :
    q^2 + (derivative q)^2 - C c ≠ 0 := by
  apply sub_ne_zero.mpr
  intro he
  have hlt : ((derivative q)^2).natDegree < (q^2).natDegree := by
    rw [natDegree_pow, natDegree_pow]
    have := natDegree_derivative_lt hq
    omega
  have eq := congrArg natDegree he
  rw [natDegree_add_eq_left_of_natDegree_lt hlt, natDegree_C, natDegree_pow] at eq
  omega

theorem putnam_1980_a5 (P : Polynomial ℝ)
    (Pnonconst : P.degree > 0) :
    Set.Finite {x : ℝ |
      0 = (∫ t in (0)..x, P.eval t * Real.sin t) ∧
      0 = (∫ t in (0)..x, P.eval t * Real.cos t)} := by
  obtain ⟨q, hq⟩ := polynomial_primitives P.natDegree P le_rfl
  have pos : 0 < P.natDegree := natDegree_pos_iff_degree_pos.mpr Pnonconst
  have hn : q.natDegree ≠ 0 := by
    intro hz
    rw [← hq, derivative_of_natDegree_zero hz, map_zero, add_zero, hz] at pos
    exact lt_irrefl _ pos
  let A (x : ℝ) := (derivative q).eval x * sin x - q.eval x * cos x
  let B (x : ℝ) := (derivative q).eval x * cos x + q.eval x * sin x
  have da (x : ℝ) : HasDerivAt A (P.eval x * sin x) x := by
    have d := (((derivative q).hasDerivAt x).fun_mul (Real.hasDerivAt_sin x)).fun_sub
      ((q.hasDerivAt x).fun_mul (Real.hasDerivAt_cos x))
    convert d using 1
    rw [← hq, eval_add]
    ring
  have db (x : ℝ) : HasDerivAt B (P.eval x * cos x) x := by
    have d := (((derivative q).hasDerivAt x).fun_mul (Real.hasDerivAt_cos x)).fun_add
      ((q.hasDerivAt x).fun_mul (Real.hasDerivAt_sin x))
    convert d using 1
    rw [← hq, eval_add]
    ring
  have identity (x : ℝ) :
      q.eval x ^ 2 + (derivative q).eval x ^ 2 = A x ^ 2 + B x ^ 2 := by
    unfold A B
    linear_combination -(q.eval x ^ 2 + (derivative q).eval x ^ 2) * sin_sq_add_cos_sq x
  apply (finite_setOf_isRoot (radial_nonconstant q hn (A 0 ^ 2 + B 0 ^ 2))).subset
  rintro x ⟨ha, hb⟩
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun y _ => da y)
    ((P.continuous.mul continuous_sin).intervalIntegrable _ _)] at ha
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun y _ => db y)
    ((P.continuous.mul continuous_cos).intervalIntegrable _ _)] at hb
  show eval x _ = 0
  rw [eval_sub, eval_add, eval_pow, eval_pow, eval_C, identity,
    sub_eq_zero.mp ha.symm, sub_eq_zero.mp hb.symm, sub_self]
