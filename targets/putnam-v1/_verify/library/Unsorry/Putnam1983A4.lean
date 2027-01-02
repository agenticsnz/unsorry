import Mathlib

open Nat

theorem putnam_1983_a4 (k m : ℕ)
(S : ℤ)
(kpos : k > 0)
(hm : m = 6 * k - 1)
(hS : S = ∑ j ∈ Finset.Icc 1 (2 * k - 1), (-1 : ℤ) ^ (j + 1) * choose m (3 * j - 1))
: (S ≠ 0) := by
  have hm3 : 3 ≤ m := by omega
  have odd : Odd (m-2) := ⟨3*k-2, by omega⟩
  -- Modulo three, choosing two from i+2 selects precisely the multiples of three.
  have filterCoeff (i : ℕ) : (↑((i+2).choose 2) : ZMod 3) = if i % 3 = 0 then 1 else 0 := by
    have he : ((i+1+1) : ℕ) * (i+1) = (i+2).choose 2 * 2 := by
      simpa using Nat.add_one_mul_choose_eq (i+1) 1
    have h := congrArg (fun n : ℕ => (n : ZMod 3)) he
    dsimp only at h
    rw [Nat.cast_mul, Nat.cast_mul, Nat.cast_two, Nat.cast_add, Nat.cast_add, Nat.cast_one] at h
    apply mul_right_cancel₀ (show (2 : ZMod 3) ≠ 0 by decide)
    rw [← h, ← ZMod.natCast_mod i 3]
    have : i % 3 < 3 := Nat.mod_lt _ (by decide)
    interval_cases i % 3 <;> decide
  let f (i : ℕ) := (-1 : ZMod 3)^i * (m.choose (i+2) : ZMod 3)
  have full : (∑ i ∈ Finset.range (m-2+1), f i * ((i+2).choose 2 : ZMod 3)) = 0 := by
    have ht := congrArg (fun n : ℤ => (n : ZMod 3))
      (Int.alternating_sum_range_choose_of_ne (by omega : m-2 ≠ 0))
    dsimp only at ht
    push_cast at ht
    rw [← mul_zero (m.choose 2 : ZMod 3), ← ht, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    unfold f
    rw [mul_assoc, ← Nat.cast_mul, Nat.choose_mul (by omega : 2 ≤ i+2),
      Nat.add_sub_cancel, Nat.cast_mul]
    ring
  rw [Finset.sum_range_succ, filterCoeff, if_pos (show (m-2)%3 = 0 by omega),
    mul_one, show f (m-2) = -1 by
      unfold f
      rw [Nat.sub_add_cancel (by omega), Nat.choose_self, Nat.cast_one, mul_one,
        odd.neg_one_pow]] at full
  have selected : (S : ZMod 3) = ∑ i ∈ Finset.range (m-2), f i * ((i+2).choose 2 : ZMod 3) := by
    rw [hS]
    push_cast
    simp_rw [filterCoeff, mul_ite, mul_one, mul_zero]
    rw [← Finset.sum_filter]
    refine Finset.sum_nbij' (fun j => 3*j-3) (fun i => i/3+1) ?_ ?_ ?_ ?_ ?_
    · intro j hj
      simp only [Finset.mem_Icc, Finset.mem_filter, Finset.mem_range] at *
      omega
    · intro i hi
      simp only [Finset.mem_Icc, Finset.mem_filter, Finset.mem_range] at *
      omega
    · intro j hj
      rw [Finset.mem_Icc] at hj
      dsimp only
      omega
    · intro i hi
      simp only [Finset.mem_filter, Finset.mem_range] at hi
      dsimp only
      omega
    · intro j hj
      rw [Finset.mem_Icc] at hj
      dsimp only
      unfold f
      rw [show 3*j-3+2 = 3*j-1 by omega, show 3*j-3 = (j-1) + 2*(j-1) by omega,
        show j+1 = j-1+2 by omega, pow_add, pow_add, pow_mul, neg_one_sq, one_pow, mul_one]
  intro h
  rw [← selected, h, Int.cast_zero, zero_add] at full
  exact (by decide : (-1 : ZMod 3) ≠ 0) full
