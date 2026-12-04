import Mathlib

/-!
Goal `brualdi-ch3-18` (Brualdi, Chapter 3, Exercise 18):
Any 5 points in the square `[0, 2] × [0, 2]` contain two distinct points at
Euclidean distance at most `√2`. Partitioning `[0, 2] × [0, 2]` into four
unit sub-squares (via `x ≤ 1` and `y ≤ 1`), the pigeonhole principle yields
two points in the same `1 × 1` sub-square, whose distance is at most `√(1^2 + 1^2) = √2`.
-/

theorem brualdi_ch3_18 (points : Fin 5 → (EuclideanSpace ℝ (Fin 2)))
    (h_points : ∀ i, 0 ≤ ((points i) 0) ∧ ((points i) 0) ≤ 2 ∧
      0 ≤ ((points i) 1) ∧ ((points i) 1) ≤ 2) :
    ∃ i j, i ≠ j ∧ dist (points i) (points j) ≤ √2 := by
  classical
  let quad : Fin 5 → Bool × Bool :=
    fun i => (decide ((points i) 0 ≤ 1), decide ((points i) 1 ≤ 1))
  have hcard : Fintype.card (Bool × Bool) < Fintype.card (Fin 5) := by decide
  obtain ⟨i, j, hij, hq⟩ := Fintype.exists_ne_map_eq_of_card_lt quad hcard
  refine ⟨i, j, hij, ?_⟩
  have hq0 : ((points i) 0 ≤ 1 ↔ (points j) 0 ≤ 1) := by
    have := congrArg Prod.fst hq
    simpa [quad] using this
  have hq1 : ((points i) 1 ≤ 1 ↔ (points j) 1 ≤ 1) := by
    have := congrArg Prod.snd hq
    simpa [quad] using this
  have hi := h_points i
  have hj := h_points j
  have hdx : ((points i) 0 - (points j) 0) ^ 2 ≤ 1 := by
    by_cases h : (points i) 0 ≤ 1
    · have hj0 : (points j) 0 ≤ 1 := hq0.mp h
      nlinarith
    · have hj0 : ¬ (points j) 0 ≤ 1 := mt hq0.mpr h
      nlinarith
  have hdy : ((points i) 1 - (points j) 1) ^ 2 ≤ 1 := by
    by_cases h : (points i) 1 ≤ 1
    · have hj1 : (points j) 1 ≤ 1 := hq1.mp h
      nlinarith
    · have hj1 : ¬ (points j) 1 ≤ 1 := mt hq1.mpr h
      nlinarith
  rw [EuclideanSpace.dist_eq, Fin.sum_univ_two]
  apply Real.sqrt_le_sqrt
  simp only [Real.dist_eq, sq_abs]
  linarith
