import Mathlib

open Metric Set EuclideanGeometry

private lemma isolated_zero_pos_A (A B C D E F G : ℝ) (hA : 0 < A) (hle : B ^ 2 - 4 * A * C < 0) :
    ∃ δ > 0, ¬∃ x y : ℝ, x ^ 2 + y ^ 2 ∈ Set.Ioo 0 (δ ^ 2) ∧
      A * x ^ 2 + B * x * y + C * y ^ 2 +
        D * x ^ 3 + E * x ^ 2 * y + F * x * y ^ 2 + G * y ^ 3 = 0 := by
  have hC : 0 < C := by nlinarith [sq_nonneg B]
  have hΔ : 0 < 4 * A * C - B ^ 2 := by linarith
  let c : ℝ := min ((4 * A * C - B ^ 2) / (8 * A)) ((4 * A * C - B ^ 2) / (8 * C))
  have hc_pos : 0 < c := lt_min (by positivity) (by positivity)
  let M : ℝ := |D| + |E| + |F| + |G| + 1
  have hM_pos : 0 < M := by positivity
  refine ⟨c / M, by positivity, ?_⟩
  rintro ⟨x, y, ⟨hpos, hlt⟩, heq⟩
  set r2 : ℝ := x ^ 2 + y ^ 2
  have hq1 : (4 * A * C - B ^ 2) / (4 * A) * y ^ 2 ≤ A * x ^ 2 + B * x * y + C * y ^ 2 := by
    have : A * x ^ 2 + B * x * y + C * y ^ 2 - (4 * A * C - B ^ 2) / (4 * A) * y ^ 2 =
        A * (x + B / (2 * A) * y) ^ 2 := by field_simp [hA.ne']; ring
    nlinarith [sq_nonneg (x + B / (2 * A) * y)]
  have hq2 : (4 * A * C - B ^ 2) / (4 * C) * x ^ 2 ≤ A * x ^ 2 + B * x * y + C * y ^ 2 := by
    have : A * x ^ 2 + B * x * y + C * y ^ 2 - (4 * A * C - B ^ 2) / (4 * C) * x ^ 2 =
        C * (y + B / (2 * C) * x) ^ 2 := by field_simp [hC.ne']; ring
    nlinarith [sq_nonneg (y + B / (2 * C) * x)]
  have hquad : c * r2 ≤ A * x ^ 2 + B * x * y + C * y ^ 2 := by
    have hcA : c ≤ (4 * A * C - B ^ 2) / (8 * A) := min_le_left _ _
    have hcC : c ≤ (4 * A * C - B ^ 2) / (8 * C) := min_le_right _ _
    have h1 : c * y ^ 2 ≤ (4 * A * C - B ^ 2) / (8 * A) * y ^ 2 :=
      mul_le_mul_of_nonneg_right hcA (sq_nonneg y)
    have h2 : c * x ^ 2 ≤ (4 * A * C - B ^ 2) / (8 * C) * x ^ 2 :=
      mul_le_mul_of_nonneg_right hcC (sq_nonneg x)
    linarith [show c * r2 = c * x ^ 2 + c * y ^ 2 by ring,
      show (4 * A * C - B ^ 2) / (4 * A) * y ^ 2 = 2 * ((4 * A * C - B ^ 2) / (8 * A) * y ^ 2) by ring,
      show (4 * A * C - B ^ 2) / (4 * C) * x ^ 2 = 2 * ((4 * A * C - B ^ 2) / (8 * C) * x ^ 2) by ring]
  let r : ℝ := Real.sqrt r2
  have hr_sq : r ^ 2 = r2 := Real.sq_sqrt hpos.le
  have hr_lt : r < c / M := by
    have : r ^ 2 < (c / M) ^ 2 := hr_sq ▸ hlt
    exact lt_of_pow_lt_pow_left₀ 2 (by positivity) this
  have hx_le : |x| ≤ r := by
    have : |x| ^ 2 ≤ r ^ 2 := by rw [sq_abs, hr_sq]; nlinarith [sq_nonneg y]
    exact le_of_pow_le_pow_left₀ (by norm_num : 2 ≠ 0) (Real.sqrt_nonneg _) this
  have hy_le : |y| ≤ r := by
    have : |y| ^ 2 ≤ r ^ 2 := by rw [sq_abs, hr_sq]; nlinarith [sq_nonneg x]
    exact le_of_pow_le_pow_left₀ (by norm_num : 2 ≠ 0) (Real.sqrt_nonneg _) this
  have hx2 : x ^ 2 ≤ r2 := by nlinarith [sq_nonneg y]
  have hy2 : y ^ 2 ≤ r2 := by nlinarith [sq_nonneg x]
  have hcub1 : |D * x ^ 3| ≤ |D| * (r * r2) := by
    rw [abs_mul, abs_pow, pow_succ, sq_abs]
    exact mul_le_mul_of_nonneg_left (by
      have := mul_le_mul hx2 hx_le (abs_nonneg x) hpos.le
      linarith) (abs_nonneg D)
  have hcub2 : |E * x ^ 2 * y| ≤ |E| * (r * r2) := by
    rw [mul_assoc, abs_mul, abs_mul, abs_pow, sq_abs]
    exact mul_le_mul_of_nonneg_left (by
      have := mul_le_mul hx2 hy_le (abs_nonneg y) hpos.le
      linarith) (abs_nonneg E)
  have hcub3 : |F * x * y ^ 2| ≤ |F| * (r * r2) := by
    rw [mul_assoc, abs_mul, abs_mul, abs_pow, sq_abs]
    exact mul_le_mul_of_nonneg_left (mul_le_mul hx_le hy2 (sq_nonneg y) (Real.sqrt_nonneg _))
      (abs_nonneg F)
  have hcub4 : |G * y ^ 3| ≤ |G| * (r * r2) := by
    rw [abs_mul, abs_pow, pow_succ, sq_abs]
    exact mul_le_mul_of_nonneg_left (by
      have := mul_le_mul hy2 hy_le (abs_nonneg y) hpos.le
      linarith) (abs_nonneg G)
  have hcub_sum : -(M * r * r2) ≤ D * x ^ 3 + E * x ^ 2 * y + F * x * y ^ 2 + G * y ^ 3 := by
    have h1 := (abs_le.mp hcub1).1
    have h2 := (abs_le.mp hcub2).1
    have h3 := (abs_le.mp hcub3).1
    have h4 := (abs_le.mp hcub4).1
    have hr_nn : 0 ≤ r * r2 := mul_nonneg (Real.sqrt_nonneg _) hpos.le
    simp only [M]; linarith
  have hMr_lt : M * r < c := by
    have := mul_lt_mul_of_pos_left hr_lt hM_pos
    rwa [mul_div_cancel₀ _ hM_pos.ne'] at this
  have hstrict : M * r * r2 < c * r2 := mul_lt_mul_of_pos_right hMr_lt hpos
  linarith

theorem putnam_1970_a2 (A B C D E F G : ℝ) (hle : B ^ 2 - 4 * A * C < 0) :
    ∃ δ > 0, ¬∃ x y : ℝ, x ^ 2 + y ^ 2 ∈ Set.Ioo 0 (δ ^ 2) ∧
      A * x ^ 2 + B * x * y + C * y ^ 2 +
        D * x ^ 3 + E * x ^ 2 * y + F * x * y ^ 2 + G * y ^ 3 = 0 := by
  have hA_ne : A ≠ 0 := by rintro rfl; nlinarith [sq_nonneg B]
  rcases lt_or_gt_of_ne hA_ne with hA_neg | hA_pos
  · obtain ⟨δ, hδ, hno⟩ := isolated_zero_pos_A (-A) (-B) (-C) (-D) (-E) (-F) (-G)
      (by linarith) (by linarith)
    refine ⟨δ, hδ, ?_⟩
    rintro ⟨x, y, hxy, heq⟩
    exact hno ⟨x, y, hxy, by linarith⟩
  · exact isolated_zero_pos_A A B C D E F G hA_pos hle
