import Mathlib

open Set MvPolynomial

theorem putnam_1971_b6 (δ : ℤ → ℤ)
(hδ : δ = fun n => sSup {t | Odd t ∧ t ∣ n})
: ∀ x : ℤ, x > 0 → |∑ i ∈ Finset.Icc 1 x, (δ i)/(i : ℚ) - 2*x/3| < 1 := by
  have oddVal {j : ℤ} (hp : 0 < j) (ho : Odd j) : δ j = j := by
    rw [hδ]
    exact IsGreatest.csSup_eq ⟨⟨ho, dvd_refl _⟩, fun _ ht => Int.le_of_dvd hp ht.2⟩
  have evenVal (j : ℤ) : δ (2 * j) = δ j := by
    have he : {t : ℤ | Odd t ∧ t ∣ 2 * j} = {t : ℤ | Odd t ∧ t ∣ j} := by
      ext t
      constructor
      · rintro ⟨ho, v, hv⟩
        refine ⟨ho, ?_⟩
        obtain ⟨k, hk⟩ := ho
        refine ⟨j - k*v, ?_⟩
        linear_combination -(k * hv) - j * hk
      · exact fun ht => ⟨ht.1, dvd_mul_of_dvd_right ht.2 2⟩
    rw [hδ]
    exact congrArg sSup he
  let f (x : ℤ) : ℚ := (δ x : ℚ) / x
  let S (x : ℤ) : ℚ := ∑ i ∈ Finset.Icc 1 x, f i
  have step (j : ℤ) (hj : 0 ≤ j) : S (j + 1) = S j + f (j + 1) := by
    dsimp [S]
    rw [← Finset.insert_Icc_right_eq_Icc_add_one (by omega : 1 ≤ j + 1),
      Finset.sum_insert (by simp), add_comm]
  have oddSum (j : ℤ) (hj : 0 ≤ j) : S (2*j+1) = S (2*j) + 1 := by
    have hp : 0 < 2*j+1 := by omega
    rw [step _ (by omega)]
    unfold f
    rw [oddVal hp (odd_two_mul_add_one _), div_self (Int.cast_ne_zero.mpr hp.ne')]
  have evenSum (m : ℕ) : S (2 * (m : ℤ)) = m + S m / 2 := by
    induction m with
    | zero => simp [S]
    | succ m ih =>
      push_cast
      rw [show 2 * ((m : ℤ)+1) = (2*m+1)+1 by ring, step _ (by omega),
        oddSum _ (by omega), ih, step (m : ℤ) (by omega)]
      have hf : f (2*m+1+1) = f ((m : ℤ)+1) / 2 := by
        rw [show 2*(m : ℤ)+1+1 = 2*(m+1) by ring]
        dsimp [f]
        rw [evenVal, Int.cast_mul, Int.cast_ofNat]
        ring
      rw [hf]
      ring
  have bound (m : ℕ) : |S m - 2 * (m : ℚ) / 3| < 1 := by
    induction m using Nat.strong_induction_on with
    | h m ih =>
      by_cases hm : m = 0
      · subst m
        simp [S]
      rcases Nat.even_or_odd m with ⟨k, rfl⟩ | ⟨k, rfl⟩
      · have hk := abs_lt.mp (ih k (by omega))
        rw [← two_mul]
        push_cast
        rw [evenSum]
        exact abs_lt.mpr ⟨by linarith, by linarith⟩
      · have hk := abs_lt.mp (ih k (by omega))
        push_cast
        rw [oddSum _ (by omega), evenSum]
        exact abs_lt.mpr ⟨by linarith, by linarith⟩
  intro x hx
  have h := bound x.toNat
  rw [← Int.cast_natCast (R := ℚ), Int.toNat_of_nonneg hx.le] at h
  exact h
