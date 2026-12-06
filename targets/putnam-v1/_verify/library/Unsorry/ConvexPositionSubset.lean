import Mathlib

theorem convex_position_subset (A B : Set (ℝ × ℝ)) (hAB : A ⊆ B) (hB : ¬∃ t ∈ B, t ∈ convexHull ℝ (B \ {t})) : ¬∃ t ∈ A, t ∈ convexHull ℝ (A \ {t}) := by
  rintro ⟨t, htA, htHull⟩
  apply hB
  have hdiff : A \ {t} ⊆ B \ {t} := by
    intro x hx
    exact ⟨hAB hx.1, hx.2⟩
  exact ⟨t, hAB htA, convexHull_mono hdiff htHull⟩
