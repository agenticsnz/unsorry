import Mathlib

open Set Filter Topology Real
abbrev putnam_1985_a5_solution : Set ℕ := {3, 4, 7, 8}

private def zeroFrequency : ℕ → ℤ → Bool
  | 0, k => decide (k = 0)
  | m+1, k => zeroFrequency m (k + (m+1 : ℕ)) || zeroFrequency m (k - (m+1 : ℕ))

private noncomputable def wave (m : ℕ) (k : ℤ) (x : ℝ) :=
  (∏ j ∈ Finset.Icc 1 m, cos (j * x)) * cos (k * x)

private noncomputable def area (m : ℕ) (k : ℤ) :=
  ∫ x in (0 : ℝ)..(2 * Real.pi), wave m k x

private lemma area_step (m : ℕ) (k : ℤ) :
    area (m+1) k = (area m (k + (m+1 : ℕ)) + area m (k - (m+1 : ℕ))) / 2 := by
  have hc (i : ℤ) : Continuous (wave m i) := by
    unfold wave
    exact (continuous_finset_prod _ fun _ _ => by fun_prop).mul (by fun_prop)
  unfold area
  rw [← intervalIntegral.integral_add ((hc _).intervalIntegrable _ _)
      ((hc _).intervalIntegrable _ _), ← intervalIntegral.integral_div]
  apply intervalIntegral.integral_congr
  intro x _
  dsimp only [wave]
  rw [Finset.prod_Icc_succ_top (by omega), Int.cast_add, Int.cast_sub,
    add_mul, sub_mul, cos_add, cos_sub, Int.cast_natCast]
  ring

private lemma area_test (m : ℕ) (k : ℤ) :
    0 ≤ area m k ∧ (area m k ≠ 0 ↔ zeroFrequency m k = true) := by
  induction m generalizing k with
  | zero =>
    by_cases h : k = 0
    · subst k
      simp [area, wave, zeroFrequency, intervalIntegral.integral_const, Real.pi_pos.le,
        Real.pi_pos.ne']
    · have hc : (k : ℝ) ≠ 0 := by exact_mod_cast h
      have h0 : area 0 k = 0 := by
        simp only [area, wave, Finset.Icc_eq_empty_of_lt (by decide : (0 : ℕ) < 1),
          Finset.prod_empty, one_mul]
        rw [intervalIntegral.integral_comp_mul_left cos hc, integral_cos,
          show (k : ℝ) * (2 * Real.pi) = ((2*k : ℤ) : ℝ) * Real.pi by push_cast; ring,
          sin_int_mul_pi]
        simp
      simp [h0, zeroFrequency, h]
  | succ m ih =>
    obtain ⟨hp, ep⟩ := ih (k + (m+1 : ℕ))
    obtain ⟨hq, eq⟩ := ih (k - (m+1 : ℕ))
    rw [area_step, zeroFrequency, Bool.or_eq_true, ← ep, ← eq]
    refine ⟨by positivity, ?_⟩
    constructor
    · intro h
      by_contra! hz
      exact h (by rw [hz.1, hz.2]; norm_num)
    · rintro (h | h) <;> intro hz <;> apply h <;> linarith

theorem putnam_1985_a5 (I : ℕ → ℝ)
    (hI : I = fun (m : ℕ) ↦ ∫ x in (0)..(2 * Real.pi), ∏ k ∈ Finset.Icc 1 m, cos (k * x)) :
    {m ∈ Finset.Icc 1 10 | I m ≠ 0} = putnam_1985_a5_solution := by
  have key (m : ℕ) : I m = area m 0 := by
    simp [hI, area, wave]
  ext m
  rw [Finset.mem_coe, Finset.mem_filter, Finset.mem_Icc, key, (area_test m 0).2]
  by_cases hm : 1 ≤ m ∧ m ≤ 10
  · rw [and_iff_right hm]
    obtain ⟨lo, hi⟩ := hm
    interval_cases m <;> decide
  · simp only [putnam_1985_a5_solution, mem_insert_iff, mem_singleton_iff]
    omega
