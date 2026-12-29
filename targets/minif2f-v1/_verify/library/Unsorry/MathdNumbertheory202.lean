import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_202 : (19 ^ 19 + 99 ^ 99) % 10 = 8 := by
  have oddPow (a k : ℕ) (ha : a ≡ 9 [MOD 10]) : a ^ (2 * k + 1) ≡ 9 [MOD 10] := by
    have hs : a ^ 2 ≡ 1 [MOD 10] := (ha.pow 2).trans (by decide)
    rw [pow_succ, pow_mul]
    simpa only [one_pow, one_mul] using (hs.pow k).mul ha
  exact (oddPow 19 9 (by decide)).add (oddPow 99 49 (by decide))
