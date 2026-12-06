import Mathlib

/-!
Goal `amc12a-2009-p2` (AMC 12A 2009, Problem 2):
Evaluates the continued fraction `1 + 1 / (1 + 1 / (1 + 1)) = 5 / 3` over `ℚ`.
-/

theorem amc12a_2009_p2 : 1 + 1 / (1 + 1 / (1 + 1)) = (5 : ℚ) / 3 := by
  norm_num
