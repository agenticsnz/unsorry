import Mathlib

open RingHom Set
noncomputable abbrev putnam_1977_a4_solution : RatFunc ℝ := RatFunc.X / (1 - RatFunc.X)

theorem putnam_1977_a4 :
    ∀ x ∈ Ioo 0 1,
      putnam_1977_a4_solution.eval (id ℝ) x = ∑' n : ℕ, x ^ 2 ^ n / (1 - x ^ 2 ^ (n + 1)) := by
  intro x hx
  have hx1 := sub_ne_zero.mpr hx.2.ne'
  -- Even after reduction the denominator divides 1 - X.
  have hq : (1 - Polynomial.X : Polynomial ℝ) ≠ 0 := by
    intro h
    apply hx1
    simpa using congrArg (Polynomial.eval x) h
  have eq : putnam_1977_a4_solution =
      algebraMap (Polynomial ℝ) (RatFunc ℝ) Polynomial.X /
      algebraMap (Polynomial ℝ) (RatFunc ℝ) (1 - Polynomial.X) := by
    simp [putnam_1977_a4_solution, RatFunc.algebraMap_X]
  have hd : Polynomial.eval x putnam_1977_a4_solution.denom ≠ 0 := by
    have div := RatFunc.denom_div_dvd (Polynomial.X : Polynomial ℝ) (1 - Polynomial.X)
    rw [← eq] at div
    intro hz
    apply hx1
    simpa using Polynomial.eval_eq_zero_of_dvd_of_eval_eq_zero div hz
  have ev : putnam_1977_a4_solution.eval (id ℝ) x = x / (1 - x) := by
    rw [RatFunc.eval, Polynomial.eval₂_id, Polynomial.eval₂_id, div_eq_div_iff hd hx1]
    simpa using congrArg (Polynomial.eval x) ((RatFunc.num_mul_eq_mul_denom_iff hq).mpr eq)
  rw [ev]
  let a (n : ℕ) := x ^ (2 ^ n)
  let b (n : ℕ) := a n / (1 - a n)
  have lt (n : ℕ) : a n < 1 :=
    pow_lt_one₀ hx.1.le hx.2 (by positivity)
  have diff (n : ℕ) : a n / (1 - a (n + 1)) = b n - b (n + 1) := by
    have hn := sub_ne_zero.mpr (lt n).ne'
    have hs := sub_ne_zero.mpr (lt (n + 1)).ne'
    have he : a (n + 1) = a n ^ 2 := by simp only [a, pow_succ 2 n, pow_mul]
    unfold b
    field_simp
    rw [he]
    ring
  have ha : Filter.Tendsto a Filter.atTop (nhds 0) :=
    (tendsto_pow_atTop_nhds_zero_of_lt_one hx.1.le hx.2).comp
      (tendsto_pow_atTop_atTop_of_one_lt (by decide : 1 < (2 : ℕ)))
  have hb : Filter.Tendsto b Filter.atTop (nhds 0) := by
    simpa [b] using ha.div (tendsto_const_nhds (x := (1 : ℝ)) |>.sub ha)
      (by norm_num : (1 : ℝ) - 0 ≠ 0)
  symm
  apply HasSum.tsum_eq
  apply (hasSum_iff_tendsto_nat_of_nonneg (fun n => div_nonneg
    (pow_nonneg hx.1.le _) (sub_nonneg.mpr (lt (n + 1)).le)) _).mpr
  change Filter.Tendsto (fun N => ∑ n ∈ Finset.range N, a n / (1 - a (n + 1))) _ _
  simp_rw [diff, Finset.sum_range_sub']
  simpa [b, a] using (tendsto_const_nhds (x := b 0)).sub hb
