import Mathlib

open Set
abbrev putnam_1971_a2_solution : Set (Polynomial ℝ) := {Polynomial.X}

theorem putnam_1971_a2 (P : Polynomial ℝ) :
    (P.eval 0 = 0 ∧ (∀ x : ℝ, P.eval (x^2 + 1) = (P.eval x)^2 + 1)) ↔ P ∈ putnam_1971_a2_solution := by
  change _ ↔ P = Polynomial.X
  constructor
  · rintro ⟨hzero, hstep⟩
    -- The orbit of zero consists of fixed points and grows by at least 1/2.
    have fixed (n : ℕ) : ∃ x : ℝ, (n : ℝ) ≤ 2 * x ∧ P.eval x = x := by
      induction n with
      | zero => exact ⟨0, by norm_num, hzero⟩
      | succ n ih =>
        obtain ⟨x, hx, hpx⟩ := ih
        refine ⟨x ^ 2 + 1, ?_, by rw [hstep, hpx]⟩
        push_cast
        nlinarith [sq_nonneg (2 * x - 1)]
    apply Polynomial.eq_of_infinite_eval_eq
    apply Set.infinite_of_not_bddAbove
    rintro ⟨b, hb⟩
    obtain ⟨n, hn⟩ := exists_nat_gt (2 * b)
    obtain ⟨x, hx, hpx⟩ := fixed n
    have hxb : x ≤ b := hb (by simpa only [Set.mem_setOf_eq, Polynomial.eval_X] using hpx)
    linarith
  · rintro rfl
    simp
