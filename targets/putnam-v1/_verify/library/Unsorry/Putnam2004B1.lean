import Mathlib

section

private lemma integralRecurrence (s : ℕ → ℚ) (a : ℕ → ℤ) (n : ℕ) (p q : ℤ)
    (hc : IsCoprime p q) (h₀ : s 0 = 0) (hn : s n = 0)
    (h : ∀ k, (q : ℚ) * s (k + 1) = p * (s k + a k))
    (i : ℕ) (hi : i ≤ n) : ∃ m : ℤ, (m : ℚ) = s i := by
  have forward (k : ℕ) : ∃ u : ℤ, (u : ℚ) = (q : ℚ) ^ k * s k := by
    induction k with
    | zero => exact ⟨0, by simp [h₀]⟩
    | succ k ih =>
      obtain ⟨u, hu⟩ := ih
      refine ⟨p * (u + q ^ k * a k), ?_⟩
      push_cast
      rw [hu, pow_succ, mul_assoc, h k]
      ring
  have backward (k : ℕ) (hk : k ≤ n) :
      ∃ v : ℤ, (v : ℚ) = (p : ℚ) ^ (n - k) * s k := by
    induction hk using Nat.decreasingInduction with
    | self => exact ⟨0, by simp [hn]⟩
    | of_succ k hk ih =>
      obtain ⟨v, hv⟩ := ih
      refine ⟨q * v - p ^ (n - k) * a k, ?_⟩
      push_cast
      rw [hv, show n - k = n - (k + 1) + 1 by omega, pow_succ]
      linear_combination (p : ℚ) ^ (n - (k + 1)) * h k
  obtain ⟨u, hu⟩ := forward i
  obtain ⟨v, hv⟩ := backward i hi
  obtain ⟨x, y, he⟩ : IsCoprime (q ^ i) (p ^ (n - i)) := hc.symm.pow_left.pow_right
  have e : (x : ℚ) * (q : ℚ) ^ i + y * (p : ℚ) ^ (n - i) = 1 := by exact_mod_cast he
  refine ⟨x * u + y * v, ?_⟩
  push_cast
  rw [hu, hv]
  linear_combination s i * e

end

open Nat Topology Filter

theorem putnam_2004_b1 (n : ℕ)
(P : Polynomial ℤ)
(r : ℚ)
(Pdeg : P.degree = n)
(Preq0 : Polynomial.aeval r P = 0)
: ∀ i ∈ Finset.range n, ∃ m : ℤ, m = ∑ j ∈ Finset.range (i + 1), (P.coeff (n - j) * r ^ (i + 1 - j)) := by
  let a (k : ℕ) := P.coeff (n - k)
  let s (k : ℕ) := ∑ j ∈ Finset.range k, (a j : ℚ) * r ^ (k - j)
  have recu (k : ℕ) : s (k + 1) = r * (s k + a k) := by
    unfold s
    rw [Finset.sum_range_succ, mul_add, Finset.mul_sum]
    congr 1
    · refine Finset.sum_congr rfl fun j hj => ?_
      have hj' := Finset.mem_range.mp hj
      rw [show k + 1 - j = k - j + 1 by omega, pow_succ]
      ring
    · rw [Nat.add_sub_cancel_left, pow_one, mul_comm]
  have last : s (n + 1) = 0 := by
    rw [recu]
    have eval : s n + a n = 0 := by
      rw [Polynomial.aeval_eq_sum_range, Polynomial.natDegree_eq_of_degree_eq_some Pdeg,
        ← Finset.sum_range_reflect, Finset.sum_range_succ] at Preq0
      simpa only [Nat.add_sub_cancel, Nat.sub_self, pow_zero, zsmul_eq_mul, mul_one,
        s, a] using Preq0
    rw [eval, mul_zero]
  have h (k : ℕ) : ((r.den : ℤ) : ℚ) * s (k + 1) = r.num * (s k + a k) := by
    have hd : (r.den : ℚ) ≠ 0 := by exact_mod_cast r.den_ne_zero
    push_cast
    rw [recu, ← mul_assoc, mul_comm (r.den : ℚ), ← (div_eq_iff hd).mp r.num_div_den]
  intro i hi
  exact integralRecurrence s a (n + 1) r.num r.den r.isCoprime_num_den
    (by simp [s]) last h (i + 1) (Nat.succ_le_succ (Finset.mem_range.mp hi).le)
