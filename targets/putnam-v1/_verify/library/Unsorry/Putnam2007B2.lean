import Mathlib

open Set Nat Function

theorem putnam_2007_b2 (f : ℝ → ℝ)
(hf : ContDiffOn ℝ 1 f (Icc 0 1))
(hfint : ∫ x in (0)..1, f x = 0)
(max : ℝ)
(heqmax : ∃ x ∈ Icc (0 : ℝ) 1, |deriv f x| = max)
(hmaxub : ∀ x ∈ Icc (0 : ℝ) 1, |deriv f x| ≤ max)
: (∀ α ∈ (Ioo (0 : ℝ) 1), |∫ x in (0)..α, f x| ≤ (1 / 8) * max) := by
  obtain ⟨x₀, _, hx₀⟩ := heqmax
  have hM : 0 ≤ max := hx₀ ▸ abs_nonneg _
  have lip {u v : ℝ} (hu : 0 ≤ u) (hv : v ≤ 1) (huv : u ≤ v) :
      |f v - f u| ≤ max * (v - u) := by
    rcases huv.eq_or_lt with rfl | h
    · simp
    have hsub : Icc u v ⊆ Icc (0 : ℝ) 1 := Icc_subset_Icc hu hv
    obtain ⟨c, hc, hs⟩ := exists_deriv_eq_slope f h (hf.continuousOn.mono hsub)
      ((hf.differentiableOn one_ne_zero).mono (Ioo_subset_Icc_self.trans hsub))
    have hm := hmaxub c (hsub (Ioo_subset_Icc_self hc))
    rw [hs, abs_div, abs_of_pos (sub_pos.mpr h)] at hm
    exact (div_le_iff₀ (sub_pos.mpr h)).mp hm
  intro α hα
  have ha := hα.1.le
  have hb := hα.2.le
  have hL : IntervalIntegrable f MeasureTheory.volume 0 α :=
    ContinuousOn.intervalIntegrable_of_Icc ha
      (hf.continuousOn.mono (Icc_subset_Icc le_rfl hb))
  have hR : IntervalIntegrable f MeasureTheory.volume α 1 :=
    ContinuousOn.intervalIntegrable_of_Icc hb
      (hf.continuousOn.mono (Icc_subset_Icc ha le_rfl))
  -- Bound the two integrals after subtracting the common value at α.
  have left : |(∫ x in (0)..α, f x) - α * f α| ≤ max * (α ^ 2 / 2) := by
    have h : ‖∫ x in (0)..α, f x - f α‖ ≤ ∫ x in (0)..α, max * (α - x) := by
      refine intervalIntegral.norm_integral_le_of_norm_le ha
        (Filter.Eventually.of_forall fun x hx => ?_) (by apply Continuous.intervalIntegrable; fun_prop)
      rw [Real.norm_eq_abs, abs_sub_comm]
      exact lip hx.1.le hb hx.2
    rw [intervalIntegral.integral_sub hL (intervalIntegrable_const (c := f α)),
      intervalIntegral.integral_const, smul_eq_mul, sub_zero, Real.norm_eq_abs,
      intervalIntegral.integral_const_mul,
      intervalIntegral.integral_sub (intervalIntegrable_const (c := α))
        ((show Continuous (fun x : ℝ => x) from continuous_id).intervalIntegrable 0 α),
      intervalIntegral.integral_const, smul_eq_mul, integral_id] at h
    convert h using 1
    ring
  have right : |(∫ x in α..1, f x) - (1 - α) * f α| ≤ max * ((1 - α) ^ 2 / 2) := by
    have h : ‖∫ x in α..1, f x - f α‖ ≤ ∫ x in α..1, max * (x - α) := by
      refine intervalIntegral.norm_integral_le_of_norm_le hb
        (Filter.Eventually.of_forall fun x hx => ?_) (by apply Continuous.intervalIntegrable; fun_prop)
      rw [Real.norm_eq_abs]
      exact lip ha hx.2 hx.1.le
    rw [intervalIntegral.integral_sub hR (intervalIntegrable_const (c := f α)),
      intervalIntegral.integral_const, smul_eq_mul, Real.norm_eq_abs,
      intervalIntegral.integral_const_mul,
      intervalIntegral.integral_sub ((show Continuous (fun x : ℝ => x) from continuous_id).intervalIntegrable α 1)
        (intervalIntegrable_const (c := α)),
      intervalIntegral.integral_const, smul_eq_mul, integral_id] at h
    convert h using 1
    ring
  -- Weight by the opposite interval lengths, cancelling the f α terms.
  let L := ∫ x in (0)..α, f x
  let R := ∫ x in α..1, f x
  have hsum : L + R = 0 := (intervalIntegral.integral_add_adjacent_intervals hL hR).trans hfint
  have hid : L = (1 - α) * (L - α * f α) - α * (R - (1 - α) * f α) := by
    linear_combination α * hsum
  change |L| ≤ _
  calc
    |L| = |(1 - α) * (L - α * f α) - α * (R - (1 - α) * f α)| := congrArg abs hid
    _ ≤ |(1 - α) * (L - α * f α)| + |α * (R - (1 - α) * f α)| := abs_sub _ _
    _ ≤ (1 - α) * (max * (α ^ 2 / 2)) + α * (max * ((1 - α) ^ 2 / 2)) := by
      rw [abs_mul, abs_mul, abs_of_nonneg (sub_nonneg.mpr hb), abs_of_nonneg ha]
      exact add_le_add (mul_le_mul_of_nonneg_left left (sub_nonneg.mpr hb))
        (mul_le_mul_of_nonneg_left right ha)
    _ = (1 / 8) * max - max * (α - 1 / 2) ^ 2 / 2 := by ring
    _ ≤ (1 / 8) * max := sub_le_self _ (by positivity)
