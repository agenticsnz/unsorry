import Mathlib

open Filter Topology
noncomputable abbrev putnam_1991_a5_solution : ℝ := 1 / 3

theorem putnam_1991_a5 (f : Set.Icc (0 : ℝ) 1 → ℝ)
  (hf : ∀ y : Set.Icc 0 1, f y = ∫ x in Set.Ioo 0 y, Real.sqrt (x ^ 4 + (y - y ^ 2) ^ 2)) :
  IsGreatest (f '' (Set.Icc 0 1)) putnam_1991_a5_solution := by
  have form (y : Set.Icc (0 : ℝ) 1) :
      f y = ∫ x in (0 : ℝ)..y.val, Real.sqrt (x^4 + (y.val - y.val^2)^2) := by
    rw [hf, intervalIntegral.integral_of_le y.property.1, MeasureTheory.integral_Ioc_eq_integral_Ioo,
      ← MeasureTheory.integral_indicator measurableSet_Ioo]
    let v (x : ℝ) := Real.sqrt (x^4 + (y.val - y.val^2)^2)
    have hsub : Set.Ioo (0:ℝ) y.val ⊆ Set.Icc 0 1 := fun _ h =>
      ⟨h.1.le, h.2.le.trans y.property.2⟩
    have e : (Set.Ioo 0 y).indicator (fun x => v x.val) =
        fun x : Set.Icc (0:ℝ) 1 => (Set.Ioo 0 y.val).indicator v x.val := by
      funext x
      by_cases h : x ∈ Set.Ioo 0 y
      · rw [Set.indicator_of_mem h,
          Set.indicator_of_mem (show x.val ∈ Set.Ioo 0 y.val from h)]
      · rw [Set.indicator_of_notMem h,
          Set.indicator_of_notMem (show x.val ∉ Set.Ioo 0 y.val from h)]
    rw [e,MeasureTheory.integral_subtype measurableSet_Icc ((Set.Ioo 0 y.val).indicator v),
      MeasureTheory.setIntegral_indicator measurableSet_Ioo, Set.inter_eq_self_of_subset_right hsub]
  constructor
  · refine ⟨1,⟨zero_le_one,le_rfl⟩,?_⟩
    rw [form]
    change (∫ x in (0 : ℝ)..1, Real.sqrt (x^4 + (1 - 1^2)^2)) = _
    have eq (x : ℝ) : Real.sqrt (x^4 + (1 - 1^2)^2) = x^2 := by
      rw [show x^4 + (1 - 1^2)^2 = (x^2)^2 by ring, Real.sqrt_sq (sq_nonneg _)]
    simp_rw [eq]
    norm_num [integral_pow,putnam_1991_a5_solution]
  · rintro _ ⟨y,_,rfl⟩
    obtain ⟨hy,hu⟩ := y.property
    change 0 ≤ y.val at hy
    change y.val ≤ 1 at hu
    let t := y.val - y.val^2
    have ht : 0 ≤ t := by unfold t; nlinarith
    rw [form]
    calc
      _ ≤ ∫ x in (0 : ℝ)..y.val, x^2+t := by
        refine intervalIntegral.integral_mono_on hy
          (Continuous.intervalIntegrable (by fun_prop) _ _)
          (Continuous.intervalIntegrable (by fun_prop) _ _) ?_
        intro x _
        apply Real.sqrt_le_iff.mpr
        exact ⟨add_nonneg (sq_nonneg _) ht, by
          change x^4+t^2 ≤ (x^2+t)^2
          nlinarith [mul_nonneg (sq_nonneg x) ht]⟩
      _ = y.val^2 - 2*y.val^3/3 := by
        rw [intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
          (Continuous.intervalIntegrable (by fun_prop) _ _),
          integral_pow,intervalIntegral.integral_const,smul_eq_mul]
        unfold t
        push_cast
        ring
      _ ≤ putnam_1991_a5_solution := by
        unfold putnam_1991_a5_solution
        nlinarith [mul_nonneg (sq_nonneg (1-y.val)) (show 0 ≤ 1+2*y.val by linarith)]
