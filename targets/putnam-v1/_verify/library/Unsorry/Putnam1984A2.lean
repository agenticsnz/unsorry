import Mathlib

abbrev putnam_1984_a2_solution : ℚ := 2

private lemma geometricDifferenceSum :
    (∑' k : ℕ, (6 : ℝ) ^ (k + 1) /
      ((3 ^ (k + 1 + 1) - 2 ^ (k + 1 + 1)) * (3 ^ (k + 1) - 2 ^ (k + 1)))) = 2 := by
  let f (k : ℕ) : ℝ := 2 ^ (k + 1) / (3 ^ (k + 1) - 2 ^ (k + 1))
  have hp (k : ℕ) : (0 : ℝ) < 3 ^ (k + 1) - 2 ^ (k + 1) :=
    sub_pos.mpr (pow_lt_pow_left₀ (by norm_num) (by norm_num) (Nat.succ_ne_zero k))
  have diff (k : ℕ) : (6 : ℝ) ^ (k + 1) /
      ((3 ^ (k + 1 + 1) - 2 ^ (k + 1 + 1)) * (3 ^ (k + 1) - 2 ^ (k + 1))) =
      f k - f (k + 1) := by
    have h := hp k
    have h' := hp (k + 1)
    dsimp only [f]
    field_simp
    rw [show (6 : ℝ) = 2 * 3 by norm_num, mul_pow,
      pow_succ (3 : ℝ) (k + 1), pow_succ (2 : ℝ) (k + 1)]
    ring
  have hf : Filter.Tendsto f Filter.atTop (nhds 0) := by
    have h := (tendsto_pow_atTop_atTop_of_one_lt (show (1 : ℝ) < 3 / 2 by norm_num)).comp
      (Filter.tendsto_add_atTop_nat 1)
    apply ((Filter.tendsto_atTop_add_const_right _ (-1) h).const_div_atTop 1).congr'
    filter_upwards with k
    change (1 : ℝ) / ((3 / 2) ^ (k + 1) + -1) = f k
    rw [← sub_eq_add_neg, div_pow, div_sub_one (by positivity), div_div_eq_mul_div, one_mul]
  apply HasSum.tsum_eq
  apply (hasSum_iff_tendsto_nat_of_nonneg _ _).mpr
  · simp_rw [diff, Finset.sum_range_sub']
    simpa only [show f 0 = 2 by norm_num [f], sub_zero] using hf.const_sub (2 : ℝ)
  · intro i
    exact div_nonneg (by positivity) (mul_nonneg (hp (i + 1)).le (hp i).le)

theorem putnam_1984_a2 : ∑' k : Set.Ici 1, ((6 : ℝ) ^ (k : ℕ) / ((3 ^ ((k : ℕ) + 1) - 2 ^ ((k : ℕ) + 1)) * (3 ^ (k : ℕ) - 2 ^ (k : ℕ)))) = putnam_1984_a2_solution := by
  let e : ℕ ≃ Set.Ici (1 : ℕ) :=
    ⟨fun n => ⟨n + 1, Nat.succ_pos n⟩, fun n => n.val - 1,
      fun n => by simp, fun n => Subtype.ext (Nat.sub_add_cancel n.property)⟩
  rw [← e.tsum_eq]
  norm_num [putnam_1984_a2_solution]
  exact geometricDifferenceSum
