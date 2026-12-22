import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.MeasureTheory.Function.JacobianOneDim
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

open Filter Topology Set MeasureTheory

private noncomputable def sophTerm (n : ℕ) (x : ℝ) :=
  (Real.log x * x) ^ n / n.factorial

-- Substituting x = exp(-t) reduces each coefficient to a Gamma integral.
private theorem sophTerm_integral (n : ℕ) :
    (∫ x in Ioo (0 : ℝ) 1, sophTerm n x) =
      (-1 : ℝ)^n * (1 / ((n : ℝ) + 1))^(n+1) := by
  let f (t : ℝ) := Real.exp (-t)
  have image : f '' Ioi 0 = Ioo 0 1 := by
    ext x
    constructor
    · rintro ⟨t, ht, rfl⟩
      exact ⟨Real.exp_pos _, Real.exp_lt_one_iff.mpr (neg_neg_of_pos ht)⟩
    · rintro ⟨h, h'⟩
      exact ⟨-Real.log x, neg_pos.mpr (Real.log_neg h h'), by simp [f, Real.exp_log h]⟩
  have hd (x : ℝ) (_ : x ∈ Ioi 0) : HasDerivWithinAt f (-f x) (Ioi 0) x := by
    simpa [f] using ((hasDerivAt_id' x).neg.exp.hasDerivWithinAt (s := Ioi 0))
  have inj : InjOn f (Ioi 0) := by
    intro x _ y _ h
    exact neg_injective (Real.exp_injective h)
  have pos : 0 < (n : ℝ) + 1 := by positivity
  have gamma := Real.integral_rpow_mul_exp_neg_mul_Ioi pos pos
  rw [Real.Gamma_nat_eq_factorial, ← Nat.cast_succ, Real.rpow_natCast] at gamma
  simp only [Nat.cast_succ, add_sub_cancel_right, Real.rpow_natCast] at gamma
  rw [← image, integral_image_eq_integral_abs_deriv_smul measurableSet_Ioi hd inj]
  have he (t : ℝ) : |-f t| • sophTerm n (f t) =
      ((-1 : ℝ)^n / n.factorial) * (t^n * Real.exp (-(((n : ℝ) + 1) * t))) := by
    unfold sophTerm f
    rw [smul_eq_mul, abs_neg, abs_of_pos (Real.exp_pos _), Real.log_exp, mul_pow,
      neg_eq_neg_one_mul t, mul_pow, show -(((n : ℝ) + 1) * t) = (n : ℝ) * (-1 * t) + -1 * t by ring,
      Real.exp_add, Real.exp_nat_mul]
    ring
  simp_rw [he]
  rw [integral_const_mul, gamma]
  have hn : (n.factorial : ℝ) ≠ 0 := by positivity
  field_simp

-- On (0,1) the exponential series is dominated by the series for exp(1).
private theorem sophTerm_sum :
    HasSum (fun n => ∫ x in Ioo (0 : ℝ) 1, sophTerm n x)
      (∫ x in Ioo (0 : ℝ) 1, x ^ x) := by
  apply hasSum_integral_of_dominated_convergence
    (fun (n : ℕ) (_ : ℝ) => (1 : ℝ)^n / n.factorial)
  · intro n
    exact (((Real.measurable_log.mul measurable_id).pow_const n).div_const
      (n.factorial : ℝ)).aestronglyMeasurable
  · intro n
    filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioo] with x hx
    have hlog := Real.log_le_sub_one_of_pos (inv_pos.mpr hx.1)
    rw [Real.log_inv] at hlog
    have hle : |Real.log x * x| ≤ 1 := by
      rw [abs_mul, abs_of_nonpos (Real.log_nonpos hx.1.le hx.2.le), abs_of_pos hx.1]
      calc
        _ ≤ x⁻¹ * x := mul_le_mul_of_nonneg_right (by linarith only [hlog]) hx.1.le
        _ = 1 := inv_mul_cancel₀ hx.1.ne'
    have hfac : |(n.factorial : ℝ)| = n.factorial := abs_of_nonneg (by positivity)
    rw [Real.norm_eq_abs, sophTerm, abs_div, abs_pow, hfac]
    exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg _) hle n) (by positivity)
  · exact Eventually.of_forall fun _ => (NormedSpace.expSeries_div_hasSum_exp (1 : ℝ)).summable
  · exact integrable_const _
  · filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioo] with x hx
    rw [Real.rpow_def_of_pos hx.1, Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp _

theorem putnam_1969_a4 : Tendsto
    (fun n => ∑ i ∈ Finset.Icc (1 : ℤ) n, (-1)^(i+1)*(i : ℝ)^(-i))
    atTop (𝓝 (∫ x in Ioo (0 : ℝ) 1, x^x)) := by
  have ht : Tendsto Int.toNat atTop atTop := by
    apply Filter.tendsto_atTop.2
    intro b
    filter_upwards [eventually_ge_atTop (b : ℤ)] with n hn
    omega
  refine (sophTerm_sum.tendsto_sum_nat.comp ht).congr' (Eventually.of_forall fun n => ?_)
  apply Finset.sum_bij (fun (i : ℕ) _ => (i : ℤ) + 1)
  · simp only [Finset.mem_Icc, Finset.mem_range]
    intros
    omega
  · intros
    omega
  · intro i hi
    rw [Finset.mem_Icc] at hi
    exact ⟨(i-1).toNat, Finset.mem_range.mpr (by omega), by omega⟩
  · intro i _
    rw [sophTerm_integral, show (i : ℤ) + 1 + 1 = ↑(i+2 : ℕ) by omega, zpow_natCast,
      pow_add (-1 : ℝ) i 2, zpow_neg, show (i : ℤ) + 1 = ↑(i+1 : ℕ) by omega, zpow_natCast]
    simp [one_div, inv_pow]
