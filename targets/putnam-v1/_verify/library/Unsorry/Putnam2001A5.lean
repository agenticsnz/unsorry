import Mathlib

section

private lemma possibleBase (a : ℤ) (ha : 0 < a)
    (hd : a ∣ 2002) (he : a + 1 ∣ 2000 ∨ a + 1 ∣ 2002) : a = 1 ∨ a = 7 ∨ a = 13 := by
  have hb : a ≤ 46 := by
    by_contra! h
    obtain ⟨q, hq⟩ := hd
    have hq0 : 0 < q := pos_of_mul_pos_right (by linarith : 0 < a * q) ha.le
    have hq1 : q ≤ 43 := by nlinarith
    have hd' : a + 1 ∣ (a + 1) * q := dvd_mul_right _ _
    rcases he with he | he
    · have hdiv : a + 1 ∣ q + 2 := by
        rw [show q + 2 = (a + 1) * q - 2000 by linarith]
        exact dvd_sub hd' he
      have := Int.le_of_dvd (by omega) hdiv
      omega
    · have hdiv : a + 1 ∣ q := by
        have hsub := dvd_sub hd' he
        rwa [show (a + 1) * q - 2002 = q by linarith] at hsub
      have := Int.le_of_dvd hq0 hdiv
      omega
  revert hd he
  interval_cases a <;> decide

private lemma noLargeExponent (a : ℤ) (ha : 0 < a)
    (h : a ^ 36 ≤ (a + 1) ^ 35) (n : ℕ) (hn : 35 ≤ n) :
    a ^ (n + 1) ≤ (a + 1) ^ n := by
  induction n, hn using Nat.le_induction with
  | base => exact h
  | succ n _ ih =>
    rw [pow_succ a (n + 1), pow_succ (a + 1)]
    exact mul_le_mul ih (by omega) ha.le (by positivity)

end

open Topology Filter Polynomial Set

theorem putnam_2001_a5 : ∃! an : ℤ × ℕ, let (a, n) := an; a > 0 ∧ n > 0 ∧ a^(n+1) - (a+1)^n = 2001 := by
  refine ⟨(13, 2), by norm_num, ?_⟩
  rintro ⟨a, n⟩ ⟨ha, hn, he⟩
  change a ^ (n + 1) - (a + 1) ^ n = 2001 at he
  have hd : a ∣ 2002 := by
    have h0 : (0 : ℤ) ≡ a [ZMOD a] := Int.modEq_iff_dvd.mpr (by simp)
    have h1 : (1 : ℤ) ≡ a + 1 [ZMOD a] := Int.modEq_iff_dvd.mpr (by simp)
    have hd := ((h0.pow (n + 1)).sub (h1.pow n)).dvd
    rw [he] at hd
    norm_num at hd
    exact hd
  have hd' : a + 1 ∣ 2000 ∨ a + 1 ∣ 2002 := by
    have h0 : (0 : ℤ) ≡ a + 1 [ZMOD a + 1] := Int.modEq_iff_dvd.mpr (by simp)
    have h1 : (-1 : ℤ) ≡ a [ZMOD a + 1] := Int.modEq_iff_dvd.mpr (by simp)
    have h := ((h1.pow (n + 1)).sub (h0.pow n)).dvd
    rw [he, zero_pow hn.ne', sub_zero] at h
    rcases Nat.even_or_odd (n + 1) with hp | hp
    · left
      rw [hp.neg_one_pow] at h
      exact h
    · right
      rw [hp.neg_one_pow] at h
      exact h
  have hcases := possibleBase a ha hd hd'
  have hbound : a ^ 36 ≤ (a + 1) ^ 35 := by
    rcases hcases with rfl | rfl | rfl <;> norm_num
  have hlt : n < 35 := by
    by_contra! h
    linarith [noLargeExponent a ha hbound n h]
  revert he
  rcases hcases with rfl | rfl | rfl <;> interval_cases n <;> decide
