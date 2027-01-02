import Mathlib

open MvPolynomial Real Nat

theorem putnam_1987_b2 (r s t : ℕ)
(hsum : r + s ≤ t)
: (∑ i : Finset.range (s + 1), (choose s i : ℚ) / (choose t (r + i)) = ((t + 1) : ℚ) / ((t + 1 - s) * choose (t - s) r)) := by
  rw [Finset.sum_coe_sort _ (fun i => (choose s i : ℚ) / choose t (r + i))]
  induction s generalizing r with
  | zero =>
    simp only [Nat.zero_add, Finset.range_one, Finset.sum_singleton, choose_zero_right, Nat.cast_one,
      Nat.add_zero, Nat.sub_zero, Nat.cast_zero, sub_zero]
    rw [← div_div, div_self (by positivity)]
  | succ s ih =>
    -- Apply Pascal's identity, retaining the two boundary terms.
    have edge := Finset.sum_range_succ'
      (fun i => (choose s i : ℚ) / choose t (r + i)) (s + 1)
    rw [Finset.sum_range_succ _ (s + 1), choose_succ_self, Nat.cast_zero, zero_div,
      add_zero] at edge
    rw [Finset.sum_range_succ']
    conv_lhs =>
      simp only [choose_succ_succ', Nat.cast_add, add_div, Finset.sum_add_distrib,
        choose_zero_right]
    rw [add_assoc]
    simp only [choose_zero_right] at edge
    rw [← edge]
    have shift (i : ℕ) : r + (i + 1) = r + 1 + i := by omega
    conv_lhs =>
      lhs
      arg 2
      ext i
      rw [shift i]
    rw [ih (r + 1) (by omega), ih r (by omega)]
    -- Both summands have a common factor after clearing the binomial denominators.
    let m := t - (s + 1)
    have hm : r ≤ m := by dsimp [m]; omega
    have ht : t - s = m + 1 := by dsimp [m]; omega
    have he : (t : ℚ) - s = m + 1 := by
      rw [← Nat.cast_sub (by omega : s ≤ t), ht, Nat.cast_add, Nat.cast_one]
    rw [ht, show (t : ℚ) + 1 - s = m + 2 by linarith,
      Nat.cast_succ, show (t : ℚ) + 1 - (s + 1) = m + 1 by linarith]
    have ha := Nat.add_one_mul_choose_eq m r
    have hb := Nat.choose_mul_succ_eq m r
    have h0 : 0 < (choose m r : ℚ) := by exact_mod_cast Nat.choose_pos hm
    have h1 : 0 < (choose (m + 1) r : ℚ) := by exact_mod_cast Nat.choose_pos (by omega : r ≤ m + 1)
    have h2 : 0 < (choose (m + 1) (r + 1) : ℚ) := by
      exact_mod_cast Nat.choose_pos (by omega : r + 1 ≤ m + 1)
    qify [show r ≤ m + 1 by omega] at ha hb
    change _ = ((t : ℚ) + 1) / ((m + 1) * choose m r)
    field_simp
    linear_combination
      choose (m + 1) r * ha +
      choose (m + 1) (r + 1) * hb
