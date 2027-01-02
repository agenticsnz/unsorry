import Mathlib

section

open Set MeasureTheory Real Filter Topology

private lemma lower80 {f : ℝ → ℝ} (hd : ContDiffOn ℝ 1 f (Icc 0 1))
    (h0 : f 0 = 0) (h1 : f 1 = 1) :
    1 / exp 1 ≤ ∫ x in Ioo 0 1, |deriv f x - f x| := by
  let D := derivWithin f (Icc 0 1)
  let F (x : ℝ) := exp (-x) * (D x - f x)
  have hD : ContinuousOn D (Icc 0 1) :=
    hd.continuousOn_derivWithin (uniqueDiffOn_Icc zero_lt_one) le_rfl
  have hF : ContinuousOn F (Icc 0 1) :=
    (continuous_neg.rexp.continuousOn).mul (hD.sub hd.continuousOn)
  have hder : ∀ x ∈ Ioo (0 : ℝ) 1, HasDerivAt (fun t => exp (-t) * f t) (F x) x := by
    intro x hx
    have hs := Icc_mem_nhds hx.1 hx.2
    have hf := (hd.differentiableOn one_ne_zero x (Ioo_subset_Icc_self hx)).differentiableAt hs
    unfold F D
    rw [derivWithin_of_mem_nhds hs]
    convert ((hasDerivAt_id' x).neg.exp.mul hf.hasDerivAt) using 1
    simp only [Pi.neg_apply]
    ring
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le zero_le_one
    (continuous_neg.rexp.continuousOn.mul hd.continuousOn) hder
    ((intervalIntegrable_iff_integrableOn_Icc_of_le zero_le_one).mpr hF.integrableOn_Icc)
  rw [intervalIntegral.integral_of_le zero_le_one, integral_Ioc_eq_integral_Ioo,
    h0, h1, mul_one, mul_zero, sub_zero, exp_neg, ← one_div] at he
  rw [← he]
  have hr : (∫ x in Ioo 0 1, |deriv f x - f x|) = ∫ x in Ioo 0 1, |D x - f x| := by
    refine setIntegral_congr_fun measurableSet_Ioo fun x hx => ?_
    rw [show D x = deriv f x from derivWithin_of_mem_nhds (Icc_mem_nhds hx.1 hx.2)]
  rw [hr]
  refine setIntegral_mono_on (hF.integrableOn_Icc.mono_set Ioo_subset_Icc_self)
    ((hD.sub hd.continuousOn).abs.integrableOn_Icc.mono_set Ioo_subset_Icc_self)
    measurableSet_Ioo fun x hx => ?_
  exact (mul_le_mul_of_nonneg_left (le_abs_self _) (exp_pos _).le).trans
    (mul_le_of_le_one_left (abs_nonneg _) (exp_le_one_iff.mpr (neg_nonpos.mpr hx.1.le)))

private lemma upper80 (u : ℝ) (h : ∀ f : ℝ → ℝ,
    ContDiffOn ℝ 1 f (Icc 0 1) → f 0 = 0 → f 1 = 1 →
    u ≤ ∫ x in Ioo 0 1, |deriv f x - f x|) : u ≤ 1 / exp 1 := by
  let B (a : ℝ) := (1 + 1 / a) * (1 - exp (-a)) / (exp 1 - exp (-a))
  have lim : Tendsto B atTop (𝓝 (1 / exp 1)) := by
    have hi : Tendsto (fun a : ℝ => 1 / a) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop tendsto_id
    have he := Real.tendsto_exp_neg_atTop_nhds_zero
    simpa [B] using (((hi.const_add 1).mul (he.const_sub 1)).div
      (he.const_sub (exp 1)) (by rw [sub_zero]; positivity))
  apply ge_of_tendsto lim
  filter_upwards [eventually_gt_atTop 0] with a ha
  let d := exp 1 - exp (-a)
  have hd : 0 < d := sub_pos.mpr (exp_lt_exp.mpr (by linarith))
  let f (x : ℝ) := (exp x - exp (-a * x)) / d
  have ht : ContDiffOn ℝ 1 f (Icc 0 1) := by unfold f; fun_prop
  have h0 : f 0 = 0 := by simp [f]
  have h1 : f 1 = 1 := by simpa [f, d] using div_self hd.ne'
  refine (h f ht h0 h1).trans_eq ?_
  let G (x : ℝ) := (1 + a) * exp (-a * x) / d
  have he (x : ℝ) : |deriv f x - f x| = G x := by
    have hder := ((hasDerivAt_id' x).exp.sub
      ((hasDerivAt_id' x).const_mul (-a)).exp).div_const d
    have hd' : deriv f x - f x = G x := by
      unfold f G
      simp only [Pi.sub_apply] at hder
      rw [hder.deriv]
      ring
    rw [hd', abs_of_pos (by unfold G; positivity)]
  simp_rw [he]
  let H (x : ℝ) := -((1 + 1 / a) * exp (-a * x) / d)
  have hder (x : ℝ) : HasDerivAt H (G x) x := by
    convert (((((hasDerivAt_id' x).const_mul (-a)).exp.const_mul (1 + 1 / a)).div_const d).neg)
      using 1
    unfold G
    field_simp
    ring
  have hG : Continuous G := by unfold G; fun_prop
  have heq := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun x _ => hder x) (hG.intervalIntegrable 0 1)
  rw [intervalIntegral.integral_of_le zero_le_one, integral_Ioc_eq_integral_Ioo] at heq
  rw [heq]
  simp only [H, B, d, mul_one, mul_zero, exp_zero]
  ring

end

noncomputable abbrev putnam_1980_a6_solution : ℝ := 1 / Real.exp 1

theorem putnam_1980_a6 (C : Set (ℝ → ℝ))
    (hC : C = {f : ℝ → ℝ | ContDiffOn ℝ 1 f (Set.Icc 0 1) ∧ f 0 = 0 ∧ f 1 = 1}) :
    IsGreatest
      {(u : ℝ) | ∀ f ∈ C, u ≤ (∫ x in Set.Ioo 0 1, |deriv f x - f x|)}
      putnam_1980_a6_solution := by
  rw [hC]
  constructor
  · rintro f ⟨hd, h0, h1⟩
    exact lower80 hd h0 h1
  · intro u hu
    exact upper80 u fun f hd h0 h1 => hu f ⟨hd, h0, h1⟩
