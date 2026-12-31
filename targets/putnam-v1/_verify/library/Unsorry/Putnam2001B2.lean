import Mathlib

open Topology Filter Polynomial Set
abbrev putnam_2001_b2_solution : Set (ℝ × ℝ) := {((3 ^ ((1 : ℝ) / 5) + 1) / 2, (3 ^ ((1 : ℝ) / 5) - 1) / 2)}

theorem putnam_2001_b2 (x y : ℝ)
    (hx : x ≠ 0)
    (hy : y ≠ 0)
    (eq1 eq2 : Prop)
    (heq1 : eq1 ↔ (1 / x + 1 / (2 * y) = (x ^ 2 + 3 * y ^ 2) * (3 * x ^ 2 + y ^ 2)))
    (heq2 : eq2 ↔ (1 / x - 1 / (2 * y) = 2 * (y ^ 4 - x ^ 4))) :
    eq1 ∧ eq2 ↔ (x, y) ∈ putnam_2001_b2_solution := by
  let t := (3 : ℝ) ^ ((1 : ℝ) / 5)
  have ht : t ^ 5 = 3 := by
    simpa [t, one_div] using Real.rpow_inv_natCast_pow (by norm_num : (0 : ℝ) ≤ 3)
      (by decide : (5 : ℕ) ≠ 0)
  have hinj : Function.Injective (fun z : ℝ => z ^ 5) :=
    (show Odd 5 from ⟨2, rfl⟩).pow_injective
  let A := (x ^ 2 + 3 * y ^ 2) * (3 * x ^ 2 + y ^ 2)
  let B := 2 * (y ^ 4 - x ^ 4)
  rw [heq1, heq2, putnam_2001_b2_solution, Set.mem_singleton_iff, Prod.mk.injEq]
  change 1 / x + 1 / (2 * y) = A ∧ 1 / x - 1 / (2 * y) = B ↔
    x = (t + 1) / 2 ∧ y = (t - 1) / 2
  have plus : (x + y) ^ 5 = x * (A + B) + y * (A - B) := by unfold A B; ring
  have minus : (x - y) ^ 5 = x * (A + B) - y * (A - B) := by unfold A B; ring
  constructor
  · rintro ⟨h₁, h₂⟩
    have ha : x * (A + B) = 2 := by
      rw [← h₁, ← h₂]
      field_simp
      ring
    have hb : y * (A - B) = 1 := by
      rw [← h₁, ← h₂]
      field_simp
      ring
    have hsum : x + y = t := hinj (by norm_num [plus, ha, hb, ht])
    have hdiff : x - y = 1 := hinj (by norm_num [minus, ha, hb])
    constructor <;> linarith
  · rintro ⟨hx', hy'⟩
    rw [show x + y = t by linarith, ht] at plus
    rw [show x - y = 1 by linarith, one_pow] at minus
    have h₁ : 1 / x = (A + B) / 2 := by
      rw [div_eq_div_iff hx (by norm_num)]
      linarith
    have h₂ : 1 / (2 * y) = (A - B) / 2 := by
      rw [div_eq_div_iff (mul_ne_zero (by norm_num) hy) (by norm_num)]
      linarith
    constructor <;> linarith
