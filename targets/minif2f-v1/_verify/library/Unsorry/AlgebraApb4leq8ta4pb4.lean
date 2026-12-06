import Mathlib

/-!
Goal `algebra-apb4leq8ta4pb4`:
For positive reals `a, b`, `(a + b)^4 ≤ 8 * (a^4 + b^4)`, since
`8 * (a^4 + b^4) - (a + b)^4 = (a - b)^2 * (7 * a^2 + 10 * a * b + 7 * b^2) ≥ 0`.
-/

theorem algebra_apb4leq8ta4pb4 (a b : ℝ) (h₀ : 0 < a ∧ 0 < b) :
    (a + b) ^ 4 ≤ 8 * (a ^ 4 + b ^ 4) := by
  have h1 : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)
  have h2 : 0 ≤ 7 * a ^ 2 + 10 * a * b + 7 * b ^ 2 := by nlinarith [h₀.1, h₀.2]
  nlinarith [mul_nonneg h1 h2]
