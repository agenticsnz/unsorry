import Mathlib

open BigOperators Real Nat Topology Rat

theorem numbertheory_nckeqnm1ckpnm1ckm1 (n k : ℕ) (h₀ : 0 < n ∧ 0 < k) (h₁ : k ≤ n) :
  Nat.choose n k = Nat.choose (n - 1) k + Nat.choose (n - 1) (k - 1) := by
  have hn := lt_of_lt_of_le h₀.2 h₁
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
  obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero h₀.2.ne'
  exact (Nat.choose_succ_succ m j).trans (Nat.add_comm _ _)
