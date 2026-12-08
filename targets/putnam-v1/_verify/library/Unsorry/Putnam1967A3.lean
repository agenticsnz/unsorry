import Mathlib

open Polynomial
abbrev putnam_1967_a3_solution : ℕ := 5

theorem putnam_1967_a3 :
    IsLeast
      {a | ∃ P : Polynomial ℤ,
        P.degree = 2 ∧
        (∃ z1 z2 : Set.Ioo (0 : ℝ) 1, z1 ≠ z2 ∧ aeval (z1 : ℝ) P = 0 ∧ aeval (z2 : ℝ) P = 0) ∧
        P.coeff 2 = a ∧ a > 0}
      putnam_1967_a3_solution := by
  constructor
  · refine ⟨5 * X ^ 2 - 5 * X + 1, ?_, ?_, ?_, by decide⟩
    · compute_degree!
    · have hs5_gt : (2 : ℝ) < Real.sqrt 5 := by
        rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]
        exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
      have hs5_lt : Real.sqrt 5 < 3 := by
        rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3)]
        exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
      let z1 : Set.Ioo (0 : ℝ) 1 := ⟨(5 - Real.sqrt 5) / 10, by constructor <;> linarith⟩
      let z2 : Set.Ioo (0 : ℝ) 1 := ⟨(5 + Real.sqrt 5) / 10, by constructor <;> linarith⟩
      refine ⟨z1, z2, ?_, ?_, ?_⟩
      · intro h
        have hval := congr_arg Subtype.val h
        dsimp only [z1, z2] at hval
        linarith
      · simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, aeval_X, z1]
        have hsq : Real.sqrt 5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
        linear_combination (1 / 20 : ℝ) * hsq
      · simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, aeval_X, z2]
        have hsq : Real.sqrt 5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
        linear_combination (1 / 20 : ℝ) * hsq
    · simp [coeff_add, coeff_sub, coeff_X_pow, coeff_X, coeff_one]
  · rintro a ⟨P, hdeg, ⟨z1, z2, hne, hz1, hz2⟩, hcoeff, ha_pos⟩
    have hnatdeg : P.natDegree = 2 := natDegree_eq_of_degree_eq_some hdeg
    have hP_eq : P = C (P.coeff 0) + C (P.coeff 1) * X + C (P.coeff 2) * X ^ 2 := by
      have h := P.as_sum_range_C_mul_X_pow
      rw [hnatdeg] at h
      simpa [Finset.sum_range_succ, pow_zero, pow_one, mul_one] using h
    have heval : ∀ x : ℝ, aeval x P =
        (a : ℝ) * x ^ 2 + (P.coeff 1 : ℝ) * x + (P.coeff 0 : ℝ) := by
      intro x
      conv_lhs => rw [hP_eq]
      simp [hcoeff]
      ring
    rw [heval] at hz1 hz2
    have hne_val : (z1 : ℝ) ≠ (z2 : ℝ) := fun h => hne (Subtype.ext h)
    have hdiff : ((z1 : ℝ) - (z2 : ℝ)) * ((a : ℝ) * ((z1 : ℝ) + (z2 : ℝ)) + (P.coeff 1 : ℝ)) = 0 := by
      linear_combination hz1 - hz2
    have hb : (P.coeff 1 : ℝ) = -(a : ℝ) * ((z1 : ℝ) + (z2 : ℝ)) := by
      rcases mul_eq_zero.mp hdiff with h1 | h2
      · exact absurd (sub_eq_zero.mp h1) hne_val
      · linarith
    have hc : (P.coeff 0 : ℝ) = (a : ℝ) * (z1 : ℝ) * (z2 : ℝ) := by
      linear_combination hz1 - (z1 : ℝ) * hb
    have hz1_pos : (0 : ℝ) < (z1 : ℝ) := z1.2.1
    have hz1_lt1 : (z1 : ℝ) < 1 := z1.2.2
    have hz2_pos : (0 : ℝ) < (z2 : ℝ) := z2.2.1
    have hz2_lt1 : (z2 : ℝ) < 1 := z2.2.2
    have ha_r : (0 : ℝ) < (a : ℝ) := by exact_mod_cast ha_pos
    have hc_pos : (0 : ℝ) < (P.coeff 0 : ℝ) := by rw [hc]; positivity
    have hc_int : (1 : ℤ) ≤ P.coeff 0 := by
      have : (0 : ℤ) < P.coeff 0 := by exact_mod_cast hc_pos
      omega
    have hc_ge1 : (1 : ℝ) ≤ (P.coeff 0 : ℝ) := by exact_mod_cast hc_int
    have hP1 : ((a + P.coeff 1 + P.coeff 0 : ℤ) : ℝ) =
        (a : ℝ) * (1 - (z1 : ℝ)) * (1 - (z2 : ℝ)) := by
      push_cast; rw [hb, hc]; ring
    have hP1_pos : (0 : ℝ) < ((a + P.coeff 1 + P.coeff 0 : ℤ) : ℝ) := by
      rw [hP1]
      have : 0 < 1 - (z1 : ℝ) := by linarith
      have : 0 < 1 - (z2 : ℝ) := by linarith
      positivity
    have hP1_int : (1 : ℤ) ≤ a + P.coeff 1 + P.coeff 0 := by
      have : (0 : ℤ) < a + P.coeff 1 + P.coeff 0 := by exact_mod_cast hP1_pos
      omega
    have hP1_ge1 : (1 : ℝ) ≤ (a : ℝ) * (1 - (z1 : ℝ)) * (1 - (z2 : ℝ)) := by
      rw [← hP1]; exact_mod_cast hP1_int
    have hprod_ge : (1 : ℝ) ≤
        (a : ℝ) ^ 2 * (((z1 : ℝ) * (1 - (z1 : ℝ))) * ((z2 : ℝ) * (1 - (z2 : ℝ)))) := by
      have h1 : (1 : ℝ) ≤ (P.coeff 0 : ℝ) * ((a : ℝ) * (1 - (z1 : ℝ)) * (1 - (z2 : ℝ))) := by
        nlinarith only [hc_ge1, hP1_ge1]
      rw [hc] at h1
      linarith
    have hq1 : (z1 : ℝ) * (1 - (z1 : ℝ)) ≤ 1 / 4 := by
      nlinarith only [sq_nonneg ((z1 : ℝ) - 1 / 2)]
    have hq2 : (z2 : ℝ) * (1 - (z2 : ℝ)) ≤ 1 / 4 := by
      nlinarith only [sq_nonneg ((z2 : ℝ) - 1 / 2)]
    have hq1_pos : 0 < (z1 : ℝ) * (1 - (z1 : ℝ)) := by
      have : 0 < 1 - (z1 : ℝ) := by linarith
      positivity
    have hq2_pos : 0 < (z2 : ℝ) * (1 - (z2 : ℝ)) := by
      have : 0 < 1 - (z2 : ℝ) := by linarith
      positivity
    have hstrict : ((z1 : ℝ) * (1 - (z1 : ℝ))) * ((z2 : ℝ) * (1 - (z2 : ℝ))) < 1 / 16 := by
      by_cases h1 : (z1 : ℝ) = 1 / 2
      · have h2 : (z2 : ℝ) ≠ 1 / 2 := fun hh => hne_val (h1.trans hh.symm)
        have hlt2 : (z2 : ℝ) * (1 - (z2 : ℝ)) < 1 / 4 := by
          have hs : ((z2 : ℝ) - 1 / 2) ^ 2 > 0 := sq_pos_of_ne_zero (sub_ne_zero.mpr h2)
          nlinarith only [hs]
        nlinarith only [hq1, hlt2, hq1_pos]
      · have hlt1 : (z1 : ℝ) * (1 - (z1 : ℝ)) < 1 / 4 := by
          have hs : ((z1 : ℝ) - 1 / 2) ^ 2 > 0 := sq_pos_of_ne_zero (sub_ne_zero.mpr h1)
          nlinarith only [hs]
        nlinarith only [hlt1, hq2, hq2_pos]
    have ha_sq : (16 : ℝ) < (a : ℝ) ^ 2 := by
      have ha2_pos : 0 < (a : ℝ) ^ 2 := sq_pos_of_pos ha_r
      nlinarith only [hprod_ge, hstrict, ha2_pos]
    have ha_sq_int : (16 : ℤ) < a ^ 2 := by exact_mod_cast ha_sq
    show (5 : ℤ) ≤ a
    nlinarith only [ha_sq_int, ha_pos]
