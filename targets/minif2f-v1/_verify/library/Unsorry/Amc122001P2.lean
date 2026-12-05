import Mathlib

theorem amc12_2001_p2 (a b n : ℕ) (h₀ : 1 ≤ a ∧ a ≤ 9) (h₁ : 0 ≤ b ∧ b ≤ 9)
    (h₂ : n = 10 * a + b) (h₃ : n = a * b + a + b) : b = 9 := by
  apply Nat.le_antisymm h₁.2
  apply Nat.le_of_mul_le_mul_left (c := a) ?_ h₀.1
  omega
