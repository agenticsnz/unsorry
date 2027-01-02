import Mathlib

open MvPolynomial Real Nat Filter Topology

theorem putnam_1987_b6 (p : ℕ)
    (F : Type*) [Field F] [Fintype F]
    (S : Set F)
    (hp : Odd p ∧ Nat.Prime p)
    (Fcard : Fintype.card F = p ^ 2)
    (Snz : ∀ x ∈ S, x ≠ 0)
    (Scard : S.ncard = ((p : ℤ) ^ 2 - 1) / 2)
    (hS : ∀ a : F, a ≠ 0 → Xor' (a ∈ S) (-a ∈ S)) :
    (Even ((S ∩ {x | ∃ a ∈ S, x = 2 * a}).ncard)) := by
  classical
  haveI : Fact p.Prime := ⟨hp.2⟩
  haveI : CharP F p := charP_of_card_eq_prime_pow Fcard
  have h2 : (2:F) ≠ 0 := by
    have hlt : 2 < p := by
      obtain ⟨k, hk⟩ := hp.1
      have := hp.2.two_le
      omega
    have h := (CharP.cast_eq_zero_iff F p 2).not.mpr
      (Nat.not_dvd_of_pos_of_lt (by decide) hlt)
    simpa using h
  have hm : (-1:F) ≠ 1 := by
    intro e
    apply h2
    calc
      (2:F) = -1 + 1 := by rw [e, one_add_one_eq_two]
      _ = 0 := neg_add_cancel _
  let T := S.toFinset
  have mem (x) : x ∈ T ↔ x ∈ S := Set.mem_toFinset
  -- The exponent is divisible by p-1, and Frobenius fixes -2.
  have hpw : (-2:F) ^ T.card = 1 := by
    have pt : 1 ≤ p := hp.2.one_lt.le
    have hs : T.card = (p-1)*((p+1)/2) := by
      rw [Set.ncard_eq_toFinset_card'] at Scard
      obtain ⟨k, hk⟩ := hp.1
      have eh : p + 1 = 2*(k+1) := by omega
      have e : (p:ℤ)^2 - 1 = 2*((p:ℤ)-1)*(k+1) := by
        rw [hk]
        push_cast
        ring
      rw [e] at Scard
      rw [eh, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
      change (T.card:ℤ) = _ at Scard
      have ed : (T.card:ℤ) = ((p:ℤ)-1)*(k+1) := by
        rw [mul_assoc] at Scard
        omega
      zify [pt]
      exact ed
    have fixed : (-2:F)^p = -2 := by
      change frobenius F p (-2) = -2
      rw [map_neg, ← one_add_one_eq_two, map_add, map_one]
    have hpow : (-2:F)^(p-1) = 1 := by
      apply mul_right_cancel₀ (neg_ne_zero.mpr h2)
      rw [← pow_succ, Nat.sub_add_cancel pt, fixed, one_mul]
    rw [hs, pow_mul, hpow, one_pow]
  let f (x : F) := if 2*x ∈ S then 2*x else -(2*x)
  have nope (x : F) (hx : x ∈ S) : -x ∉ S := by
    rcases hS x (Snz x hx) with h | h
    · exact h.2
    · exact (h.2 hx).elim
  have maps (x : F) (hx : x ∈ T) : f x ∈ T := by
    rw [mem]
    unfold f
    split_ifs with h
    · exact h
    · rcases hS (2*x) (mul_ne_zero h2 (Snz x ((mem _).mp hx))) with g | g
      · exact (h g.1).elim
      · exact g.1
  have inj : Set.InjOn f T := by
    intro x hx y hy e
    have hx' := (mem x).mp hx
    have hy' := (mem y).mp hy
    unfold f at e
    split_ifs at e
    · exact mul_left_cancel₀ h2 e
    · rw [← mul_neg] at e
      exact (nope y hy' ((mul_left_cancel₀ h2 e) ▸ hx')).elim
    · rw [← mul_neg] at e
      exact (nope x hx' ((mul_left_cancel₀ h2 e).symm ▸ hy')).elim
    · exact mul_left_cancel₀ h2 (neg_inj.mp e)
  have perm : T.image f = T := by
    refine Finset.eq_of_subset_of_card_le ?_ (Finset.card_image_of_injOn inj).ge
    exact Finset.image_subset_iff.mpr maps
  let U := T.filter fun x => 2*x ∈ S
  have Ucard : (S ∩ {x | ∃ a ∈ S, x = 2*a}).ncard = U.card := by
    have e : S ∩ {x | ∃ a ∈ S, x = 2*a} = (↑(U.image (fun x => 2*x)) : Set F) := by
      ext x
      simp only [Set.mem_inter_iff, Set.mem_setOf_eq, Finset.mem_coe,
        Finset.mem_image, U, Finset.mem_filter, mem]
      constructor
      · rintro ⟨hx, a, ha, rfl⟩
        exact ⟨a, ⟨ha, hx⟩, rfl⟩
      · rintro ⟨a, ⟨ha, h⟩, rfl⟩
        exact ⟨h, a, ha, rfl⟩
    rw [e, Set.ncard_coe_finset, Finset.card_image_of_injective _ (mul_right_injective₀ h2)]
  -- Product preservation measures the parity of the signs relative to -2.
  have nz : ∏ x ∈ T, x ≠ (0:F) :=
    Finset.prod_ne_zero_iff.mpr fun x hx => Snz x ((mem x).mp hx)
  have sign (x : F) : f x = (if 2*x ∈ S then -1 else 1) * ((-2)*x) := by
    unfold f
    split_ifs <;> ring
  have prod : ∏ x ∈ T, f x = ∏ x ∈ T, x := by
    calc
      _ = ∏ x ∈ T.image f, x := (Finset.prod_image (f := id) inj).symm
      _ = _ := by rw [perm]
  simp_rw [sign] at prod
  rw [Finset.prod_mul_distrib, ← Finset.prod_filter, Finset.prod_const,
    Finset.prod_mul_distrib, Finset.prod_const, hpw, one_mul] at prod
  rw [Ucard, ← neg_one_pow_eq_one_iff_even hm]
  exact mul_right_cancel₀ nz (prod.trans (one_mul _).symm)
