import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_22 (b : ℕ) (h₀ : b < 10)
  (h₁ : Nat.sqrt (10 * b + 6) * Nat.sqrt (10 * b + 6) = 10 * b + 6) : b = 3 ∨ b = 1 := by
  generalize Nat.sqrt (10 * b + 6) = r at h₁
  have hr : r ≤ 9 := by
    by_contra! h
    have h10 : 10 ≤ r := by omega
    have := Nat.mul_le_mul h10 h10
    omega
  interval_cases r <;> omega
