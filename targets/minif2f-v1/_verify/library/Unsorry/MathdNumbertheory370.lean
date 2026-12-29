import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_370 (n : ℕ) (h₀ : n % 7 = 3) : (2 * n + 1) % 7 = 0 := by
  rw [Nat.add_mod, Nat.mul_mod, h₀]
