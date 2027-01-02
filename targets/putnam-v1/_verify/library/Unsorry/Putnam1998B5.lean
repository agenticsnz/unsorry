import Mathlib

open Set Function Metric
abbrev putnam_1998_b5_solution : ℕ := 1

theorem putnam_1998_b5 (N : ℕ)
(hN : N = ∑ i ∈ Finset.range 1998, 10^i)
: putnam_1998_b5_solution = (Nat.floor (10^1000 * Real.sqrt N)) % 10 := by
  -- Locate the scaled square root between consecutive integers by squaring.
  let q : ℕ := (10 ^ 1999 - 7) / 3
  have lower : q ^ 2 ≤ 10 ^ 2000 * N := by
    rw [hN, Nat.geomSum_eq (by decide : 2 ≤ 10)]
    unfold q
    decide +kernel
  have upper : 10 ^ 2000 * N < (q + 1) ^ 2 := by
    rw [hN, Nat.geomSum_eq (by decide : 2 ≤ 10)]
    unfold q
    decide +kernel
  have hs : (10 ^ 1000 * Real.sqrt N) ^ 2 = (10 : ℝ) ^ 2000 * N := by
    rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg N), ← pow_mul]
  have pos : 0 ≤ 10 ^ 1000 * Real.sqrt N :=
    mul_nonneg (pow_nonneg (by norm_num : (0 : ℝ) ≤ 10) _) (Real.sqrt_nonneg _)
  have hf : Nat.floor (10 ^ 1000 * Real.sqrt N) = q := by
    apply (Nat.floor_eq_iff pos).mpr
    constructor
    · apply le_of_sq_le_sq _ pos
      rw [hs]
      exact_mod_cast lower
    · apply lt_of_pow_lt_pow_left₀ 2 (add_nonneg (Nat.cast_nonneg q) zero_le_one)
      rw [hs]
      exact_mod_cast upper
  rw [hf]
  unfold q
  decide +kernel
