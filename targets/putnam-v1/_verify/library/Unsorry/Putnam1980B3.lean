import Mathlib

abbrev putnam_1980_b3_solution : Set ℝ := {a : ℝ | a ≥ 3}

theorem putnam_1980_b3 (a : ℝ)
(u : ℕ → ℝ)
(hu : u 0 = a ∧ (∀ n : ℕ, u (n + 1) = 2 * u n - n ^ 2))
: (∀ n : ℕ, u n > 0) ↔ a ∈ putnam_1980_b3_solution := by
  have hu' (n : ℕ) : u n = (n : ℝ) ^ 2 + 2 * n + 3 + (a - 3) * 2 ^ n := by
    induction n with
    | zero => simp [hu.1]
    | succ n ih =>
      rw [hu.2, ih, Nat.cast_succ, pow_succ]
      ring
  change (∀ n, u n > 0) ↔ 3 ≤ a
  constructor
  · intro h
    have hlim : Filter.Tendsto (fun n : ℕ => ((n : ℝ) ^ 2 + 2 * n + 3) / 2 ^ n)
        Filter.atTop (nhds 0) := by
      have t (k : ℕ) := tendsto_pow_const_div_const_pow_of_one_lt k (by norm_num : (1 : ℝ) < 2)
      simpa only [pow_one, pow_zero, add_div, ← mul_div_assoc, mul_one, mul_zero, add_zero]
        using ((t 2).add ((t 1).const_mul 2)).add ((t 0).const_mul 3)
    have hbound : 3 - a ≤ 0 := by
      refine ge_of_tendsto' hlim fun n => ?_
      apply (le_div_iff₀ (by positivity : (0 : ℝ) < 2 ^ n)).2
      linarith [h n, hu' n]
    linarith
  · intro ha n
    rw [hu' n]
    have : 0 ≤ a - 3 := sub_nonneg.mpr ha
    positivity
