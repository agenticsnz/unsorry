import Mathlib

abbrev putnam_1999_a1_solution : Prop := True

theorem putnam_1999_a1 : putnam_1999_a1_solution ↔ ∃ f g h : Polynomial ℝ, ∀ x : ℝ, |f.eval x| - |g.eval x| + h.eval x = if x < -1 then -1 else (if (x ≤ 0) then 3 * x + 2 else -2 * x + 2) := by
  refine ⟨fun _ => ?_, fun _ => trivial⟩
  refine ⟨Polynomial.C (3/2) * (Polynomial.X + 1), Polynomial.C (5/2) * Polynomial.X, Polynomial.C (1/2) - Polynomial.X, ?_⟩
  intro x
  simp only [Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_add, Polynomial.eval_C, Polynomial.eval_X, Polynomial.eval_one]
  split_ifs with h k
  · rw [abs_of_neg (by linarith : 3 / 2 * (x + 1) < 0),
        abs_of_neg (by linarith : 5 / 2 * x < 0)]
    ring
  · rw [abs_of_nonneg (by linarith : 0 ≤ 3 / 2 * (x + 1)),
        abs_of_nonpos (by linarith : 5 / 2 * x ≤ 0)]
    ring
  · rw [abs_of_nonneg (by linarith : 0 ≤ 3 / 2 * (x + 1)),
        abs_of_nonneg (by linarith : 0 ≤ 5 / 2 * x)]
    ring
