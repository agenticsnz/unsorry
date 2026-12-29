import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1984_p2 (a b : ℤ) (h₀ : 0 < a ∧ 0 < b) (h₁ : ¬7 ∣ a) (h₂ : ¬7 ∣ b) (h₃ : ¬7 ∣ a + b)
  (h₄ : 7 ^ 7 ∣ (a + b) ^ 7 - a ^ 7 - b ^ 7) : 19 ≤ a + b := by
  obtain ⟨ha, hb⟩ := h₀
  let q := a ^ 2 + a * b + b ^ 2
  have hf : (a + b) ^ 7 - a ^ 7 - b ^ 7 =
      7 * (a * (b * ((a + b) * q ^ 2))) := by
    dsimp [q]
    ring
  rw [hf, show (7 : ℤ) ^ 7 = 7 * 7 ^ 6 by norm_num,
    mul_dvd_mul_iff_left (by norm_num : (7 : ℤ) ≠ 0)] at h₄
  have hp : Prime (7 : ℤ) := Int.prime_ofNat_iff.mpr Nat.prime_seven
  have hd : 7 ^ 6 ∣ q ^ 2 :=
    hp.pow_dvd_of_dvd_mul_left 6 h₃ (hp.pow_dvd_of_dvd_mul_left 6 h₂
      (hp.pow_dvd_of_dvd_mul_left 6 h₁ h₄))
  have hq : 0 < q := by
    dsimp [q]
    positivity
  have hlo := Int.le_of_dvd (pow_pos hq 2) hd
  by_contra! h
  have hs : a + b ≤ 18 := by omega
  have hq' : q ≤ 18 ^ 2 := by
    dsimp [q]
    nlinarith only [mul_pos ha hb, pow_le_pow_left₀ (add_pos ha hb).le hs 2]
  have hhi := pow_le_pow_left₀ hq.le hq' 2
  norm_num at hlo hhi
  omega
