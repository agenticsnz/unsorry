import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_84 : Int.floor ((9 : ℝ) / 160 * 100) = 5 := by
  apply Int.floor_eq_iff.mpr
  constructor <;> norm_num
