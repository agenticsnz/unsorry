import Mathlib

/-!
Goal `aimeii-2020-p6` (AIME II 2020, Problem 6):
The Lyness-type recurrence `t n = (5 * t (n - 1) + 1) / (25 * t (n - 2))`
starting from `t 1 = 20`, `t 2 = 21` repeats with period 5:
`20, 21, 53/250, 103/26250, 101/525, 20, 21, ...`.
Hence `t 2020 = t 5 = 101 / 525` and `525 + 101 = 626`.
-/

theorem aimeii_2020_p6 (t : ℕ → ℚ) (h₀ : t 1 = 20) (h₁ : t 2 = 21)
    (h₂ : ∀ n ≥ 3, t n = (5 * t (n - 1) + 1) / (25 * t (n - 2))) :
    ↑(t 2020).den + (t 2020).num = 626 := by
  have hstep : ∀ m, t (m + 1) = 20 → t (m + 2) = 21 →
      t (m + 5) = 101 / 525 ∧ t (m + 6) = 20 ∧ t (m + 7) = 21 := by
    intro m hm1 hm2
    have hm3 : t (m + 3) = 53 / 250 := by
      have h := h₂ (m + 3) (by omega)
      have e1 : m + 3 - 1 = m + 2 := by omega
      have e2 : m + 3 - 2 = m + 1 := by omega
      rw [e1, e2, hm1, hm2] at h; norm_num at h; exact h
    have hm4 : t (m + 4) = 103 / 26250 := by
      have h := h₂ (m + 4) (by omega)
      have e1 : m + 4 - 1 = m + 3 := by omega
      have e2 : m + 4 - 2 = m + 2 := by omega
      rw [e1, e2, hm2, hm3] at h; norm_num at h; exact h
    have hm5 : t (m + 5) = 101 / 525 := by
      have h := h₂ (m + 5) (by omega)
      have e1 : m + 5 - 1 = m + 4 := by omega
      have e2 : m + 5 - 2 = m + 3 := by omega
      rw [e1, e2, hm3, hm4] at h; norm_num at h; exact h
    have hm6 : t (m + 6) = 20 := by
      have h := h₂ (m + 6) (by omega)
      have e1 : m + 6 - 1 = m + 5 := by omega
      have e2 : m + 6 - 2 = m + 4 := by omega
      rw [e1, e2, hm4, hm5] at h; norm_num at h; exact h
    have hm7 : t (m + 7) = 21 := by
      have h := h₂ (m + 7) (by omega)
      have e1 : m + 7 - 1 = m + 6 := by omega
      have e2 : m + 7 - 2 = m + 5 := by omega
      rw [e1, e2, hm5, hm6] at h; norm_num at h; exact h
    exact ⟨hm5, hm6, hm7⟩
  have hper : ∀ k, t (5 * k + 1) = 20 ∧ t (5 * k + 2) = 21 := by
    intro k
    induction k with
    | zero => exact ⟨h₀, h₁⟩
    | succ k ih =>
      have hs := hstep (5 * k) ih.1 ih.2
      exact ⟨by simpa [Nat.mul_add, Nat.add_assoc] using hs.2.1,
             by simpa [Nat.mul_add, Nat.add_assoc] using hs.2.2⟩
  have h2020 : t 2020 = 101 / 525 := (hstep (5 * 403) (hper 403).1 (hper 403).2).1
  rw [h2020]
  norm_num
