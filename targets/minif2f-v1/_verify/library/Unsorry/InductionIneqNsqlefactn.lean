import Mathlib

open BigOperators Real Nat Topology Rat

theorem induction_ineq_nsqlefactn (n : ℕ) (h₀ : 4 ≤ n) : n ^ 2 ≤ n ! := by
  induction n, h₀ using Nat.le_induction with
  | base => decide
  | succ n hn ih =>
    have h : n + 1 ≤ n ^ 2 := by nlinarith
    rw [factorial_succ, pow_two]
    exact Nat.mul_le_mul_left _ (h.trans ih)
