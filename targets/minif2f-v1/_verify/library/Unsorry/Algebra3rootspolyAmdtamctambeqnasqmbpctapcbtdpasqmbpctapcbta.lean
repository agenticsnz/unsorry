import Mathlib

/-!
Goal `algebra-3rootspoly-amdtamctambeqnasqmbpctapcbtdpasqmbpctapcbta`:
Cubic polynomial identity over `ℂ`.
-/

theorem algebra_3rootspoly_amdtamctambeqnasqmbpctapcbtdpasqmbpctapcbta (b c d a : ℂ) :
    (a - d) * (a - c) * (a - b) =
      -((a ^ 2 - (b + c) * a + c * b) * d) + (a ^ 2 - (b + c) * a + c * b) * a := by
  ring
