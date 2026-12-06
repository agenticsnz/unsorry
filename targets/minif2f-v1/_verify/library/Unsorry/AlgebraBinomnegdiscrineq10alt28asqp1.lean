import Mathlib

/-!
Goal `algebra-binomnegdiscrineq-10alt28asqp1`:
Completing the square gives `28 * a^2 - 10 * a + 1 = (28 * a - 5)^2 / 28 + 3 / 28 ≥ 0`.
-/

theorem algebra_binomnegdiscrineq_10alt28asqp1 (a : ℝ) : 10 * a ≤ 28 * a ^ 2 + 1 := by
  nlinarith [sq_nonneg (28 * a - 5)]
