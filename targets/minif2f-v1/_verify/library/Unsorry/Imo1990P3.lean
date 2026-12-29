import Mathlib

open BigOperators Real Nat Topology Rat

private lemma minFac_dvd_succ_of_odd_power (n a : ℕ) (hn : 2 ≤ n)
    (ho : Odd n) (hd : n ∣ a ^ n + 1) : n.minFac ∣ a + 1 := by
  let p := n.minFac
  have hp : Nat.Prime p := Nat.minFac_prime (by omega)
  letI : Fact p.Prime := ⟨hp⟩
  have h0 : ((a ^ n + 1 : ℕ) : ZMod p) = 0 :=
    (ZMod.natCast_eq_zero_iff _ _).mpr ((Nat.minFac_dvd n).trans hd)
  push_cast at h0
  have he : (-(a : ZMod p)) ^ n = 1 := by
    rw [ho.neg_pow, eq_neg_of_add_eq_zero_left h0, neg_neg]
  have hz : -(a : ZMod p) ≠ 0 := by
    intro hz
    rw [hz, zero_pow (by omega : n ≠ 0)] at he
    exact zero_ne_one he
  have hc : Nat.Coprime n (p - 1) := by
    have h2 := hp.two_le
    exact Nat.coprime_of_lt_minFac (by omega) (show p - 1 < p by omega)
  have hi : -(a : ZMod p) = 1 :=
    orderOf_eq_one_iff.mp (Nat.eq_one_of_dvd_coprimes hc
      (orderOf_dvd_of_pow_eq_one he) (ZMod.orderOf_dvd_card_sub_one hz))
  apply (ZMod.natCast_eq_zero_iff _ p).mp
  rw [Nat.cast_add, Nat.cast_one, ← hi, add_neg_cancel]

private lemma nine_not_dvd_imo1990 (n : ℕ) (ho : Odd n)
    (hd : n ^ 2 ∣ 2 ^ n + 1) : ¬9 ∣ n := by
  letI : Fact (Nat.Prime 3) := ⟨Nat.prime_three⟩
  have he := padicValNat.pow_add_pow (p := 3) (x := 2) (y := 1)
    (by decide) (by decide) (by decide) ho
  rw [one_pow, show 2 + 1 = 3 by rfl, padicValNat.self (by decide)] at he
  have hl : padicValNat 3 (n ^ 2) ≤ padicValNat 3 (2 ^ n + 1) :=
    (padicValNat_dvd_iff_le (by positivity)).mp (pow_padicValNat_dvd.trans hd)
  rw [padicValNat.pow _ ho.pos.ne', he] at hl
  intro h9
  have h2 : 2 ≤ padicValNat 3 n :=
    (padicValNat_dvd_iff_le ho.pos.ne').mp h9
  omega

theorem imo_1990_p3 (n : ℕ) (h₀ : 2 ≤ n) (h₁ : n ^ 2 ∣ 2 ^ n + 1) : n = 3 := by
  have hd : n ∣ 2 ^ n + 1 := (dvd_pow_self n (by decide : 2 ≠ 0)).trans h₁
  have ho : Odd n := by
    rw [Nat.odd_iff]
    by_contra h
    have h₂ : 2 ∣ n := by omega
    have hsum := h₂.trans hd
    have heven := dvd_pow_self (2 : ℕ) (by omega : n ≠ 0)
    omega
  have h9 := nine_not_dvd_imo1990 n ho h₁
  have h3 : 3 ∣ n := by
    have hp := Nat.minFac_prime (show n ≠ 1 by omega)
    have hmin := minFac_dvd_succ_of_odd_power n 2 h₀ ho hd
    have he := (Nat.dvd_prime Nat.prime_three).mp hmin
    rw [← he.resolve_left hp.ne_one]
    exact Nat.minFac_dvd n
  obtain ⟨k, hk⟩ := h3
  have hkpos : 1 ≤ k := by omega
  by_cases he : k = 1
  · omega
  have hk₂ : 2 ≤ k := by omega
  have hodd : Odd k := (Nat.odd_mul.mp (hk ▸ ho : Odd (3 * k))).2
  have hkd : k ∣ 8 ^ k + 1 := by
    rw [hk, pow_mul] at hd
    exact (dvd_mul_left k 3).trans hd
  have hp := Nat.minFac_prime he
  have hmin : k.minFac ∣ 3 ^ 2 := minFac_dvd_succ_of_odd_power k 8 hk₂ hodd hkd
  have hp3 := hp.dvd_of_dvd_pow hmin
  have hke : k.minFac = 3 := ((Nat.dvd_prime Nat.prime_three).mp hp3).resolve_left hp.ne_one
  have h3k := Nat.minFac_dvd k
  rw [hke] at h3k
  omega
