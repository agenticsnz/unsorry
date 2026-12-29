import Mathlib

open BigOperators Real Nat Topology Rat

theorem induction_sum2kp1npqsqm1 (n : ℕ) :
  ∑ k ∈ Finset.range n, (2 * k + 3) = (n + 1) ^ 2 - 1 := by
  have h : (∑ k ∈ Finset.range n, (2 * k + 3)) + 1 = (n + 1) ^ 2 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, add_right_comm, ih]
      ring
  omega
