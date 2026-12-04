import Mathlib

/-!
Goal `amc12a-2008-p4` (AMC 12A 2008, Problem 4):
The telescoping product `∏ k ∈ Finset.Icc 1 n, (4 * k + 4) / (4 * k) = n + 1`
evaluates to `502` at `n = 501`.
-/

private lemma prod_telescope (n : ℕ) :
    (∏ k ∈ Finset.Icc (1 : ℕ) n, ((4 : ℝ) * k + 4) / (4 * k)) = (n : ℝ) + 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hu : Finset.Icc (1 : ℕ) (n + 1) = insert (n + 1) (Finset.Icc 1 n) := by
      ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    rw [hu, Finset.prod_insert (by simp : n + 1 ∉ Finset.Icc (1 : ℕ) n), ih]
    push_cast
    have hne : (4 : ℝ) * ((n : ℝ) + 1) ≠ 0 := by positivity
    field_simp [hne]

theorem amc12a_2008_p4 :
    (∏ k ∈ Finset.Icc (1 : ℕ) 501, ((4 : ℝ) * k + 4) / (4 * k)) = 502 := by
  rw [prod_telescope 501]
  norm_num
