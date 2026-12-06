import Mathlib

/-!
Goal `algebra-manipexpr-apbeq2cceqiacpbceqm2`:
`a * c + b * c = (a + b) * c = 2 * c^2 = 2 * I^2 = -2`.
-/

theorem algebra_manipexpr_apbeq2cceqiacpbceqm2 (a b c : ℂ) (h₀ : a + b = 2 * c)
    (h₁ : c = Complex.I) : a * c + b * c = -2 := by
  calc
    a * c + b * c = (a + b) * c := by ring
    _ = 2 * c ^ 2 := by rw [h₀]; ring
    _ = 2 * Complex.I ^ 2 := by rw [h₁]
    _ = -2 := by rw [Complex.I_sq]; norm_num
