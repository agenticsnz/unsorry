import Mathlib

open Nat
abbrev putnam_1983_a5_solution : Prop := True

theorem putnam_1983_a5 :
    (∃ α : ℝ, α > 0 ∧ ∀ n : ℕ, n > 0 → Even (⌊α ^ n⌋ - n)) ↔ putnam_1983_a5_solution := by
  refine ⟨fun _ => trivial, fun _ => ?_⟩
  let a : ℝ := (3 + √17) / 2
  let b : ℝ := (√17 - 3) / 2
  have hs : (√17)^2 = 17 := Real.sq_sqrt (by norm_num)
  have lo : 3 < √17 := by nlinarith [Real.sqrt_nonneg 17]
  have hi : √17 < 5 := by nlinarith
  have hb : 0 < b := by dsimp [b]; linarith
  have hb' : b < 1 := by dsimp [b]; linarith
  have ha : a^2 = 3*a+2 := by
    dsimp [a]
    linear_combination hs / 4
  have hc : (-b)^2 = 3*(-b)+2 := by
    dsimp [b]
    linear_combination hs / 4
  have step (x : ℝ) (h : x^2 = 3*x+2) (k : ℕ) :
      x^(k+2) = 3*x^(k+1) + 2*x^k := by
    rw [_root_.pow_add, h, _root_.pow_succ]
    ring
  have oddSum (m : ℕ) : ∃ z : ℤ, a^(m+1) + (-b)^(m+1) = 2*(z : ℝ)+1 := by
    induction m using Nat.twoStepInduction with
    | zero =>
      refine ⟨1, ?_⟩
      norm_num [a, b]
      ring
    | one =>
      refine ⟨6, ?_⟩
      change a^2 + (-b)^2 = 2 * ((6 : ℤ) : ℝ) + 1
      rw [ha, hc]
      norm_num [a, b]
      ring
    | more m h₀ h₁ =>
      obtain ⟨u, hu⟩ := h₀
      obtain ⟨v, hv⟩ := h₁
      refine ⟨3*v+2*u+2, ?_⟩
      rw [show m+2+1 = m+1+2 by omega, step a ha, step (-b) hc]
      push_cast
      linear_combination 3 * hv + 2 * hu
  refine ⟨a, by dsimp [a]; positivity, ?_⟩
  intro n hn
  obtain ⟨z, hz⟩ := oddSum (n-1)
  rw [Nat.sub_add_cancel hn] at hz
  have bp := pow_pos hb n
  have bl := pow_lt_one₀ hb.le hb' hn.ne'
  rw [Int.even_iff]
  rcases Nat.even_or_odd n with h | h
  · rw [h.neg_pow] at hz
    have hf : ⌊a^n⌋ = 2*z := by
      apply Int.floor_eq_iff.mpr
      push_cast
      constructor <;> linarith
    rw [Nat.even_iff] at h
    omega
  · rw [h.neg_pow] at hz
    have hf : ⌊a^n⌋ = 2*z+1 := by
      apply Int.floor_eq_iff.mpr
      push_cast
      constructor <;> linarith
    rw [Nat.odd_iff] at h
    omega
