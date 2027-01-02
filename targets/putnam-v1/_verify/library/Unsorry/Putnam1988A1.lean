import Mathlib

open MeasureTheory
abbrev putnam_1988_a1_solution : ℝ := 6

theorem putnam_1988_a1 (R : Set (Fin 2 → ℝ))
    (hR : R = {p | |p 0| - |p 1| ≤ 1 ∧ |p 1| ≤ 1}) :
    (volume R).toReal = putnam_1988_a1_solution := by
  let S : Set (ℝ × ℝ) := {p | |p.1| - |p.2| ≤ 1 ∧ |p.2| ≤ 1}
  have sm : MeasurableSet S := by
    exact (measurableSet_le (measurable_fst.abs.sub measurable_snd.abs)
      measurable_const).inter (measurableSet_le measurable_snd.abs measurable_const)
  have mv : volume R = volume S := by
    rw [hR]
    exact (volume_preserving_finTwoArrow ℝ).measure_preimage_equiv S
  let w (y : ℝ) := 2 * (1 + |y|)
  let I := Set.Icc (-1 : ℝ) 1
  -- Each nonempty horizontal slice is a closed interval.
  have slice (y : ℝ) : volume ((fun x : ℝ => (x,y)) ⁻¹' S) =
      I.indicator (fun u => ENNReal.ofReal (w u)) y := by
    by_cases h : y ∈ I
    · rw [Set.indicator_of_mem h]
      have h' : |y| ≤ 1 := abs_le.mpr h
      have he : (fun x : ℝ => (x,y)) ⁻¹' S = Set.Icc (-(1+|y|)) (1+|y|) := by
        ext x
        change (|x| - |y| ≤ 1 ∧ |y| ≤ 1) ↔ _
        rw [and_iff_left h', sub_le_iff_le_add, abs_le]
        rfl
      rw [he, Real.volume_Icc]
      congr 1
      unfold w
      ring
    · rw [Set.indicator_of_notMem h]
      have he : (fun x : ℝ => (x,y)) ⁻¹' S = ∅ := by
        exact Set.eq_empty_of_forall_notMem fun _ hx => h (abs_le.mp hx.2)
      rw [he,measure_empty]
  have cw : Continuous w := by unfold w; fun_prop
  have area : volume R = ENNReal.ofReal (∫ y in (-1 : ℝ)..1, w y) := by
    rw [mv, Measure.volume_eq_prod, Measure.prod_apply_symm sm]
    simp_rw [slice]
    rw [lintegral_indicator (show MeasurableSet I from measurableSet_Icc),
      ← ofReal_integral_eq_lintegral_ofReal (cw.integrableOn_Icc :
        IntegrableOn w I volume) (Filter.Eventually.of_forall fun y => by
          change 0 ≤ w y
          unfold w
          positivity)]
    rw [integral_Icc_eq_integral_Ioc, intervalIntegral.integral_of_le (by norm_num)]
  have val : (∫ y in (-1 : ℝ)..1, w y) = 6 := by
    rw [← intervalIntegral.integral_add_adjacent_intervals
      (cw.intervalIntegrable (-1) 0) (cw.intervalIntegrable 0 1)]
    have neg : (∫ y in (-1 : ℝ)..0, w y) = ∫ y in (-1 : ℝ)..0, 2 * (1-y) := by
      apply intervalIntegral.integral_congr
      intro y hy
      rw [Set.uIcc_of_le (by norm_num : (-1:ℝ) ≤ 0)] at hy
      simp [w, abs_of_nonpos hy.2, sub_eq_add_neg]
    have pos : (∫ y in (0 : ℝ)..1, w y) = ∫ y in (0 : ℝ)..1, 2 * (1+y) := by
      apply intervalIntegral.integral_congr
      intro y hy
      rw [Set.uIcc_of_le zero_le_one] at hy
      simp [w, abs_of_nonneg hy.1]
    rw [neg, pos, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_sub (continuous_const (y := (1 : ℝ)) |>.intervalIntegrable _ _)
        ((show Continuous (fun x : ℝ => x) from continuous_id).intervalIntegrable _ _),
      intervalIntegral.integral_add (continuous_const (y := (1 : ℝ)) |>.intervalIntegrable _ _)
        ((show Continuous (fun x : ℝ => x) from continuous_id).intervalIntegrable _ _)]
    norm_num [integral_id]
  rw [area,val]
  norm_num [putnam_1988_a1_solution]
