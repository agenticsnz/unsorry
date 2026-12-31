import Mathlib

open Filter Topology

theorem putnam_1994_b6 (n : ℕ → ℤ)
(hn : ∀ a : ℕ, n a = 101 * a - 100 * 2 ^ a)
: ∀ a b c d : Set.Icc 0 99, (n a + n b ≡ n c + n d [ZMOD 10100]) → (({a, b} : Set (Set.Icc 0 99)) = {c, d}) := by
  intro a b c d h
  letI : Fact (Nat.Prime 101) := ⟨by decide⟩
  -- The two projections of the congruence determine the sum and product.
  rw [hn, hn, hn, hn, Int.modEq_iff_dvd] at h
  have he : (a.val+b.val)%100 = (c.val+d.val)%100 := by omega
  have sum : (2 : ZMod 101)^a.val + 2^b.val = 2^c.val + 2^d.val := by
    have hs : ((2:ℤ)^a.val + 2^b.val : ℤ) ≡ 2^c.val + 2^d.val [ZMOD 101] := by
      rw [Int.modEq_iff_dvd]
      omega
    have hs' := (ZMod.intCast_eq_intCast_iff _ _ 101).mpr hs
    push_cast at hs'
    exact hs'
  have ord : orderOf (2 : ZMod 101) = 100 := by
    have ten : (2:ZMod 101)^10 = 14 := by decide
    have fifty : (2:ZMod 101)^50 = -1 := by
      rw [show 50 = 10 * 5 by decide, pow_mul, ten]
      decide
    have hundred : (2:ZMod 101)^100 = 1 := by
      rw [show 100 = 50 * 2 by decide, pow_mul, fifty, neg_one_sq]
    apply orderOf_eq_of_pow_and_pow_div_prime (by decide) hundred
    intro p hp hd
    change p ∣ 2^2 * 5^2 at hd
    rcases hp.dvd_mul.mp hd with h2|h5
    · have e := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp (hp.dvd_of_dvd_pow h2)
      rw [e, show 100/2 = 50 by decide, fifty]
      decide
    · have e := (Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 5)).mp
        (hp.dvd_of_dvd_pow h5)
      rw [e, show 100/5 = 10*2 by decide, pow_mul, ten]
      decide
  have finite : IsOfFinOrder (2 : ZMod 101) := orderOf_ne_zero_iff.mp (by rw [ord]; decide)
  have prod : (2 : ZMod 101)^a.val * 2^b.val = 2^c.val * 2^d.val := by
    rw [← pow_add, ← pow_add, finite.pow_inj_mod, ord, he]
  have inj (x y : Set.Icc 0 99) (e : (2 : ZMod 101)^x.val = 2^y.val) : x = y := by
    have hx := x.property.2
    have hy := y.property.2
    rw [finite.pow_inj_mod, ord, Nat.mod_eq_of_lt (by omega : x.val < 100),
      Nat.mod_eq_of_lt (by omega : y.val < 100)] at e
    exact Subtype.ext e
  -- The two field elements are thus the roots of the same monic quadratic.
  have root : ((2 : ZMod 101)^a.val - 2^c.val) * (2^a.val - 2^d.val) = 0 := by
    linear_combination (2 : ZMod 101)^a.val * sum - prod
  rcases mul_eq_zero.mp root with h1|h2
  · have e := sub_eq_zero.mp h1
    rw [e] at sum
    rw [inj a c e, inj b d (add_left_cancel sum)]
  · have e := sub_eq_zero.mp h2
    rw [e, add_comm (2^c.val : ZMod 101)] at sum
    rw [inj a d e, inj b c (add_left_cancel sum), Set.pair_comm]
