import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

private lemma cond_iff {n : ℕ} (hn : 0 < n) (k : ℕ) :
    ((8 : ℝ) / 15 < n / (n + k) ∧ (n : ℝ) / (n + k) < 7 / 13) ↔
      (6 * n : ℝ) / 7 < (k : ℝ) ∧ (k : ℝ) < 7 * n / 8 := by
  have hN : (0:ℝ) < n := Nat.cast_pos.mpr hn
  have hK : (0:ℝ) < n + k := by positivity
  have hpos : (0:ℝ) < n / (n + k) := by
    apply div_pos (Nat.cast_pos.mpr hn) hK
  constructor
  · rintro ⟨h1, h2⟩
    have e1 := (lt_div_iff₀ hK).mp h1
    have e2 := (div_lt_iff₀ hK).mp h2
    constructor
    · linarith
    · linarith
  · rintro ⟨h1, h2⟩
    have e1 : (8:ℝ) / 15 * (n + k) < n := by linarith
    have e2 : n < (7:ℝ) / 13 * (n + k) := by linarith
    exact ⟨(lt_div_iff₀ hK).mpr e1, (div_lt_iff₀ hK).mpr e2⟩

theorem aime_1987_p8 :
    IsGreatest { n : ℕ | 0 < n ∧ ∃! k : ℕ, (8 : ℝ) / 15 < n / (n + k) ∧
      (n : ℝ) / (n + k) < 7 / 13 } 112 := by
  constructor
  · refine ⟨by norm_num, ⟨97, ?_, ?_⟩⟩
    · exact (cond_iff (by norm_num) 97).mpr ⟨by norm_num, by norm_num⟩
    · intro k hk
      have h := (cond_iff (by norm_num) k).mp hk
      norm_num at h
      have hk1 : 96 < k := by exact_mod_cast h.1
      have hk2 : k < 98 := by exact_mod_cast h.2
      omega
  · rintro x ⟨hx0, hx1⟩
    obtain ⟨w, pw, huniq⟩ := hx1
    by_contra hgt
    have hx113 : 113 ≤ x := by omega
    have hx : (0:ℝ) < x := Nat.cast_pos.mpr (by omega)
    set m := Nat.floor ((6 * x : ℝ) / 7) with hm
    have hle : (m : ℝ) ≤ 6 * x / 7 := Nat.floor_le (by positivity)
    have hlt : (6 * x / 7 : ℝ) < (m : ℝ) + 1 := Nat.lt_floor_add_one _
    have hup : (6 * x / 7 : ℝ) + 2 < 7 * x / 8 := by
      have hxR : (113:ℝ) ≤ x := by exact_mod_cast hx113
      linarith
    have hmc1 : (↑(m + 1 : ℕ) : ℝ) = (m : ℝ) + 1 := by push_cast; ring
    have hmc2 : (↑(m + 2 : ℕ) : ℝ) = (m : ℝ) + 2 := by push_cast; ring
    have k1sat := (cond_iff (by omega) (m + 1)).mpr
      ⟨by rw [hmc1]; linarith, by rw [hmc1]; linarith⟩
    have k2sat := (cond_iff (by omega) (m + 2)).mpr
      ⟨by rw [hmc2]; linarith, by rw [hmc2]; linarith⟩
    have heq1 := huniq (m + 1) k1sat
    have heq2 := huniq (m + 2) k2sat
    omega
