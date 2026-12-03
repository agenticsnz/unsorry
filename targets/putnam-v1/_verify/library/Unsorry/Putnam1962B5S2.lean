import Mathlib.Algebra.BigOperators.Field
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Lift
import Mathlib.Tactic.NormNum

/-- Increasing the endpoint adds a unit term and divides every old term by `exp 1`. -/
theorem putnam_1962_b5_exp_sum_lt_two (n : ℤ) (ng1 : n > 1) :
    ∑ i ∈ Finset.Icc 1 n, Real.exp ((i : ℝ) - n) < 2 := by
  lift n to ℕ using (by omega)
  clear ng1
  push_cast
  induction n with
  | zero =>
    norm_num [Finset.Icc_eq_empty_of_lt (show (0 : ℤ) < 1 by decide)]
  | succ k ih =>
    push_cast
    have hI : Finset.Icc (1 : ℤ) ((k : ℤ) + 1) =
        insert ((k : ℤ) + 1) (Finset.Icc (1 : ℤ) (k : ℤ)) := by
      ext i
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hout : (k : ℤ) + 1 ∉ Finset.Icc (1 : ℤ) k := by simp
    have hstep (i : ℤ) :
        Real.exp ((i : ℝ) - (k + 1)) = Real.exp ((i : ℝ) - k) / Real.exp 1 := by
      rw [← Real.exp_sub, sub_sub]
    rw [hI, Finset.sum_insert hout]
    simp only [Int.cast_add, Int.cast_natCast, Int.cast_one, sub_self, Real.exp_zero]
    simp_rw [hstep]
    rw [← Finset.sum_div]
    have he : 2 ≤ Real.exp 1 := by linarith [Real.add_one_le_exp (1 : ℝ)]
    have hsmall : (∑ i ∈ Finset.Icc (1 : ℤ) k, Real.exp ((i : ℝ) - k)) / Real.exp 1 < 1 :=
      (div_lt_one (Real.exp_pos 1)).mpr (ih.trans_le he)
    linarith
