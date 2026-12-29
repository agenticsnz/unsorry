import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_156 (n : ℕ) (h₀ : 0 < n) : Nat.gcd (n + 7) (2 * n + 1) ≤ 13 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero h₀.ne'
  have h := Nat.gcd_dvd_left (k + 1 + 7) (2 * (k + 1) + 1)
  have h' := Nat.gcd_dvd_right (k + 1 + 7) (2 * (k + 1) + 1)
  have hd := Nat.dvd_sub (dvd_mul_of_dvd_right h 2) h'
  rw [show 2 * (k + 1 + 7) - (2 * (k + 1) + 1) = 13 by omega] at hd
  exact Nat.le_of_dvd (by decide) hd
