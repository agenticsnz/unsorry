import Mathlib

section

open Polynomial

private noncomputable def rising80 (n : ℕ) : ℕ[X] :=
  ∏ i ∈ Finset.range n, (X + C i)

private lemma next80 (n d : ℕ) : (rising80 (n+1)).coeff (d+1) =
    (rising80 n).coeff d + (rising80 n).coeff (d+1) * n := by
  rw [rising80, Finset.prod_range_succ, mul_add, coeff_add, coeff_mul_X, coeff_mul_C]
  rfl

private lemma linear80 (n : ℕ) : (rising80 (n+1)).coeff 1 = n.factorial := by
  induction n with
  | zero => simp [rising80]
  | succ n ih =>
    have h : (rising80 (n+1)).coeff 0 = 0 := by
      unfold rising80
      rw [Finset.prod_range_succ']
      simp
    rw [next80 (n+1) 0, h, ih, Nat.factorial_succ, zero_add, mul_comm]

private lemma degree80 (n d : ℕ) (h : n < d) : (rising80 n).coeff d = 0 := by
  apply coeff_eq_zero_of_natDegree_lt
  unfold rising80
  apply lt_of_le_of_lt (natDegree_prod_le (Finset.range n) (fun i => (X + C i : ℕ[X])))
  simp only [natDegree_X_add_C, Finset.sum_const, Finset.card_range, smul_eq_mul, mul_one]
  exact h

private lemma recurrence80 (G : ℤ × ℤ → ℚ)
    (hG : ∀ d n : ℕ, d ≤ n → (d = 1 → G (d, n) = 1/(n : ℚ)) ∧
      (d > 1 → G (d, n) = (d/(n : ℚ))*∑ i ∈ Finset.Icc d n, G ((d : ℤ) - 1, (i : ℤ) - 1)))
    (n d : ℕ) (hd : 1 ≤ d) (hn : d ≤ n) :
    n.factorial * G (d,n) = (d.factorial : ℚ) * (rising80 n).coeff d := by
  induction n generalizing d with
  | zero => omega
  | succ n ih =>
    by_cases e : d = 1
    · subst d
      rw [(hG _ _ hn).1 rfl, linear80, Nat.factorial_succ]
      push_cast
      simp only [Nat.factorial_one, Nat.cast_one, one_mul]
      field_simp
    obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : d ≠ 0)
    have hk : 1 ≤ k := by omega
    let S := ∑ i ∈ Finset.Icc (k+1) n, G (((k+1 : ℕ) : ℤ) - 1, (i : ℤ) - 1)
    have old : (n.factorial : ℚ) * (k+1 : ℕ) * S =
        n * ((k+1).factorial : ℚ) * (rising80 n).coeff (k+1) := by
      by_cases kl : k + 1 ≤ n
      · have h := ih (k+1) (by omega) kl
        rw [(hG _ _ kl).2 (by omega)] at h
        change (n.factorial : ℚ) * (((k+1 : ℕ) : ℚ) / n * S) = _ at h
        have hn' : n ≠ 0 := by omega
        field_simp at h
        linarith
      · have fs : S = 0 := by simp [S, Finset.Icc_eq_empty_of_lt (not_le.mp kl)]
        rw [fs, degree80 n _ (not_le.mp kl)]
        simp
    have prev := ih k hk (by omega)
    rw [(hG _ _ hn).2 (by omega), Finset.sum_Icc_succ_top hn, next80]
    change ((n+1).factorial : ℚ) * (((k+1 : ℕ) : ℚ) / (n+1 : ℕ) *
      (S + G (((k+1 : ℕ) : ℤ) - 1, ((n+1 : ℕ) : ℤ) - 1))) = _
    rw [Nat.factorial_succ, Nat.factorial_succ]
    rw [Nat.factorial_succ] at old
    push_cast at old ⊢
    rw [add_sub_cancel_right, add_sub_cancel_right]
    rw [mul_comm ((n : ℚ) + 1), mul_assoc, ← mul_assoc ((n : ℚ) + 1),
      mul_div_cancel₀ _ (by positivity)]
    linear_combination old + (k + 1 : ℚ) * prev

