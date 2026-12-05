import Mathlib

/-!
Goal `algebra-amgm-prod1toneq1-sum1tongeqn`:
For `a : ℕ → NNReal` and `n : ℕ`, if `∏ i ∈ Finset.range n, a i = 1`,
then `∑ i ∈ Finset.range n, a i ≥ n`, by the unweighted AM-GM inequality.
-/

theorem algebra_amgm_prod1toneq1_sum1tongeqn (a : ℕ → NNReal) (n : ℕ)
    (h₀ : Finset.prod (Finset.range n) a = 1) : Finset.sum (Finset.range n) a ≥ n := by
  rcases eq_or_ne n 0 with rfl | hn
  · simp
  have hn_pos : (0 : ℝ) < (n : ℝ) := by positivity
  rw [ge_iff_le, ← NNReal.coe_le_coe]
  push_cast
  have hprod : (∏ i ∈ Finset.range n, (a i : ℝ)) = 1 := by
    exact_mod_cast congrArg (fun x : NNReal => (x : ℝ)) h₀
  have hamgm := Real.geom_mean_le_arith_mean_weighted (Finset.range n)
    (fun _ => (1 : ℝ) / n) (fun i => (a i : ℝ))
    (fun _ _ => by positivity)
    (by simp [hn_pos.ne'])
    (fun i _ => (a i).coe_nonneg)
  have hlhs : (∏ i ∈ Finset.range n, (a i : ℝ) ^ ((1 : ℝ) / n)) = 1 := by
    rw [Real.finset_prod_rpow (Finset.range n) (fun i => (a i : ℝ))
      (fun i _ => (a i).coe_nonneg), hprod, Real.one_rpow]
  rw [hlhs, ← Finset.mul_sum] at hamgm
  have hmul := mul_le_mul_of_nonneg_left hamgm hn_pos.le
  field_simp at hmul
  linarith
