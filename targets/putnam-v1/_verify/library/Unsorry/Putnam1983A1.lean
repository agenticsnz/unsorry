import Mathlib

abbrev putnam_1983_a1_solution : ℕ := 2301

theorem putnam_1983_a1 : {n : ℤ | n > 0 ∧ (n ∣ 10 ^ 40 ∨ n ∣ 20 ^ 30)}.encard = putnam_1983_a1_solution := by
  let A := Nat.divisors (10 ^ 40)
  let B := Nat.divisors (20 ^ 30)
  have count (i j : ℕ) : (Nat.divisors (2 ^ i * 5 ^ j)).card = (i + 1) * (j + 1) := by
    have h : Nat.Coprime (2 ^ i) (5 ^ j) :=
      ((show Nat.Coprime 2 5 by decide).pow_left i).pow_right j
    rw [h.card_divisors_mul, ← ArithmeticFunction.sigma_zero_apply,
      ← ArithmeticFunction.sigma_zero_apply,
      ArithmeticFunction.sigma_zero_apply_prime_pow (by decide : Nat.Prime 2),
      ArithmeticFunction.sigma_zero_apply_prime_pow (by decide : Nat.Prime 5)]
  have ha : A.card = 41 * 41 := by
    unfold A
    rw [show (10 : ℕ) ^ 40 = 2 ^ 40 * 5 ^ 40 by decide, count]
  have hb : B.card = 61 * 31 := by
    unfold B
    rw [show (20 : ℕ) ^ 30 = 2 ^ 60 * 5 ^ 30 by decide, count]
  -- Common positive divisors are precisely the divisors of the gcd.
  have hi : A ∩ B = Nat.divisors (2 ^ 40 * 5 ^ 30) := by
    rw [show (2 : ℕ) ^ 40 * 5 ^ 30 = Nat.gcd (10 ^ 40) (20 ^ 30) by decide +kernel]
    ext n
    simp only [A, B, Finset.mem_inter, Nat.mem_divisors, Nat.dvd_gcd_iff]
    simp
  have hu : (A ∪ B).card = 2301 := by
    have h := Finset.card_union_add_card_inter A B
    rw [hi, count, ha, hb] at h
    omega
  have eq : {n : ℤ | n > 0 ∧ (n ∣ 10 ^ 40 ∨ n ∣ 20 ^ 30)} =
      (fun m : ℕ => (m : ℤ)) '' (↑(A ∪ B) : Set ℕ) := by
    ext n
    constructor
    · rintro ⟨hn, hd⟩
      refine ⟨n.toNat, ?_, Int.toNat_of_nonneg hn.le⟩
      have he := Int.toNat_of_nonneg hn.le
      rw [← he] at hd
      simp only [A, B, Finset.mem_coe, Finset.mem_union, Nat.mem_divisors]
      exact_mod_cast (show (↑n.toNat ∣ (10 : ℤ) ^ 40 ∧ (10 : ℤ) ^ 40 ≠ 0) ∨
        (↑n.toNat ∣ (20 : ℤ) ^ 30 ∧ (20 : ℤ) ^ 30 ≠ 0) from
        hd.imp (fun h => ⟨h, by norm_num⟩) (fun h => ⟨h, by norm_num⟩))
    · rintro ⟨m, hm, rfl⟩
      rw [Finset.mem_coe, Finset.mem_union] at hm
      unfold A B at hm
      change 0 < (m : ℤ) ∧ ((m : ℤ) ∣ 10 ^ 40 ∨ (m : ℤ) ∣ 20 ^ 30)
      rcases hm with h | h
      · exact ⟨by exact_mod_cast Nat.pos_of_mem_divisors h,
          Or.inl (by exact_mod_cast (Nat.mem_divisors.mp h).1)⟩
      · exact ⟨by exact_mod_cast Nat.pos_of_mem_divisors h,
          Or.inr (by exact_mod_cast (Nat.mem_divisors.mp h).1)⟩
  rw [eq, (Nat.cast_injective (R := ℤ)).encard_image, Set.encard_coe_eq_coe_finsetCard, hu]
