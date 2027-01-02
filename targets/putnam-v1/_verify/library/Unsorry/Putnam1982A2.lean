import Mathlib

open Set Function Filter Topology Polynomial Real
abbrev putnam_1982_a2_solution : Prop := True

theorem putnam_1982_a2 (B : ℕ → ℝ → ℝ)
(hB : B = fun (n : ℕ) (x : ℝ) ↦ ∑ k ∈ Finset.Icc 1 n, (k : ℝ) ^ x)
(f : ℕ → ℝ)
(hf : f = fun n ↦ B n (logb n 2) / (n * logb 2 n) ^ 2)
: (∃ L : ℝ, Tendsto (fun N ↦ ∑ j ∈ Finset.Icc 2 N, f j) atTop (𝓝 L)) ↔ putnam_1982_a2_solution := by
  refine iff_of_true ?_ trivial
  let g (n : ℕ) := (8 : ℝ) / (n * (1 + logb 2 n)^2)
  have base : (1 : ℝ) < 2 := by norm_num
  have gs : Summable g := by
    have mono : ∀ ⦃m n : ℕ⦄, 0 < m → m ≤ n → g n ≤ g m := by
      intro m n hm hmn
      have hm' : (1 : ℝ) ≤ m := by exact_mod_cast hm
      have hm0 := logb_nonneg base hm'
      have hlog := logb_le_logb_of_le base (zero_lt_one.trans_le hm')
        (show (m : ℝ) ≤ n by exact_mod_cast hmn)
      unfold g
      gcongr
    rw [← summable_condensed_iff_of_nonneg (f := g) (fun n => by unfold g; positivity) mono]
    -- At powers of two the comparison collapses to an inverse-square series.
    have hi := (summable_nat_add_iff 1).mpr
      ((Real.summable_one_div_nat_pow (p := 2)).mpr (by decide))
    refine (hi.mul_left (8 : ℝ)).congr fun k => ?_
    unfold g
    push_cast
    rw [logb_pow, logb_self_eq_one base, mul_one, add_comm (1 : ℝ)]
    field_simp
  have fs : Summable f := by
    refine Summable.of_norm_bounded_eventually_nat gs ?_
    filter_upwards [eventually_ge_atTop 2] with n hn
    have hn' : 2 ≤ (n : ℝ) := by exact_mod_cast hn
    have ho : 1 < (n : ℝ) := base.trans_le hn'
    have hl : 1 ≤ logb 2 n := by
      simpa [logb_self_eq_one base] using logb_le_logb_of_le base zero_lt_two hn'
    have hp : 0 < logb 2 n := zero_lt_one.trans_le hl
    have hB0 : 0 ≤ B n (logb n 2) := by
      rw [hB]
      exact Finset.sum_nonneg (fun k _ => by positivity)
    have hBn : B n (logb n 2) ≤ (n : ℝ) * 2 := by
      rw [hB]
      calc
        _ ≤ ∑ _ ∈ Finset.Icc 1 n, (2 : ℝ) := by
          refine Finset.sum_le_sum fun k hk => ?_
          have hkn : (k : ℝ) ≤ n := by exact_mod_cast (Finset.mem_Icc.mp hk).2
          exact (Real.rpow_le_rpow (by positivity) hkn (logb_nonneg ho base.le)).trans_eq
            (rpow_logb (by linarith) ho.ne' zero_lt_two)
        _ = _ := by simp [Nat.card_Icc]
    rw [hf, Real.norm_eq_abs, abs_of_nonneg (div_nonneg hB0 (sq_nonneg _))]
    calc
      _ ≤ (n : ℝ) * 2 / (n * logb 2 n)^2 :=
        div_le_div_of_nonneg_right hBn (sq_nonneg _)
      _ = 8 / (n * (2 * logb 2 n)^2) := by field_simp; ring
      _ ≤ g n := by unfold g; gcongr; linarith
  refine ⟨(∑' n, f n) - ∑ j ∈ Finset.range 2, f j, ?_⟩
  have ht := (fs.hasSum.tendsto_sum_nat.comp (tendsto_add_atTop_nat 1)).sub_const
    (∑ j ∈ Finset.range 2, f j)
  refine ht.congr' ?_
  filter_upwards [eventually_ge_atTop 2] with n hn
  rw [← Finset.Ico_add_one_right_eq_Icc, Finset.sum_Ico_eq_sub f (by omega)]
  rfl
