import Mathlib

open BigOperators Real Nat Topology Rat

theorem induction_divisibility_3div2tooddnp1 (n : ℕ) : 3 ∣ 2 ^ (2 * n + 1) + 1 := by
  induction n with
  | zero => decide
  | succ n ih =>
    have step : 2 ^ (2 * (n + 1) + 1) + 1 =
        2 ^ (2 * n + 1) + 1 + 3 * 2 ^ (2 * n + 1) := by
      rw [show 2 * (n + 1) + 1 = 2 * n + 1 + 2 by omega, pow_add]
      ring
    rw [step]
    exact dvd_add ih (dvd_mul_right _ _)
