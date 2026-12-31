import Mathlib

section

open Finset

private def initialLcm (k : ℕ) := ((List.range k).map Nat.succ).foldl Nat.lcm 1

private lemma nextLcm (k : ℕ) :
    initialLcm (k + 1) = Nat.lcm (initialLcm k) (k + 1) := by
  simp [initialLcm, List.range_succ]

private lemma initialLcm_ne (k : ℕ) : initialLcm k ≠ 0 := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [nextLcm]
    exact Nat.lcm_ne_zero ih (Nat.succ_ne_zero k)

private lemma lcmExponent {p : ℕ} (hp : p.Prime) (j : ℕ) (hj : 0 < j) (k : ℕ) :
    j ≤ (initialLcm k).factorization p ↔ p ^ j ≤ k := by
  induction k with
  | zero =>
    simp [initialLcm, hj.ne', hp.ne_zero]
  | succ k ih =>
    rw [nextLcm, Nat.factorization_lcm (initialLcm_ne k) (Nat.succ_ne_zero k),
      Finsupp.sup_apply, le_sup_iff, ih, ← hp.pow_dvd_iff_le_factorization (Nat.succ_ne_zero k)]
    constructor
    · rintro (h | h)
      · omega
      · exact Nat.le_of_dvd (by omega) h
    · intro h
      rcases h.eq_or_lt with e | e
      · exact Or.inr (dvd_of_eq e)
      · exact Or.inl (by omega)

private lemma countBelow {n r : ℕ} (hr : r ≤ n) :
    (∑ i ∈ Icc 1 n, if i ≤ r then 1 else 0) = r := by
  rw [sum_boole, Nat.cast_id]
  have h : (Icc 1 n).filter (fun i => i ≤ r) = Icc 1 r := by
    ext i
    simp only [mem_filter, mem_Icc]
    omega
  rw [h, Nat.card_Icc]
  omega

private lemma lcmContribution {n p : ℕ} (hp : p.Prime) (i : ℕ) (hi : i ∈ Icc 1 n) :
    (initialLcm (n / i)).factorization p =
      ∑ j ∈ Icc 1 n, if i ≤ n / p ^ j then 1 else 0 := by
  obtain ⟨hi₀, hi₁⟩ := mem_Icc.mp hi
  have hpos : n / i ≠ 0 := (Nat.div_pos hi₁ hi₀).ne'
  have bound : (initialLcm (n / i)).factorization p ≤ n := by
    by_contra! h
    have hpow := (lcmExponent hp (n + 1) (by omega) (n / i)).mp h
    have hlog := (Nat.le_log_iff_pow_le hp.one_lt hpos).mpr hpow
    exact (not_lt_of_ge ((Nat.log_le_self p (n / i)).trans (Nat.div_le_self n i))) hlog
  rw [← countBelow bound]
  refine sum_congr rfl fun j hj => ?_
  have hj₀ := (mem_Icc.mp hj).1
  have hiff : j ≤ (initialLcm (n / i)).factorization p ↔ i ≤ n / p ^ j := by
    rw [lcmExponent hp j hj₀, Nat.le_div_iff_mul_le hi₀,
      Nat.le_div_iff_mul_le (pow_pos hp.pos j), mul_comm i]
  exact if_congr hiff rfl rfl

end

open MvPolynomial Set Nat

theorem putnam_2003_b3 (n : ℕ) :
    n ! = ∏ i ∈ Finset.Icc 1 n, ((List.range ⌊n / i⌋₊).map succ).foldl Nat.lcm 1 := by
  change n ! = ∏ i ∈ Finset.Icc 1 n, initialLcm (n / i)
  have hn (i : ℕ) (_ : i ∈ Finset.Icc 1 n) : initialLcm (n / i) ≠ 0 := initialLcm_ne _
  apply Nat.eq_of_factorization_eq (Nat.factorial_ne_zero _) (Finset.prod_ne_zero_iff.mpr hn)
  intro p
  by_cases hp : p.Prime
  · rw [Nat.factorization_prod_apply hn,
      Nat.factorization_factorial hp (Nat.lt_succ_of_le (Nat.log_le_self p n)),
      show Finset.Ico 1 n.succ = Finset.Icc 1 n from Finset.Ico_succ_right_eq_Icc 1 n]
    calc
      _ = ∑ j ∈ Finset.Icc 1 n, ∑ i ∈ Finset.Icc 1 n,
          if i ≤ n / p ^ j then 1 else 0 := by
        exact Finset.sum_congr rfl fun j _ => (countBelow (Nat.div_le_self n (p ^ j))).symm
      _ = _ := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun i hi => (lcmContribution hp i hi).symm
  · rw [Nat.factorization_eq_zero_of_not_prime _ hp, Nat.factorization_eq_zero_of_not_prime _ hp]
