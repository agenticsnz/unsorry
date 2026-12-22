import Mathlib.Analysis.Convolution
import Mathlib.MeasureTheory.Measure.Lebesgue.Integral
import Mathlib.Tactic.Linarith

open MeasureTheory Set

-- Extend by zero. The autocorrelation is even, so exactly half its integral
-- is on the positive half-line, and the integrand vanishes for shifts ≥ 1.
private theorem half_autocorrelation (u : ℝ → ℝ) (hu : IntegrableOn u (Icc 0 1)) :
    ∃ C : ℝ → ℝ, Integrable C ∧
      (∀ x ≥ 0, C x = ∫ y in Ioo x 1, u y * u (y - x)) ∧
      2 * (∫ x in Ioo (0 : ℝ) 1, C x) = (∫ x in Ioo (0 : ℝ) 1, u x) ^ 2 := by
  let v := (Ioo (0 : ℝ) 1).indicator u
  have hv : Integrable v := (integrable_indicator_iff measurableSet_Ioo).mpr
    (hu.mono_set Ioo_subset_Icc_self)
  let C (x : ℝ) := ∫ y, v y * v (y - x)
  have hc : C = convolution v (fun x => v (-x)) (ContinuousLinearMap.mul ℝ ℝ) volume := by
    funext x
    rw [convolution_def]
    simp only [neg_sub, ContinuousLinearMap.mul_apply', C]
  have hi : Integrable C := by
    rw [hc]
    exact hv.integrable_convolution _ hv.comp_neg
  have hpos (x : ℝ) (hx : 0 ≤ x) : C x = ∫ y in Ioo x 1, u y * u (y - x) := by
    rw [← integral_indicator measurableSet_Ioo]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    by_cases h : y ∈ Ioo x 1
    · have hy : y ∈ Ioo (0 : ℝ) 1 := ⟨hx.trans_lt h.1, h.2⟩
      have hd : y - x ∈ Ioo (0 : ℝ) 1 := ⟨sub_pos.mpr h.1, (sub_le_self y hx).trans_lt h.2⟩
      simp only [v, indicator_of_mem h, indicator_of_mem hy, indicator_of_mem hd]
    · rw [indicator_of_notMem h]
      by_cases hy : y ∈ Ioo (0 : ℝ) 1
      · have hd : y - x ∉ Ioo (0 : ℝ) 1 := fun hh => h ⟨sub_pos.mp hh.1, hy.2⟩
        simp only [v, indicator_of_notMem hd, mul_zero]
      · simp only [v, indicator_of_notMem hy, zero_mul]
  have heven (x : ℝ) : C (-x) = C x := by
    unfold C
    rw [← integral_add_right_eq_self (fun y => v y * v (y - x)) x]
    simp only [sub_neg_eq_add, add_sub_cancel_right, mul_comm]
  have habs (x : ℝ) : C |x| = C x := by
    rcases le_total 0 x with h | h
    · rw [abs_of_nonneg h]
    · rw [abs_of_nonpos h, heven]
  have hcut : (∫ x in Ioi (0 : ℝ), C x) = ∫ x in Ioo (0 : ℝ) 1, C x := by
    rw [← integral_indicator measurableSet_Ioi, ← integral_indicator measurableSet_Ioo]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun x => ?_
    by_cases hx : 0 < x
    · rw [indicator_of_mem (show x ∈ Ioi (0 : ℝ) from hx)]
      by_cases h : x < 1
      · rw [indicator_of_mem (show x ∈ Ioo (0 : ℝ) 1 from ⟨hx, h⟩)]
      · rw [indicator_of_notMem (show x ∉ Ioo (0 : ℝ) 1 from fun hh => h hh.2),
          hpos x hx.le, Ioo_eq_empty_of_le (le_of_not_gt h)]
        simp
    · simp [indicator, hx]
  refine ⟨C, hi, hpos, ?_⟩
  rw [← hcut, ← integral_comp_abs]
  simp_rw [habs]
  rw [hc, integral_convolution _ hv hv.comp_neg, integral_neg_eq_self]
  simp only [ContinuousLinearMap.mul_apply', v, integral_indicator measurableSet_Ioo, sq]

theorem putnam_1967_a4 (lambda : ℝ) (hlambda : lambda > 1 / 2) :
    ¬∃ u : ℝ → ℝ, IntegrableOn u (Icc 0 1) ∧ ∀ x ∈ Icc 0 1,
      u x = 1 + lambda * (∫ y in Ioo x 1, u y * u (y - x)) := by
  rintro ⟨u, hu, he⟩
  obtain ⟨C, hi, hpos, hhalf⟩ := half_autocorrelation u hu
  let m := ∫ x in Ioo (0 : ℝ) 1, u x
  have hm : m = 1 + lambda * (∫ x in Ioo (0 : ℝ) 1, C x) := by
    calc
      m = ∫ x in Ioo (0 : ℝ) 1, (1 + lambda * C x) := by
        apply setIntegral_congr_fun measurableSet_Ioo
        intro x hx
        rw [he x (Ioo_subset_Icc_self hx), ← hpos x hx.1.le]
      _ = _ := by
        rw [integral_add (integrable_const _) ((hi.integrableOn).const_mul lambda),
          integral_const_mul]
        simp
  change 2 * _ = m ^ 2 at hhalf
  have heq : 2 * m = 2 + lambda * m ^ 2 := by rw [← hhalf, hm]; ring
  have hn : m ≠ 0 := by intro h; rw [h] at heq; norm_num at heq
  nlinarith only [heq, mul_lt_mul_of_pos_right hlambda (sq_pos_of_ne_zero hn),
    sq_nonneg (m - 2)]
