import Mathlib

private lemma weightedGeometricIdentity {K : Type*} [Field K] (x : K) (m : ℕ) :
    (∑ i ∈ Finset.range m, ((i : K) + 1) * x ^ i) * (1 - x) =
      (∑ i ∈ Finset.range m, x ^ i) - (m : K) * x ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, Finset.sum_range_succ, add_mul, ih, Nat.cast_succ, pow_succ]
    ring

private lemma weightedGeometricAtOne {K : Type*} [Field K] (m : ℕ) :
    (∑ i ∈ Finset.range m, ((i : K) + 1)) * 2 = (m : K) * (m + 1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, add_mul, ih, Nat.cast_succ]
    ring

private lemma weightedGeometricValue {p : ℕ} [Fact p.Prime] (hp : 2 < p) (x : ZMod p) :
    (∑ i ∈ Finset.range (p - 1), ((i : ZMod p) + 1) * x ^ i) = (1 - x)⁻¹ := by
  have hex : (∑ i ∈ Finset.range p, ((i : ZMod p) + 1) * x ^ i) =
      ∑ i ∈ Finset.range (p - 1), ((i : ZMod p) + 1) * x ^ i := by
    have hc : ((p - 1 : ℕ) : ZMod p) + 1 = 0 := by
      rw [Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one, sub_add_cancel, ZMod.natCast_self]
    conv_lhs => arg 1; rw [← Nat.sub_add_cancel (by omega : 1 ≤ p)]
    rw [Finset.sum_range_succ, hc, zero_mul, add_zero]
  rw [← hex]
  by_cases hx : x = 1
  · subst x
    simp only [one_pow, mul_one, sub_self, inv_zero]
    have h₂ : (2 : ZMod p) ≠ 0 := by
      have hv := ZMod.val_natCast_of_lt hp
      norm_num at hv
      intro h
      rw [h, ZMod.val_zero] at hv
      contradiction
    have h := weightedGeometricAtOne (K := ZMod p) p
    rw [ZMod.natCast_self, zero_mul] at h
    exact (mul_eq_zero.mp h).resolve_right h₂
  · have hsum : (∑ i ∈ Finset.range p, x ^ i) = 1 := by
      apply mul_right_cancel₀ (sub_ne_zero.mpr hx)
      rw [geom_sum_mul, ZMod.pow_card, one_mul]
    apply eq_inv_of_mul_eq_one_left
    rw [weightedGeometricIdentity, ZMod.natCast_self, zero_mul, sub_zero, hsum]

theorem putnam_1983_a3 (p : ℕ)
(F : ℕ → ℕ)
(poddprime : Odd p ∧ p.Prime)
(hF : ∀ n : ℕ, F n = ∑ i ∈ Finset.range (p - 1), (i + 1) * n ^ i)
: ∀ a ∈ Finset.Icc 1 p, ∀ b ∈ Finset.Icc 1 p, a ≠ b → ¬(F a ≡ F b [MOD p]) := by
  letI : Fact p.Prime := ⟨poddprime.2⟩
  have hp : 2 < p := by
    have h := poddprime.2.two_le
    obtain ⟨k, hk⟩ := poddprime.1
    omega
  have h (a : ℕ) : (F a : ZMod p) = (1 - (a : ZMod p))⁻¹ := by
    rw [hF]
    push_cast
    exact weightedGeometricValue hp _
  intro a ha b hb hab he
  have eq := (ZMod.natCast_eq_natCast_iff (F a) (F b) p).mpr he
  rw [h a, h b] at eq
  have heq : (a : ZMod p) = b := sub_right_injective (inv_injective eq)
  obtain ⟨ha₁, ha₂⟩ := Finset.mem_Icc.mp ha
  obtain ⟨hb₁, hb₂⟩ := Finset.mem_Icc.mp hb
  have hd : ((a - 1 : ℕ) : ZMod p) = ((b - 1 : ℕ) : ZMod p) := by
    rw [Nat.cast_sub ha₁, Nat.cast_sub hb₁, heq]
  have hv := congrArg ZMod.val hd
  rw [ZMod.val_natCast_of_lt (by omega : a - 1 < p),
    ZMod.val_natCast_of_lt (by omega : b - 1 < p)] at hv
  omega
