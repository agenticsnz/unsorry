import Mathlib.Data.Real.Archimedean
import Mathlib.Tactic.Ring

/-- Shift both right-hand sides by one small positive rational and solve the system. -/
theorem putnam_1968_a2 (a b c d e f : ℤ) (ε : ℝ) (hne : a * d ≠ b * c) (hε : ε > 0) :
    ∃ r s : ℚ, (|r * a + s * b - e| : ℝ) ∈ Set.Ioo 0 ε ∧
      (|r * c + s * d - f| : ℝ) ∈ Set.Ioo 0 ε := by
  obtain ⟨q, hq, hqε⟩ := exists_rat_btwn hε
  have hdet : (a : ℚ) * d - b * c ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hne)
  let r : ℚ := ((e + q) * d - b * (f + q)) / (a * d - b * c : ℚ)
  let s : ℚ := (a * (f + q) - (e + q) * c) / (a * d - b * c : ℚ)
  have ha : r * a + s * b - e = q := by
    dsimp only [r, s]
    rw [sub_eq_iff_eq_add, div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, div_eq_iff hdet]
    ring
  have hc : r * c + s * d - f = q := by
    dsimp only [r, s]
    rw [sub_eq_iff_eq_add, div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, div_eq_iff hdet]
    ring
  have ha' := congrArg (fun t : ℚ => (t : ℝ)) ha
  have hc' := congrArg (fun t : ℚ => (t : ℝ)) hc
  push_cast at ha' hc'
  refine ⟨r, s, ?_⟩
  simpa only [ha', hc', abs_of_pos hq, and_self] using
    (show (q : ℝ) ∈ Set.Ioo 0 ε from ⟨hq, hqε⟩)
