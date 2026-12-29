import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12b_2002_p11 (a b : ℕ) (h₀ : Nat.Prime a) (h₁ : Nat.Prime b) (h₂ : Nat.Prime (a + b))
  (h₃ : Nat.Prime (a - b)) : Nat.Prime (a + b + (a - b + (a + b))) := by
  have hd := h₃.two_le
  have hb : b = 2 := by
    have hb' := h₁.two_le
    have ha₂ := h₀.eq_two_or_odd
    have hb₂ := h₁.eq_two_or_odd
    have hs₂ := h₂.eq_two_or_odd
    omega
  subst b
  have ha : a = 5 := by
    have h : 3 ∣ a - 2 ∨ 3 ∣ a ∨ 3 ∣ a + 2 := by omega
    rw [h₃.dvd_iff_eq (by decide), h₀.dvd_iff_eq (by decide),
      h₂.dvd_iff_eq (by decide)] at h
    omega
  subst a
  decide
