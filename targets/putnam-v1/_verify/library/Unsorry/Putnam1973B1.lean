import Mathlib

open Nat Set MeasureTheory Topology Filter

theorem putnam_1973_b1 (n : ℕ)
(a : Finset.Icc 1 (2 * n + 1) → ℤ)
(h_remove : ∀ S : Finset (Finset.Icc 1 (2 * n + 1)), S.card = 2*n → ∃ T, T ⊆ S ∧ T.card = n ∧ ∑ i ∈ T, a i = ∑ i ∈ (S \ T), a i)
: ∀ i j : Finset.Icc 1 (2 * n + 1), a i = a j := by
  have hd : ∀ k : ℕ, ∀ i j, (2 : ℤ) ^ k ∣ a i - a j := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      intro i j
      let b := fun t => a t - a j
      have hs : ∀ x, (2 : ℤ) ^ (k + 1) ∣ ∑ t ∈ Finset.univ.erase x, b t := by
        intro x
        let S := Finset.univ.erase x
        have hc : S.card = 2 * n := by
          simp [S, Finset.card_erase_of_mem, Nat.card_Icc]
        obtain ⟨T, ht, htc, he⟩ := h_remove S hc
        have ha : ∑ t ∈ S, a t = 2 * ∑ t ∈ T, a t := by
          rw [← Finset.sum_sdiff ht, ← he, two_mul (∑ t ∈ T, a t)]
        have hb : ∑ t ∈ S, b t = 2 * ∑ t ∈ T, b t := by
          simp only [b, Finset.sum_sub_distrib, Finset.sum_const, hc, htc,
            nsmul_eq_mul, ha, Nat.cast_mul, Nat.cast_ofNat]
          ring
        change (2 : ℤ) ^ (k + 1) ∣ ∑ t ∈ S, b t
        rw [_root_.pow_succ' (2 : ℤ), hb]
        exact mul_dvd_mul_left _ (Finset.dvd_sum fun t _ => ih t j)
      have hdiff :
          (∑ t ∈ Finset.univ.erase j, b t) - (∑ t ∈ Finset.univ.erase i, b t) =
            a i - a j := by
        have hi := Finset.sum_erase_add Finset.univ b (Finset.mem_univ i)
        have hj := Finset.sum_erase_add Finset.univ b (Finset.mem_univ j)
        change _ = b i
        rw [show b j = 0 by exact sub_self _] at hj
        linear_combination hj - hi
      exact hdiff ▸ dvd_sub (hs j) (hs i)
  intro i j
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt |a i - a j| (by norm_num : (1 : ℤ) < 2)
  exact sub_eq_zero.mp (Int.eq_zero_of_abs_lt_dvd (hd k i j) hk)
