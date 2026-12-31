import Mathlib

section

open MvPolynomial

variable {n : ℕ}

-- The factorial weights make multiplication by X i adjoint to pderiv i.
private def weight (m : Fin n →₀ ℕ) : ℝ := ∏ j, (Nat.factorial (m j) : ℝ)

private lemma weight_add_one (m : Fin n →₀ ℕ) (i : Fin n) :
    weight (m + Finsupp.single i 1) = weight m * ((m i : ℝ) + 1) := by
  unfold weight
  have h (j : Fin n) : (Nat.factorial ((m + Finsupp.single i 1 : Fin n →₀ ℕ) j) : ℝ) =
      (Nat.factorial (m j) : ℝ) * (if i = j then (m i : ℝ) + 1 else 1) := by
    by_cases he : i = j
    · subst j
      simp [Nat.factorial_succ, mul_comm]
    · simp [he]
  simp_rw [h]
  rw [Finset.prod_mul_distrib]
  simp

private lemma coeff_derivative (P : MvPolynomial (Fin n) ℝ) (m : Fin n →₀ ℕ) (i : Fin n) :
    coeff m (pderiv i P) = coeff (m + Finsupp.single i 1) P * ((m i : ℝ) + 1) := by
  classical
  induction P using MvPolynomial.induction_on' with
  | add P Q hp hq => rw [map_add, coeff_add, hp, hq, coeff_add, add_mul]
  | monomial d a =>
    rw [pderiv_monomial, coeff_monomial, coeff_monomial]
    by_cases he : d = m + Finsupp.single i 1
    · subst d
      simp
    · rw [if_neg he, zero_mul]
      split
      · next h =>
        by_cases hz : d i = 0
        · simp [hz]
        · have hle : Finsupp.single i 1 ≤ d :=
            Finsupp.single_le_iff.mpr (Nat.one_le_iff_ne_zero.mpr hz)
          exact (he (by rw [← h, tsub_add_cancel_of_le hle])).elim
      · rfl

private noncomputable def pairing (P Q : MvPolynomial (Fin n) ℝ) : ℝ :=
  ∑ m ∈ P.support, weight m * coeff m P * coeff m Q

private lemma pairing_comm (P Q : MvPolynomial (Fin n) ℝ) : pairing P Q = pairing Q P := by
  classical
  have extend (U V : MvPolynomial (Fin n) ℝ) :
      pairing U V = ∑ m ∈ U.support ∪ V.support, weight m * coeff m U * coeff m V := by
    exact Finset.sum_subset Finset.subset_union_left
      (fun m _ hm => by rw [notMem_support_iff.mp hm]; ring)
  rw [extend P Q, extend Q P, Finset.union_comm]
  exact Finset.sum_congr rfl fun _ _ => by ring

private lemma pairing_sum (P : MvPolynomial (Fin n) ℝ) (Q : Fin n → MvPolynomial (Fin n) ℝ) :
    pairing P (∑ i, Q i) = ∑ i, pairing P (Q i) := by
  unfold pairing
  simp_rw [coeff_sum, Finset.mul_sum]
  exact Finset.sum_comm

private lemma pairing_mul (P Q : MvPolynomial (Fin n) ℝ) (i : Fin n) :
    pairing (P * X i) Q = pairing P (pderiv i Q) := by
  unfold pairing
  rw [support_mul_X, Finset.sum_map]
  apply Finset.sum_congr rfl
  intro m _
  simp only [addRightEmbedding_apply, coeff_mul_X, weight_add_one, coeff_derivative]
  rw [mul_right_comm (weight m) ((m i : ℝ) + 1), mul_assoc (weight m * coeff m P),
    mul_comm ((m i : ℝ) + 1)]

private lemma pairing_pos (P : MvPolynomial (Fin n) ℝ) (hnz : P ≠ 0) : 0 < pairing P P := by
  have nonempty : P.support.Nonempty := by
    by_contra h
    exact hnz (by simpa using Finset.not_nonempty_iff_eq_empty.mp h)
  apply Finset.sum_pos _ nonempty
  intro m hm
  rw [mul_assoc, ← sq]
  exact mul_pos (Finset.prod_pos fun _ _ => by positivity)
    (sq_pos_of_ne_zero (mem_support_iff.mp hm))

end

open Nat Set

theorem putnam_2005_b5 (n : ℕ)
(npos : n > 0)
(P : MvPolynomial (Fin n) ℝ)
(hderiv : ∑ i : Fin n, (MvPolynomial.pderiv i)^[2] P = 0)
(hsumsq : ∑ i : Fin n, (MvPolynomial.X i) ^ 2 ∣ P)
: (P = 0) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero npos.ne'
  obtain ⟨Q, hQ⟩ := hsumsq
  have hsum : P = ∑ i : Fin (k + 1), Q * MvPolynomial.X i ^ 2 := by
    rw [← Finset.mul_sum, mul_comm, ← hQ]
  have hz : pairing P P = 0 := by
    calc
      pairing P P = pairing P (∑ i : Fin (k + 1), Q * MvPolynomial.X i ^ 2) := congrArg (pairing P) hsum
      _ = ∑ i : Fin (k + 1), pairing Q ((MvPolynomial.pderiv i)^[2] P) := by
        rw [pairing_sum]
        apply Finset.sum_congr rfl
        intro i _
        rw [pairing_comm P, sq, ← mul_assoc, pairing_mul, pairing_mul,
          Function.iterate_succ_apply, Function.iterate_one]
      _ = pairing Q (∑ i : Fin (k + 1), (MvPolynomial.pderiv i)^[2] P) := (pairing_sum Q _).symm
      _ = 0 := by rw [hderiv]; simp [pairing]
  by_contra hnz
  exact (pairing_pos P hnz).ne hz.symm
