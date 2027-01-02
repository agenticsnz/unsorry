import Mathlib

open Metric Set EuclideanGeometry Filter Topology

theorem putnam_1970_b2 (T : ℝ)
(H : Polynomial ℝ)
(hT : T > 0)
(hH : H.degree ≤ 3)
: (H.eval (-T / Real.sqrt 3) + H.eval (T / Real.sqrt 3))/2 = ⨍ t in Set.Icc (-T) T, H.eval t := by
  have hd : H.natDegree < 4 := Nat.lt_succ_of_le
    (Polynomial.natDegree_le_of_degree_le (n := 3) hH)
  have ht : -T ≤ T := by linarith
  have hi (i : ℕ) (_ : i ∈ Finset.range 4) :
      IntervalIntegrable (fun y : ℝ => H.coeff i * y ^ i) MeasureTheory.volume (-T) T :=
    (by fun_prop : Continuous (fun y : ℝ => H.coeff i * y ^ i)).intervalIntegrable _ _
  rw [MeasureTheory.setAverage_eq, Real.volume_real_Icc_of_le ht, smul_eq_mul,
    MeasureTheory.integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le ht]
  simp_rw [Polynomial.eval_eq_sum_range' hd]
  rw [intervalIntegral.integral_finset_sum (f := fun i y => H.coeff i * y ^ i) hi,
    ← Finset.sum_add_distrib, Finset.sum_div, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i hi'
  rw [intervalIntegral.integral_const_mul, integral_pow]
  have hs : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hn : T - -T ≠ 0 := by linarith
  have hn' := Finset.mem_range.mp hi'
  interval_cases i
  · norm_num
    field_simp
  · norm_num
    ring
  · rw [div_pow, div_pow, hs]
    norm_num
    field_simp
    ring
  · norm_num
    ring
