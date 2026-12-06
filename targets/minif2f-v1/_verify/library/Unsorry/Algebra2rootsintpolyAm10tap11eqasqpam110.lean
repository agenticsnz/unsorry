import Mathlib

/-!
Goal `algebra-2rootsintpoly-am10tap11eqasqpam110`:
Polynomial expansion `(a - 10) * (a + 11) = a^2 + a - 110` over `ℂ`.
-/

theorem algebra_2rootsintpoly_am10tap11eqasqpam110 (a : ℂ) :
    (a - 10) * (a + 11) = a ^ 2 + a - 110 := by
  ring
