import Mathlib

open Set Function Filter Topology Polynomial Real
noncomputable abbrev putnam_1982_a3_solution : ℝ := (Real.pi / 2) * log Real.pi

private lemma arctan_quot_int {t : ℝ} (ht : 0 ≤ t) :
    IntervalIntegrable (fun x => arctan x / x) MeasureTheory.volume 0 t := by
  have hi : IntervalIntegrable (fun _ => (1 : ℝ)) MeasureTheory.volume 0 t :=
    intervalIntegrable_const
  apply hi.mono_fun'
  · exact (continuous_arctan.measurable.div measurable_id).aestronglyMeasurable
  · rw [Set.uIoc_of_le ht]
    filter_upwards [MeasureTheory.ae_restrict_mem measurableSet_Ioc] with x hx
    have hp := arctan_nonneg.mpr hx.1.le
    change ‖arctan x / x‖ ≤ 1
    rw [Real.norm_eq_abs, abs_of_nonneg (div_nonneg hp hx.1.le), div_le_iff₀ hx.1, one_mul]
    simpa using le_tan hp (arctan_lt_pi_div_two x)

private lemma arctan_rescale {t : ℝ} (ht : 0 < t) :
    (∫ x in (0 : ℝ)..t, (arctan (Real.pi * x) - arctan x) / x) =
      ∫ x in t..(Real.pi*t), arctan x / x := by
  let f (x : ℝ) := arctan x / x
  have h₁ : IntervalIntegrable f MeasureTheory.volume 0 t := arctan_quot_int ht.le
  have h₂ : IntervalIntegrable f MeasureTheory.volume 0 (Real.pi*t) :=
    arctan_quot_int (by positivity)
  have h₃ : IntervalIntegrable (fun x => f (Real.pi*x)) MeasureTheory.volume 0 t := by
    simpa [Real.pi_ne_zero] using h₂.comp_mul_left (c := Real.pi)
  have he (x : ℝ) : (arctan (Real.pi*x) - arctan x) / x =
      Real.pi * f (Real.pi*x) - f x := by
    by_cases hx : x = 0
    · simp [hx, f]
    unfold f
    field_simp
  simp_rw [he]
  rw [intervalIntegral.integral_sub (h₃.const_mul _) h₁,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_comp_mul_left f Real.pi_ne_zero,
    mul_zero, smul_eq_mul, mul_inv_cancel_left₀ Real.pi_ne_zero,
    intervalIntegral.integral_interval_sub_left h₂ h₁]

theorem putnam_1982_a3 :
  Tendsto (fun t ↦ ∫ x in (0)..t, (arctan (Real.pi * x) - arctan x) / x) atTop (𝓝 putnam_1982_a3_solution) := by
  have limits : Tendsto arctan atTop (𝓝 (Real.pi / 2)) :=
    tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds
  have bounds (t : ℝ) (ht : 0 < t) :
      arctan t * log Real.pi ≤ (∫ x in (0 : ℝ)..t, (arctan (Real.pi*x) - arctan x) / x) ∧
      (∫ x in (0 : ℝ)..t, (arctan (Real.pi*x) - arctan x) / x) ≤
        (Real.pi / 2) * log Real.pi := by
    rw [arctan_rescale ht]
    have hle : t ≤ Real.pi*t := le_mul_of_one_le_left ht.le (by linarith [pi_gt_three])
    have hn : 0 ∉ Set.uIcc t (Real.pi*t) := by
      rw [Set.uIcc_of_le hle]
      exact fun hx => ht.not_ge hx.1
    have hint : IntervalIntegrable (fun x : ℝ => x⁻¹) MeasureTheory.volume t (Real.pi*t) :=
      ContinuousOn.intervalIntegrable_of_Icc hle
        (continuousOn_id.inv₀ (fun _ hx => (ht.trans_le hx.1).ne'))
    have hq := (arctan_quot_int ht.le).symm.trans
      (arctan_quot_int (mul_pos Real.pi_pos ht).le)
    have ev (c : ℝ) : (∫ x in t..(Real.pi*t), c * x⁻¹) = c * log Real.pi := by
      rw [intervalIntegral.integral_const_mul, integral_inv hn, mul_div_cancel_right₀ _ ht.ne']
    rw [← ev, ← ev (Real.pi / 2)]
    constructor
    · apply intervalIntegral.integral_mono_on hle (hint.const_mul _) hq
      intro x hx
      rw [div_eq_mul_inv]
      exact mul_le_mul_of_nonneg_right (arctan_mono hx.1) (inv_nonneg.mpr (ht.le.trans hx.1))
    · apply intervalIntegral.integral_mono_on hle hq (hint.const_mul _)
      intro x hx
      rw [div_eq_mul_inv]
      exact mul_le_mul_of_nonneg_right (arctan_lt_pi_div_two _).le
        (inv_nonneg.mpr (ht.le.trans hx.1))
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' (limits.mul_const (log Real.pi))
    tendsto_const_nhds ((eventually_gt_atTop 0).mono fun t ht => (bounds t ht).1)
    ((eventually_gt_atTop 0).mono fun t ht => (bounds t ht).2)
