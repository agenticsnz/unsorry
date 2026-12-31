import Mathlib

open Topology Filter Nat Set Function

theorem putnam_2000_b5 (S : ℕ → Set ℤ)
(hSfin : ∀ n, Set.Finite (S n))
(hSpos : ∀ n, ∀ s ∈ S n, s > 0)
(hSdef : ∀ n, ∀ a, a ∈ S (n + 1) ↔ Xor' (a - 1 ∈ S n) (a ∈ S n))
: (∀ n, ∃ N ≥ n, S N = S 0 ∪ {M : ℤ | M - N ∈ S 0}) := by
  classical
  have step (k n : ℕ) (a : ℤ) :
      a ∈ S (n + 2 ^ k) ↔ Xor' (a - (↑(2 ^ k : ℕ) : ℤ) ∈ S n) (a ∈ S n) := by
    induction k generalizing n a with
    | zero => simpa using hSdef n a
    | succ k ih =>
      rw [pow_succ, mul_two, ← add_assoc, ih, ih, ih, Nat.cast_add, sub_add_eq_sub_sub]
      unfold Xor'
      tauto
  intro n
  obtain ⟨b, hb⟩ := (hSfin 0).bddAbove
  let k := n + b.toNat
  have hk : k < 2 ^ k := Nat.lt_two_pow_self
  have hn : n ≤ 2 ^ k := by unfold k at *; omega
  have hb' : b < (↑(2 ^ k : ℕ) : ℤ) := by
    have h : b.toNat ≤ k := Nat.le_add_left _ _
    omega
  refine ⟨2 ^ k, hn, ?_⟩
  ext a
  have hs := step k 0 a
  rw [zero_add] at hs
  have hd : a - (↑(2 ^ k : ℕ) : ℤ) ∈ S 0 → a ∉ S 0 := by
    intro h ha
    have hpos := hSpos 0 _ h
    have hle := hb ha
    omega
  rw [hs, Set.mem_union, Set.mem_setOf_eq]
  unfold Xor'
  tauto
