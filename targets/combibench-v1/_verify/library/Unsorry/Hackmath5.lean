import Mathlib

open MeasureTheory ProbabilityTheory ENNReal

theorem hackmath_5 : uniformOn (Ω := (Fin 20)) ⊤ {i | i.1 < 10} = ((1 / 2) : ENNReal ) := by
  have h : {i : Fin 20 | i.1 < 10} = (Finset.Iio (10 : Fin 20) : Set (Fin 20)) := by
    ext i
    rw [Finset.mem_coe, Finset.mem_Iio]
    rfl
  change uniformOn (Set.univ : Set (Fin 20)) _ = _
  rw [uniformOn_univ, h, Measure.count_apply_finset, Fin.card_Iio, Fintype.card_fin]
  change ((10 : ℕ) : ℝ≥0∞) / ((20 : ℕ) : ℝ≥0∞) = 1 / 2
  refine (ENNReal.div_eq_div_iff ?_ ?_ ?_ ?_).mpr ?_ <;> norm_num
