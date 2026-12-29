import Mathlib

open BigOperators Real Nat Topology Rat

private lemma countTwoThree (a b m : ℕ) (h2 : Nat.Coprime 2 m) (h3 : Nat.Coprime 3 m) :
    (Nat.divisors (2 ^ a * (3 ^ b * m))).card =
      (a + 1) * (b + 1) * (Nat.divisors m).card := by
  have h23 : Nat.Coprime 2 3 := by decide
  have hc := ((h23.pow_right b).mul_right h2).pow_left a
  rw [hc.card_divisors_mul, (h3.pow_left b).card_divisors_mul,
    Nat.divisors_prime_pow Nat.prime_two, Nat.divisors_prime_pow Nat.prime_three]
  simp only [Finset.card_map, Finset.card_range, mul_assoc]

-- x and y count the exponent choices for 2 and 3. The remaining factor contributes t.
private lemma solveCounts (x y t : ℕ)
    (h1 : (x + 1) * y * t = 28) (h2 : x * (y + 1) * t = 30) :
    (x + 1) * (y + 1) * t = 35 := by
  have delta : x * t = y * t + 2 := by linarith only [h1, h2]
  have hd : t ∣ 2 := by
    apply (Nat.dvd_add_iff_right (dvd_mul_left t y)).mpr
    rw [← delta]
    exact dvd_mul_left _ _
  -- Eliminate x to leave a single quadratic in y for each divisor t of 2.
  have hy : y * ((y + 1) * t + 2) = 28 := by
    have h : x * t * y = (y * t + 2) * y := congrArg (· * y) delta
    linarith only [h, h1]
  rcases (Nat.dvd_prime Nat.prime_two).mp hd with ht | ht
  · subst t
    have hy4 : y = 4 := by
      rcases lt_trichotomy y 4 with hl | he | hg
      · linarith only [hy, hl, Nat.mul_le_mul hl.le hl.le]
      · exact he
      · linarith only [hy, hg, Nat.mul_le_mul hg.le hg.le]
    subst y
    norm_num at delta
    subst x
    decide
  · subst t
    by_cases hl : y ≤ 2
    · linarith only [hy, hl, Nat.mul_le_mul hl hl]
    · have hg : 3 ≤ y := by omega
      linarith only [hy, hg, Nat.mul_le_mul hg hg]

theorem mathd_numbertheory_709 (n : ℕ) (h₀ : 0 < n) (h₁ : Finset.card (Nat.divisors (2 * n)) = 28)
  (h₂ : Finset.card (Nat.divisors (3 * n)) = 30) : Finset.card (Nat.divisors (6 * n)) = 35 := by
  obtain ⟨a, r, hr, hn⟩ := Nat.exists_eq_pow_mul_and_not_dvd h₀.ne' 2 (by decide)
  have hr0 : r ≠ 0 := by
    rintro rfl
    exact hr (dvd_zero _)
  obtain ⟨b, m, hm, hrm⟩ := Nat.exists_eq_pow_mul_and_not_dvd hr0 3 (by decide)
  subst r
  have h2 : Nat.Coprime 2 m := Nat.prime_two.coprime_iff_not_dvd.mpr fun h =>
    hr (dvd_mul_of_dvd_right h _)
  have h3 := Nat.prime_three.coprime_iff_not_dvd.mpr hm
  subst n
  rw [show 2 * (2 ^ a * (3 ^ b * m)) = 2 ^ (a + 1) * (3 ^ b * m) by ring,
    countTwoThree _ _ _ h2 h3] at h₁
  rw [show 3 * (2 ^ a * (3 ^ b * m)) = 2 ^ a * (3 ^ (b + 1) * m) by ring,
    countTwoThree _ _ _ h2 h3] at h₂
  rw [show 6 * (2 ^ a * (3 ^ b * m)) = 2 ^ (a + 1) * (3 ^ (b + 1) * m) by ring,
    countTwoThree _ _ _ h2 h3]
  exact solveCounts (a + 1) (b + 1) _ h₁ h₂
