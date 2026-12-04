import Mathlib

/-!
Goal `aimeii-2001-p3` (AIME II 2001, Problem 3):
The recurrence `x n = x (n - 1) - x (n - 2) + x (n - 3) - x (n - 4)` (`n ≥ 5`)
satisfies `x (n + 5) = -x n` and hence has period 10 for `n ≥ 1`.
Therefore `x 531 + x 753 + x 975 = x 1 + x 3 + x 5 = 211 + 420 + 267 = 898`.
-/

theorem aimeii_2001_p3 (x : ℕ → ℤ) (h₀ : x 1 = 211) (h₂ : x 2 = 375) (h₃ : x 3 = 420)
    (h₄ : x 4 = 523) (h₆ : ∀ n ≥ 5, x n = x (n - 1) - x (n - 2) + x (n - 3) - x (n - 4)) :
    x 531 + x 753 + x 975 = 898 := by
  have hx5 : x 5 = 267 := by
    have h := h₆ 5 (by omega)
    norm_num at h
    omega
  have hneg : ∀ n ≥ 1, x (n + 5) = -x n := by
    intro n hn
    have ha := h₆ (n + 5) (by omega)
    have hb := h₆ (n + 4) (by omega)
    have hc1 : n + 5 - 1 = n + 4 := by omega
    have hc2 : n + 5 - 2 = n + 3 := by omega
    have hc3 : n + 5 - 3 = n + 2 := by omega
    have hc4 : n + 5 - 4 = n + 1 := by omega
    have hd1 : n + 4 - 1 = n + 3 := by omega
    have hd2 : n + 4 - 2 = n + 2 := by omega
    have hd3 : n + 4 - 3 = n + 1 := by omega
    have hd4 : n + 4 - 4 = n := by omega
    rw [hc1, hc2, hc3, hc4] at ha
    rw [hd1, hd2, hd3, hd4] at hb
    omega
  have hper : ∀ k n, n ≥ 1 → x (n + 10 * k) = x n := by
    intro k
    induction k with
    | zero => intro n _; simp
    | succ k ih =>
      intro n hn
      have h1 : n + 10 * (k + 1) = (n + 10 * k + 5) + 5 := by omega
      rw [h1, hneg (n + 10 * k + 5) (by omega), hneg (n + 10 * k) (by omega), neg_neg]
      exact ih n hn
  have h531 : x 531 = x 1 := hper 53 1 (by omega)
  have h753 : x 753 = x 3 := hper 75 3 (by omega)
  have h975 : x 975 = x 5 := hper 97 5 (by omega)
  omega
