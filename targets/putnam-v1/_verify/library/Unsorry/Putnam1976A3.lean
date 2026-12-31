import Mathlib

abbrev putnam_1976_a3_solution : Set (ℕ × ℕ × ℕ × ℕ) := {(3, 2, 2, 3), (2, 3, 3, 2)}

theorem putnam_1976_a3 : {(p, r, q, s) : ℕ × ℕ × ℕ × ℕ | Nat.Prime p ∧ Nat.Prime q ∧ r > 1 ∧ s > 1 ∧ |(p^r : ℤ) - q^s| = 1} = putnam_1976_a3_solution := by
  -- An odd integral divisor of a power of two is a unit.
  have unit (s : ℕ) (x : ℤ) (odd : x % 2 = 1) (hd : x ∣ (2:ℤ)^s) : x = 1 ∨ x = -1 := by
    rw [← Int.natAbs_dvd_natAbs, Int.natAbs_pow] at hd
    change x.natAbs ∣ 2^s at hd
    obtain ⟨i,_,h⟩ := (Nat.dvd_prime_pow Nat.prime_two).mp hd
    cases i with
    | zero => rw [pow_zero] at h; omega
    | succ i =>
      have : 2 ∣ x.natAbs := by rw [h]; exact dvd_pow_self _ (by omega)
      omega
  have primeOdd (p : ℕ) (hp : Nat.Prime p) (h : p ≠ 2) : Odd (p : ℤ) := by
    exact_mod_cast hp.odd_of_ne_two h
  have solve (p r s : ℕ) (hp : Nat.Prime p) (hr : r > 1) (hs : s > 1)
      (h : |(p:ℤ)^r - 2^s| = 1) : p = 3 ∧ r = 2 ∧ s = 3 := by
    have e := (abs_eq (by decide : (0:ℤ) ≤ 1)).mp h
    have four : (4:ℤ) ∣ 2^s := by
      exact pow_dvd_pow (2:ℤ) (show 2 ≤ s by omega)
    have pne : p ≠ 2 := by
      rintro rfl
      have : (4:ℤ) ∣ (↑(2:ℕ):ℤ)^r := by
        exact pow_dvd_pow (2:ℤ) (show 2 ≤ r by omega)
      omega
    have pp := primeOdd p hp pne
    have p3 : (3:ℤ) ≤ p := by have := hp.two_le; omega
    have low : (p:ℤ)^2 ≤ (p:ℤ)^r := pow_le_pow_right₀ (by omega) (by omega)
    rcases Nat.even_or_odd r with even | odd
    · obtain ⟨k,hk⟩ := even
      let t := (p:ℤ)^k
      have tsq : t^2 = (p:ℤ)^r := by rw [hk, pow_add]; exact sq t
      have t3 : 3 ≤ t := by
        have ht : 0 ≤ t := by unfold t; positivity
        nlinarith
      have ot : Odd t := pp.pow
      have mod4 : 4 ∣ t^2 - 1 := by
        obtain ⟨a,ha⟩ := ot
        exact ⟨a^2+a, by rw [ha]; ring⟩
      have prod : (t-1)*(t+1) = 2^s := by
        have : t^2-1 = 2^s := by omega
        linarith
      have tval : t = 3 := by
        rw [Int.odd_iff] at ot
        by_cases rem : t%4 = 3
        · have hd : (t-1)/2 ∣ (2:ℤ)^s := by
            rw [← prod]
            exact dvd_mul_of_dvd_left ⟨2, by omega⟩ _
          have := unit s ((t-1)/2) (by omega) hd
          omega
        · have hd : (t+1)/2 ∣ (2:ℤ)^s := by
            rw [← prod]
            exact dvd_mul_of_dvd_right ⟨2, by omega⟩ _
          have := unit s ((t+1)/2) (by omega) hd
          omega
      rw [tval] at tsq prod
      have pv : p = 3 := by
        by_contra he
        have : (4:ℤ) ≤ p := by omega
        nlinarith
      refine ⟨pv, (pow_right_strictMono₀ (by omega : (1:ℤ) < p)).injective ?_,
        (pow_right_strictMono₀ (by decide : (1:ℤ) < 2)).injective ?_⟩
      · rw [← tsq, pv]
        norm_num
      · norm_num at prod ⊢
        exact prod.symm
    · -- For an odd exponent the geometric quotient is odd and too large to be a unit.
      let w := (p:ℤ)^r - 2^s
      change w = 1 ∨ w = -1 at e
      have wp : w^r = w := by
        rcases e with e|e
        · rw [e, one_pow]
        · rw [e, odd.neg_one_pow]
      let z := ∑ i ∈ Finset.range r, (p:ℤ)^i * w^(r-1-i)
      have prod : z * ((p:ℤ)-w) = 2^s := by
        unfold z
        rw [geom_sum₂_mul, wp]
        unfold w
        ring
      have wz : (w : ZMod 2) = 1 := by
        rcases e with e|e <;> rw [e] <;> decide
      have oz : Odd z := by
        rw [← ZMod.intCast_eq_one_iff_odd]
        unfold z
        push_cast
        simp [wz, (hp.odd_of_ne_two pne).natCast_zmod_two, odd.natCast_zmod_two]
      have zu := unit s z (Int.odd_iff.mp oz) ⟨_,prod.symm⟩
      have eq : w = (p:ℤ)^r - 2^s := rfl
      rcases zu with h|h <;> rcases e with he|he <;> rw [h] at prod <;> nlinarith
  ext ⟨p,r,q,s⟩
  simp only [Set.mem_setOf_eq, putnam_1976_a3_solution, Set.mem_insert_iff,
    Set.mem_singleton_iff, Prod.mk.injEq]
  constructor
  · rintro ⟨hp,hq,hr,hs,h⟩
    by_cases eq : q = 2
    · subst q
      norm_num only [Nat.cast_ofNat] at h
      obtain ⟨rfl,rfl,rfl⟩ := solve p r s hp hr hs h
      simp
    have ep : p = 2 := by
      by_contra ne
      have hx : Odd ((p:ℤ)^r) := (primeOdd p hp ne).pow
      have hy : Odd ((q:ℤ)^s) := (primeOdd q hq eq).pow
      rw [Int.odd_iff] at hx hy
      rw [abs_eq (by decide : (0:ℤ) ≤ 1)] at h
      omega
    subst p
    rw [abs_sub_comm] at h
    norm_num only [Nat.cast_ofNat] at h
    obtain ⟨rfl,rfl,rfl⟩ := solve q s r hq hs hr h
    simp
  · rintro (⟨rfl,rfl,rfl,rfl⟩|⟨rfl,rfl,rfl,rfl⟩) <;> norm_num
