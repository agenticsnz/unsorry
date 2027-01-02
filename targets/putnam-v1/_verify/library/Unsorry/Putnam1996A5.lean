import Mathlib

open Function

theorem putnam_1996_a5 (p : ℕ)
(hpprime : Prime p)
(hpge3 : p > 3)
(k : ℕ)
(hk : k = Nat.floor (2*p/(3 : ℚ)))
: p^2 ∣ ∑ i ∈ Finset.Icc 1 k, Nat.choose p i := by
  have hp := Nat.prime_iff.mpr hpprime
  letI : Fact p.Prime := ⟨hp⟩
  have hp3 : ¬3 ∣ p := by
    intro h
    rcases (Nat.dvd_prime hp).mp h with h | h <;> omega
  have kval : k = 2*p/3 := by
    rw [hk]
    have h := Nat.floor_div_natCast ((↑(2*p : ℕ)) : ℚ) 3
    rw [Nat.floor_natCast] at h
    simpa using h
  have kp : k < p := by omega
  have split : k + k/2 + 1 = p := by
    rcases (by omega : p = 3*(p/3)+1 ∨ p = 3*(p/3)+2) with h | h
    · have : k = 2*(p/3) := by omega
      omega
    · have : k = 2*(p/3)+1 := by omega
      omega
  have nz (i : ℕ) (hi : 0 < i) (hl : i < p) : (i : ZMod p) ≠ 0 := by
    rw [Ne, ZMod.natCast_eq_zero_iff]
    exact fun h => hl.not_ge (Nat.le_of_dvd hi h)
  have two : (2 : ZMod p) ≠ 0 := by simpa using nz 2 (by decide) (by omega)
  let b (i : ℕ) := p.choose i / p
  have exactDiv (i : ℕ) (hi : 0 < i) (hl : i < p) : p * b i = p.choose i :=
    Nat.mul_div_cancel' (hp.dvd_choose_self hi.ne' hl)
  have pascal (i : ℕ) (hi : i < p) :
      ((p-1).choose i : ZMod p) = (-1)^i := by
    induction i with
    | zero => simp
    | succ i ih =>
      have h := (ZMod.natCast_eq_zero_iff (p.choose (i+1)) p).mpr
        (hp.dvd_choose_self (by omega) hi)
      have he : p.choose (i+1) = (p-1).choose i + (p-1).choose (i+1) := by
        simpa [Nat.sub_add_cancel hp.pos] using Nat.choose_succ_succ' (p-1) i
      rw [he, Nat.cast_add, ih (by omega)] at h
      rw [pow_succ, mul_neg_one]
      rw [add_comm] at h
      exact eq_neg_of_add_eq_zero_left h
  let term (i : ℕ) : ZMod p := if Even i then -(i : ZMod p)⁻¹ else (i : ZMod p)⁻¹
  have modB (i : ℕ) (hi : i ∈ Finset.Icc 1 k) : (b i : ZMod p) = term i := by
    obtain ⟨hi,hik⟩ := Finset.mem_Icc.mp hi
    obtain _ | j := i
    · omega
    have hj : j+1 < p := by omega
    have aux : p * (p-1).choose j = p.choose (j+1) * (j+1) := by
      simpa [Nat.sub_add_cancel hp.pos] using Nat.add_one_mul_choose_eq (p-1) j
    rw [← exactDiv (j+1) hi hj, mul_assoc] at aux
    have he := Nat.eq_of_mul_eq_mul_left hp.pos aux
    have h : (b (j+1) : ZMod p) * (↑(j+1 : ℕ) : ZMod p) = (-1)^j := by
      rw [← Nat.cast_mul, ← he, pascal j (by omega)]
    apply mul_right_cancel₀ (nz (j+1) hi hj)
    rw [h]
    unfold term
    have hz := nz (j+1) hi hj
    rcases Nat.even_or_odd j with h | h
    · rw [if_neg (by rw [Nat.even_add_one]; exact not_not.mpr h), h.neg_one_pow, inv_mul_cancel₀ hz]
    · rw [if_pos (by rw [Nat.even_add_one]; rw [Nat.even_iff]; obtain ⟨r, hr⟩ := h; omega), h.neg_one_pow, neg_mul, inv_mul_cancel₀ hz]
  let H (n : ℕ) : ZMod p := ∑ i ∈ Finset.Icc 1 n, (i : ZMod p)⁻¹
  have nextH (n : ℕ) : H (n+1) = H n + (↑(n+1 : ℕ) : ZMod p)⁻¹ :=
    Finset.sum_Icc_succ_top (by omega : 1 ≤ n+1) _
  -- Subtract the even terms twice to convert to an alternating sum.
  have alt (n : ℕ) : (∑ i ∈ Finset.Icc 1 n, term i) = H n - H (n/2) := by
    induction n with
    | zero => simp [H]
    | succ n ih =>
      rw [Finset.sum_Icc_succ_top (by omega : 1 ≤ n+1),ih,nextH]
      unfold term
      split_ifs with h
      · obtain ⟨r,hr⟩ := h
        have hh : n.succ/2 = n/2+1 := by omega
        rw [hh, nextH (n/2), show n+1 = 2*(n/2+1) by omega, Nat.cast_mul, Nat.cast_two,
          mul_inv_rev, ← one_div (2 : ZMod p)]
        have hb : (1 : ZMod p)/2 + 1/2 = 1 := by rw [← add_div, one_add_one_eq_two, div_self two]
        linear_combination -(↑(n/2 + 1 : ℕ) : ZMod p)⁻¹ * hb
      · rw [Nat.even_iff] at h
        rw [show n.succ / 2 = n/2 by omega]
        ring
  -- Reflection i -> p-i pairs the remaining reciprocal terms.
  let J := Finset.Ico (k/2+1) (k+1)
  have cancel : (∑ i ∈ J, (i : ZMod p)⁻¹) = 0 := by
    have reflectSum := Finset.sum_Ico_reflect (fun i => (i : ZMod p)⁻¹) (k/2+1)
      (by omega : k+1 ≤ p+1)
    rw [show p+1-(k+1) = k/2+1 by omega, show p+1-(k/2+1) = k+1 by omega] at reflectSum
    have e : (∑ i ∈ J, (i : ZMod p)⁻¹) = -∑ i ∈ J, (i : ZMod p)⁻¹ := by
      rw [← Finset.sum_neg_distrib]
      refine reflectSum.symm.trans (Finset.sum_congr rfl fun i hi => ?_)
      have hi' := (Finset.mem_Ico.mp hi).2
      dsimp only
      rw [Nat.cast_sub (show i ≤ p by omega), ZMod.natCast_self, zero_sub, inv_neg]
    exact (mul_eq_zero.mp (by rw [two_mul]; exact eq_neg_iff_add_eq_zero.mp e :
      (2 : ZMod p) * (∑ i ∈ J, (i : ZMod p)⁻¹) = 0)).resolve_left two
  have total : p ∣ ∑ i ∈ Finset.Icc 1 k, b i := by
    rw [← ZMod.natCast_eq_zero_iff, Nat.cast_sum, Finset.sum_congr rfl modB, alt]
    unfold H
    rw [← Finset.Ico_add_one_right_eq_Icc, ← Finset.Ico_add_one_right_eq_Icc,
      ← Finset.sum_Ico_consecutive _ (by omega : 1 ≤ k/2+1) (by omega : k/2+1 ≤ k+1)]
    exact (add_sub_cancel_left _ _).trans cancel
  rw [show (∑ i ∈ Finset.Icc 1 k, p.choose i) = p * ∑ i ∈ Finset.Icc 1 k, b i by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i hi =>
      (exactDiv i (Finset.mem_Icc.mp hi).1 ((Finset.mem_Icc.mp hi).2.trans_lt kp)).symm]
  rw [sq]
  exact mul_dvd_mul dvd_rfl total
