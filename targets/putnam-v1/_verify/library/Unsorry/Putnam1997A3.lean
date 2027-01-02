import Mathlib

section

open MeasureTheory Set Filter Topology

private lemma denom97 (n : ℕ) :
    (∏ i : Finset.range n, 2 * ((i : ℝ) + 1)) = (2 : ℝ) ^ n * n.factorial := by
  rw [Finset.prod_coe_sort (Finset.range n) (fun i : ℕ => 2 * ((i : ℝ) + 1)),
     Finset.prod_mul_distrib, Finset.prod_const, Finset.card_range,
    Nat.factorial_eq_prod_range_add_one]
  simp only [Nat.cast_prod, Nat.cast_add, Nat.cast_one]

private noncomputable def G97 (n : ℕ) (x : ℝ) :=
  (x ^ (2*n+1) * Real.exp (-(1/2) * x ^ 2)) / (2 ^ n * (n.factorial : ℝ)) ^ 2

private lemma moment97 (n : ℕ) :
    ∫ x in Ioi (0 : ℝ), G97 n x = (1/2 : ℝ) ^ n / n.factorial := by
  have h := integral_rpow_mul_exp_neg_mul_rpow (p := 2) (q := ↑(2*n+1 : ℕ))
    (b := 1/2) (by norm_num) (by push_cast; linarith [Nat.cast_nonneg (α := ℝ) n]) (by norm_num)
  simp only [Real.rpow_natCast, Real.rpow_two] at h
  rw [neg_div, Real.rpow_neg (by norm_num : (0:ℝ) ≤ 1/2),
    show ((↑(2*n+1 : ℕ) : ℝ) + 1) / 2 = (n : ℝ) + 1 by push_cast; ring,
    Real.Gamma_nat_eq_factorial, ← Nat.cast_add_one, Real.rpow_natCast, pow_succ] at h
  unfold G97
  rw [integral_div, h, div_pow, one_pow]
  have hn : (n.factorial : ℝ) ≠ 0 := by positivity
  field_simp

private lemma limit97 :
    Tendsto (fun t => ∫ x in Icc 0 t, ∑' n, G97 n x) atTop (𝓝 (Real.exp (1/2))) := by
  have hi (n : ℕ) : IntegrableOn (G97 n) (Ioi 0) := by
    by_contra h
    have hh := moment97 n
    rw [integral_undef h] at hh
    exact (show (0:ℝ) < (1/2 : ℝ) ^ n / n.factorial by positivity).ne hh
  have he : HasSum (fun n => (1/2 : ℝ) ^ n / n.factorial) (Real.exp (1/2)) := by
    rw [Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp _
  have hn (n : ℕ) : ∫ x in Ioi (0 : ℝ), ‖G97 n x‖ = (1/2 : ℝ) ^ n / n.factorial := by
    rw [← moment97]
    refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
    exact Real.norm_of_nonneg (by have : 0 < x := hx; unfold G97; positivity)
  have hh := hasSum_integral_of_summable_integral_norm (F := G97) (μ := volume.restrict (Ioi 0))
    hi (by simp_rw [hn]; exact he.summable)
  simp_rw [moment97] at hh
  have hval := hh.unique he
  have hsum : IntegrableOn (fun x => ∑' n, G97 n x) (Ioi 0) := by
    by_contra h
    rw [integral_undef h] at hval
    exact (Real.exp_pos _).ne hval
  rw [← hval]
  refine (intervalIntegral_tendsto_integral_Ioi 0 hsum (tendsto_id : Tendsto (id : ℝ → ℝ) atTop atTop)).congr' ?_
  filter_upwards [eventually_ge_atTop (0 : ℝ)] with t ht
  simp only [id_eq, intervalIntegral.integral_of_le ht, integral_Icc_eq_integral_Ioc]

end

open Filter Topology
noncomputable abbrev putnam_1997_a3_solution : ℝ := Real.sqrt (Real.exp 1)

theorem putnam_1997_a3 (series1 series2 : ℝ → ℝ)
(hseries1 : series1 = fun x => ∑' n : ℕ, (-1)^n * x^(2*n + 1)/(∏ i : Finset.range n, 2 * ((i : ℝ) + 1)))
(hseries2 : series2 = fun x => ∑' n : ℕ, x^(2*n)/(∏ i : Finset.range n, (2 * ((i : ℝ) + 1))^2))
: Tendsto (fun t => ∫ x in Set.Icc 0 t, series1 x * series2 x) atTop (𝓝 (putnam_1997_a3_solution)) := by
  have h₁ (x : ℝ) : series1 x = x * Real.exp (-(1/2) * x ^ 2) := by
    rw [hseries1, Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
    dsimp only
    rw [← tsum_mul_left]
    apply tsum_congr
    intro n
    rw [denom97, pow_add, pow_one, pow_mul, mul_pow, ← neg_div, div_pow]
    ring
  have h₂ (x : ℝ) : series1 x * series2 x = ∑' n, G97 n x := by
    rw [h₁, hseries2]
    dsimp only
    rw [← tsum_mul_left]
    apply tsum_congr
    intro n
    unfold G97
    rw [Finset.prod_pow, denom97, pow_add, pow_one]
    ring
  have he : putnam_1997_a3_solution = Real.exp (1/2) := by
    unfold putnam_1997_a3_solution
    rw [show Real.exp 1 = Real.exp (1/2) ^ 2 by
      rw [sq, ← Real.exp_add]; norm_num, Real.sqrt_sq (Real.exp_pos _).le]
  simp_rw [h₂, he]
  exact limit97
