import Mathlib

open MvPolynomial Real Nat

theorem putnam_1987_b3 (F : Type*) [Field F]
(hF : (1 : F) + 1 ≠ 0)
: {(x, y) : F × F | x ^ 2 + y ^ 2 = 1} = {(1, 0)} ∪ {((r ^ 2 - 1) / (r ^ 2 + 1), (2 * r) / (r ^ 2 + 1)) | r ∈ {r' : F | r' ^ 2 ≠ -1}} := by
  ext ⟨x, y⟩
  have htwo : (2 : F) ≠ 0 := by simpa only [one_add_one_eq_two] using hF
  simp only [Set.mem_setOf_eq, Set.mem_union, Set.mem_singleton_iff, Prod.mk.injEq]
  constructor
  · intro h
    by_cases hx : x = 1
    · subst x
      left
      refine ⟨rfl, ?_⟩
      have hz : y ^ 2 = 0 := by linear_combination h
      exact eq_zero_of_pow_eq_zero hz
    right
    have hn : 1 - x ≠ 0 := sub_ne_zero.mpr (Ne.symm hx)
    let r := y / (1-x)
    have hr : r * (1-x) = y := div_mul_cancel₀ _ hn
    have hd : (r^2 + 1) * (1-x) = 2 := by
      apply mul_right_cancel₀ hn
      linear_combination (r * (1-x) + y) * hr + h
    have hd' : r^2 + 1 ≠ 0 := by
      intro he
      rw [he, zero_mul] at hd
      exact htwo hd.symm
    refine ⟨r, fun he => hd' (by rw [he, neg_add_cancel]), ?_, ?_⟩
    · apply (div_eq_iff hd').mpr
      linear_combination hd
    · apply (div_eq_iff hd').mpr
      linear_combination (r^2+1) * hr - r * hd
  · rintro (⟨rfl, rfl⟩ | ⟨r, hr, rfl, rfl⟩)
    · ring
    have hn : r ^ 2 + 1 ≠ 0 := fun he => hr (eq_neg_of_add_eq_zero_left he)
    field_simp
    ring
