import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_458 (n : ℕ) (h₀ : n % 8 = 7) : n % 4 = 3 := by
  rw [← Nat.mod_mod_of_dvd n (show 4 ∣ 8 by decide), h₀]
