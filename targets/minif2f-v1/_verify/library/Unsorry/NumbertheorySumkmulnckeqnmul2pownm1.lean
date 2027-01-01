import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Order.Interval.Finset.Nat

theorem numbertheory_sumkmulnckeqnmul2pownm1 (n : ℕ) (h₀ : 0 < n) :
    (∑ k ∈ Finset.Icc 1 n, k * Nat.choose n k) = n * 2 ^ (n - 1) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero h₀.ne'
  rw [Nat.succ_sub_one, ← Nat.sum_range_choose, Finset.mul_sum]
  refine Finset.sum_bij' (fun k _ => k - 1) (fun j _ => j + 1) ?_ ?_ ?_ ?_ ?_
  · intro k hk
    have h := Finset.mem_Icc.mp hk
    apply Finset.mem_range.mpr
    dsimp only
    omega
  · intro j hj
    have h := Finset.mem_range.mp hj
    apply Finset.mem_Icc.mpr
    dsimp only
    omega
  · intro k hk
    exact Nat.sub_add_cancel (Finset.mem_Icc.mp hk).1
  · intro j _
    exact Nat.add_sub_cancel j 1
  · intro k hk
    rw [Nat.succ_mul_choose_eq, Nat.succ_eq_add_one (k - 1),
      Nat.sub_add_cancel (Finset.mem_Icc.mp hk).1, Nat.mul_comm]
