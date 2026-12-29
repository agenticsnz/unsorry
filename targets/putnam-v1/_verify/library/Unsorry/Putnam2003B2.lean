import Mathlib

section

open Finset

private lemma pascalAverage (k : ℕ) (f : ℕ → ℚ) :
    (∑ i ∈ range (k + 1 + 1), ((k + 1).choose i : ℚ) * f i) =
      (∑ i ∈ range (k + 1), (k.choose i : ℚ) * f i) +
      ∑ i ∈ range (k + 1), (k.choose i : ℚ) * f (i + 1) := by
  have h := sum_range_succ' (fun i => (k.choose i : ℚ) * f i) (k + 1)
  rw [sum_range_succ _ (k + 1)] at h
  rw [sum_range_succ']
  simp only [Nat.choose_succ_succ', Nat.cast_add, add_mul, Nat.choose_succ_self,
    Nat.cast_zero, zero_mul, add_zero, sum_add_distrib, Nat.choose_zero_right] at h ⊢
  linarith

private lemma harmonicAverage (k : ℕ) :
    ((k : ℚ) + 1) * (∑ i ∈ range (k + 1), (k.choose i : ℚ) * (1 / (↑(1 + i) : ℚ))) =
      2 ^ (k + 1) - 1 := by
  have h : ∑ i ∈ range (k + 1 + 1), ((k + 1).choose i : ℚ) = 2 ^ (k + 1) := by
    exact_mod_cast Nat.sum_range_choose (k + 1)
  rw [sum_range_succ', Nat.choose_zero_right, Nat.cast_one] at h
  rw [mul_sum, ← h, add_sub_cancel_right]
  refine sum_congr rfl fun i _ => ?_
  have e : ((k : ℚ) + 1) * k.choose i = ((k + 1).choose (i + 1) : ℚ) * (i + 1 : ℚ) := by
    exact_mod_cast Nat.add_one_mul_choose_eq k i
  rw [Nat.add_comm 1 i, ← mul_assoc, e]
  push_cast
  field_simp

end

open MvPolynomial Set

theorem putnam_2003_b2 (n : ℕ)
  (hn : n > 0)
  (seq : ℕ → ℕ → ℚ)
  (hinit : ∀ j ∈ Icc 1 n, seq 0 j = 1 / j)
  (havg : ∀ᵉ (k ∈ Icc 1 (n - 1)) (j ∈ Icc 1 (n - k)),
    seq k j = (seq (k - 1) j + seq (k - 1) (j + 1)) / 2) :
  (seq (n - 1) 1 < 2 / n) := by
  have formula (k j : ℕ) (hj : 1 ≤ j) (hle : k + j ≤ n) :
      (2 : ℚ) ^ k * seq k j =
        ∑ i ∈ Finset.range (k + 1), (k.choose i : ℚ) * (1 / (↑(j + i) : ℚ)) := by
    induction k generalizing j with
    | zero =>
      rw [hinit j ⟨hj, by omega⟩]
      simp
    | succ k ih =>
      have h := havg (k + 1) ⟨by omega, by omega⟩ j ⟨hj, by omega⟩
      rw [Nat.add_sub_cancel] at h
      rw [h, pascalAverage k (fun i => 1 / (↑(j + i) : ℚ)), ← ih j hj (by omega)]
      have hnext := ih (j + 1) (by omega) (by omega)
      have e : (∑ i ∈ Finset.range (k + 1), (k.choose i : ℚ) * (1 / (↑(j + (i + 1)) : ℚ))) =
          (2 : ℚ) ^ k * seq k (j + 1) := by
        rw [hnext]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [show j + (i + 1) = j + 1 + i by omega]
      rw [e, pow_succ]
      ring
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
  have he := formula k 1 le_rfl le_rfl
  have h : ((k : ℚ) + 1) * ((2 : ℚ) ^ k * seq k 1) = 2 ^ (k + 1) - 1 := by
    rw [he, harmonicAverage]
  rw [Nat.succ_sub_one, Nat.cast_succ, lt_div_iff₀ (by positivity)]
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ (2 : ℚ) ^ k by positivity)
  rw [pow_succ] at h
  linarith
