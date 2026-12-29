import Mathlib

open Topology Filter Nat

theorem putnam_2000_b2 : (∀ m n : ℕ, m ≥ 1 → n ≥ m → n ∣ Nat.gcd m n * Nat.choose n m) := by
  intro m n hm hn
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show m ≠ 0 by omega)
  obtain ⟨l, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show n ≠ 0 by omega)
  rw [← Nat.gcd_mul_right]
  apply Nat.dvd_gcd
  · rw [Nat.mul_comm k.succ, ← Nat.add_one_mul_choose_eq]
    exact dvd_mul_right _ _
  · exact dvd_mul_right _ _
