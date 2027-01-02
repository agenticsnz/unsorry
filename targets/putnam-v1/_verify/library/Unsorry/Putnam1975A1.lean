import Mathlib

open Polynomial
abbrev putnam_1975_a1_solution : ((ℤ × ℤ) → ℤ) × ((ℤ × ℤ) → ℤ) := (fun (a, b) => a + b + 1, fun (a, b) => a - b)

theorem putnam_1975_a1 (nab nxy : (ℤ × ℤ × ℤ) → Prop)
(hnab : nab = fun (n, a, b) => n = (a^2 + (a : ℚ))/2 + (b^2 + (b : ℚ))/2)
(hnxy : nxy = fun (n, x, y) => 4*n + 1 = x^2 + y^2)
: (∀ n a b : ℤ, nab (n, a, b) → nxy (n, putnam_1975_a1_solution.1 (a, b), putnam_1975_a1_solution.2 (a, b))) ∧
∀ n : ℤ, (∃ x y : ℤ, nxy (n, x, y)) → ∃ a b : ℤ, nab (n, a, b) := by
  subst nab nxy
  constructor
  · intro n a b hab
    change 4 * n + 1 = (a + b + 1) ^ 2 + (a - b) ^ 2
    dsimp only at hab
    qify
    linarith
  rintro n ⟨x, y, hxy⟩
  dsimp only at hxy
  have parity (z : ℤ) : z ^ 2 % 2 = z % 2 := by
    rw [sq, Int.mul_emod]
    rcases (show z % 2 = 0 ∨ z % 2 = 1 by omega) with h | h <;> rw [h] <;> decide
  -- The two squares have opposite parity, so the inverse map is integral.
  let a := (x + y - 1) / 2
  let b := (x - y - 1) / 2
  have ha : 2 * a = x + y - 1 := by
    have := parity x
    have := parity y
    dsimp [a]
    omega
  have hb : 2 * b = x - y - 1 := by
    have := parity x
    have := parity y
    dsimp [b]
    omega
  have hx : x = a + b + 1 := by omega
  have hy : y = a - b := by omega
  refine ⟨a, b, ?_⟩
  dsimp only
  rw [hx, hy] at hxy
  qify at hxy
  linarith
