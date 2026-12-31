import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

private lemma sum_sq_eq_1009_of_dvd (w v : ℕ) (hd : 4 ∣ w) (h : w ^ 2 + v ^ 2 = 1009) :
    w = 28 ∧ v = 15 := by
  rcases hd with ⟨t, rfl⟩
  have ht : t < 8 := by
    by_contra h8
    push_neg at h8
    nlinarith
  interval_cases t
  · have : v ≤ 31 ∨ 32 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 31 ∨ 32 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 30 ∨ 31 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 29 ∨ 30 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 27 ∨ 28 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 24 ∨ 25 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · have : v ≤ 20 ∨ 21 ≤ v := by omega
    rcases this with h1 | h1 <;> nlinarith
  · constructor
    · rfl
    · have : v ≤ 14 ∨ v = 15 ∨ 16 ≤ v := by omega
      rcases this with h1 | h1 | h1
      · nlinarith
      · exact h1
      · nlinarith

private lemma sum_sq_eq_1009 (u v : ℕ) (h : u ^ 2 + v ^ 2 = 1009) :
    (u = 15 ∧ v = 28) ∨ (u = 28 ∧ v = 15) := by
  have hmod : 4 ∣ u ∨ 4 ∣ v := by
    have hu4 : u = 4 * (u / 4) + u % 4 := (Nat.div_add_mod u 4).symm
    have hv4 : v = 4 * (v / 4) + v % 4 := (Nat.div_add_mod v 4).symm
    set ru := u % 4 with hru_def
    set rv := v % 4 with hrv_def
    have hru : ru < 4 := Nat.mod_lt u (by decide)
    have hrv : rv < 4 := Nat.mod_lt v (by decide)
    have hexp : u ^ 2 + v ^ 2 =
        8 * (2 * (u / 4) ^ 2 + (u / 4) * ru + 2 * (v / 4) ^ 2 + (v / 4) * rv) +
        (ru ^ 2 + rv ^ 2) := by
      conv_lhs => rw [hu4, hv4]
      ring
    have h8 : (ru ^ 2 + rv ^ 2) % 8 = 1 := by omega
    have hzero : ru = 0 ∨ rv = 0 := by
      revert h8
      interval_cases ru <;> interval_cases rv <;> decide
    rcases hzero with h0 | h0
    · left
      exact Nat.dvd_of_mod_eq_zero (hru_def.symm.trans h0)
    · right
      exact Nat.dvd_of_mod_eq_zero (hrv_def.symm.trans h0)
  rcases hmod with hu | hv
  · right
    exact sum_sq_eq_1009_of_dvd u v hu h
  · left
    have h' : v ^ 2 + u ^ 2 = 1009 := by linarith
    have ⟨h1, h2⟩ := sum_sq_eq_1009_of_dvd v u hv h'
    exact ⟨h2, h1⟩

theorem imo_1977_p5 (a b q r : ℕ) (h₀ : r < a + b) (h₁ : a ^ 2 + b ^ 2 = (a + b) * q + r)
  (h₂ : q ^ 2 + r = 1977) :
  abs ((a : ℤ) - 22) = 15 ∧ abs ((b : ℤ) - 22) = 28 ∨
    abs ((a : ℤ) - 22) = 28 ∧ abs ((b : ℤ) - 22) = 15 := by
  have h0z : (r : ℤ) < (a : ℤ) + (b : ℤ) := by exact_mod_cast h₀
  have h1z : (a : ℤ) ^ 2 + (b : ℤ) ^ 2 = ((a : ℤ) + (b : ℤ)) * (q : ℤ) + (r : ℤ) := by
    exact_mod_cast h₁
  have h2z : (q : ℤ) ^ 2 + (r : ℤ) = 1977 := by exact_mod_cast h₂
  have hq0 : (0 : ℤ) ≤ (q : ℤ) := Nat.cast_nonneg q
  have hr0 : (0 : ℤ) ≤ (r : ℤ) := Nat.cast_nonneg r
  have hab_pos : (0 : ℤ) < (a : ℤ) + (b : ℤ) := by omega
  have hsq_ineq : ((a : ℤ) + (b : ℤ)) ^ 2 ≤ 2 * ((a : ℤ) ^ 2 + (b : ℤ) ^ 2) := by
    nlinarith [sq_nonneg ((a : ℤ) - (b : ℤ))]
  have hab_lt : (a : ℤ) + (b : ℤ) < 2 * (q : ℤ) + 2 := by
    by_contra h
    push_neg at h
    have hmul :
        2 * (((a : ℤ) + (b : ℤ)) * (q : ℤ)) + 2 * ((a : ℤ) + (b : ℤ)) ≤
          ((a : ℤ) + (b : ℤ)) ^ 2 := by
      nlinarith
    linarith
  have hr_le : (r : ℤ) ≤ 2 * (q : ℤ) := by omega
  have hq_ge : 44 ≤ (q : ℤ) := by
    by_contra h
    push_neg at h
    nlinarith
  have hq_le : (q : ℤ) ≤ 44 := by
    by_contra h
    push_neg at h
    nlinarith
  have hq : (q : ℤ) = 44 := by omega
  have hr : (r : ℤ) = 41 := by nlinarith
  have hsq_z : ((a : ℤ) - 22) ^ 2 + ((b : ℤ) - 22) ^ 2 = 1009 := by
    rw [hq, hr] at h1z
    linear_combination h1z
  set u := ((a : ℤ) - 22).natAbs
  set v := ((b : ℤ) - 22).natAbs
  have hu_eq : (u : ℤ) = abs ((a : ℤ) - 22) := Int.natCast_natAbs _
  have hv_eq : (v : ℤ) = abs ((b : ℤ) - 22) := Int.natCast_natAbs _
  have huv_z : (u : ℤ) ^ 2 + (v : ℤ) ^ 2 = 1009 := by
    rw [hu_eq, hv_eq, sq_abs, sq_abs]
    exact hsq_z
  have huv : u ^ 2 + v ^ 2 = 1009 := by exact_mod_cast huv_z
  rcases sum_sq_eq_1009 u v huv with ⟨hu, hv⟩ | ⟨hu, hv⟩
  · left
    rw [← hu_eq, ← hv_eq, hu, hv]
    norm_num
  · right
    rw [← hu_eq, ← hv_eq, hu, hv]
    norm_num
