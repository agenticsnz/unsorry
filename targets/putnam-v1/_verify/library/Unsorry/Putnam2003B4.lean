import Mathlib

open MvPolynomial Set Nat

theorem putnam_2003_b4 (f : ℝ → ℝ)
  (a b c d e : ℤ)
  (r1 r2 r3 r4 : ℝ)
  (ane0 : a ≠ 0)
  (hf1 : ∀ z, f z = a * z ^ 4 + b * z ^ 3 + c * z ^ 2 + d * z + e)
  (hf2 : ∀ z, f z = a * (z - r1) * (z - r2) * (z - r3) * (z - r4)) :
  (¬Irrational (r1 + r2) ∧ r1 + r2 ≠ r3 + r4) → ¬Irrational (r1 * r2) := by
  rintro ⟨hr, hne⟩
  have ha : (a : ℝ) ≠ 0 := by exact_mod_cast ane0
  have h (z : ℝ) := (hf1 z).symm.trans (hf2 z)
  have hb : (b : ℝ) = -a * ((r1 + r2) + (r3 + r4)) := by
    linarith only [h 1, h (-1), h 2, h (-2)]
  have hc : (c : ℝ) = a * (r1 * r2 + r3 * r4 + (r1 + r2) * (r3 + r4)) := by
    linarith only [h 0, h 1, h (-1)]
  have hd : (d : ℝ) = -a * ((r1 + r2) * (r3 * r4) + (r3 + r4) * (r1 * r2)) := by
    linarith only [h 1, h (-1), h 2, h (-2)]
  simp only [Irrational, not_not, Set.mem_range] at hr ⊢
  obtain ⟨s, hs⟩ := hr
  let t : ℚ := -b / (a : ℚ) - s
  have ht : (t : ℝ) = r3 + r4 := by
    unfold t
    push_cast
    rw [hb, hs]
    field_simp
    ring
  refine ⟨(d + s * (c - a * s * t)) / (a * (s - t)), ?_⟩
  push_cast
  rw [hs, ht, div_eq_iff (mul_ne_zero ha (sub_ne_zero.mpr hne)), hc, hd]
  ring
