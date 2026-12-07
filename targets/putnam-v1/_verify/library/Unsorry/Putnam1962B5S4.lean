import Mathlib

theorem putnam_1962_b5_top_three_gt_bound (n : ℤ) (hn : n ≥ 3) :
    (3 * (n : ℝ) + 1) / (2 * (n : ℝ) + 2) <
      (1 : ℝ) + ((n - 1 : ℝ) / n) ^ (n : ℝ) + ((n - 2 : ℝ) / n) ^ (n : ℝ) := by
  obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le (by omega : (0 : ℤ) ≤ n)
  have hm : 3 ≤ m := by omega
  have hcast : ((m : ℤ) : ℝ) = (m : ℝ) := by norm_cast
  rw [hcast, Real.rpow_natCast, Real.rpow_natCast]
  set x : ℝ := (m : ℝ)
  have hx3 : (3 : ℝ) ≤ x := by change (3 : ℝ) ≤ (m : ℝ); exact_mod_cast hm
  have hx0 : 0 < x := by linarith
  have hx1 : 0 < x - 1 := by linarith
  have hx2 : 0 < x - 2 := by linarith
  -- Lower bound ((x - 1) / x) ^ m > (exp 1)⁻¹ * ((x - 1) / x)
  have hb1 : (Real.exp 1)⁻¹ * ((x - 1) / x) < ((x - 1) / x) ^ m := by
    have hstep : 1 + 1 / (x - 1) < Real.exp (1 / (x - 1)) := by
      have := Real.add_one_lt_exp (show (1 / (x - 1) : ℝ) ≠ 0 by positivity)
      linarith
    have hrew : 1 + 1 / (x - 1) = x / (x - 1) := by field_simp [hx1.ne']; ring
    rw [hrew] at hstep
    have hpow : (x / (x - 1)) ^ (m - 1) < (Real.exp (1 / (x - 1))) ^ (m - 1) :=
      pow_lt_pow_left₀ hstep (by positivity) (by omega)
    have hexp : (Real.exp (1 / (x - 1))) ^ (m - 1) = Real.exp 1 := by
      rw [← Real.exp_nat_mul]
      congr 1
      have hsub : ((m - 1 : ℕ) : ℝ) = x - 1 := by
        rw [Nat.cast_sub (by omega : 1 ≤ m)]; norm_num [x]
      rw [hsub]; field_simp [hx1.ne']
    rw [hexp] at hpow
    have hinv : (Real.exp 1)⁻¹ < ((x / (x - 1)) ^ (m - 1))⁻¹ :=
      inv_strictAnti₀ (by positivity) hpow
    have hinv_eq : ((x / (x - 1)) ^ (m - 1))⁻¹ = ((x - 1) / x) ^ (m - 1) := by
      rw [← inv_pow, inv_div]
    rw [hinv_eq] at hinv
    have hmul := mul_lt_mul_of_pos_right hinv (show 0 < (x - 1) / x by positivity)
    rwa [← pow_succ, Nat.sub_add_cancel (by omega : 1 ≤ m)] at hmul
  -- Lower bound ((x - 2) / x) ^ m > (exp 1)⁻¹ ^ 2 * ((x - 2) / x) ^ 2
  have hb2 : (Real.exp 1)⁻¹ ^ 2 * ((x - 2) / x) ^ 2 < ((x - 2) / x) ^ m := by
    have hstep : 1 + 2 / (x - 2) < Real.exp (2 / (x - 2)) := by
      have := Real.add_one_lt_exp (show (2 / (x - 2) : ℝ) ≠ 0 by positivity)
      linarith
    have hrew : 1 + 2 / (x - 2) = x / (x - 2) := by field_simp [hx2.ne']; ring
    rw [hrew] at hstep
    have hpow : (x / (x - 2)) ^ (m - 2) < (Real.exp (2 / (x - 2))) ^ (m - 2) :=
      pow_lt_pow_left₀ hstep (by positivity) (by omega)
    have hexp : (Real.exp (2 / (x - 2))) ^ (m - 2) = Real.exp 1 ^ 2 := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
      congr 1
      have hsub : ((m - 2 : ℕ) : ℝ) = x - 2 := by
        rw [Nat.cast_sub (by omega : 2 ≤ m)]; norm_num [x]
      rw [hsub]; field_simp [hx2.ne']; ring
    rw [hexp] at hpow
    have hinv : (Real.exp 1 ^ 2)⁻¹ < ((x / (x - 2)) ^ (m - 2))⁻¹ :=
      inv_strictAnti₀ (by positivity) hpow
    have hinv_eq : ((x / (x - 2)) ^ (m - 2))⁻¹ = ((x - 2) / x) ^ (m - 2) := by
      rw [← inv_pow, inv_div]
    rw [hinv_eq, ← inv_pow] at hinv
    have hmul := mul_lt_mul_of_pos_right hinv (show 0 < ((x - 2) / x) ^ 2 by positivity)
    rwa [← pow_add, Nat.sub_add_cancel (by omega : 2 ≤ m)] at hmul
  -- Rational lower bound 367/1000 < (exp 1)⁻¹ from Real.exp_one_lt_d9
  have he1 : (367 / 1000 : ℝ) < (Real.exp 1)⁻¹ := by
    have he := Real.exp_one_lt_d9
    rw [lt_inv_comm₀ (by norm_num) (Real.exp_pos 1)]
    linarith
  have he2 : (367 / 1000 : ℝ) ^ 2 < (Real.exp 1)⁻¹ ^ 2 := by nlinarith
  have h1' : (367 / 1000 : ℝ) * ((x - 1) / x) < ((x - 1) / x) ^ m :=
    lt_trans (mul_lt_mul_of_pos_right he1 (by positivity)) hb1
  have h2' : (367 / 1000 : ℝ) ^ 2 * ((x - 2) / x) ^ 2 < ((x - 2) / x) ^ m :=
    lt_trans (mul_lt_mul_of_pos_right he2 (by positivity)) hb2
  -- Show the rational lower bound strictly exceeds (3*x + 1)/(2*x + 2) for all x ≥ 3
  have hrat : (3 * x + 1) / (2 * x + 2) <
      1 + (367 / 1000 : ℝ) * ((x - 1) / x) + (367 / 1000 : ℝ) ^ 2 * ((x - 2) / x) ^ 2 := by
    rw [← sub_pos]
    set t : ℝ := x - 3
    have ht : 0 ≤ t := by linarith
    have hnum : 0 < 2 * (367 / 1000 : ℝ) * x * (x - 1) * (x + 1) +
        2 * (367 / 1000 : ℝ) ^ 2 * (x + 1) * (x - 2) ^ 2 - x ^ 2 * (x - 1) := by
      have hpoly : 2 * (367 / 1000 : ℝ) * x * (x - 1) * (x + 1) +
          2 * (367 / 1000 : ℝ) ^ 2 * (x + 1) * (x - 2) ^ 2 - x ^ 2 * (x - 1) =
          (3378 / 1000000 : ℝ) * t ^ 3 + (222268 / 1000000 : ℝ) * t ^ 2 +
          (508402 / 1000000 : ℝ) * t + (693512 / 1000000 : ℝ) := by
        simp only [t]; ring
      rw [hpoly]
      positivity
    have hdiff : 1 + (367 / 1000 : ℝ) * ((x - 1) / x) +
        (367 / 1000 : ℝ) ^ 2 * ((x - 2) / x) ^ 2 - (3 * x + 1) / (2 * x + 2) =
        (2 * (367 / 1000 : ℝ) * x * (x - 1) * (x + 1) +
          2 * (367 / 1000 : ℝ) ^ 2 * (x + 1) * (x - 2) ^ 2 - x ^ 2 * (x - 1)) /
        (2 * x ^ 2 * (x + 1)) := by
      field_simp [hx0.ne', show (2 * x + 2 : ℝ) ≠ 0 by linarith, show (x + 1 : ℝ) ≠ 0 by linarith]
      ring
    rw [hdiff]
    exact div_pos hnum (by positivity)
  linarith
