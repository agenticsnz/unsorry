import Mathlib

open Topology Filter Nat Function Polynomial

theorem putnam_1992_b2 (Q : ℕ → ℕ → ℕ)
    (hQ : Q = fun n k ↦ coeff ((1 + X + X ^ 2 + X ^ 3) ^ n) k)
    (n k : ℕ) :
    Q n k = ∑ j ∈ Finset.Iic k, choose n j * (if 2 * j ≤ k then choose n (k - 2 * j) else 0) := by
  rw [hQ]
  change ((1 + X + X^2 + X^3 : ℕ[X]) ^ n).coeff k = _
  have factor : (1 + X + X^2 + X^3 : ℕ[X]) = (1 + X) * (X^2 + 1) := by ring
  let g (j : ℕ) := choose n j * (if 2*j ≤ k then choose n (k-2*j) else 0)
  have expand : ((1 + X + X^2 + X^3 : ℕ[X]) ^ n).coeff k =
      ∑ j ∈ Finset.range (n+1), g j := by
    rw [factor, mul_pow, add_pow (X^2 : ℕ[X]) 1, Finset.mul_sum, finset_sum_coeff]
    apply Finset.sum_congr rfl
    intro j _
    rw [one_pow, mul_one, ← pow_mul, ← mul_assoc, ← C_eq_natCast, coeff_mul_C,
      coeff_mul_X_pow', coeff_one_add_X_pow, Nat.cast_id, Nat.cast_id, mul_comm]
  rw [expand]
  change _ = ∑ j ∈ Finset.Iic k, g j
  have hn : Finset.range (n+1) ⊆ Finset.Iic (max n k) := by
    intro i hi
    exact Finset.mem_Iic.mpr (le_trans (Nat.le_of_lt_succ (Finset.mem_range.mp hi)) (le_max_left _ _))
  have hk : Finset.Iic k ⊆ Finset.Iic (max n k) :=
    fun _ hi => Finset.mem_Iic.mpr (le_trans (Finset.mem_Iic.mp hi) (le_max_right _ _))
  apply Eq.trans (b := ∑ j ∈ Finset.Iic (max n k), g j)
  · apply Finset.sum_subset hn
    intro j _ hj
    simp only [Finset.mem_range] at hj
    simp [g, Nat.choose_eq_zero_of_lt (show n < j by omega)]
  · symm
    apply Finset.sum_subset hk
    intro j _ hj
    simp only [Finset.mem_Iic] at hj
    simp [g, show ¬2*j ≤ k by omega]
