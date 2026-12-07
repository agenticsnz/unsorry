import Mathlib

/-!
Goal `algebra-2varlineareq-xpeeq7-2xpeeq3-eeq11-xeqn4`:
Solving the complex linear system `x + e = 7`, `2 * x + e = 3` gives `e = 11` and `x = -4`.
-/

theorem algebra_2varlineareq_xpeeq7_2xpeeq3_eeq11_xeqn4 (x e : ℂ) (h₀ : x + e = 7)
    (h₁ : 2 * x + e = 3) : e = 11 ∧ x = -4 := by
  constructor
  · linear_combination 2 * h₀ - h₁
  · linear_combination h₁ - h₀
