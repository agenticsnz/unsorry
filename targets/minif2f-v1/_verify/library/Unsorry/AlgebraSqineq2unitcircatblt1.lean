import Mathlib

/-!
Goal `algebra-sqineq-2unitcircatblt1`:
From `a^2 + b^2 = 2` and `(a - b)^2 ≥ 0`, we obtain `2 * a * b ≤ a^2 + b^2 = 2`, hence `a * b ≤ 1`.
-/

theorem algebra_sqineq_2unitcircatblt1 (a b : ℝ) (h₀ : a ^ 2 + b ^ 2 = 2) : a * b ≤ 1 := by
  nlinarith [sq_nonneg (a - b)]
