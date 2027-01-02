import Mathlib

open Topology Filter Nat
noncomputable abbrev putnam_1984_b1_solution : Polynomial ℝ × Polynomial ℝ := (Polynomial.X + 3, -Polynomial.X - 2)

theorem putnam_1984_b1 (f : ℕ → ℤ)
(hf : ∀ n > 0, f n = ∑ i : Set.Icc 1 n, ((i)! : ℤ))
: let (P, Q) := putnam_1984_b1_solution; ∀ n ≥ 1, f (n + 2) = P.eval (n : ℝ) * f (n + 1) + Q.eval (n : ℝ) * f n := by
  have sum_form (k : ℕ) (hk : 0 < k) :
      f k = ∑ i ∈ Finset.Icc 1 k, ((i)! : ℤ) := by
    rw [hf k hk]
    exact (Finset.sum_subtype (p := fun i => i ∈ Set.Icc 1 k) (Finset.Icc 1 k)
      (by simp) (fun i => ((i)! : ℤ))).symm
  have step (k : ℕ) (hk : 0 < k) :
      (f (k + 1) : ℝ) = (f k : ℝ) + ((k + 1)! : ℝ) := by
    rw [sum_form (k + 1) (by omega), sum_form k hk,
      Finset.sum_Icc_succ_top (by omega : 1 ≤ k + 1)]
    push_cast
    rfl
  intro n hn
  simp
  rw [step (n + 1) (by omega), Nat.factorial_succ (n + 1), step n hn]
  push_cast
  ring
