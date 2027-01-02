import Mathlib

section

open Polynomial

-- Along each line through the origin only the coefficient of the square is needed.
private lemma interpolate87 (c y z : ℂ) (i j : ℕ) :
    ((C (c * y ^ i * z ^ j) * X ^ (i+j)).coeff 2) =
      y ^ 2 * ((C (c * 1 ^ i * 0 ^ j) * X ^ (i+j)).coeff 2) +
      z ^ 2 * ((C (c * 0 ^ i * 1 ^ j) * X ^ (i+j)).coeff 2) +
      y * z * (((C (c * (-1) ^ i * (-1) ^ j) * X ^ (i+j)).coeff 2) -
        ((C (c * 1 ^ i * 0 ^ j) * X ^ (i+j)).coeff 2) -
        ((C (c * 0 ^ i * 1 ^ j) * X ^ (i+j)).coeff 2)) := by
  simp only [coeff_C_mul_X_pow]
  split
  · have : i ≤ 2 := by omega
    interval_cases i
    · obtain rfl : j = 2 := by omega
      ring
    · obtain rfl : j = 1 := by omega
      ring
    · obtain rfl : j = 0 := by omega
      ring
  · ring

private lemma norm87 (u v : ℂ) (hu : ‖u‖ = 10) (h : 5 * u ^ 2 + 6 * v ^ 2 - 7 * u * v = 0) :
    ‖v‖ = 5 / 3 * Real.sqrt 30 := by
  have hu' : u ≠ 0 := norm_ne_zero_iff.mp (by rw [hu]; norm_num)
  let z := v / u
  have hz : 5 + 6 * z ^ 2 - 7 * z = 0 := by
    unfold z
    field_simp
    linear_combination h
  have hr := congrArg Complex.re hz
  have hi := congrArg Complex.im hz
  norm_num [sq, Complex.mul_re, Complex.mul_im] at hr hi
  have hne : z.im ≠ 0 := by
    intro he
    rw [he] at hr
    nlinarith [sq_nonneg (12 * z.re - 7)]
  have hz' : 12 * z.re - 7 = 0 := by
    apply (mul_eq_zero.mp (show (12 * z.re - 7) * z.im = 0 by linarith)).resolve_right hne
  have hsq : ‖z‖ ^ 2 = 5 / 6 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    nlinarith
  rw [show v = z * u from (div_mul_cancel₀ _ hu').symm, norm_mul, hu]
  apply (sq_eq_sq₀ (by positivity) (by positivity)).mp
  rw [mul_pow, hsq, mul_pow, Real.sq_sqrt (by norm_num)]
  norm_num

end

open MvPolynomial Real
noncomputable abbrev putnam_1987_a4_solution : ℂ := (5 / 3) * sqrt 30

theorem putnam_1987_a4 (P : MvPolynomial (Fin 3) ℂ)
(hPreal : ∀ i : Fin 3 →₀ ℕ, (coeff i P).im = 0)
(F : ℝ → ℝ → ℝ)
(vars : ℂ → ℂ → ℂ → (Fin 3 → ℂ))
(hvars : vars = fun a b c ↦ fun i ↦ ite (i = 0) a (ite (i = 1) b c))
(h : ∀ x y z u : ℝ, eval (vars (u * x) (u * y) (u * z)) P = u ^ 2 * F (y - x) (z - x))
(hPval : eval (vars 1 0 0) P = 4 ∧ eval (vars 0 1 0) P = 5 ∧ eval (vars 0 0 1) P = 6)
(A B C : ℂ)
(hPABC : eval (vars A B C) P = 0)
(habs : ‖B - A‖ = 10)
: (‖C - A‖ = putnam_1987_a4_solution) := by
  have hv : ∀ a b c, vars a b c = ![a,b,c] := by
    intro a b c
    funext i
    fin_cases i <;> simp [hvars]
  let coef (i : Fin 3 →₀ ℕ) : ℂ := ((coeff i P).re : ℂ) * 0 ^ i 0
  let Q (y z : ℂ) : Polynomial ℂ := ∑ i ∈ P.support,
    Polynomial.C (coef i * y ^ i 1 * z ^ i 2) * Polynomial.X ^ (i 1 + i 2)
  let T (y z : ℂ) := (Q y z).coeff 2
  have ev (y z t : ℂ) : (Q y z).eval t = eval (vars 0 (t*y) (t*z)) P := by
    unfold Q
    rw [Polynomial.eval_finset_sum, hv, eval_eq']
    refine Finset.sum_congr rfl fun i _ => ?_
    have hc : ((coeff i P).re : ℂ) = coeff i P := by
      apply Complex.ext <;> simp [hPreal]
    simp [Polynomial.eval_mul, coef, hc, Fin.prod_univ_succ, mul_pow, pow_add]
    ring
  have it : (Set.range (fun x : ℝ => (x : ℂ))).Infinite :=
    Set.infinite_range_of_injective Complex.ofReal_injective
  have ht (y z : ℝ) : T y z = F y z := by
    have eq : Q y z = Polynomial.C (F y z : ℂ) * Polynomial.X ^ 2 := by
      apply Polynomial.eq_of_infinite_eval_eq
      refine it.mono ?_
      rintro _ ⟨t, rfl⟩
      simp only [Set.mem_setOf_eq, ev, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow,
        Polynomial.eval_X]
      simpa [mul_comm] using h 0 y z t
    unfold T
    rw [eq, Polynomial.coeff_C_mul_X_pow, if_pos rfl]
  have he (x y z : ℝ) : eval (vars x y z) P = T ((y:ℂ)-x) ((z:ℂ)-x) := by
    rw [← Complex.ofReal_sub, ← Complex.ofReal_sub, ht]
    simpa using h x y z 1
  have h1 : T (-1) (-1) = 4 := by simpa [hPval.1] using (he 1 0 0).symm
  have h2 : T 1 0 = 5 := by simpa [hPval.2.1] using (he 0 1 0).symm
  have h3 : T 0 1 = 6 := by simpa [hPval.2.2] using (he 0 0 1).symm
  have interp (y z : ℂ) : T y z = y ^ 2 * T 1 0 + z ^ 2 * T 0 1 +
      y * z * (T (-1) (-1) - T 1 0 - T 0 1) := by
    simp only [T, Q, Polynomial.finset_sum_coeff, ← Finset.sum_sub_distrib,
      Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => interpolate87 _ _ _ _ _
  have form : P = 5 * (X 1 - X 0) ^ 2 + 6 * (X 2 - X 0) ^ 2 -
      7 * (X 1 - X 0) * (X 2 - X 0) := by
    apply MvPolynomial.funext_set (fun _ => Set.range (fun x : ℝ => (x : ℂ))) (fun _ => it)
    intro w hw
    obtain ⟨x, hx⟩ := hw 0 (Set.mem_univ _)
    obtain ⟨y, hy⟩ := hw 1 (Set.mem_univ _)
    obtain ⟨z, hz⟩ := hw 2 (Set.mem_univ _)
    have hw' : w = vars x y z := by
      rw [hv]
      funext i
      fin_cases i
      · exact hx.symm
      · exact hy.symm
      · exact hz.symm
    rw [hw', he, interp, h1, h2, h3, hv]
    simp
    ring
  rw [form, hv] at hPABC
  simp at hPABC
  rw [norm87 (B-A) (C-A) habs hPABC]
  simp [putnam_1987_a4_solution]
