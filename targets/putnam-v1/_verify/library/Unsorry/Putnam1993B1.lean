import Mathlib

abbrev putnam_1993_b1_solution : ℕ := 3987

theorem putnam_1993_b1 :
    IsLeast
    {n : ℕ | 0 < n ∧
      ∀ m ∈ Set.Ioo (0 : ℤ) (1993), ∃ k : ℤ,
      (m / 1993 < (k : ℝ) / n) ∧ ((k : ℝ) / n < (m + 1) / 1994) }
    putnam_1993_b1_solution := by
  unfold putnam_1993_b1_solution
  constructor
  · refine ⟨by decide, ?_⟩
    intro m hm
    have h : (m : ℝ) < 1993 := by exact_mod_cast hm.2
    refine ⟨2 * m + 1, ?_⟩
    push_cast
    constructor <;> linarith
  · rintro n ⟨hn, H⟩
    obtain ⟨k, h₁, h₂⟩ := H 1992 (by constructor <;> norm_num)
    have hn' : (0 : ℝ) < n := by exact_mod_cast hn
    rw [div_lt_div_iff₀ (by norm_num) hn'] at h₁
    rw [div_lt_div_iff₀ hn' (by norm_num)] at h₂
    have lo : 1993 * ((n : ℤ) - k) < (n : ℤ) := by
      have : 1993 * ((n : ℝ) - k) < (n : ℝ) := by
        norm_num at h₁
        linarith
      exact_mod_cast this
    have hi : (n : ℤ) < 1994 * ((n : ℤ) - k) := by
      have : (n : ℝ) < 1994 * ((n : ℝ) - k) := by
        norm_num at h₂
        linarith
      exact_mod_cast this
    omega
