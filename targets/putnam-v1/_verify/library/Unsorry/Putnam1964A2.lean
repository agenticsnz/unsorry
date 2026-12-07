import Mathlib

open Set
abbrev putnam_1964_a2_solution : ℝ → Set (ℝ → ℝ) := fun _ ↦ ∅

theorem putnam_1964_a2 (α : ℝ) :
    (putnam_1964_a2_solution α =
      {f : ℝ → ℝ | (∀ x ∈ Icc 0 1, f x > 0) ∧ ContinuousOn f (Icc 0 1) ∧
        ∫ x in (0)..1, f x = 1 ∧ ∫ x in (0)..1, x * f x = α ∧
        ∫ x in (0)..1, x ^ 2 * f x = α ^ 2}) := by
  ext f
  simp only [putnam_1964_a2_solution, mem_empty_iff_false, mem_setOf_eq, false_iff]
  rintro ⟨hpos, hcont, hi0, hi1, hi2⟩
  let g : ℝ → ℝ := fun x => (x - α) ^ 2 * f x
  have hg_cont : ContinuousOn g (Icc 0 1) :=
    ((continuous_id.sub continuous_const).pow 2).continuousOn.mul hcont
  have hg_nn : ∀ x ∈ Icc (0 : ℝ) 1, 0 ≤ g x := fun x hx =>
    mul_nonneg (sq_nonneg _) (hpos x hx).le
  have hint0 : IntervalIntegrable f MeasureTheory.volume 0 1 :=
    hcont.intervalIntegrable_of_Icc (by norm_num)
  have hint1 : IntervalIntegrable (fun x => x * f x) MeasureTheory.volume 0 1 :=
    (continuous_id.continuousOn.mul hcont).intervalIntegrable_of_Icc (by norm_num)
  have hint2 : IntervalIntegrable (fun x => x ^ 2 * f x) MeasureTheory.volume 0 1 :=
    ((continuous_id.pow 2).continuousOn.mul hcont).intervalIntegrable_of_Icc (by norm_num)
  have hg_int_zero : ∫ x in (0 : ℝ)..1, g x = 0 := by
    have hfun : g = fun x => x ^ 2 * f x + (-2 * α) * (x * f x) + α ^ 2 * f x := by
      ext x; simp only [g]; ring
    rw [hfun,
      intervalIntegral.integral_add (hint2.add (hint1.const_mul _)) (hint0.const_mul _),
      intervalIntegral.integral_add hint2 (hint1.const_mul _),
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
      hi2, hi1, hi0]
    ring
  have hg_nn_ioc : ∀ x ∈ Ioc (0 : ℝ) 1, 0 ≤ g x := fun x hx => hg_nn x (Ioc_subset_Icc_self hx)
  have hpos_int : 0 < ∫ x in (0 : ℝ)..1, g x := by
    by_cases hα : α = 0
    · refine intervalIntegral.integral_pos (by norm_num : (0 : ℝ) < 1) hg_cont hg_nn_ioc
        ⟨1, by norm_num, ?_⟩
      simp only [g, hα, sub_zero, one_pow, one_mul]
      exact hpos 1 (by norm_num)
    · refine intervalIntegral.integral_pos (by norm_num : (0 : ℝ) < 1) hg_cont hg_nn_ioc
        ⟨0, by norm_num, ?_⟩
      simp only [g, zero_sub, neg_sq]
      exact mul_pos (sq_pos_of_ne_zero hα) (hpos 0 (by norm_num))
  linarith
