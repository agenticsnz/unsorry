import Mathlib.Data.Real.Basic
import Mathlib.RingTheory.Binomial

open Polynomial

/-- Falling factorials satisfy the Chu–Vandermonde convolution. -/
theorem putnam_1962_b1 (p : ℕ → ℝ → ℝ)
    (x y : ℝ) (n : ℕ)
    (h0 : p 0 = fun _ : ℝ => 1)
    (hp : ∀ n > 0, p n = fun x : ℝ => ∏ i ∈ Finset.range n, (x - i)) :
    p n (x+y) = ∑ k ∈ Finset.range (n+1), Nat.choose n k * (p k x) * (p (n - k) y) := by
  have heval (k : ℕ) (z : ℝ) : (descPochhammer ℤ k).smeval z = p k z := by
    rw [← aeval_eq_smeval, aeval_def, ← eval_map, descPochhammer_map,
      descPochhammer_eval_eq_prod_range]
    cases k with
    | zero => simp [h0]
    | succ k => rw [hp _ (Nat.succ_pos _)]
  have h := Ring.descPochhammer_smeval_add n (Commute.all x y)
  rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk] at h
  simpa only [heval, mul_assoc] using h
