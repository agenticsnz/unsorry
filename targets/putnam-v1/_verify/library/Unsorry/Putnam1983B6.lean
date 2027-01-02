import Mathlib

open Nat Filter Topology Real Polynomial

private lemma putnam1983B6_double (n : ℕ) (z : ℂ) :
    ∃ p q : Polynomial ℤ, (z ^ 2 - 1) * ((aeval z p) ^ 2 + (aeval z q) ^ 2) =
      (z ^ 2) ^ (2 ^ n) - 1 := by
  induction n with
  | zero =>
    refine ⟨1, 0, ?_⟩
    simp
  | succ n ih =>
    obtain ⟨p, q, h⟩ := ih
    refine ⟨p - X ^ (2 ^ n) * q, q + X ^ (2 ^ n) * p, ?_⟩
    simp only [map_sub, map_add, map_mul, map_pow, aeval_X]
    have he : (z ^ (2 ^ n)) ^ 2 = (z ^ 2) ^ (2 ^ n) := by
      rw [← pow_mul, Nat.mul_comm, pow_mul]
    rw [pow_succ 2 n, pow_mul]
    calc
      _ = ((z ^ 2 - 1) * ((aeval z p) ^ 2 + (aeval z q) ^ 2)) *
          ((z ^ (2 ^ n)) ^ 2 + 1) := by ring
      _ = _ := by rw [h, he]; ring

theorem putnam_1983_b6 (n : ℕ)
(npos : n > 0)
(α : ℂ)
(hα : α ^ (2 ^ n + 1) - 1 = 0 ∧ α ≠ 1)
: (∃ p q : Polynomial ℤ, (aeval α p) ^ 2 + (aeval α q) ^ 2 = -1) := by
  have hroot : α ^ (2 ^ n + 1) = 1 := sub_eq_zero.mp hα.1
  have hn : α ^ 2 ≠ 1 := by
    intro he
    have hp : α ^ (2 ^ n) = 1 := by
      obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero npos.ne'
      rw [pow_succ' 2, pow_mul, he, one_pow]
    rw [pow_succ, hp, one_mul] at hroot
    exact hα.2 hroot
  have hr : α ^ 2 * (α ^ 2) ^ (2 ^ n) = 1 := by
    rw [← _root_.pow_succ' (α ^ 2) (2 ^ n), ← pow_mul, Nat.mul_comm, pow_mul, hroot, one_pow]
  obtain ⟨p, q, h⟩ := putnam1983B6_double n α
  refine ⟨X * p, X * q, ?_⟩
  simp only [map_mul, aeval_X]
  apply mul_left_cancel₀ (sub_ne_zero.mpr hn)
  linear_combination α ^ 2 * h + hr
