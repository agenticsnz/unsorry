import Mathlib

open EuclideanGeometry Filter Topology Set

theorem putnam_1972_a5 (n : ℕ)
(hn : n > 1)
: ¬((n : ℤ) ∣ 2^n - 1) := by
  intro h
  have h2n : 1 ≤ 2 ^ n := Nat.one_le_pow n 2 (by norm_num)
  have hcast : ((2 ^ n - 1 : ℕ) : ℤ) = (2 : ℤ) ^ n - 1 := by
    rw [Nat.cast_sub h2n]
    push_cast
    rfl
  rw [← hcast] at h
  have hn_dvd : n ∣ 2 ^ n - 1 := Int.ofNat_dvd.mp h
  set p := n.minFac
  have hp : p.Prime := Nat.minFac_prime (by omega)
  haveI : Fact p.Prime := ⟨hp⟩
  have hp_dvd_n : p ∣ n := Nat.minFac_dvd n
  have hp_dvd : p ∣ 2 ^ n - 1 := dvd_trans hp_dvd_n hn_dvd
  have hp_ne_two : p ≠ 2 := by
    intro h2
    rw [h2] at hp_dvd
    have h2pow : 2 ∣ 2 ^ n := dvd_pow_self 2 (by omega)
    rcases hp_dvd with ⟨k, hk⟩
    rcases h2pow with ⟨m, hm⟩
    omega
  have hp_gt_two : 2 < p := by
    have := hp.two_le
    omega
  have h2_ne : (2 : ZMod p) ≠ 0 := by
    intro h0
    have hdiv : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp (by exact_mod_cast h0)
    have hle : p ≤ 2 := Nat.le_of_dvd (by norm_num) hdiv
    omega
  have h2pow_eq : (2 : ZMod p) ^ n = 1 := by
    have hz : ((2 ^ n - 1 : ℕ) : ZMod p) = 0 :=
      (ZMod.natCast_eq_zero_iff (2 ^ n - 1) p).mpr hp_dvd
    rw [Nat.cast_sub h2n] at hz
    push_cast at hz
    exact sub_eq_zero.mp hz
  set d := orderOf (2 : ZMod p)
  have hd_dvd_n : d ∣ n := orderOf_dvd_of_pow_eq_one h2pow_eq
  have hflt : (2 : ZMod p) ^ (p - 1) = 1 := ZMod.pow_card_sub_one_eq_one h2_ne
  have hd_dvd_pm1 : d ∣ p - 1 := orderOf_dvd_of_pow_eq_one hflt
  have hd_pos : 0 < d := Nat.pos_of_dvd_of_pos hd_dvd_pm1 (by omega)
  have hd_le : d ≤ p - 1 := Nat.le_of_dvd (by omega) hd_dvd_pm1
  have hd_ne_one : d ≠ 1 := by
    intro hd1
    have h21 : (2 : ZMod p) = 1 := orderOf_eq_one_iff.mp hd1
    have h10 : (1 : ZMod p) = 0 := by
      calc
        (1 : ZMod p) = 2 - 1 := by ring
        _ = 1 - 1 := by rw [h21]
        _ = 0 := by ring
    exact one_ne_zero h10
  have hp_le_d : p ≤ d := Nat.minFac_le_of_dvd (by omega : 2 ≤ d) hd_dvd_n
  omega
