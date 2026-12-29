import Mathlib

section

open Topology Filter MeasureTheory Real Set

private lemma chirpIntegral (s : ℝ) (hs : -1 ≤ s) :
    ∃ y : ℝ, Tendsto (fun B : ℝ => ∫ x in (0 : ℝ)..B, cos (x^2 + s*x)) atTop (𝓝 y) := by
  let f (x : ℝ) := cos (x^2 + s*x)
  let F (x : ℝ) := sin (x^2 + s*x) / (2*x+s)
  let g (x : ℝ) := 2 * sin (x^2 + s*x) / (2*x+s)^2
  have den {x : ℝ} (hx : 1 ≤ x) : x ≤ 2*x+s := by linarith
  have hf : Continuous f := by unfold f; fun_prop
  have hg : IntegrableOn g (Ioi 1) volume := by
    have hi := integrableOn_Ioi_rpow_of_lt (show (-2 : ℝ) < -1 by norm_num)
      (show (0 : ℝ) < 1 by norm_num)
    refine (hi.const_mul 2).mono' (by apply Measurable.aestronglyMeasurable; unfold g; fun_prop) ?_
    filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioi] with x hx
    change 1 < x at hx
    have hp : 0 < x := by linarith
    dsimp [g]
    rw [abs_div, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2),
      abs_of_nonneg (sq_nonneg (2*x+s)), Real.rpow_neg hp.le, Real.rpow_two, ← div_eq_mul_inv]
    exact div_le_div₀ (by norm_num) (by linarith [abs_sin_le_one (x^2 + s*x)])
      (by positivity) (pow_le_pow_left₀ hp.le (den hx.le) _)
  have hF : Tendsto F atTop (𝓝 0) := by
    apply tendsto_zero_iff_norm_tendsto_zero.mpr
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
      tendsto_inv_atTop_zero (Eventually.of_forall fun _ => norm_nonneg _) ?_
    filter_upwards [eventually_ge_atTop (1 : ℝ)] with x hx
    have hp : 0 < x := by linarith
    dsimp [F]
    rw [abs_div, abs_of_pos (hp.trans_le (den hx)), ← one_div]
    exact div_le_div₀ zero_le_one (abs_sin_le_one _) hp (den hx)
  have hd (x : ℝ) (hx : 1 ≤ x) : HasDerivAt F (f x - g x) x := by
    have hn : 2*x+s ≠ 0 := by linarith [den hx]
    unfold F f g
    convert ((((hasDerivAt_id' x).pow 2).add
      ((hasDerivAt_id' x).const_mul s)).sin.div
        (((hasDerivAt_id' x).const_mul 2).add_const s) hn) using 1
    simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one, mul_one, Pi.add_apply, Pi.pow_apply]
    rw [eq_div_iff (pow_ne_zero 2 hn), sub_mul, div_mul_cancel₀ _ (pow_ne_zero 2 hn)]
    ring
  have lim := ((hF.sub_const (F 1)).add
    (intervalIntegral_tendsto_integral_Ioi 1 hg tendsto_id)).const_add
      (∫ x in (0 : ℝ)..1, f x)
  refine ⟨_, lim.congr' ?_⟩
  filter_upwards [eventually_ge_atTop (1 : ℝ)] with b hb
  have hg' : IntervalIntegrable g volume 1 b :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le hb).mpr
      (hg.mono_set (fun _ hx => hx.1))
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun x hx => hd x (by rw [uIcc_of_le hb] at hx; exact hx.1))
    ((hf.intervalIntegrable 1 b).sub hg')
  rw [intervalIntegral.integral_sub (hf.intervalIntegrable 1 b) hg'] at he
  change (∫ x in (0 : ℝ)..1, f x) + (F b - F 1 + ∫ x in (1:ℝ)..b, g x) =
    ∫ x in (0 : ℝ)..b, f x
  rw [← he, sub_add_cancel, intervalIntegral.integral_add_adjacent_intervals
    (hf.intervalIntegrable 0 1) (hf.intervalIntegrable 1 b)]

end

open Topology Filter

theorem putnam_2000_a4 : ∃ y : ℝ, Tendsto (fun B : ℝ => ∫ x in Set.Ioo 0 B, Real.sin x * Real.sin (x ^ 2)) atTop (𝓝 y) := by
  obtain ⟨a, ha⟩ := chirpIntegral (-1) le_rfl
  obtain ⟨b, hb⟩ := chirpIntegral 1 (by norm_num)
  refine ⟨(a - b) / 2, ((ha.sub hb).div_const 2).congr' ?_⟩
  filter_upwards [eventually_ge_atTop (0 : ℝ)] with B hB
  have hc (s : ℝ) : Continuous (fun x : ℝ => Real.cos (x^2 + s*x)) := by fun_prop
  rw [MeasureTheory.setIntegral_congr_set MeasureTheory.Ioo_ae_eq_Ioc,
    ← intervalIntegral.integral_of_le hB,
    ← intervalIntegral.integral_sub ((hc (-1)).intervalIntegrable 0 B)
      ((hc 1).intervalIntegrable 0 B), ← intervalIntegral.integral_div]
  apply intervalIntegral.integral_congr
  intro x _
  dsimp only
  rw [neg_one_mul, ← sub_eq_add_neg, one_mul, Real.cos_sub, Real.cos_add]
  ring
