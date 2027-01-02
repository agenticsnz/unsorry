import Mathlib

open Filter Topology
abbrev putnam_1991_a2_solution : Prop := False

theorem putnam_1991_a2 (n : ℕ) (hn : 1 ≤ n) :
  putnam_1991_a2_solution ↔ (∃ A B : Matrix (Fin n) (Fin n) ℝ,
    A ≠ B ∧ A ^ 3 = B ^ 3 ∧
    A ^ 2 * B = B ^ 2 * A ∧
    Nonempty (Invertible (A ^ 2 + B ^ 2))) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hn)
  unfold putnam_1991_a2_solution
  constructor
  · exact False.elim
  · rintro ⟨A, B, hne, hc, hm, ⟨hi⟩⟩
    have hu : IsUnit (A ^ 2 + B ^ 2) := isUnit_of_invertible _
    apply hne
    apply hu.mul_left_cancel
    rw [add_mul, add_mul, ← pow_succ, ← pow_succ, hm, hc, add_comm]
