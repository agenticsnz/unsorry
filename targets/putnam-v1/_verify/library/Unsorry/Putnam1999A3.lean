import Mathlib

open Filter Topology Metric

theorem putnam_1999_a3 (f : ℝ → ℝ)
    (hf : f = fun x ↦ 1 / (1 - 2 * x - x ^ 2))
    (a : ℕ → ℝ)
    (hf' : ∀ᶠ x in 𝓝 0, Tendsto (fun N : ℕ ↦ ∑ n ∈ Finset.range N, (a n) * x ^ n) atTop (𝓝 (f x)))
    (n : ℕ) :
    ∃ m : ℕ, (a n) ^ 2 + (a (n + 1)) ^ 2 = a m := by
  let U := 1 + Real.sqrt 2
  let V := 1 - Real.sqrt 2
  have uv : U * V = -1 := by unfold U V; nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
  have plus : U + V = 2 := by unfold U V; ring
  have ne : U - V ≠ 0 := by
    unfold U V
    linarith [Real.sqrt_pos.mpr (show (0:ℝ) < 2 by norm_num)]
  let b (i : ℕ) := (U^(i+1) - V^(i+1)) / (U-V)
  -- Convergence at 2x bounds the terms at x by a summable geometric sequence.
  have ha : HasFPowerSeriesAt f (FormalMultilinearSeries.ofScalars ℝ a) 0 := by
    rw [hasFPowerSeriesAt_iff]
    have ht : Tendsto (fun x : ℝ => 2*x) (𝓝 0) (𝓝 0) := by
      simpa using (continuous_const.mul continuous_id : Continuous (fun x : ℝ => 2*x)).tendsto 0
    filter_upwards [hf',ht.eventually hf'] with x hx hy
    have hz : Tendsto (fun i : ℕ => a i * (2*x)^i) atTop (𝓝 0) := by
      have h := (hy.comp (tendsto_add_atTop_nat 1)).sub hy
      simpa [Function.comp_def, Finset.sum_range_succ] using h
    have hs : Summable (fun i : ℕ => a i * x^i) := by
      refine Summable.of_norm_bounded_eventually_nat
        (summable_geometric_of_lt_one (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num)) ?_
      filter_upwards [hz.norm.eventually (gt_mem_nhds (by norm_num : ‖(0:ℝ)‖ < 1))] with i hi
      have he : a i * x^i = a i * (2*x)^i * ((1:ℝ)/2)^i := by
        rw [mul_assoc, ← mul_pow]
        ring_nf
      rw [he,norm_mul, Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ (1/2 : ℝ)^i)]
      exact mul_le_of_le_one_left (by positivity) hi.le
    have e := tendsto_nhds_unique hs.hasSum.tendsto_sum_nat hx
    simpa only [zero_add, FormalMultilinearSeries.coeff_ofScalars, smul_eq_mul,
      mul_comm, e] using hs.hasSum
  have hb : HasFPowerSeriesAt f (FormalMultilinearSeries.ofScalars ℝ b) 0 := by
    rw [hasFPowerSeriesAt_iff]
    have small (t : ℝ) : ∀ᶠ x : ℝ in 𝓝 0, |t*x| < 1 :=
      (show Continuous (fun x : ℝ => |t*x|) by fun_prop).continuousAt.eventually
        (gt_mem_nhds (by simp))
    filter_upwards [small U,small V] with x hx hy
    have hu : 1-U*x ≠ 0 := by linarith [(abs_lt.mp hx).2]
    have hv : 1-V*x ≠ 0 := by linarith [(abs_lt.mp hy).2]
    have den : 1 - 2*x - x^2 = (1-U*x)*(1-V*x) := by
      linear_combination x * plus - x^2 * uv
    have h := (((hasSum_geometric_of_abs_lt_one hx).mul_left U).sub
      ((hasSum_geometric_of_abs_lt_one hy).mul_left V)).div_const (U-V)
    simp only [FormalMultilinearSeries.coeff_ofScalars, smul_eq_mul, zero_add, hf]
    convert h using 1
    · funext j
      simp only [b, mul_pow, pow_succ]
      ring
    · rw [den, ← div_eq_mul_inv, ← div_eq_mul_inv, div_sub_div _ _ hu hv]
      field_simp
      ring
  have eq : a = b :=
    FormalMultilinearSeries.ofScalars_series_injective ℝ ℝ (ha.eq_formalMultilinearSeries hb)
  refine ⟨2*n+2, ?_⟩
  rw [eq]
  have alg (r s : ℝ) :
      (r-s)^2 + (r*U-s*V)^2 = (U-V)*(r^2*U-s^2*V) := by
    linear_combination (r-s)^2 * uv
  unfold b
  rw [show 2*n+2+1 = (n+1)*2+1 by omega, pow_succ U ((n+1)*2), pow_succ V ((n+1)*2),
    pow_mul, pow_mul, pow_succ U (n+1), pow_succ V (n+1)]
  field_simp
  linarith [alg (U^(n+1)) (V^(n+1))]
