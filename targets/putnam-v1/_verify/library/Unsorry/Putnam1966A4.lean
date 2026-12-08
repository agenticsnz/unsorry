import Mathlib

open Topology Filter

theorem putnam_1966_a4 (a : ℕ → ℤ)
(ha1 : a 1 = 2)
(hai : ∀ n ≥ 1, a (n + 1) = (if ∃ m : ℤ, m^2 = a n + 1 = True then a n + 2 else a n + 1))
: ∀ n ≥ 1, a n = n + round (Real.sqrt n) := by
  have hround : ∀ (n k : ℕ), 1 ≤ k → k ^ 2 - k < n → n ≤ k ^ 2 + k →
      round (Real.sqrt (n : ℝ)) = (k : ℤ) := by
    intro n k hk hlo hhi
    rw [round_eq]
    have hlo_r : ((k : ℝ) - 1 / 2) ^ 2 < (n : ℝ) := by
      have h1 : k ^ 2 - k + 1 ≤ n := by omega
      have h2 : (k : ℝ) ^ 2 - (k : ℝ) + 1 ≤ (n : ℝ) := by
        have hk_le : k ≤ k ^ 2 := by nlinarith
        have hcast : ((k ^ 2 - k + 1 : ℕ) : ℝ) ≤ (n : ℝ) := by exact_mod_cast h1
        rw [Nat.cast_add, Nat.cast_sub hk_le, Nat.cast_pow, Nat.cast_one] at hcast
        exact hcast
      nlinarith
    have hhi_r : (n : ℝ) < ((k : ℝ) + 1 / 2) ^ 2 := by
      have h2 : (n : ℝ) ≤ (k : ℝ) ^ 2 + (k : ℝ) := by exact_mod_cast hhi
      nlinarith
    have hs_gt : (k : ℝ) - 1 / 2 < Real.sqrt (n : ℝ) := by
      have hnn : 0 ≤ (k : ℝ) - 1 / 2 := by
        have : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk
        linarith
      rw [← Real.sqrt_sq hnn]
      exact Real.sqrt_lt_sqrt (sq_nonneg _) hlo_r
    have hs_lt : Real.sqrt (n : ℝ) < (k : ℝ) + 1 / 2 := by
      have hnn : 0 ≤ (k : ℝ) + 1 / 2 := by positivity
      rw [← Real.sqrt_sq hnn]
      exact Real.sqrt_lt_sqrt (Nat.cast_nonneg _) hhi_r
    exact Int.floor_eq_iff.mpr ⟨by push_cast; linarith, by push_cast; linarith⟩
  have hclaim : ∀ n ≥ 1, ∃ k : ℕ, 1 ≤ k ∧ k ^ 2 - k < n ∧ n ≤ k ^ 2 + k ∧ a n = (n : ℤ) + k := by
    intro n hn
    induction n, hn using Nat.le_induction with
    | base =>
      exact ⟨1, le_rfl, by norm_num, by norm_num, by omega⟩
    | succ n hn ih =>
      obtain ⟨k, hk, hlo, hhi, ha_eq⟩ := ih
      have hai_n := hai n hn
      by_cases htop : n = k ^ 2 + k
      · refine ⟨k + 1, by omega, ?_, ?_, ?_⟩
        · have : (k + 1) ^ 2 - (k + 1) = k ^ 2 + k := by
            zify [show k + 1 ≤ (k + 1) ^ 2 by nlinarith]; ring
          omega
        · nlinarith
        · have hsq : (∃ m : ℤ, m ^ 2 = a n + 1) = True := eq_true <| by
            refine ⟨(k : ℤ) + 1, ?_⟩
            rw [ha_eq, htop]
            push_cast; ring
          rw [hai_n, if_pos hsq, ha_eq]
          push_cast; ring
      · have hlt : n < k ^ 2 + k := by omega
        refine ⟨k, hk, by omega, by omega, ?_⟩
        have hnsq : ¬ ((∃ m : ℤ, m ^ 2 = a n + 1) = True) := by
          intro h
          obtain ⟨m, hmeq⟩ := of_eq_true h
          have hlow : (k : ℤ) ^ 2 < m ^ 2 := by
            have hk_le : k ≤ k ^ 2 := by nlinarith
            have hlo_z : (k : ℤ) ^ 2 - (k : ℤ) < (n : ℤ) := by
              have hcast : ((k ^ 2 - k : ℕ) : ℤ) < (n : ℤ) := by exact_mod_cast hlo
              rw [Nat.cast_sub hk_le, Nat.cast_pow] at hcast
              exact hcast
            linarith
          have hhigh : m ^ 2 < ((k : ℤ) + 1) ^ 2 := by
            have hlt_z : (n : ℤ) < (k : ℤ) ^ 2 + (k : ℤ) := by exact_mod_cast hlt
            nlinarith
          have habs : (k : ℤ) < |m| ∧ |m| < (k : ℤ) + 1 := by
            have hmsq_abs : |m| ^ 2 = m ^ 2 := sq_abs m
            constructor <;> nlinarith [abs_nonneg m]
          omega
        rw [hai_n, if_neg hnsq, ha_eq]
        push_cast; ring
  intro n hn
  obtain ⟨k, hk, hlo, hhi, ha_eq⟩ := hclaim n hn
  rw [hround n k hk hlo hhi, ha_eq]
