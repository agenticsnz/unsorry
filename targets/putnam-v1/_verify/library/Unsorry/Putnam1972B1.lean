import Mathlib

open EuclideanGeometry Filter Topology Set MeasureTheory Metric

theorem putnam_1972_b1 (S : ℝ → ℝ)
(hS : S = fun (x : ℝ) => ∑' n : ℕ, x^n * (x - 1)^(2*n) / (Nat.factorial n))
(p : ℕ → ℝ)
(hp : ∃ a : ℝ, a > 0 ∧ ∀ x ∈ ball 0 a, ∑' n : ℕ, (p n)*x^n = S x)
: ¬∃ n : ℕ, p n = 0 ∧ p (n + 1) = 0 ∧ p (n + 2) = 0 := by
  have form : S = fun x => Real.exp (x * (x - 1) ^ 2) := by
    rw [hS, Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
    funext x
    exact tsum_congr fun n => by rw [mul_pow, pow_mul]
  obtain ⟨a, ha, hp⟩ := hp
  have series : HasFPowerSeriesAt S (FormalMultilinearSeries.ofScalars ℝ p) 0 := by
    rw [hasFPowerSeriesAt_iff]
    filter_upwards [ball_mem_nhds (0 : ℝ) ha] with x hx
    have hs : Summable (fun n => p n * x ^ n) := by
      by_contra h
      have he := hp x hx
      rw [tsum_eq_zero_of_not_summable h, form] at he
      exact (Real.exp_pos _).ne he
    simpa only [FormalMultilinearSeries.coeff_ofScalars, smul_eq_mul, zero_add,
      mul_comm] using (hp x hx ▸ hs.hasSum : HasSum (fun n => p n * x ^ n) (S x))
  obtain ⟨r, hr⟩ := series
  have coeff (n : ℕ) : (n.factorial : ℝ) * p n = iteratedDeriv n S 0 := by
    simpa only [FormalMultilinearSeries.apply_eq_prod_smul_coeff,
      FormalMultilinearSeries.coeff_ofScalars, Finset.prod_const, Finset.card_univ,
      Fintype.card_fin, smul_eq_mul, nsmul_eq_mul, one_pow, one_mul,
      iteratedDeriv_eq_iteratedFDeriv] using hr.factorial_smul 1 n
  let P (x : ℝ) := 3 * x ^ 2 - 4 * x + 1
  have ode : deriv S = fun x => P x * S x := by
    rw [form]
    funext x
    have hd := ((hasDerivAt_id' x).mul (((hasDerivAt_id' x).sub_const 1).pow 2)).exp
    simp only [Pi.mul_apply, Pi.pow_apply] at hd
    rw [hd.deriv]
    unfold P
    ring
  have poly (i : ℕ) (hi : 2 ≤ i) :
      iteratedDeriv i P 0 = if i = 2 then 6 else 0 := by
    unfold P
    rw [iteratedDeriv_fun_add (by fun_prop) (by fun_prop),
      iteratedDeriv_fun_sub (by fun_prop) (by fun_prop),
      iteratedDeriv_const_mul (f := fun z : ℝ => z ^ 2) (by fun_prop),
      iteratedDeriv_const_mul (f := fun z : ℝ => z) (by fun_prop),
      iteratedDeriv_fun_pow_zero, iteratedDeriv_fun_id_zero, iteratedDeriv_const]
    split <;> norm_num [show i ≠ 0 by omega, show i ≠ 1 by omega, Nat.factorial]
  have down (n : ℕ) (h1 : p (n + 1) = 0) (h2 : p (n + 2) = 0) (h3 : p (n + 3) = 0) :
      p n = 0 := by
    have hz (i : ℕ) (hi : p i = 0) : iteratedDeriv i S 0 = 0 := by rw [← coeff, hi, mul_zero]
    have h := hz (n + 3) h3
    have hP : ContDiffAt ℝ (↑(n + 2 : ℕ)) P 0 := by unfold P; fun_prop
    have hS' : ContDiffAt ℝ (↑(n + 2 : ℕ)) S 0 := by rw [form]; fun_prop
    rw [iteratedDeriv_succ', ode, iteratedDeriv_fun_mul hP hS',
      Finset.sum_eq_single 2] at h
    · rw [poly 2 le_rfl, if_pos rfl, Nat.add_sub_cancel, ← coeff] at h
      have hc : 0 < (n + 2).choose 2 := Nat.choose_pos (by omega)
      exact (mul_eq_zero.mp (mul_eq_zero.mp h |>.resolve_left (by positivity))).resolve_left
        (by positivity)
    · intro i _ hi
      rcases lt_or_ge i 2 with hl | hl
      · interval_cases i
        · rw [Nat.sub_zero, hz _ h2, mul_zero]
        · rw [show n + 2 - 1 = n + 1 by omega, hz _ h1, mul_zero]
      · rw [poly i hl, if_neg hi, mul_zero, zero_mul]
    · simp
  rintro ⟨n, h0, h1, h2⟩
  induction n with
  | zero =>
    have h := coeff 0
    simp [h0, form] at h
  | succ n ih => exact ih (down n h0 h1 h2) h0 h1
