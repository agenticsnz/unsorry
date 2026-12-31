import Mathlib

open Polynomial Real Complex Matrix Filter Topology Multiset

theorem putnam_1975_b5 (e : ℝ)
(he : e = Real.exp 1)
(f : ℕ → ℝ → ℝ)
(h0 : ∀ x : ℝ, f 0 x = e^x)
(hf : ∀ n : ℕ, ∀ x : ℝ, f (n + 1) x = x * (deriv (f n) x))
: ∑' n : ℕ, (f n 1)/(Nat.factorial n) = e^e := by
  have base : f 0 = Real.exp := by
    ext x
    rw [h0, he, Real.exp_one_rpow]
  have smooth (n k : ℕ) : ContDiff ℝ k (f n) := by
    induction n generalizing k with
    | zero => rw [base]; fun_prop
    | succ n ih =>
      rw [show f (n+1) = (fun x => x * deriv (f n) x) from funext (hf n)]
      have h : ContDiff ℝ ((k : WithTop ENat)+1) (f n) := by
        simpa using ih (k+1)
      exact contDiff_id.mul h.deriv'
  let F (z : ℂ) := Complex.exp (Complex.exp z)
  -- The exponential change of variables turns x d/dx into ordinary differentiation.
  have coeff (n : ℕ) (x : ℝ) : iteratedDeriv n F (x:ℂ) = (f n (Real.exp x) : ℂ) := by
    induction n generalizing x with
    | zero => simp [F,base,Complex.ofReal_exp]
    | succ n ih =>
      have hd : Differentiable ℂ (iteratedDeriv n F) :=
        ContDiff.differentiable_iteratedDeriv' n (by unfold F; fun_prop)
      have hg : Differentiable ℝ (f n) := (smooth n 1).differentiable (by simp)
      have d := (hd (x:ℂ)).hasDerivAt.comp_ofReal
      have eq : (fun y : ℝ => iteratedDeriv n F (y:ℂ)) =
          (fun y : ℝ => (f n (Real.exp y) : ℂ)) := funext ih
      rw [eq] at d
      have d' := ((hg (Real.exp x)).hasDerivAt.comp x (Real.hasDerivAt_exp x)).ofReal_comp
      rw [iteratedDeriv_succ, hf, mul_comm]
      exact d.unique d'
  have c0 (n : ℕ) : iteratedDeriv n F 0 = (f n 1 : ℂ) := by
    simpa using coeff n 0
  apply HasSum.tsum_eq
  rw [← Complex.hasSum_ofReal]
  have h := Complex.hasSum_taylorSeries_of_entire
    (show Differentiable ℂ F by unfold F; fun_prop) 0 1
  simp only [sub_zero, one_pow, c0, smul_eq_mul, one_mul] at h
  rw [he, Real.exp_one_rpow]
  simp only [Complex.ofReal_exp, Complex.ofReal_one, Complex.ofReal_div, Complex.ofReal_natCast]
  simpa only [F, div_eq_mul_inv, mul_comm] using h
