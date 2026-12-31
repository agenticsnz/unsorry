import Mathlib

section

open Set MeasureTheory Real Filter

private noncomputable def F81 (z : ℝ × ℝ) :=
  (exp z.2 - exp z.1) / (z.2 - z.1)

private lemma nonneg81 (z : ℝ × ℝ) : 0 ≤ F81 z := by
  rcases le_total z.1 z.2 with h|h
  · exact div_nonneg (sub_nonneg.mpr (exp_le_exp.mpr h)) (sub_nonneg.mpr h)
  · exact div_nonneg_of_nonpos (sub_nonpos.mpr (exp_le_exp.mpr h)) (sub_nonpos.mpr h)

private lemma int81 (t : ℝ) : IntegrableOn F81 (Ico 0 t ×ˢ Ico 0 t) (volume.prod volume) := by
  apply Measure.integrableOn_of_bounded (M := exp t)
  · rw [Measure.prod_prod]
    exact ENNReal.mul_ne_top measure_Ico_lt_top.ne measure_Ico_lt_top.ne
  · exact (show Measurable F81 by unfold F81; fun_prop).aestronglyMeasurable
  filter_upwards [ae_restrict_mem (measurableSet_Ico.prod measurableSet_Ico)] with z hz
  have h := (convex_Iic t).norm_image_sub_le_of_norm_deriv_le
    (f := Real.exp) (fun a _ => differentiableAt_exp)
    (C := exp t) (fun a ha => by
      rw [Real.deriv_exp, Real.norm_of_nonneg (exp_pos a).le]
      exact exp_le_exp.mpr ha) hz.1.2.le hz.2.2.le
  unfold F81
  rw [norm_div]
  exact div_le_of_le_mul₀ (by positivity) (by positivity) h

private lemma lower81 {t : ℝ} (ht : 2 ≤ t) :
    (exp (-1) - exp (-2)) * log (t / 2) ≤ exp (-t) *
      ∫ y in Ico 0 t, ∫ x in Ico 0 t, (exp x - exp y) / (x - y) := by
  let A := exp (t - 1) - exp (t - 2)
  let B (z : ℝ × ℝ) := (A * (t - z.1)⁻¹) * 1
  let S := Ico (0 : ℝ) (t - 2) ×ˢ Ico (t - 1) t
  have hs : S ⊆ Ico (0 : ℝ) t ×ˢ Ico 0 t := by
    rintro ⟨y,x⟩ ⟨⟨hy,hy'⟩,⟨hx,hx'⟩⟩
    exact ⟨⟨hy, by linarith⟩, ⟨by linarith, hx'⟩⟩
  have hi : IntegrableOn B S (volume.prod volume) := by
    have hc : ContinuousOn B (Icc (0:ℝ) (t-2) ×ˢ Icc (t-1) t) := by
      unfold B
      refine (continuousOn_const.mul ((continuousOn_const.sub continuous_fst.continuousOn).inv₀ ?_)).mul
        continuousOn_const
      intro z hz
      have : z.1 ≤ t - 2 := hz.1.2
      linarith
    exact (hc.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)).mono_set
      (Set.prod_mono Ico_subset_Icc_self Ico_subset_Icc_self)
  have hbound : ∫ z in S, B z ∂volume.prod volume ≤
      ∫ z in Ico (0:ℝ) t ×ˢ Ico 0 t, F81 z ∂volume.prod volume := by
    refine le_trans (setIntegral_mono_on hi ((int81 t).mono_set hs)
      (measurableSet_Ico.prod measurableSet_Ico) ?_)
      (setIntegral_mono_set (int81 t) (Eventually.of_forall nonneg81) (Eventually.of_forall hs))
    rintro ⟨y,x⟩ ⟨⟨_,hy⟩,⟨hx,hx'⟩⟩
    change A * (t-y)⁻¹ * 1 ≤ (exp x - exp y) / (x-y)
    rw [mul_one, ← div_eq_mul_inv]
    apply div_le_div₀
    · exact sub_nonneg.mpr (exp_le_exp.mpr (by linarith))
    · exact sub_le_sub (exp_le_exp.mpr hx) (exp_le_exp.mpr hy.le)
    · linarith
    · linarith
  have hval : ∫ z in S, B z ∂volume.prod volume = A * log (t / 2) := by
    unfold S B
    rw [setIntegral_prod_mul (fun y => A * (t - y)⁻¹) (fun _ => (1:ℝ)),
      integral_const_mul, setIntegral_const, Real.volume_real_Ico_of_le (by linarith : t-1 ≤ t),
      smul_eq_mul, show t - (t-1) = 1 by ring, one_mul, mul_one,
      ← integral_Icc_eq_integral_Ico, integral_Icc_eq_integral_Ioc,
      ← intervalIntegral.integral_of_le (by linarith : 0 ≤ t - 2),
      intervalIntegral.integral_comp_sub_left (fun u : ℝ => u⁻¹) t,
      show t - (t - 2) = 2 by ring, sub_zero,
      integral_inv_of_pos (by norm_num) (by linarith)]
  calc
    _ = exp (-t) * ∫ z in S, B z ∂volume.prod volume := by
      rw [hval, ← mul_assoc]
      unfold A
      rw [mul_sub, ← exp_add, ← exp_add, show -t + (t - 1) = -1 by ring,
        show -t + (t - 2) = -2 by ring]
    _ ≤ _ := by
      rw [setIntegral_prod F81 (int81 t)] at hbound
      exact mul_le_mul_of_nonneg_left hbound (exp_pos _).le

end

open Topology Filter Set Polynomial Function
abbrev putnam_1981_a3_solution : Prop := False

theorem putnam_1981_a3 (f : ℝ → ℝ)
(hf : f = fun t : ℝ => Real.exp (-t) * ∫ y in (Ico 0 t), ∫ x in (Ico 0 t), (Real.exp x - Real.exp y) / (x - y))
: (∃ L : ℝ, Tendsto f atTop (𝓝 L)) ↔ putnam_1981_a3_solution := by
  have hc : 0 < Real.exp (-1) - Real.exp (-2) :=
    sub_pos.mpr (Real.exp_lt_exp.mpr (by norm_num))
  have hlim : Tendsto (fun t : ℝ => (Real.exp (-1) - Real.exp (-2)) * Real.log (t / 2))
      atTop atTop := by
    exact (Real.tendsto_log_atTop.comp
      (tendsto_id.atTop_div_const (by norm_num : (0 : ℝ) < 2))).const_mul_atTop hc
  have hdiv : Tendsto f atTop atTop := by
    apply tendsto_atTop_mono' _ _ hlim
    filter_upwards [eventually_ge_atTop (2 : ℝ)] with t ht
    rw [hf]
    exact lower81 ht
  constructor
  · rintro ⟨L, hL⟩
    exact not_tendsto_atTop_of_tendsto_nhds hL hdiv
  · intro h
    exact False.elim h
