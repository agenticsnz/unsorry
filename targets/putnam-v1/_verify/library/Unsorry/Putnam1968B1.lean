import Mathlib

open MeasureTheory
open scoped ProbabilityTheory
abbrev putnam_1968_b1_solution : ℝ → ℝ → ℝ → ℝ := fun a b c => a + b - c

theorem putnam_1968_b1 {Ω : Type*}
    [MeasureSpace Ω]
    [IsProbabilityMeasure (ℙ : Measure Ω)]
    (X Y : Ω → ℤ)
    (hX : Measurable X)
    (hY : Measurable Y)
    (_hX' : Set.Finite (X '' Set.univ))
    (_hY' : Set.Finite (Y '' Set.univ))
    (k : ℤ) :
    (ℙ {ω : Ω | min (X ω) (Y ω) = k}).toReal =
      putnam_1968_b1_solution (ℙ (X⁻¹' {k})).toReal (ℙ (Y⁻¹' {k})).toReal
      (ℙ {ω : Ω | max (X ω) (Y ω) = k}).toReal := by
  let A : Set Ω := X ⁻¹' {k}
  let B : Set Ω := Y ⁻¹' {k}
  let M₁ : Set Ω := {ω : Ω | min (X ω) (Y ω) = k}
  let M₂ : Set Ω := {ω : Ω | max (X ω) (Y ω) = k}
  have hBm : MeasurableSet B := hY (measurableSet_singleton k)
  have hM₂m : MeasurableSet M₂ := (hX.max hY) (measurableSet_singleton k)
  have hunion : M₁ ∪ M₂ = A ∪ B := by
    ext ω
    simp only [Set.mem_union, Set.mem_setOf_eq, Set.mem_preimage, Set.mem_singleton_iff,
      M₁, M₂, A, B]
    rcases le_total (X ω) (Y ω) with h | h
    · simp [min_eq_left h, max_eq_right h]
    · simp [min_eq_right h, max_eq_left h, or_comm]
  have hinter : M₁ ∩ M₂ = A ∩ B := by
    ext ω
    simp only [Set.mem_inter_iff, Set.mem_setOf_eq, Set.mem_preimage, Set.mem_singleton_iff,
      M₁, M₂, A, B]
    rcases le_total (X ω) (Y ω) with h | h
    · simp [min_eq_left h, max_eq_right h]
    · simp [min_eq_right h, max_eq_left h, and_comm]
  have h1 := measure_union_add_inter M₁ hM₂m (μ := (ℙ : Measure Ω))
  have h2 := measure_union_add_inter A hBm (μ := (ℙ : Measure Ω))
  have heq : ℙ M₁ + ℙ M₂ = ℙ A + ℙ B := by
    rw [← h1, hunion, hinter, h2]
  have hreal : (ℙ M₁).toReal + (ℙ M₂).toReal = (ℙ A).toReal + (ℙ B).toReal := by
    rw [← ENNReal.toReal_add (measure_ne_top ℙ M₁) (measure_ne_top ℙ M₂),
      ← ENNReal.toReal_add (measure_ne_top ℙ A) (measure_ne_top ℙ B), heq]
  simp only [putnam_1968_b1_solution]
  linarith
