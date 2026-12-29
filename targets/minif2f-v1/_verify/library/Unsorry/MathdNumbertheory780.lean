import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_780 (m x : ℤ) (h₀ : 0 ≤ x) (h₁ : 10 ≤ m ∧ m ≤ 99) (h₂ : 6 * x % m = 1)
  (h₃ : (x - 6 ^ 2) % m = 0) : m = 43 := by
  obtain ⟨n, rfl⟩ := Int.eq_ofNat_of_zero_le h₀
  have he := Int.emod_add_mul_ediv (6 * (n : ℤ)) m
  rw [h₂] at he
  obtain ⟨d, hd⟩ := Int.dvd_of_emod_eq_zero h₃
  have hm : m ∣ 215 := by
    refine ⟨6 * (n : ℤ) / m - 6 * d, ?_⟩
    linarith only [he, hd]
  obtain ⟨k, hk⟩ := hm
  have hpos : 0 < m := by omega
  have hk₁ : 0 < k := pos_of_mul_pos_right (by rw [← hk]; norm_num) hpos.le
  have hk₂ : k < 43 := by nlinarith [mul_le_mul_of_nonneg_right h₁.1 hk₁.le]
  have hp : Prime (43 : ℤ) := Int.prime_ofNat_iff.mpr (by norm_num)
  have hdvd : (43 : ℤ) ∣ m * k := by rw [← hk]; norm_num
  have h43 := (hp.dvd_or_dvd hdvd).resolve_right (by omega)
  have hor : m = 43 ∨ m = 86 := by omega
  rcases hor with h | h
  · exact h
  · rw [h] at hk
    omega
