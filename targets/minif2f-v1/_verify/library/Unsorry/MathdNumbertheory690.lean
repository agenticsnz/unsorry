import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_690 :
    IsLeast { a : ℕ | 0 < a ∧ a ≡ 2 [MOD 3] ∧ a ≡ 4 [MOD 5] ∧ a ≡ 6 [MOD 7] ∧ a ≡ 8 [MOD 9] } 314 := by
  constructor
  · simp only [Set.mem_setOf_eq, Nat.ModEq]
    decide
  · intro a ha
    obtain ⟨_, _, h₅, h₇, h₉⟩ := ha
    have d₅ : 5 ∣ a + 1 := Nat.modEq_zero_iff_dvd.mp (h₅.add_right 1)
    have d₇ : 7 ∣ a + 1 := Nat.modEq_zero_iff_dvd.mp (h₇.add_right 1)
    have d₉ : 9 ∣ a + 1 := Nat.modEq_zero_iff_dvd.mp (h₉.add_right 1)
    have d₃₅ := (show Nat.Coprime 5 7 by decide).mul_dvd_of_dvd_of_dvd d₅ d₇
    have h := (show Nat.Coprime (5 * 7) 9 by decide).mul_dvd_of_dvd_of_dvd d₃₅ d₉
    exact Nat.le_of_succ_le_succ (Nat.le_of_dvd (Nat.succ_pos a) h)