-- In characteristic p the linear factors exhaust the whole field.
private lemma reduce80 (p : ℕ) [Fact p.Prime] :
    (rising80 p).map (Nat.castRingHom (ZMod p)) = (X ^ p - X : (ZMod p)[X]) := by
  have hp : 1 < p := (Fact.out : p.Prime).one_lt
  have hroots : (X ^ p - X : (ZMod p)[X]).roots = Finset.univ.val := by
    simpa [ZMod.card] using FiniteField.roots_X_pow_card_sub_X (ZMod p)
  have hs : (X ^ p - X : (ZMod p)[X]).Splits := by
    rw [splits_iff_card_roots, hroots, Finset.card_val, Finset.card_univ, ZMod.card,
      FiniteField.X_pow_card_sub_X_natDegree_eq _ hp]
  have hm : (X ^ p - X : (ZMod p)[X]).Monic := by
    exact monic_X_pow_sub (by rw [degree_X]; exact_mod_cast hp)
  rw [hs.eq_prod_roots_of_monic hm, hroots, rising80, Polynomial.map_prod]
  change _ = ∏ x : ZMod p, (X - C x)
  refine Finset.prod_bij (fun i _ => -(i : ZMod p)) (by simp) ?_ ?_ ?_
  · intro a ha b hb he
    have := congrArg ZMod.val (neg_injective he)
    rwa [ZMod.val_natCast_of_lt (Finset.mem_range.mp ha),
      ZMod.val_natCast_of_lt (Finset.mem_range.mp hb)] at this
  · intro b _
    exact ⟨(-b).val, Finset.mem_range.mpr (ZMod.val_lt _), by simp⟩
  · intro a _
    simp

private lemma denom80 (m n : ℕ) : ((m : ℚ) / n).den ∣ n := by
  have hd := Rat.den_dvd (m : ℤ) n
  rw [Rat.divInt_eq_div] at hd
  push_cast at hd
  exact_mod_cast hd

end

open Set

theorem putnam_1980_b6 (G : ℤ × ℤ → ℚ)
(hG : ∀ d n : ℕ, d ≤ n → (d = 1 → G (d, n) = 1/(n : ℚ)) ∧ (d > 1 → G (d, n) = (d/(n : ℚ))*∑ i ∈ Finset.Icc d n, G ((d : ℤ) - 1, (i : ℤ) - 1)))
: ∀ d p : ℕ, 1 < d ∧ d ≤ p ∧ Prime p → ¬p ∣ (G (d, p)).den := by
  rintro d p ⟨hd, hdp, hp⟩
  have prime := Nat.prime_iff.mpr hp
  letI : Fact p.Prime := ⟨prime⟩
  have formula := recurrence80 G hG p d (by omega) hdp
  have divis : p ∣ d.factorial * (rising80 p).coeff d := by
    rcases hdp.eq_or_lt with rfl | hlt
    · exact dvd_mul_of_dvd_left (prime.dvd_factorial.mpr le_rfl) _
    apply dvd_mul_of_dvd_right
    rw [← ZMod.natCast_eq_zero_iff]
    have h := congrArg (fun P => Polynomial.coeff P d) (reduce80 p)
    simp [Polynomial.coeff_map, Polynomial.coeff_sub, Polynomial.coeff_X_pow, hlt.ne,
      Polynomial.coeff_X, show 1 ≠ d by omega] at h
    exact h
  obtain ⟨q, hq⟩ := divis
  have hfac : p.factorial = p * (p-1).factorial := by
    conv_lhs => rw [← Nat.sub_add_cancel prime.pos, Nat.factorial_succ]
    rw [Nat.sub_add_cancel prime.pos]
  have heq : G (d,p) = (q : ℚ) / (p-1).factorial := by
    rw [hfac, ← Nat.cast_mul, hq] at formula
    push_cast at formula
    have hn : p ≠ 0 := prime.ne_zero
    rw [eq_div_iff (by positivity)]
    exact mul_left_cancel₀ (by positivity : (p : ℚ) ≠ 0) (by linarith)
  rw [heq]
  intro h
  have := prime.dvd_factorial.mp (h.trans (denom80 q _))
  have := prime.pos
  omega
