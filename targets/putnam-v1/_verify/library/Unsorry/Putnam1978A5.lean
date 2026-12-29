import Mathlib

open Set Real

private lemma log_ratio_concave :
    ConcaveOn ℝ (Ioo 0 Real.pi) (fun x => log (sin x) - log x) := by
  let g (x : ℝ) := cos x / sin x - x⁻¹
  let h (x : ℝ) := -1 / sin x ^ 2 - -1 / x ^ 2
  have df (x : ℝ) (hx : x ∈ Ioo 0 Real.pi) :
      HasDerivAt (fun t => log (sin t) - log t) (g x) x := by
    have pos := sin_pos_of_pos_of_lt_pi hx.1 hx.2
    exact ((hasDerivAt_sin x).log pos.ne').sub (hasDerivAt_log hx.1.ne')
  have dg (x : ℝ) (hx : x ∈ Ioo 0 Real.pi) : HasDerivAt g (h x) x := by
    have pos := sin_pos_of_pos_of_lt_pi hx.1 hx.2
    have numer : -sin x * sin x - cos x * cos x = -1 := by
      nlinarith [sin_sq_add_cos_sq x]
    have d := ((hasDerivAt_cos x).fun_div (hasDerivAt_sin x) pos.ne').sub
      ((hasDerivAt_id' x).inv hx.1.ne')
    rw [numer] at d
    exact d
  refine concaveOn_of_hasDerivWithinAt2_nonpos (f' := g) (f'' := h) (convex_Ioo _ _)
    (fun x hx => (df x hx).continuousAt.continuousWithinAt)
    (fun x hx => (df x (interior_subset hx)).hasDerivWithinAt)
    (fun x hx => (dg x (interior_subset hx)).hasDerivWithinAt) ?_
  intro x hx
  have hx' : x ∈ Ioo 0 Real.pi := interior_subset hx
  have pos := sin_pos_of_pos_of_lt_pi hx'.1 hx'.2
  have le : sin x ^ 2 ≤ x ^ 2 := pow_le_pow_left₀ pos.le (sin_le hx'.1.le) 2
  unfold h
  rw [neg_div, neg_div, sub_nonpos, neg_le_neg_iff]
  exact one_div_le_one_div_of_le (by positivity) le

theorem putnam_1978_a5 (n : ℕ)
(npos : n > 0)
(a : Fin n → ℝ)
(ha : ∀ i : Fin n, a i ∈ Ioo 0 Real.pi)
(μ : ℝ)
(hμ : μ = ∑ i : Fin n, a i / n)
: (∏ i : Fin n, sin (a i) / (a i) ≤ (sin μ / μ) ^ n) := by
  have hn : 0 < (n : ℝ) := by positivity
  have weights : ∑ _i : Fin n, (1 : ℝ) / n = 1 := by
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp
  have nonneg : ∀ _i ∈ (Finset.univ : Finset (Fin n)), 0 ≤ (1 : ℝ) / n :=
    fun _ _ => by positivity
  have avg : ∑ i : Fin n, (1 / (n : ℝ)) • a i = μ := by
    rw [hμ]
    simp only [smul_eq_mul, div_eq_mul_inv, mul_one, mul_comm]
  have hmean := (convex_Ioo (0 : ℝ) Real.pi).sum_mem nonneg weights (fun i _ => ha i)
  rw [avg] at hmean
  have j := log_ratio_concave.le_map_sum nonneg weights (fun i _ => ha i)
  rw [avg] at j
  have pos (i : Fin n) : 0 < sin (a i) / a i :=
    div_pos (sin_pos_of_pos_of_lt_pi (ha i).1 (ha i).2) (ha i).1
  have mpos := sin_pos_of_pos_of_lt_pi hmean.1 hmean.2
  apply (log_le_log_iff (Finset.prod_pos fun i _ => pos i)
    (pow_pos (div_pos mpos hmean.1) n)).mp
  rw [Real.log_prod (fun i _ => (pos i).ne'), Real.log_pow,
    Real.log_div mpos.ne' hmean.1.ne']
  have he (i : Fin n) : log (sin (a i) / a i) = log (sin (a i)) - log (a i) :=
    Real.log_div (sin_pos_of_pos_of_lt_pi (ha i).1 (ha i).2).ne' (ha i).1.ne'
  simp_rw [he]
  simp only [smul_eq_mul, ← Finset.mul_sum, one_div] at j
  exact (inv_mul_le_iff₀ hn).mp j
