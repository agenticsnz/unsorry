import Mathlib

abbrev putnam_1986_a2_solution : ℕ := 3

theorem putnam_1986_a2 : (Nat.floor ((10 ^ 20000 : ℝ) / (10 ^ 100 + 3)) % 10 = putnam_1986_a2_solution) := by
  -- Break the large power into blocks and evaluate the natural quotient exactly.
  have h := Nat.floor_div_eq_div (K := ℝ) ((10 ^ 100) ^ 200) (10 ^ 100 + 3)
  simp only [Nat.cast_pow, Nat.cast_add, Nat.cast_ofNat] at h
  rw [show (10 : ℝ) ^ 20000 = (10 ^ 100) ^ 200 from pow_mul 10 100 200, h]
  decide +kernel
