import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem imo_2006_p3 (a b c : ℝ) :
  a * b * (a ^ 2 - b ^ 2) + b * c * (b ^ 2 - c ^ 2) + c * a * (c ^ 2 - a ^ 2) ≤
  9 * Real.sqrt 2 / 32 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 2 := by
  set L := a * b * (a ^ 2 - b ^ 2) + b * c * (b ^ 2 - c ^ 2) + c * a * (c ^ 2 - a ^ 2)
  set R := 9 * Real.sqrt 2 / 32 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 2
  set u := 2 * a - b - c
  set v := 2 * b - c - a
  set w := 2 * c - a - b
  set X := u ^ 2 + v ^ 2 + w ^ 2
  set Y := 3 * (a + b + c) ^ 2
  have hX : 0 ≤ X := by dsimp only [X]; positivity
  have hY : 0 ≤ Y := by dsimp only [Y]; positivity
  have hR : 0 ≤ R := by dsimp only [R]; positivity
  have hsum : X + Y = 9 * (a ^ 2 + b ^ 2 + c ^ 2) := by
    dsimp only [X, Y, u, v, w]; ring
  have hL1 : 27 * L = -((u - v) * (v - w) * (w - u)) * (a + b + c) := by
    dsimp only [L, u, v, w]; ring
  have hL : 2187 * L ^ 2 = ((u - v) * (v - w) * (w - u)) ^ 2 * Y := by
    calc 2187 * L ^ 2 = 3 * (27 * L) ^ 2 := by ring
      _ = 3 * (-((u - v) * (v - w) * (w - u)) * (a + b + c)) ^ 2 := by rw [hL1]
      _ = ((u - v) * (v - w) * (w - u)) ^ 2 * Y := by dsimp only [Y]; ring
  have hw : w = -(u + v) := by
    dsimp only [u, v, w]; ring
  have hdisc : X ^ 3 - 2 * ((u - v) * (v - w) * (w - u)) ^ 2 = 54 * (u * v * w) ^ 2 := by
    dsimp only [X]; rw [hw]; ring
  have hpoly : 27 * (X + Y) ^ 4 - 256 * (X ^ 3 * Y) =
      (X - 3 * Y) ^ 2 * (27 * X ^ 2 + 14 * X * Y + 3 * Y ^ 2) := by
    ring
  have hstep1 : 4374 * L ^ 2 ≤ X ^ 3 * Y := by
    have h1 : X ^ 3 * Y - 4374 * L ^ 2 = 54 * (u * v * w) ^ 2 * Y := by
      linear_combination Y * hdisc - 2 * hL
    have h2 : 0 ≤ 54 * (u * v * w) ^ 2 * Y := by positivity
    linarith
  have hstep2 : 256 * (X ^ 3 * Y) ≤ 27 * (X + Y) ^ 4 := by
    have h2 : 0 ≤ (X - 3 * Y) ^ 2 * (27 * X ^ 2 + 14 * X * Y + 3 * Y ^ 2) := by positivity
    linarith
  have hRsq : R ^ 2 = 81 / 512 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 4 := by
    have hsqrt2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    calc R ^ 2
        = 81 * Real.sqrt 2 ^ 2 / 1024 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 4 := by dsimp only [R]; ring
      _ = 81 * 2 / 1024 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 4 := by rw [hsqrt2]
      _ = 81 / 512 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 4 := by ring
  have hLsq : L ^ 2 ≤ R ^ 2 := by
    have hcomb : 1119744 * L ^ 2 ≤ 27 * (X + Y) ^ 4 := by linarith
    have hpow : 27 * (X + Y) ^ 4 = 177147 * (a ^ 2 + b ^ 2 + c ^ 2) ^ 4 := by
      rw [hsum]; ring
    rw [hpow] at hcomb
    rw [hRsq]
    linarith
  by_contra h
  push_neg at h
  have hprod : 0 < (L - R) * (L + R) := mul_pos (by linarith) (by linarith)
  have hdiff : L ^ 2 - R ^ 2 = (L - R) * (L + R) := by ring
  linarith
