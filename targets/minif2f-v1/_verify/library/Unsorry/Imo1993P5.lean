import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1993_p5 : ∃ f : ℕ → ℕ, f 1 = 2 ∧ ∀ n, f (f n) = f n + n ∧ ∀ n, f n < f (n + 1) := by
  let r := Real.goldenRatio
  have hr : r ^ 2 = r + 1 := Real.goldenRatio_sq
  have hlo : 1 < r := Real.one_lt_goldenRatio
  have hhi : r < 2 := Real.goldenRatio_lt_two
  have hp : 0 < r := Real.goldenRatio_pos
  let f := fun n : ℕ => ⌊r * n + 1 / 2⌋₊
  have low (n : ℕ) : (f n : ℝ) ≤ r * n + 1 / 2 := Nat.floor_le (by positivity)
  have high (n : ℕ) : r * n + 1 / 2 < (f n : ℝ) + 1 := Nat.lt_floor_add_one _
  refine ⟨f, ?_, fun n => ⟨?_, ?_⟩⟩
  · have h : 3 / 2 < r := by nlinarith
    change ⌊r * (↑(1 : ℕ) : ℝ) + 1 / 2⌋₊ = 2
    apply (Nat.floor_eq_iff (by positivity)).mpr
    push_cast
    constructor <;> linarith
  · -- Multiplying the rounding error by r - 1 keeps it strictly within half a unit.
    have hmul : (r - 1) * (r * n) = (n : ℝ) := by
      linear_combination (n : ℝ) * hr
    have h₁ := mul_le_mul_of_nonneg_left (low n) (sub_nonneg.mpr hlo.le)
    have h₂ := mul_lt_mul_of_pos_left (high n) (sub_pos.mpr hlo)
    change ⌊r * (f n : ℝ) + 1 / 2⌋₊ = f n + n
    apply (Nat.floor_eq_iff (by positivity)).mpr
    rw [Nat.cast_add]
    constructor <;> linarith only [hmul, h₁, h₂, hhi]
  · intro k
    have hu := high (k + 1)
    push_cast at hu
    have h : (f k : ℝ) < (f (k + 1) : ℝ) := by linarith only [low k, hu, hlo]
    exact_mod_cast h
