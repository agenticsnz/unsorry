import Mathlib

open Nat Topology Filter

theorem putnam_2004_a3 (u : ℕ → ℝ)
(hubase : u 0 = 1 ∧ u 1 = 1 ∧ u 2 = 1)
(hudet : ∀ n : ℕ, Matrix.det (fun i j : Fin 2 => u (n + i * 2 + j)) = (n)!)
: ∀ n : ℕ, ∃ m : ℤ, u n = m := by
  have det (n : ℕ) : u n * u (n + 3) - u (n + 1) * u (n + 2) = n ! := by
    simpa [Matrix.det_fin_two] using hudet n
  have step (n : ℕ) : u n * u (n + 1) = n ! ∧ u (n + 2) = (n + 1 : ℝ) * u n := by
    induction n with
    | zero => simp [hubase.1, hubase.2.1, hubase.2.2]
    | succ n ih =>
      obtain ⟨hp, hr⟩ := ih
      have hn : u n ≠ 0 := by
        have hpos : 0 < u n * u (n + 1) := by rw [hp]; positivity
        exact left_ne_zero_of_mul hpos.ne'
      constructor
      · change u (n + 1) * u (n + 2) = ((n + 1)! : ℝ)
        rw [hr, Nat.factorial_succ, Nat.cast_mul, ← hp, Nat.cast_add, Nat.cast_one]
        ring
      · change u (n + 3) = ((↑(n + 1) : ℝ) + 1) * u (n + 1)
        push_cast
        apply mul_left_cancel₀ hn
        have hd := det n
        rw [hr, ← hp] at hd
        linarith
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    match n with
    | 0 => exact ⟨1, by simp [hubase.1]⟩
    | 1 => exact ⟨1, by simp [hubase.2.1]⟩
    | k + 2 =>
      obtain ⟨m, hm⟩ := ih k (by omega)
      exact ⟨((k : ℤ) + 1) * m, by rw [(step k).2, hm]; push_cast; rfl⟩
