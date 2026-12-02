import Mathlib.Data.Set.Card
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-- Exactly three ordered integer right triangles have area twice their perimeter. -/
theorem putnam_1965_b3 :
    {(a, b, c) : ℤ × ℤ × ℤ | a > 0 ∧ a ≤ b ∧ c > 0 ∧ a^2 + b^2 = c^2 ∧
      a*b/(2 : ℚ) = 2*(a + b + c)}.ncard = 3 := by
  let solutions : Set (ℤ × ℤ × ℤ) := {(9, 40, 41), (10, 24, 26), (12, 16, 20)}
  suffices h : {(a, b, c) : ℤ × ℤ × ℤ | a > 0 ∧ a ≤ b ∧ c > 0 ∧ a^2 + b^2 = c^2 ∧
      a*b/(2 : ℚ) = 2*(a + b + c)} = solutions by
    rw [h]
    unfold solutions
    rw [Set.ncard_insert_of_notMem (by decide), Set.ncard_pair (by decide)]
  ext ⟨a, b, c⟩
  constructor
  · rintro ⟨ha, hab, hc, hpyth, harea⟩
    have hareaQ : (a : ℚ) * b = 4 * (a + b + c) := by
      linarith only [harea]
    have hprod : a * b = 4 * (a + b + c) := by exact_mod_cast hareaQ
    have hzero : (a + b + c) * (a + b - c - 8) = 0 := by
      nlinarith only [hpyth, hprod]
    have hlin := (mul_eq_zero.mp hzero).resolve_left (by omega)
    have hfactor : (a - 8) * (b - 8) = 32 := by
      nlinarith only [hlin, hprod]
    have hbc : b < c := by
      by_contra! h
      nlinarith only [mul_self_le_mul_self hc.le h, sq_pos_of_pos ha, hpyth]
    have hlo : 9 ≤ a := by omega
    have hhi : a ≤ 13 := by
      by_contra! h
      have hl : (6 : ℤ) * 6 ≤ (a - 8) * (b - 8) :=
        mul_le_mul (by omega) (by omega) (by decide) (by omega)
      omega
    simp only [solutions, Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq]
    interval_cases a <;> norm_num at hfactor ⊢ <;> omega
  · simp only [solutions, Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq]
    rintro (⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩) <;> norm_num
