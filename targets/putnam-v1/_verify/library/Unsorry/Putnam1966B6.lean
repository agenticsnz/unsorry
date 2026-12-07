import Mathlib

open Topology Filter

theorem putnam_1966_b6 (y : ℝ → ℝ)
(hy : Differentiable ℝ y ∧ Differentiable ℝ (deriv y))
(diffeq : deriv (deriv y) + Real.exp * y = 0)
: ∃ r s N : ℝ, ∀ x > N, r ≤ y x ∧ y x ≤ s := by
  let E : ℝ → ℝ := fun x => (y x) ^ 2 + Real.exp (-x) * (deriv y x) ^ 2
  have hE_deriv : ∀ x : ℝ, HasDerivAt E (-(Real.exp (-x) * (deriv y x) ^ 2)) x := by
    intro x
    have hde : deriv (deriv y) x + Real.exp x * y x = 0 := congr_fun diffeq x
    have h1 : HasDerivAt (fun t => (y t) ^ 2) (2 * y x ^ (2 - 1) * deriv y x) x :=
      (hy.1 x).hasDerivAt.pow 2
    have h2 : HasDerivAt (fun t => Real.exp (-t)) (Real.exp (-x) * (-1)) x :=
      (hasDerivAt_neg x).exp
    have h3 : HasDerivAt (fun t => (deriv y t) ^ 2)
        (2 * deriv y x ^ (2 - 1) * deriv (deriv y) x) x :=
      (hy.2 x).hasDerivAt.pow 2
    have hsum := h1.add (h2.mul h3)
    have hexp : Real.exp (-x) * Real.exp x = 1 := by
      rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
    convert hsum using 1
    have hdd : deriv (deriv y) x = -(Real.exp x * y x) := by linarith
    rw [hdd]
    simp only [Nat.reduceSub, pow_one]
    linear_combination 2 * y x * deriv y x * hexp
  have hE_anti : Antitone E := by
    refine antitone_of_deriv_nonpos (fun x => (hE_deriv x).differentiableAt) fun x => ?_
    rw [(hE_deriv x).deriv]
    have : 0 ≤ Real.exp (-x) * (deriv y x) ^ 2 := by positivity
    linarith
  let M : ℝ := Real.sqrt (E 0)
  have hE0_nn : 0 ≤ E 0 := by dsimp only [E]; positivity
  refine ⟨-M, M, 0, fun x hx => ?_⟩
  have hEx : E x ≤ E 0 := hE_anti (le_of_lt hx)
  have hy_sq : (y x) ^ 2 ≤ M ^ 2 := by
    have hterm : 0 ≤ Real.exp (-x) * (deriv y x) ^ 2 := by positivity
    have h1 : (y x) ^ 2 ≤ E x := by dsimp only [E]; linarith
    rw [Real.sq_sqrt hE0_nn]
    linarith
  have hM_nn : 0 ≤ M := Real.sqrt_nonneg _
  have habs : |y x| ≤ M := by
    have := (sq_le_sq.mp hy_sq)
    rwa [abs_of_nonneg hM_nn] at this
  exact abs_le.mp habs
