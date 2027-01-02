import Mathlib

open Filter Topology Bornology Set Polynomial

theorem putnam_1997_b4 (a : ℕ → ℕ → ℤ)
    (ha : ∀ m n, a m n = coeff ((1 + X + X ^ 2) ^ m) n)
    (k : ℕ) :
    (∑ i ∈ Finset.Iic ⌊2 * (k : ℚ) / 3⌋₊, (-1) ^ i * a (k - i) i) ∈ Icc 0 1 := by
  let P : Polynomial ℤ := 1 + X + X^2
  let q := X * (-P)
  let G := ∑ m ∈ Finset.range (k+1), q^m
  let R := G + G * X^2
  -- The finite geometric sum is enough to determine all coefficients through k.
  have identity : R + R * X = 1 - q^(k+1) := by
    calc
      _ = G * (1-q) := by unfold R q P; ring
      _ = _ := geom_sum_mul_neg q (k+1)
  have rel (n : ℕ) (hn : n ≤ k) :
      R.coeff n + (R * X).coeff n = (1 : Polynomial ℤ).coeff n := by
    have van : (q^(k+1)).coeff n = 0 := by
      unfold q
      rw [mul_pow, coeff_X_pow_mul', if_neg (by omega)]
    simpa only [coeff_add, coeff_sub, van, sub_zero] using
      congrArg (fun r : Polynomial ℤ => r.coeff n) identity
  have rc (n : ℕ) (hn : n ≤ k) : R.coeff n = (-1 : ℤ)^n := by
    induction n with
    | zero => simpa using rel 0 hn
    | succ n ih =>
      have eq := rel (n+1) hn
      rw [coeff_mul_X, coeff_one, if_neg (by omega)] at eq
      rw [pow_succ]
      linarith [ih (by omega)]
  have bound (n : ℕ) (hn : n ≤ k) : (-1 : ℤ)^n * G.coeff n ∈ Icc 0 1 := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      have h := rc n hn
      unfold R at h
      rw [coeff_add, coeff_mul_X_pow'] at h
      have hs : ((-1 : ℤ)^n)^2 = 1 := by rw [← pow_mul, mul_comm, pow_mul]; simp
      split_ifs at h with h2
      · have hh := ih (n-2) (by omega) (by omega)
        have he : (-1 : ℤ)^(n-2) = (-1 : ℤ)^n := by
          conv => rhs; rw [show n = n-2+2 by omega, pow_add]
          norm_num
        rw [he, mem_Icc] at hh
        have eq := congrArg (fun t : ℤ => (-1 : ℤ)^n * t) h
        constructor <;> nlinarith [hh.1, hh.2]
      · rw [add_zero] at h
        rw [h, ← sq, hs]
        exact ⟨zero_le_one, le_rfl⟩
  have cutoff (i : ℕ) : i ∈ Finset.Iic ⌊2 * (k : ℚ) / 3⌋₊ ↔ i * 3 ≤ 2 * k := by
    rw [Finset.mem_Iic, Nat.le_floor_iff (by positivity), le_div_iff₀ (by norm_num)]
    norm_cast
  have sub : Finset.Iic ⌊2 * (k : ℚ) / 3⌋₊ ⊆ Finset.range (k+1) := by
    intro i hi
    rw [cutoff] at hi
    exact Finset.mem_range.mpr (by omega)
  have trunc : (∑ i ∈ Finset.Iic ⌊2 * (k : ℚ) / 3⌋₊, (-1)^i * a (k-i) i) =
      ∑ i ∈ Finset.range (k+1), (-1)^i * a (k-i) i := by
    apply Finset.sum_subset sub
    intro i hi ho
    rw [cutoff] at ho
    rw [Finset.mem_range] at hi
    have hd : P.natDegree ≤ 2 := by unfold P; compute_degree!
    have hv : (P^(k-i)).natDegree < i := by
      rw [natDegree_pow]
      exact (Nat.mul_le_mul_left _ hd).trans_lt (by omega)
    rw [ha]
    exact mul_eq_zero_of_right _ (coeff_eq_zero_of_natDegree_lt hv)
  have extract : (-1 : ℤ)^k * G.coeff k =
      ∑ i ∈ Finset.range (k+1), (-1)^i * a (k-i) i := by
    unfold G
    rw [finset_sum_coeff, Finset.mul_sum, ← Finset.sum_range_reflect]
    refine Finset.sum_congr rfl fun i hi => ?_
    have hi' : i ≤ k := by simpa using hi
    have hc : (-P)^(k-i) = C ((-1 : ℤ)^(k-i)) * P^(k-i) := by
      rw [map_pow, ← mul_pow]
      simp
    have sign : (-1 : ℤ)^k * (-1)^(k-i) = (-1)^i := by
      rw [← pow_add, show k+(k-i) = i+2*(k-i) by omega, pow_add, pow_mul]
      simp
    unfold q
    rw [Nat.add_sub_cancel, mul_pow, coeff_X_pow_mul', if_pos (Nat.sub_le _ _),
      Nat.sub_sub_self hi', hc, coeff_C_mul, ← mul_assoc, sign, ha]
  rw [trunc, ← extract]
  exact bound k le_rfl
