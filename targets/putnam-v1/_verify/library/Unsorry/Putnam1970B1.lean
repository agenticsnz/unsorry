import Mathlib.Analysis.SumIntegralComparisons
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

open Filter Topology

noncomputable abbrev putnam_1970_b1_solution : ℝ :=
  Real.exp (2 * Real.log 5 - 4 + 2 * Real.arctan 2)

private noncomputable def logQuad (x : ℝ) := Real.log (1 + x ^ 2)

private theorem logQuad_integral :
    (∫ x in (0 : ℝ)..2, logQuad x) = 2 * Real.log 5 - 4 + 2 * Real.arctan 2 := by
  let F (x : ℝ) := x * logQuad x - 2 * x + 2 * Real.arctan x
  have hd (x : ℝ) : HasDerivAt F (logQuad x) x := by
    have hx : 0 < 1 + x ^ 2 := by positivity
    have h : HasDerivAt logQuad (2 * x / (1 + x ^ 2)) x := by
      simpa [logQuad, Pi.pow_def] using
        (((hasDerivAt_id' x).pow 2).const_add 1).log hx.ne'
    convert (((hasDerivAt_id' x).mul h).sub ((hasDerivAt_id' x).const_mul 2)).add
      ((Real.hasDerivAt_arctan x).const_mul 2) using 1
    field_simp
    ring
  have hc : Continuous logQuad :=
    (continuous_const.add (continuous_id.pow 2)).log (fun x => by
      change (1 : ℝ) + x ^ 2 ≠ 0
      positivity)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hd x)
    (hc.intervalIntegrable 0 2)]
  norm_num [F, logQuad]

-- The upper and lower Riemann sums telescope to an error of log 5 / n.
private theorem logQuad_bounds {n : ℕ} (hn : 0 < n) :
    let S := ∑ i ∈ Finset.range (2*n), logQuad ((↑(i+1 : ℕ) : ℝ) / n)
    let I := ∫ x in (0 : ℝ)..2, logQuad x
    I ≤ S / n ∧ S / n ≤ I + Real.log 5 / n := by
  have hn' : 0 < (n : ℝ) := by positivity
  let g (x : ℝ) := logQuad (x / n)
  have mono : MonotoneOn g (Set.Icc 0 (0 + ((2*n : ℕ) : ℝ))) := by
    intro x hx y _ hxy
    apply Real.log_le_log (by positivity)
    exact add_le_add_right (pow_le_pow_left₀ (div_nonneg hx.1 hn'.le)
      (div_le_div_of_nonneg_right hxy hn'.le) 2) _
  have low := mono.sum_le_integral
  have high := mono.integral_le_sum
  simp only [zero_add] at low high
  have endpt : ((2*n : ℕ) : ℝ) / n = 2 := by push_cast; field_simp
  have area : (∫ x in (0 : ℝ)..((2*n : ℕ) : ℝ), g x) =
      n * ∫ x in (0 : ℝ)..2, logQuad x := by
    unfold g
    rw [intervalIntegral.integral_comp_div logQuad hn'.ne', zero_div, endpt, smul_eq_mul]
  have gap := Finset.sum_range_sub (fun i : ℕ => g i) (2*n)
  have htop : g ((2*n : ℕ) : ℝ) = Real.log 5 := by
    unfold g logQuad
    rw [endpt]
    norm_num
  have hzero : g 0 = 0 := by simp [g, logQuad]
  rw [Finset.sum_sub_distrib, htop, Nat.cast_zero, hzero] at gap
  rw [area] at high low
  dsimp only
  constructor
  · rw [le_div_iff₀ hn', mul_comm]
    exact high
  · rw [div_le_iff₀ hn', add_mul, div_mul_cancel₀ _ hn'.ne', mul_comm _ (n : ℝ)]
    change (∑ i ∈ Finset.range (2*n), g (↑(i+1 : ℕ))) ≤ _
    linarith only [gap, low]

-- Take logarithms. The constant term in each of the 2n factors cancels 4 log n.
private theorem product_log_sum {n : ℤ} (hn : 0 < n) :
    (1 / (n : ℝ)^4 * ∏ i ∈ Finset.Icc (1 : ℤ) (2*n),
      ((n^2 + i^2) : ℝ)^((1 : ℝ)/n)) =
    Real.exp ((∑ i ∈ Finset.range (2*n.toNat), logQuad ((↑(i+1 : ℕ) : ℝ) / n)) / n) := by
  have hp : 0 < (n : ℝ) := by exact_mod_cast hn
  let a (i : ℤ) := ((n^2 + i^2) : ℝ)^((1 : ℝ)/n)
  have ha (i : ℤ) : 0 < a i := Real.rpow_pos_of_pos (by positivity) _
  have hprod : 0 < ∏ i ∈ Finset.Icc (1 : ℤ) (2*n), a i :=
    Finset.prod_pos fun i _ => ha i
  change 1 / (n : ℝ)^4 * (∏ i ∈ Finset.Icc (1 : ℤ) (2*n), a i) = _
  rw [← Real.exp_log (mul_pos (one_div_pos.mpr (pow_pos hp 4)) hprod)]
  congr 1
  rw [Real.log_mul (by positivity) hprod.ne', Real.log_div (by norm_num) (by positivity),
    Real.log_one, Real.log_pow, Real.log_prod (fun i _ => (ha i).ne')]
  have term (i : ℕ) : Real.log (a ((i : ℤ) + 1)) =
      (2 * Real.log n + logQuad ((↑(i+1 : ℕ) : ℝ) / n)) / n := by
    have he : (n : ℝ)^2 + (((i : ℤ) + 1 : ℤ) : ℝ)^2 =
        (n : ℝ)^2 * (1 + ((↑(i+1 : ℕ) : ℝ) / n)^2) := by
      push_cast
      field_simp
    unfold a logQuad
    rw [Real.log_rpow (by positivity), he, Real.log_mul (by positivity) (by positivity),
      Real.log_pow]
    push_cast
    ring
  have reindex : (∑ i ∈ Finset.range (2*n.toNat),
      (2 * Real.log n + logQuad ((↑(i+1 : ℕ) : ℝ) / n)) / n) =
      ∑ i ∈ Finset.Icc (1 : ℤ) (2*n), Real.log (a i) := by
    apply Finset.sum_bij (fun (i : ℕ) _ => (i : ℤ) + 1)
    · simp only [Finset.mem_range, Finset.mem_Icc]
      intros
      omega
    · intros
      omega
    · intro i hi
      rw [Finset.mem_Icc] at hi
      exact ⟨(i-1).toNat, Finset.mem_range.mpr (by omega), by omega⟩
    · exact fun i _ => (term i).symm
  rw [← reindex, ← Finset.sum_div, Finset.sum_add_distrib, Finset.sum_const,
    Finset.card_range, nsmul_eq_mul]
  have he : (n.toNat : ℝ) = n := by exact_mod_cast Int.toNat_of_nonneg hn.le
  push_cast
  rw [he]
  field_simp
  ring

theorem putnam_1970_b1 : Tendsto (fun n => 1/(n^4) * ∏ i ∈ Finset.Icc (1 : ℤ) (2*n),
    ((n^2 + i^2) : ℝ)^((1 : ℝ)/n)) atTop (𝓝 putnam_1970_b1_solution) := by
  let I := ∫ x in (0 : ℝ)..2, logQuad x
  let s (n : ℤ) := (∑ i ∈ Finset.range (2*n.toNat), logQuad ((↑(i+1 : ℕ) : ℝ) / n)) / n
  have he : Tendsto (fun n : ℤ => I + Real.log 5 / (n : ℝ)) atTop (𝓝 I) := by
    simpa using (tendsto_const_nhds (x := I)).add
      (tendsto_const_nhds (x := Real.log 5) |>.div_atTop
        (tendsto_intCast_atTop_atTop (R := ℝ)))
  have hb : ∀ᶠ n : ℤ in atTop, I ≤ s n ∧ s n ≤ I + Real.log 5 / n := by
    filter_upwards [eventually_gt_atTop (0 : ℤ)] with n hn
    have h := logQuad_bounds (n := n.toNat) (by omega)
    have hcast : (n.toNat : ℝ) = n := by exact_mod_cast Int.toNat_of_nonneg hn.le
    simpa only [s, I, hcast] using h
  have hs : Tendsto s atTop (𝓝 I) := tendsto_of_tendsto_of_tendsto_of_le_of_le'
    tendsto_const_nhds he (hb.mono fun _ h => h.1) (hb.mono fun _ h => h.2)
  unfold putnam_1970_b1_solution
  rw [← logQuad_integral]
  refine (Real.continuous_exp.continuousAt.tendsto.comp hs).congr' ?_
  filter_upwards [eventually_gt_atTop (0 : ℤ)] with n hn
  exact (product_log_sum hn).symm
