import Mathlib

/-!
Goal `brualdi-ch8-9` (Brualdi, Chapter 8, Exercise 9):
The `k`-th forward difference of `h : ℕ → ℤ` with step `1` satisfies
`Δ^k h(n) = ∑ j ∈ range (k + 1), (-1)^(k - j) * C(k, j) * h(n + j)`.
Proven by induction on `k` via Pascal's identity.
-/

theorem brualdi_ch8_9 (h : ℕ → ℤ) (k n : ℕ) : (fwdDiff 1)^[k] h n =
    ∑ j ∈ Finset.range (k + 1),
      (-1 : ℤ) ^ (k - j) * Nat.choose k j * h (n + j) := by
  induction k generalizing n with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', fwdDiff, ih (n + 1), ih n]
    rw [Finset.sum_range_succ (fun j => (-1 : ℤ) ^ (k - j) * Nat.choose k j * h (n + 1 + j)) k]
    rw [Finset.sum_range_succ' (fun j => (-1 : ℤ) ^ (k - j) * Nat.choose k j * h (n + j)) k]
    rw [Finset.sum_range_succ'
      (fun j => (-1 : ℤ) ^ (k + 1 - j) * Nat.choose (k + 1) j * h (n + j)) (k + 1)]
    rw [Finset.sum_range_succ
      (fun j => (-1 : ℤ) ^ (k + 1 - (j + 1)) * Nat.choose (k + 1) (j + 1) * h (n + (j + 1))) k]
    have hmid :
        (∑ j ∈ Finset.range k, (-1 : ℤ) ^ (k - j) * Nat.choose k j * h (n + 1 + j)) -
        (∑ j ∈ Finset.range k, (-1 : ℤ) ^ (k - (j + 1)) * Nat.choose k (j + 1) * h (n + (j + 1))) =
        ∑ j ∈ Finset.range k,
          (-1 : ℤ) ^ (k + 1 - (j + 1)) * Nat.choose (k + 1) (j + 1) * h (n + (j + 1)) := by
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun j hj => ?_
      rw [Finset.mem_range] at hj
      have hn : n + 1 + j = n + (j + 1) := by omega
      have he1 : k + 1 - (j + 1) = k - j := by omega
      have he2 : k - j = (k - (j + 1)) + 1 := by omega
      rw [hn, he1, he2, pow_succ, Nat.choose_succ_succ]
      push_cast
      ring
    simp only [Nat.sub_self, pow_zero, Nat.choose_self, Nat.cast_one, one_mul,
      Nat.sub_zero, Nat.choose_zero_right, add_zero, mul_one]
    have hsign : (-1 : ℤ) ^ (k + 1) = -((-1 : ℤ) ^ k) := by rw [pow_succ]; ring
    have htop : n + 1 + k = n + (k + 1) := by omega
    rw [htop, hsign]
    linarith [hmid]
