import Mathlib

open Set Filter Topology
abbrev putnam_1988_a3_solution : Set ℝ := {x | x > 1 / 2}

theorem putnam_1988_a3 : {x : ℝ | ∃ L : ℝ, Tendsto (fun t ↦ ∑ n ∈ Finset.Icc (1 : ℕ) t, (((1 / n) / Real.sin (1 / n) - 1) ^ x)) atTop (𝓝 L)} = putnam_1988_a3_solution := by
  ext x
  let t (i : ℕ) := (1:ℝ)/(i+1)
  let b (i : ℕ) := t i / Real.sin (t i) - 1
  -- On this interval the excess over one lies between two multiples of t².
  have bounds (i) : (t i / 4)^2 ≤ b i ∧ b i ≤ (t i)^2 := by
    have ht : 0 < t i := by unfold t; positivity
    have ht1 : t i ≤ 1 := (div_le_one (by positivity : (0:ℝ) < i+1)).mpr (by simp)
    have lo := Real.sin_gt_sub_cube ht ht1
    have hi := le_of_abs_le (Real.sin_bound
      (show |t i| ≤ 1 by rwa [abs_of_pos ht]))
    rw [abs_of_pos ht] at hi
    have lt := Real.sin_lt ht
    have tc : (t i)^3 ≤ t i := by
      simpa using pow_le_pow_of_le_one ht.le ht1 (show 1 ≤ 3 by decide)
    have tf := pow_le_pow_of_le_one ht.le ht1 (show 3 ≤ 4 by decide)
    have hs : t i / 2 < Real.sin (t i) := by linarith
    have hp : 0 < Real.sin (t i) := by linarith
    unfold b
    constructor
    · rw [le_sub_iff_add_le, le_div_iff₀ hp]
      nlinarith [mul_le_mul_of_nonneg_left lt.le (sq_nonneg (t i))]
    · rw [sub_le_iff_le_add, div_le_iff₀ hp]
      nlinarith [mul_le_mul_of_nonneg_left hs.le (sq_nonneg (t i))]
  have pos (i) : 0 < b i := lt_of_lt_of_le (by unfold t; positivity) (bounds i).1
  have conv : (∃ L, Tendsto (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m,
      ((1/(n:ℝ))/Real.sin (1/n)-1)^x) atTop (𝓝 L)) ↔ Summable (fun i => b i ^ x) := by
    have eq (m : ℕ) : (∑ n ∈ Finset.Icc 1 m, ((1/(n:ℝ))/Real.sin (1/n)-1)^x) =
        ∑ i ∈ Finset.range m, b i ^ x := by
      rw [show Finset.Icc 1 m = Finset.Ico 1 (m+1) by
        ext i; simp only [Finset.mem_Icc, Finset.mem_Ico]; omega,
        Finset.sum_Ico_eq_sum_range, Nat.add_sub_cancel]
      exact Finset.sum_congr rfl fun i _ => by simp [b,t, add_comm]
    simp_rw [eq]
    exact exists_congr fun L =>
      (hasSum_iff_tendsto_nat_of_nonneg (f := fun i => b i ^ x)
        (fun i => (Real.rpow_pos_of_pos (pos i) _).le) L).symm
  change _ ↔ x > 1 / 2
  rw [Set.mem_setOf_eq, conv]
  constructor
  · intro h
    by_contra! hx
    have comp (i) : t i ≤ 4 * b i ^ x := by
      have hb : b i ≤ 1 := (bounds i).2.trans (pow_le_one₀
        (by unfold t; positivity) ((div_le_one (by positivity : (0:ℝ) < i+1)).mpr (by simp)))
      have e := Real.rpow_le_rpow_of_exponent_ge (pos i) hb hx
      rw [← Real.sqrt_eq_rpow] at e
      have a : t i/4 ≤ Real.sqrt (b i) := Real.le_sqrt_of_sq_le (bounds i).1
      linarith
    have ht : Summable t := Summable.of_nonneg_of_le (fun i => by unfold t; positivity)
      comp (h.mul_left 4)
    exact not_tendsto_atTop_of_tendsto_nhds ht.hasSum.tendsto_sum_nat
      Real.tendsto_sum_range_one_div_nat_succ_atTop
  · intro hx
    have hx' : 0 < x := by linarith
    have p : Summable (fun i : ℕ => 1 / ((i:ℝ)+1) ^ (2*x)) := by
      have h := (Real.summable_one_div_nat_rpow (p := 2*x)).mpr (by linarith)
      simpa using (summable_nat_add_iff 1).mpr h
    refine Summable.of_nonneg_of_le (fun i => (Real.rpow_pos_of_pos (pos i) _).le) ?_ p
    intro i
    refine (Real.rpow_le_rpow (pos i).le (bounds i).2 hx'.le).trans_eq ?_
    have ht : 0 ≤ t i := by unfold t; positivity
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht]
    unfold t
    rw [Real.div_rpow (by norm_num) (by positivity), Real.one_rpow]
    norm_num
