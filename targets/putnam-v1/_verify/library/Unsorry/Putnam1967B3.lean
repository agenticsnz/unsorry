import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Tactic.FunProp

open MeasureTheory Topology Filter

private theorem bound_on_period {f : ℝ → ℝ} (hc : Continuous f)
    (hp : Function.Periodic f 1) : ∃ C : ℝ, ∀ x, ‖f x‖ ≤ C := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn
    (hc.continuousOn : ContinuousOn f (Set.Icc 0 1))
  refine ⟨C, fun x => ?_⟩
  have he : f (Int.fract x) = f x := by
    simpa only [Int.fract, mul_one] using hp.sub_int_mul_eq (x := x) ⌊x⌋
  rw [← he]
  exact hC _ ⟨Int.fract_nonneg x, (Int.fract_lt_one x).le⟩

private theorem shift_unit_period {h : ℝ → ℝ} (hp : Function.Periodic h 1) (t : ℝ) :
    (∫ x in Set.Ioo (0 : ℝ) 1, h (x + t)) = ∫ x in Set.Ioo (0 : ℝ) 1, h x := by
  rw [← integral_Ioc_eq_integral_Ioo, ← integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le zero_le_one, ← intervalIntegral.integral_of_le zero_le_one,
    intervalIntegral.integral_comp_add_right, zero_add, add_comm 1]
  simpa only [zero_add] using hp.intervalIntegral_add_eq t 0

theorem putnam_1967_b3 (f g : ℝ → ℝ)
    (fgcont : Continuous f ∧ Continuous g)
    (fgperiod : Function.Periodic f 1 ∧ Function.Periodic g 1) :
    Tendsto (fun n : ℤ => ∫ x in Set.Ioo 0 1, f x * g (n * x)) atTop
      (𝓝 ((∫ x in Set.Ioo 0 1, f x) * (∫ x in Set.Ioo 0 1, g x))) := by
  obtain ⟨hf, hg⟩ := fgcont
  obtain ⟨pf, pg⟩ := fgperiod
  obtain ⟨A, hA⟩ := bound_on_period hf pf
  obtain ⟨B, hB⟩ := bound_on_period hg pg
  have hA0 := (norm_nonneg _).trans (hA 0)
  let μ := volume.restrict (Set.Ioo (0 : ℝ) 1)
  -- Average over the phase t twice, with and without compensating the shift in f.
  let F (n : ℤ) (p : ℝ × ℝ) := f (p.1 + p.2 / n) * g (p.2 + n * p.1)
  let G (n : ℤ) (p : ℝ × ℝ) := f p.1 * g (p.2 + n * p.1)
  have hFi (n : ℤ) : Integrable (F n) (μ.prod μ) := by
    apply (integrable_const (A * B)).mono' (show Continuous (F n) by unfold F; fun_prop).aestronglyMeasurable
    exact Eventually.of_forall fun p => by
      unfold F
      rw [norm_mul]
      exact mul_le_mul (hA _) (hB _) (norm_nonneg _) hA0
  have hGi (n : ℤ) : Integrable (G n) (μ.prod μ) := by
    apply (integrable_const (A * B)).mono' (show Continuous (G n) by unfold G; fun_prop).aestronglyMeasurable
    exact Eventually.of_forall fun p => by
      unfold G
      rw [norm_mul]
      exact mul_le_mul (hA _) (hB _) (norm_nonneg _) hA0
  have hF (n : ℤ) (hn : 0 < n) :
      (∫ p, F n p ∂μ.prod μ) = ∫ x, f x * g (n * x) ∂μ := by
    have pn : Function.Periodic (fun x => f x * g (n * x)) 1 := by
      intro x
      simp only [pf x, mul_add, pg.int_mul n (n * x)]
    have hshift (t : ℝ) : (∫ x, F n (x, t) ∂μ) = ∫ x, f x * g (n * x) ∂μ := by
      have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
      have he (x : ℝ) : (n : ℝ) * (x + t / n) = t + n * x := by
        rw [mul_add, mul_div_cancel₀ _ hn', add_comm]
      simpa only [F, he] using shift_unit_period pn (t / n)
    rw [integral_prod_symm _ (hFi n)]
    simp_rw [hshift]
    simp [μ]
  have hG (n : ℤ) : (∫ p, G n p ∂μ.prod μ) = (∫ x, f x ∂μ) * ∫ x, g x ∂μ := by
    rw [integral_prod _ (hGi n), ← integral_mul_const]
    apply integral_congr_ae
    exact Eventually.of_forall fun x => by
      simp only [G, integral_const_mul, μ, shift_unit_period pg]
  -- The compensation goes to zero pointwise and the periodic factors are bounded.
  have lim : Tendsto (fun n : ℤ => ∫ p, F n p - G n p ∂μ.prod μ) atTop (𝓝 0) := by
    rw [← integral_zero (μ := μ.prod μ) (G := ℝ)]
    apply tendsto_integral_filter_of_dominated_convergence (fun _ => A * B + A * B)
    · exact Eventually.of_forall fun n => ((hFi n).sub (hGi n)).aestronglyMeasurable
    · exact Eventually.of_forall fun n => Eventually.of_forall fun p => by
        apply (norm_sub_le _ _).trans
        unfold F G
        rw [norm_mul, norm_mul]
        exact add_le_add (mul_le_mul (hA _) (hB _) (norm_nonneg _) hA0)
          (mul_le_mul (hA _) (hB _) (norm_nonneg _) hA0)
    · exact integrable_const _
    · refine Eventually.of_forall fun p => ?_
      have ht : Tendsto (fun n : ℤ => p.1 + p.2 / (n : ℝ)) atTop (𝓝 p.1) := by
        simpa using (tendsto_const_nhds (x := p.1)).add
          (tendsto_const_nhds (x := p.2) |>.div_atTop
            (tendsto_intCast_atTop_atTop (R := ℝ)))
      have hdiff := tendsto_iff_norm_sub_tendsto_zero.mp (hf.continuousAt.tendsto.comp ht)
      simp only [F, G, ← sub_mul]
      apply Tendsto.zero_mul_isBoundedUnder_le
      · exact tendsto_zero_iff_norm_tendsto_zero.mpr hdiff
      · exact isBoundedUnder_of_eventually_le (a := B) (Eventually.of_forall fun _ => hB _)
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  apply tendsto_zero_iff_norm_tendsto_zero.mp
  refine lim.congr' ?_
  filter_upwards [eventually_gt_atTop (0 : ℤ)] with n hn
  rw [integral_sub (hFi n) (hGi n), hF n hn, hG n]
