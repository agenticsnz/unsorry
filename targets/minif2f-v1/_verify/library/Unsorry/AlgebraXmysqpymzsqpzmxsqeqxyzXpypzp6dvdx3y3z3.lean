import Mathlib

/-!
Goal `algebra-xmysqpymzsqpzmxsqeqxyz-xpypzp6dvdx3y3z3`:
If `x, y, z : ℤ` satisfy `(x - y)^2 + (y - z)^2 + (z - x)^2 = x * y * z`,
then `x + y + z + 6 ∣ x^3 + y^3 + z^3`.

With `k = x^2 + y^2 + z^2 - x * y - y * z - z * x`, we have
`2 * k = (x - y)^2 + (y - z)^2 + (z - x)^2 = x * y * z`, and therefore
`(x + y + z + 6) * k = (x^3 + y^3 + z^3 - 3 * x * y * z) + 3 * (2 * k) = x^3 + y^3 + z^3`.
-/

theorem algebra_xmysqpymzsqpzmxsqeqxyz_xpypzp6dvdx3y3z3 (x y z : ℤ)
    (h₀ : (x - y) ^ 2 + (y - z) ^ 2 + (z - x) ^ 2 = x * y * z) :
    x + y + z + 6 ∣ x ^ 3 + y ^ 3 + z ^ 3 := by
  refine ⟨x ^ 2 + y ^ 2 + z ^ 2 - x * y - y * z - z * x, ?_⟩
  linear_combination -3 * h₀
