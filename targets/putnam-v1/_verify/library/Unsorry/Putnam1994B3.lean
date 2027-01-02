import Mathlib

open Filter Topology
abbrev putnam_1994_b3_solution : Set ℝ := Set.Iio 1

-- Keep the original nested binder hf, which is not named in its conclusion.
set_option linter.unusedVariables false in
theorem putnam_1994_b3 :
    {k | ∀ f (hf : (∀ x, 0 < f x ∧ f x < deriv f x) ∧ Differentiable ℝ f),
      ∃ N, ∀ x > N, Real.exp (k * x) < f x} = putnam_1994_b3_solution := by
  ext k
  constructor
  · intro h
    -- This function grows strictly faster than its own value at every point,
    -- yet stays below the exponential with exponent x.
    let f (x : ℝ) := Real.exp (x - Real.exp (-x))
    have hd (x : ℝ) : HasDerivAt f (f x * (1 - Real.exp (-x) * (-1))) x :=
      ((hasDerivAt_id' x).sub (hasDerivAt_id' x).neg.exp).exp
    have hf (x : ℝ) : 0 < f x ∧ f x < deriv f x := by
      have hp : 0 < f x := Real.exp_pos _
      rw [(hd x).deriv]
      exact ⟨hp, by nlinarith [mul_pos hp (Real.exp_pos (-x))]⟩
    obtain ⟨N, hN⟩ := h f ⟨hf, fun x => (hd x).differentiableAt⟩
    obtain ⟨x, hx⟩ := exists_gt (max N 0)
    have hk := Real.exp_lt_exp.mp (hN x (lt_of_le_of_lt (le_max_left _ _) hx))
    change k < 1
    apply lt_of_mul_lt_mul_right _ (show 0 ≤ x by exact (le_max_right _ _).trans hx.le)
    linarith [Real.exp_pos (-x)]
  · intro hk f hf
    change k < 1 at hk
    have mono : StrictMono (fun x => Real.log (f x) - x) := by
      apply strictMono_of_deriv_pos
      intro x
      have h : HasDerivAt (fun y => Real.log (f y) - y) (deriv f x / f x - 1) x :=
        ((hf.2 x).hasDerivAt.log (hf.1 x).1.ne').sub (hasDerivAt_id' x)
      rw [h.deriv]
      exact sub_pos.mpr ((one_lt_div (hf.1 x).1).mpr (hf.1 x).2)
    refine ⟨max 0 (-Real.log (f 0) / (1 - k)), ?_⟩
    intro x hx
    obtain ⟨h0, h1⟩ := max_lt_iff.mp hx
    have hm : Real.log (f 0) - 0 < Real.log (f x) - x := mono h0
    have h2 := (div_lt_iff₀ (sub_pos.mpr hk)).mp h1
    rw [← Real.log_lt_log_iff (Real.exp_pos _) (hf.1 x).1, Real.log_exp]
    linarith
