import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_151 : Int.ceil (Real.sqrt 27) - Int.floor (Real.sqrt 26) = 1 := by
  have h : ∀ a : ℝ, 25 < a → a < 36 → 5 < Real.sqrt a ∧ Real.sqrt a < 6 := by
    intro a ha hb
    rw [Real.lt_sqrt (by norm_num), Real.sqrt_lt' (by norm_num)]
    constructor <;> linarith
  have h₁ : Int.ceil (Real.sqrt 27) = 6 := by
    apply Int.ceil_eq_iff.mpr
    push_cast
    constructor <;> linarith [(h 27 (by norm_num) (by norm_num)).1,
      (h 27 (by norm_num) (by norm_num)).2]
  have h₂ : Int.floor (Real.sqrt 26) = 5 := by
    apply Int.floor_eq_iff.mpr
    push_cast
    constructor <;> linarith [(h 26 (by norm_num) (by norm_num)).1,
      (h 26 (by norm_num) (by norm_num)).2]
  rw [h₁,h₂]
  norm_num
