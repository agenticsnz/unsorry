import Mathlib

/-!
Goal `amc12a-2008-p2` (AMC 12A 2008, Problem 2):
Solving `x * (1 / 2 + 2 / 3) = 1` gives `x = 6 / 7`.
-/

theorem amc12a_2008_p2 (x : ℝ) (h₀ : x * (1 / 2 + 2 / 3) = 1) : x = 6 / 7 := by
  linarith
