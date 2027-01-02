import Mathlib

open Filter Topology Nat
abbrev putnam_1990_a1_solution : (ℕ → ℤ) × (ℕ → ℤ) := (fun n : ℕ => (n)!, fun n : ℕ => 2 ^ n)

theorem putnam_1990_a1 (T : ℕ → ℤ)
    (hT012 : T 0 = 2 ∧ T 1 = 3 ∧ T 2 = 6)
    (hTn : ∀ n, T (n + 3) = (n + 7) * T (n + 2) - 4 * (n + 3) * T (n + 1) + (4 * n + 4) * T n) :
    T = putnam_1990_a1_solution.1 + putnam_1990_a1_solution.2 := by
  let f (i : ℕ) : ℤ := i.factorial + (2 : ℤ)^i
  have hf (i : ℕ) : T i = f i ∧ T (i+1) = f (i+1) ∧ T (i+2) = f (i+2) := by
    induction i with
    | zero =>
      norm_num [f, Nat.factorial, hT012.1, hT012.2.1, hT012.2.2]
    | succ i ih =>
      refine ⟨ih.2.1, ih.2.2, ?_⟩
      change T (i+3) = f (i+3)
      rw [hTn, ih.1, ih.2.1, ih.2.2]
      unfold f
      rw [Nat.factorial_succ (i+2), Nat.factorial_succ (i+1), Nat.factorial_succ i]
      push_cast
      simp only [pow_add]
      ring
  funext i
  exact (hf i).1
