import Mathlib

open Topology Filter Set Polynomial Function
abbrev putnam_1981_b1_solution : ℝ := -1

theorem putnam_1981_b1 (f : ℕ → ℝ)
(hf : f = fun n : ℕ => ((1 : ℝ)/n^5) * ∑ h ∈ Finset.Icc 1 n, ∑ k ∈ Finset.Icc 1 n, (5*(h : ℝ)^4 - 18*h^2*k^2 + 5*k^4))
: Tendsto f atTop (𝓝 putnam_1981_b1_solution) := by
  have sqsum (n : ℕ) : (∑ i ∈ Finset.Icc 1 n, (i : ℝ)^2) =
      n * ((n : ℝ) + 1) * (2 * n + 1) / 6 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_Icc_succ_top (by omega : 1 ≤ n + 1), ih]
      push_cast
      ring
  have fourth (n : ℕ) : (∑ i ∈ Finset.Icc 1 n, (i : ℝ)^4) =
      n * ((n : ℝ) + 1) * (2 * n + 1) * (3 * n^2 + 3 * n - 1) / 30 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_Icc_succ_top (by omega : 1 ≤ n + 1), ih]
      push_cast
      ring
  let g (x : ℝ) := -1 - 19/6*x - 3*x^2 - 5/6*x^3
  have hlim := (show Continuous g by unfold g; fun_prop).continuousAt
    (x := 0) |>.tendsto.comp (tendsto_inv_atTop_nhds_zero_nat (𝕜 := ℝ))
  rw [show g 0 = putnam_1981_b1_solution by norm_num [g, putnam_1981_b1_solution]] at hlim
  refine hlim.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with n hn
  have hn' : (n : ℝ) ≠ 0 := by positivity
  rw [hf]
  simp only [Function.comp_apply, g, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel, nsmul_eq_mul,
    ← Finset.mul_sum, ← Finset.sum_mul, sqsum, fourth]
  field_simp
  ring
