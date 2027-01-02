import Mathlib

open Set MvPolynomial

theorem putnam_1971_b3 (T : ℝ)
(hT : T > 0)
: MeasureTheory.volume {t : ℝ | t ≥ T ∧ Nat.floor t = 2 * (Nat.floor (t - T))} = 1 := by
  let n := Nat.floor T
  have hn : (n : ℝ) ≤ T := Nat.floor_le hT.le
  have ht : T < (n : ℝ) + 1 := Nat.lt_floor_add_one T
  have hn0 : 0 ≤ (n : ℝ) := by positivity
  -- The only possible floors of t - T are n and n+1.
  have describe : {t : ℝ | t ≥ T ∧ Nat.floor t = 2 * Nat.floor (t - T)} =
      Ico (T + n) (2 * n + 1) ∪ Ico (2 * (n : ℝ) + 2) (T + n + 2) := by
    ext t
    constructor
    · rintro ⟨htT, h⟩
      let k := Nat.floor (t - T)
      have hk : (k : ℝ) ≤ t - T := Nat.floor_le (sub_nonneg.mpr htT)
      have hk' : t - T < (k : ℝ) + 1 := Nat.lt_floor_add_one _
      have he : Nat.floor t = 2 * k := h
      obtain ⟨hl, hu⟩ := (Nat.floor_eq_iff (hT.le.trans htT)).mp he
      push_cast at hl hu
      have h1 : n ≤ k := by
        by_contra! hnk
        have hkn : (k : ℝ) + 1 ≤ n := by exact_mod_cast hnk
        linarith
      have h2 : k < n + 2 := by
        exact_mod_cast (show (k : ℝ) < n + 2 by linarith)
      rcases (show k = n ∨ k = n + 1 by omega) with e | e
      · rw [e] at hk hl hu
        left
        constructor <;> linarith
      · rw [e] at hk' hl
        push_cast at hk' hl
        right
        constructor <;> linarith
    · have suff (k : ℕ) (h : (k : ℝ) ≤ t - T ∧ t - T < k + 1)
          (h' : 2 * (k : ℝ) ≤ t ∧ t < 2 * (k : ℝ) + 1) :
          t ≥ T ∧ Nat.floor t = 2 * Nat.floor (t - T) := by
        have hh : 0 ≤ t - T := (Nat.cast_nonneg k).trans h.1
        refine ⟨by linarith, ?_⟩
        rw [(Nat.floor_eq_iff hh).mpr h, Nat.floor_eq_iff (by linarith : 0 ≤ t)]
        push_cast
        exact h'
      rintro (⟨hl, hu⟩ | ⟨hl, hu⟩)
      · apply suff n <;> constructor <;> linarith
      · apply suff (n + 1) <;> push_cast <;> constructor <;> linarith
  have hd : Disjoint (Ico (T + n) (2 * n + 1)) (Ico (2 * (n : ℝ) + 2) (T + n + 2)) := by
    rw [Set.disjoint_left]
    rintro x ⟨_, hx⟩ ⟨hy, _⟩
    linarith
  rw [describe, MeasureTheory.measure_union hd measurableSet_Ico, Real.volume_Ico,
    Real.volume_Ico, ← ENNReal.ofReal_add (by linarith) (by linarith)]
  convert ENNReal.ofReal_one using 2
  ring
