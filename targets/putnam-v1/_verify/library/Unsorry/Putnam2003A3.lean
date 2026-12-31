import Mathlib

open Set
noncomputable abbrev putnam_2003_a3_solution : ℝ := 2 * Real.sqrt 2 - 1

theorem putnam_2003_a3 (f : ℝ → ℝ)
    (hf : ∀ x : ℝ, f x = |Real.sin x + Real.cos x + Real.tan x + 1 / Real.tan x + 1 / Real.cos x + 1 / Real.sin x|) :
    IsLeast (Set.range f) putnam_2003_a3_solution := by
  have hsqrt : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hrt : 1 < Real.sqrt 2 := by nlinarith [Real.sqrt_nonneg 2]
  have hrt' : Real.sqrt 2 < 3 / 2 := by nlinarith
  have formula (x : ℝ) (h : Real.sin x * Real.cos x ≠ 0) :
      f x = |Real.sin x + Real.cos x - 1 + 2 / (Real.sin x + Real.cos x - 1) + 1| := by
    have hs := left_ne_zero_of_mul h
    have hc := right_ne_zero_of_mul h
    have ht : Real.sin x + Real.cos x - 1 ≠ 0 := by
      intro he
      apply h
      nlinarith [Real.sin_sq_add_cos_sq x, congrArg (fun t : ℝ => t ^ 2) (sub_eq_zero.mp he)]
    rw [hf, Real.tan_eq_sin_div_cos]
    congr 1
    field_simp
    linear_combination (Real.sin x + Real.cos x) * Real.sin_sq_add_cos_sq x
  unfold putnam_2003_a3_solution
  constructor
  · let g (x : ℝ) := Real.sin x + Real.cos x
    have hg : Continuous g := by unfold g; fun_prop
    have ht : 1 - Real.sqrt 2 ∈ Icc (g Real.pi) (g 0) := by
      simp only [g, Real.sin_pi, Real.cos_pi, Real.sin_zero, Real.cos_zero, zero_add, mem_Icc]
      constructor <;> linarith
    obtain ⟨x, _, hx⟩ := intermediate_value_Icc' Real.pi_pos.le hg.continuousOn ht
    unfold g at hx
    have hn : Real.sin x * Real.cos x ≠ 0 := by
      intro hz
      nlinarith [Real.sin_sq_add_cos_sq x, congrArg (fun t : ℝ => t ^ 2) hx]
    have e : 2 / (-Real.sqrt 2) = -Real.sqrt 2 :=
      (div_eq_iff (by linarith : -Real.sqrt 2 ≠ 0)).mpr (by nlinarith)
    refine ⟨x, ?_⟩
    rw [formula x hn, hx, sub_right_comm, sub_self, zero_sub, e, abs_of_neg (by linarith)]
    linarith
  · rintro _ ⟨x, rfl⟩
    by_cases h : Real.sin x * Real.cos x = 0
    · have hb := Real.sin_sq_add_cos_sq x
      have e : f x = 2 := by
        rw [hf, Real.tan_eq_sin_div_cos]
        rcases mul_eq_zero.mp h with h | h
        · have he : Real.cos x = 1 ∨ Real.cos x = -1 := by
            rw [h] at hb
            exact sq_eq_one_iff.mp (by nlinarith)
          rcases he with e | e <;> norm_num [h, e]
        · have he : Real.sin x = 1 ∨ Real.sin x = -1 := by
            rw [h] at hb
            exact sq_eq_one_iff.mp (by nlinarith)
          rcases he with e | e <;> norm_num [h, e]
      linarith
    rw [formula x h]
    let t := Real.sin x + Real.cos x - 1
    have ht : t ≠ 0 := by
      intro he
      apply h
      unfold t at he
      nlinarith [Real.sin_sq_add_cos_sq x, congrArg (fun w : ℝ => w ^ 2) (sub_eq_zero.mp he)]
    have lower : 2 * Real.sqrt 2 ≤ |t + 2 / t| := by
      apply le_of_mul_le_mul_left _ (abs_pos.mpr ht)
      rw [← abs_mul, mul_add, mul_div_cancel₀ _ ht, abs_of_nonneg (show 0 ≤ t * t + 2 by nlinarith [sq_nonneg t])]
      nlinarith [sq_nonneg (|t| - Real.sqrt 2), sq_abs t]
    have e := abs_add_le (t + 2 / t + 1) (-1)
    rw [add_neg_cancel_right, abs_neg, abs_one] at e
    change 2 * Real.sqrt 2 - 1 ≤ |t + 2 / t + 1|
    linarith
