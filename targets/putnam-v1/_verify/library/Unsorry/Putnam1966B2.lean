import Mathlib

private def hasCoprimeMod210 (r : Fin 210) : Bool :=
  (List.finRange 10).any fun i =>
    (List.finRange 10).all fun j =>
      (i == j) ||
        ([2, 3, 5, 7] : List ℕ).all fun p =>
          !((r.val + i.val) % p == 0 && (r.val + j.val) % p == 0)

private lemma all_mod210_good : (List.finRange 210).all hasCoprimeMod210 = true := by
  decide

theorem putnam_1966_b2 (S : ℤ → Set ℤ)
    (hS : S = fun n : ℤ =>
      {n, n + 1, n + 2, n + 3, n + 4, n + 5, n + 6, n + 7, n + 8, n + 9}) :
    ∀ n : ℤ, n > 0 → (∃ k ∈ S n, ∀ m ∈ S n, k ≠ m → IsCoprime m k) := by
  intro n _hn
  have hmod_lt : (n % 210).toNat < 210 := by
    have h1 : 0 ≤ n % 210 := Int.emod_nonneg n (by norm_num)
    have h2 : n % 210 < 210 := Int.emod_lt_of_pos n (by norm_num)
    omega
  let r : Fin 210 := ⟨(n % 210).toNat, hmod_lt⟩
  have hr_eq : (r.val : ℤ) = n % 210 := by
    have h1 : 0 ≤ n % 210 := Int.emod_nonneg n (by norm_num)
    simp only [r]; omega
  have hgood : hasCoprimeMod210 r = true :=
    List.all_eq_true.mp all_mod210_good r (List.mem_finRange r)
  simp only [hasCoprimeMod210, List.any_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq,
    Bool.not_eq_true', Bool.and_eq_false_iff, beq_eq_false_iff_ne] at hgood
  rcases hgood with ⟨i, _, hi⟩
  have hmem_S : ∀ t : Fin 10, n + (t.val : ℤ) ∈ S n := by
    intro t; subst hS; fin_cases t <;> simp
  have hof_S : ∀ m ∈ S n, ∃ j : Fin 10, m = n + (j.val : ℤ) := by
    intro m hm; subst hS
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hm
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact ⟨0, by simp⟩
    · exact ⟨1, by simp⟩
    · exact ⟨2, by simp⟩
    · exact ⟨3, by simp⟩
    · exact ⟨4, by simp⟩
    · exact ⟨5, by simp⟩
    · exact ⟨6, by simp⟩
    · exact ⟨7, by simp⟩
    · exact ⟨8, by simp⟩
    · exact ⟨9, by simp⟩
  refine ⟨n + (i.val : ℤ), hmem_S i, fun m hm hne => ?_⟩
  rcases hof_S m hm with ⟨j, rfl⟩
  have hij : i ≠ j := fun h => hne (by simp [h])
  have hp_ok := (hi j (List.mem_finRange j)).resolve_left hij
  rw [Int.isCoprime_iff_gcd_eq_one]
  by_contra hgcd
  obtain ⟨p, hp_prime, hp_dvd⟩ := Nat.exists_prime_and_dvd hgcd
  have hpm : (p : ℤ) ∣ n + (j.val : ℤ) :=
    dvd_trans (Int.natCast_dvd_natCast.mpr hp_dvd) (Int.gcd_dvd_left _ _)
  have hpk : (p : ℤ) ∣ n + (i.val : ℤ) :=
    dvd_trans (Int.natCast_dvd_natCast.mpr hp_dvd) (Int.gcd_dvd_right _ _)
  have hp_diff : (p : ℤ) ∣ (i.val : ℤ) - (j.val : ℤ) := by
    have := dvd_sub hpk hpm
    simpa [add_sub_add_left_eq_sub] using this
  have hdiff_ne : (i.val : ℤ) - (j.val : ℤ) ≠ 0 := by
    intro h; exact hij (Fin.ext (by omega))
  have hp_le : p ≤ 9 := by
    have hnat : p ∣ ((i.val : ℤ) - (j.val : ℤ)).natAbs := Int.natCast_dvd.mp hp_diff
    have hpos_abs : 0 < ((i.val : ℤ) - (j.val : ℤ)).natAbs := Int.natAbs_pos.mpr hdiff_ne
    have hle_abs := Nat.le_of_dvd hpos_abs hnat
    omega
  have hp_mem : p ∈ ([2, 3, 5, 7] : List ℕ) := by
    have hge2 := hp_prime.two_le
    interval_cases p
    · decide
    · decide
    · exfalso; exact absurd hp_prime (by decide)
    · decide
    · exfalso; exact absurd hp_prime (by decide)
    · decide
    · exfalso; exact absurd hp_prime (by decide)
    · exfalso; exact absurd hp_prime (by decide)
  have hp_210 : (p : ℤ) ∣ 210 := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hp_mem
    rcases hp_mem with rfl | rfl | rfl | rfl <;> norm_num
  have hmod_div : ∀ t : Fin 10, (p : ℤ) ∣ n + (t.val : ℤ) → (r.val + t.val) % p = 0 := by
    intro t ht
    have hdiv_r : (p : ℤ) ∣ (r.val : ℤ) + (t.val : ℤ) := by
      rw [hr_eq]
      have hq : n = 210 * (n / 210) + n % 210 := (Int.mul_ediv_add_emod n 210).symm
      have : (n % 210) + (t.val : ℤ) = (n + (t.val : ℤ)) - 210 * (n / 210) := by linarith
      rw [this]
      exact dvd_sub ht (dvd_mul_of_dvd_left hp_210 _)
    have hnat : p ∣ r.val + t.val := by
      exact_mod_cast hdiv_r
    exact Nat.mod_eq_zero_of_dvd hnat
  rcases hp_ok p hp_mem with hni | hnj
  · exact hni (hmod_div i hpk)
  · exact hnj (hmod_div j hpm)
