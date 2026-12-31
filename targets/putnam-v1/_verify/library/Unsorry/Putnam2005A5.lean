import Mathlib

open Nat Set
noncomputable abbrev putnam_2005_a5_solution : ℝ := Real.pi * (Real.log 2) / 8

theorem putnam_2005_a5 :
  ∫ x in (0:ℝ)..1, (Real.log (x+1))/(x^2 + 1) = putnam_2005_a5_solution := by
  let f (x : ℝ) := (1 - x) / (x + 1)
  let df (x : ℝ) := -2 / (x + 1) ^ 2
  let g (x : ℝ) := Real.log (x + 1) / (x ^ 2 + 1)
  have bounds (x : ℝ) (hx : x ∈ uIcc (0 : ℝ) 1) : 0 ≤ x ∧ x ≤ 1 := by
    rwa [uIcc_of_le zero_le_one] at hx
  have hdf (x : ℝ) (hx : x ∈ uIcc (0 : ℝ) 1) : HasDerivAt f (df x) x := by
    have h : 0 < x + 1 := by linarith [(bounds x hx).1]
    convert ((hasDerivAt_id' x).const_sub 1).div ((hasDerivAt_id' x).add_const 1) h.ne' using 1
    unfold df
    ring
  have hc : ContinuousOn df (uIcc 0 1) := by
    refine continuousOn_const.div (by fun_prop) fun x hx => ?_
    have h := (bounds x hx).1
    positivity
  have cg : ContinuousOn g (Ici 0) := by
    refine ContinuousOn.div (ContinuousOn.log (by fun_prop) ?_) (by fun_prop) ?_
    · intro x hx
      have h : 0 ≤ x := hx
      positivity
    · intro x _
      positivity
  have him : f '' (uIcc 0 1) ⊆ Ici 0 := by
    rintro _ ⟨x, hx, rfl⟩
    obtain ⟨h, h'⟩ := bounds x hx
    exact div_nonneg (sub_nonneg.mpr h') (by positivity)
  have hg : IntervalIntegrable g MeasureTheory.volume 0 1 :=
    (cg.mono (fun x hx => (bounds x hx).1)).intervalIntegrable
  have hlog : Continuous (fun x : ℝ => Real.log 2 * (1 / (1 + x ^ 2))) :=
    continuous_const.mul (continuous_const.div (by fun_prop) (by intro x; positivity))
  have he := intervalIntegral.integral_comp_mul_deriv' hdf hc (cg.mono him)
  rw [show f 0 = 1 by norm_num [f], show f 1 = 0 by norm_num [f],
    intervalIntegral.integral_symm (f := g)] at he
  have hcomp : (∫ x in (0 : ℝ)..1, (g ∘ f) x * df x) =
      ∫ x in (0 : ℝ)..1, (g x - Real.log 2 * (1 / (1 + x ^ 2))) := by
    refine intervalIntegral.integral_congr fun x hx => ?_
    have h : 0 < x + 1 := by linarith [(bounds x hx).1]
    have hq : 0 < ((1 - x) / (x + 1)) ^ 2 + 1 := by positivity
    dsimp [g, f, df]
    rw [show (1 - x) / (x + 1) + 1 = 2 / (x + 1) by field_simp; ring,
      Real.log_div (by norm_num) h.ne']
    field_simp
    ring
  rw [hcomp, intervalIntegral.integral_sub hg (hlog.intervalIntegrable 0 1),
    intervalIntegral.integral_const_mul, integral_one_div_one_add_sq,
    Real.arctan_one, Real.arctan_zero] at he
  change (∫ x in (0 : ℝ)..1, g x) = Real.pi * Real.log 2 / 8
  linarith
