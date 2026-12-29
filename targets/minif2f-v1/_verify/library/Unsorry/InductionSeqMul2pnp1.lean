import Mathlib

open BigOperators Real Nat Topology Rat

theorem induction_seq_mul2pnp1 (n : ℕ) (u : ℕ → ℕ) (h₀ : u 0 = 0)
  (h₁ : ∀ n, u (n + 1) = 2 * u n + (n + 1)) : u n = 2 ^ (n + 1) - (n + 2) := by
  have h : u n + (n + 2) = 2 ^ (n + 1) := by
    induction n with
    | zero => norm_num [h₀]
    | succ n ih =>
      rw [h₁, pow_succ 2 (n + 1)]
      omega
  omega
