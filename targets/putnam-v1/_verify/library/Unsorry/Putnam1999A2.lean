import Mathlib

theorem putnam_1999_a2 (p : Polynomial ℝ)
(hp : ∀ x, p.eval x ≥ 0)
: ∃ᵉ (k) (f : Fin k → Polynomial ℝ),
    k > 0 ∧
    ∀ x : ℝ, p.eval x = ∑ j : Fin k, ((f j).eval x) ^ 2 := by
  induction hd : p.natDegree using Nat.strong_induction_on generalizing p with
  | h n ih =>
    -- At a global minimum the excess has a double root.
    obtain ⟨a,ha⟩ := p.exists_forall_norm_le
    have hmin (x : ℝ) : p.eval a ≤ p.eval x := by
      simpa only [Real.norm_eq_abs, abs_of_nonneg (hp a), abs_of_nonneg (hp x)] using ha x
    have hm : IsLocalMin (fun x : ℝ => p.eval x) a := Filter.Eventually.of_forall hmin
    have der : p.derivative.eval a = 0 := (p.deriv (x := a)).symm.trans hm.deriv_eq_zero
    obtain ⟨r,hr⟩ := (Polynomial.dvd_iff_isRoot.mpr
      (show Polynomial.IsRoot (p - Polynomial.C (p.eval a)) a by
        simp [Polynomial.IsRoot]))
    have hr0 : r.eval a = 0 := by
      have h := congrArg (fun s : Polynomial ℝ => s.derivative.eval a) hr
      simpa [Polynomial.derivative_mul, der] using h.symm
    obtain ⟨q,hq⟩ := Polynomial.dvd_iff_isRoot.mpr (show Polynomial.IsRoot r a from hr0)
    rw [hq, ← mul_assoc, ← sq] at hr
    have formula (x : ℝ) : p.eval x - p.eval a = (x - a)^2 * q.eval x := by
      simpa using congrArg (Polynomial.eval x) hr
    by_cases hz : q = 0
    · refine ⟨1, fun _ => Polynomial.C (Real.sqrt (p.eval a)), by decide, fun x => ?_⟩
      have h := formula x
      simp [hz] at h
      simpa [Real.sq_sqrt (hp a)] using sub_eq_zero.mp h
    have pos (x : ℝ) (hx : x ≠ a) : q.eval x ≥ 0 := by
      have h := sub_nonneg.mpr (hmin x)
      rw [formula] at h
      exact nonneg_of_mul_nonneg_right h (sq_pos_of_ne_zero (sub_ne_zero.mpr hx))
    have nonneg (x : ℝ) : q.eval x ≥ 0 := by
      by_cases hx : x = a
      · subst x
        have hc : ContinuousWithinAt (fun y : ℝ => q.eval y) ({a}ᶜ) a :=
          q.continuous.continuousWithinAt
        exact ge_of_tendsto hc (eventually_mem_nhdsWithin.mono (fun y hy => pos y hy))
      exact pos x hx
    have hdeg := congrArg Polynomial.natDegree hr
    rw [Polynomial.natDegree_sub_C, Polynomial.natDegree_mul
      (pow_ne_zero 2 (Polynomial.X_sub_C_ne_zero a)) hz, Polynomial.natDegree_pow,
      Polynomial.natDegree_X_sub_C] at hdeg
    obtain ⟨k,f,_,hf⟩ := ih q.natDegree (by omega) q nonneg rfl
    refine ⟨k+1, Fin.cons (Polynomial.C (Real.sqrt (p.eval a)))
      (fun j => (Polynomial.X - Polynomial.C a) * f j), Nat.succ_pos k, fun x => ?_⟩
    rw [Fin.sum_univ_succ]
    simp only [Fin.cons_zero, Fin.cons_succ, Polynomial.eval_C, Polynomial.eval_mul,
      Polynomial.eval_sub, Polynomial.eval_X, mul_pow, Real.sq_sqrt (hp a)]
    rw [← Finset.mul_sum, ← hf]
    linarith [formula x]
