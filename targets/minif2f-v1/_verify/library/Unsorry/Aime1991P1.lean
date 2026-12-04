import Mathlib

/-!
AIME 1991 Problem 1: positive naturals `x y` with `xy + x + y = 71` and
`x^2 y + x y^2 = 880` satisfy `x^2 + y^2 = 146`.

Let `p = xy`, `s = x + y`. Then `p + s = 71`, `p * s = 880`, hence
`p^2 - 71 p + 880 = (p - 16)(p - 55) = 0`, so `p = 16` or `p = 55`.
If `p = 55`, then `s = 16` and `x^2 + y^2 = s^2 - 2p = 146`.
If `p = 16`, then `s = 55` and `(x - y)^2 = s^2 - 4p = 2961`, which lies
strictly between `54^2 = 2916` and `55^2 = 3025` — not a perfect square,
contradiction.
-/

theorem aime_1991_p1 (x y : ℕ) (h₀ : 0 < x ∧ 0 < y) (h₁ : x * y + (x + y) = 71)
  (h₂ : x ^ 2 * y + x * y ^ 2 = 880) : x ^ 2 + y ^ 2 = 146 := by
  -- p = xy, s = x + y (в виде атомов ↑x * ↑y, ↑x + ↑y)
  have h0 : (x : ℤ) * y + (x + y) = 71 := by omega
  have h1 : (x : ℤ) * y * ((x : ℤ) + y) = 880 := by
    have h2c : ((x ^ 2 * y + x * y ^ 2 : ℕ) : ℤ) = 880 := by rw [h₂]; norm_num
    have h2z : (x : ℤ) ^ 2 * (y : ℤ) + (x : ℤ) * (y : ℤ) ^ 2 = 880 := by
      push_cast at h2c ⊢; exact h2c
    linear_combination h2z
  -- p² - 71p + 880 = (p - 16)(p - 55) = 0
  have hsq : ((x : ℤ) * y) ^ 2 = 71 * ((x : ℤ) * y) - 880 := by
    linear_combination (x : ℤ) * y * h0 - h1
  have hsplit : ((x : ℤ) * y - 16) * ((x : ℤ) * y - 55) = 0 := by
    linear_combination hsq
  rcases mul_eq_zero.mp hsplit with hp16 | hp55
  · -- p = 16 ⇒ s = 55 ⇒ (x - y)² = 2961, not a perfect square
    have hpv : (x : ℤ) * y = 16 := by linarith
    have hs55 : (x : ℤ) + y = 55 := by linarith
    have hd : ((x : ℤ) - y) ^ 2 = ((x : ℤ) + y) ^ 2 - 4 * ((x : ℤ) * y) := by ring
    rw [hs55, hpv] at hd
    norm_num at hd
    rcases abs_cases ((x : ℤ) - y) with heq | heq
    · have hb : |(x : ℤ) - y| ≤ 54 ∨ |(x : ℤ) - y| ≥ 55 := by omega
      rcases hb with hb | hb
      · have hbound : (|(x : ℤ) - y| : ℤ) ^ 2 ≤ 2916 := by nlinarith
        have he2 : ((x : ℤ) - y) ^ 2 = |(x : ℤ) - y| ^ 2 := by rw [heq.1]
        omega
      · have hbound : (|(x : ℤ) - y| : ℤ) ^ 2 ≥ 3025 := by nlinarith
        have he2 : ((x : ℤ) - y) ^ 2 = |(x : ℤ) - y| ^ 2 := by rw [heq.1]
        omega
    · have hb : |(x : ℤ) - y| ≤ 54 ∨ |(x : ℤ) - y| ≥ 55 := by omega
      rcases hb with hb | hb
      · have hbound : (|(x : ℤ) - y| : ℤ) ^ 2 ≤ 2916 := by nlinarith
        have he2 : ((x : ℤ) - y) ^ 2 = |(x : ℤ) - y| ^ 2 := by rw [heq.1]; ring
        omega
      · have hbound : (|(x : ℤ) - y| : ℤ) ^ 2 ≥ 3025 := by nlinarith
        have he2 : ((x : ℤ) - y) ^ 2 = |(x : ℤ) - y| ^ 2 := by rw [heq.1]; ring
        omega
  · -- p = 55 ⇒ s = 16 ⇒ x² + y² = s² - 2p = 146
    have hpv : (x : ℤ) * y = 55 := by linarith
    have hs16 : (x : ℤ) + y = 16 := by linarith
    have hfin : (x : ℤ) ^ 2 + (y : ℤ) ^ 2 = ((x : ℤ) + y) ^ 2 - 2 * ((x : ℤ) * y) := by ring
    rw [hs16, hpv] at hfin
    norm_num at hfin
    linarith [hfin]
