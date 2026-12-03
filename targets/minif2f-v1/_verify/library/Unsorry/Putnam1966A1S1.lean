import Mathlib

theorem putnam_1966_a1_step (n : ℤ) (hn : 0 ≤ n) : n ^ 2 / 4 + (if Even (n + 1) then (n + 1) / 2 else (n + 1 - 1) / 2) = (n + 1) ^ 2 / 4 := by
  rcases Int.emod_two_eq_zero_or_one n with h | h
  · -- n чётное: else-ветка, n = 2k
    have he : ¬Even (n + 1) := by
      have h1 : (n + 1) % 2 = 1 := by omega
      rw [Int.even_iff]
      omega
    rw [if_neg he]
    have hr : n + 1 - 1 = n := by ring
    rw [hr]
    obtain ⟨k, hk⟩ : ∃ k, n = 2 * k := ⟨n / 2, by omega⟩
    subst hk
    have hq : (2 * k) ^ 2 = 4 * k ^ 2 := by ring
    have e1 : (2 * k) ^ 2 / 4 = k ^ 2 := by rw [hq]; omega
    have hq2 : (2 * k + 1) ^ 2 = 4 * (k ^ 2 + k) + 1 := by ring
    have e2 : (2 * k + 1) ^ 2 / 4 = k ^ 2 + k := by rw [hq2]; omega
    rw [e1, e2]
    omega
  · -- n нечётное: then-ветка, n = 2k+1
    have he : Even (n + 1) := by
      have h0 : (n + 1) % 2 = 0 := by omega
      rw [Int.even_iff]
      omega
    rw [if_pos he]
    obtain ⟨k, hk⟩ : ∃ k, n = 2 * k + 1 := ⟨(n - 1) / 2, by omega⟩
    subst hk
    have hq : (2 * k + 1) ^ 2 = 4 * (k ^ 2 + k) + 1 := by ring
    have e1 : (2 * k + 1) ^ 2 / 4 = k ^ 2 + k := by rw [hq]; omega
    have hq2 : (2 * k + 2) ^ 2 = 4 * (k ^ 2 + 2 * k + 1) := by ring
    have e2 : (2 * k + 2) ^ 2 / 4 = k ^ 2 + 2 * k + 1 := by rw [hq2]; omega
    have e3 : (2 * k + 2) / 2 = k + 1 := by omega
    have e4 : 2 * k + 1 + 1 = 2 * k + 2 := by ring
    rw [e4, e1, e2, e3]
    omega
