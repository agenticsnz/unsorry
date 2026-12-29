import Mathlib

open BigOperators Real Nat Topology Rat

theorem induction_divisibility_9div10tonm1 (n : ℕ) (h₀ : 0 < n) : 9 ∣ 10 ^ n - 1 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero h₀.ne'
  induction k with
  | zero => decide
  | succ k ih =>
    have hp : 0 < 10 ^ (k + 1) := by positivity
    rw [pow_succ]
    omega
