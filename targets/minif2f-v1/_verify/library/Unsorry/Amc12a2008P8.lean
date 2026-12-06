import Mathlib

/-!
Goal `amc12a-2008-p8` (AMC 12A 2008, Problem 8):
For positive reals `x, y` with `y^3 = 1` and `6 * x^2 = 2 * (6 * y^2)`,
we have `y = 1`, `x^2 = 2`, hence `x = √2` and `x^3 = 2 * √2`.
-/

theorem amc12a_2008_p8 (x y : ℝ) (h₀ : 0 < x ∧ 0 < y) (h₁ : y ^ 3 = 1)
    (h₂ : 6 * x ^ 2 = 2 * (6 * y ^ 2)) : x ^ 3 = 2 * Real.sqrt 2 := by
  have hy : y = 1 := by
    have hfac : (y - 1) * (y ^ 2 + y + 1) = 0 := by linear_combination h₁
    have hpos : 0 < y ^ 2 + y + 1 := by nlinarith [h₀.2]
    linarith [(mul_eq_zero.mp hfac).resolve_right hpos.ne']
  have hx2 : x ^ 2 = 2 := by rw [hy] at h₂; linarith
  have hx : x = Real.sqrt 2 := by
    rw [← hx2, Real.sqrt_sq h₀.1.le]
  calc
    x ^ 3 = x ^ 2 * x := by ring
    _ = 2 * Real.sqrt 2 := by rw [hx2, hx]
