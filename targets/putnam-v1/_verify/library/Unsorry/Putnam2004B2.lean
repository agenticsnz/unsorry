import Mathlib

open Nat Topology Filter

theorem putnam_2004_b2 (m n : ℕ)
(mnpos : m > 0 ∧ n > 0)
: ((m + n)! / ((m + n) ^ (m + n) : ℚ)) < (((m)! / (m ^ m : ℚ)) * ((n)! / (n ^ n : ℚ))) := by
  obtain ⟨hm, hn⟩ := mnpos
  have h : (m : ℚ) ^ m * (n : ℚ) ^ n * (m + n).choose m <
      ((m : ℚ) + n) ^ (m + n) := by
    rw [add_pow]
    have e : m + n - m = n := by omega
    have lt := Finset.single_lt_sum
      (f := fun i => (m : ℚ) ^ i * (n : ℚ) ^ (m + n - i) * (m + n).choose i)
      (s := Finset.range (m + n + 1)) (i := m) (j := 0) hm.ne
      (Finset.mem_range.mpr (by omega)) (Finset.mem_range.mpr (by omega))
      (by simp; positivity) (fun _ _ _ => by positivity)
    simpa only [e] using lt
  have hf : ((m + n).choose m : ℚ) * m ! * n ! = (m + n)! := by
    exact_mod_cast (show (m + n).choose m * m ! * n ! = (m + n)! by
      simpa only [Nat.add_sub_cancel_left] using
        Nat.choose_mul_factorial_mul_factorial (Nat.le_add_right m n))
  rw [← hf]
  field_simp
  linarith only [h]
