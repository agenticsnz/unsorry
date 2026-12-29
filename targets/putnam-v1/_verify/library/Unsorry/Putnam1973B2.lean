import Mathlib

open Nat Set MeasureTheory Topology Filter

private lemma ratPartsPow1973 (z : ℂ)
    (hz : ∃ a b : ℚ, z.re = a ∧ z.im = b) (m : ℕ) :
    ∃ a b : ℚ, (z ^ m).re = a ∧ (z ^ m).im = b := by
  obtain ⟨a, b, ha, hb⟩ := hz
  induction m with
  | zero => exact ⟨1, 0, by simp, by simp⟩
  | succ m ih =>
    obtain ⟨c, d, hc, hd⟩ := ih
    refine ⟨c * a - d * b, c * b + d * a, ?_, ?_⟩ <;>
      simp [pow_succ, Complex.mul_re, Complex.mul_im, hc, hd, ha, hb]

private lemma unitSquareDistance1973 (w : ℂ) (hw : ‖w‖ = 1) :
    ‖w ^ 2 - 1‖ = |2 * w.im| := by
  have hc : w * (starRingEnd ℂ) w = 1 := by rw [Complex.mul_conj', hw]; norm_num
  have he : w ^ 2 - 1 = w * (w - (starRingEnd ℂ) w) := by
    rw [mul_sub, hc, sq]
  rw [he, Complex.sub_conj, norm_mul, hw, one_mul, norm_mul, Complex.norm_I, mul_one,
    Complex.norm_real, Real.norm_eq_abs]

theorem putnam_1973_b2 (z : ℂ)
(hzrat : ∃ q1 q2 : ℚ, z.re = q1 ∧ z.im = q2)
(hznorm : ‖z‖ = 1)
: ∀ n : ℤ, ∃ q : ℚ, ‖z^(2*n) - 1‖ = q := by
  intro n
  have hi : ∃ q : ℚ, (z ^ n).im = q := by
    cases n with
    | ofNat m =>
      obtain ⟨_, b, _, hb⟩ := ratPartsPow1973 z hzrat m
      exact ⟨b, by simpa using hb⟩
    | negSucc m =>
      obtain ⟨_, b, _, hb⟩ := ratPartsPow1973 z hzrat (m + 1)
      refine ⟨-b, ?_⟩
      rw [zpow_negSucc, Complex.inv_eq_conj (by simp [norm_pow, hznorm]),
        Complex.conj_im, hb, Rat.cast_neg]
  obtain ⟨q, hq⟩ := hi
  refine ⟨|2 * q|, ?_⟩
  rw [zpow_mul', zpow_ofNat, unitSquareDistance1973 _ (by simp [norm_zpow, hznorm]), hq]
  norm_cast
