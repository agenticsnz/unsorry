import Mathlib

open Set Nat Function
noncomputable abbrev putnam_2007_b3_solution : ℝ := (2 ^ 2006 / Real.sqrt 5) * (((1 + Real.sqrt 5) / 2) ^ 4017 + ((1 + Real.sqrt 5) / 2) ^ (-4017 : ℤ))

theorem putnam_2007_b3 (x : ℕ → ℝ)
(hx0 : x 0 = 1)
(hx : ∀ n : ℕ, x (n + 1) = 3 * (x n) + ⌊(x n) * Real.sqrt 5⌋)
: (x 2007 = putnam_2007_b3_solution) := by
  let r := Real.sqrt 5
  have hr2 : r ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have hr0 : 0 ≤ r := Real.sqrt_nonneg _
  have hlo : 2 < r := by nlinarith
  have hhi : r < 3 := by nlinarith
  -- Keep both conjugates. The smaller one is the fractional part of r * x n.
  have orbit (n : ℕ) : ∃ i j : ℤ, x n = (i : ℝ) ∧
      x n * r + j = (r + 2) * (3 + r) ^ n ∧
      x n * r - j = (r - 2) * (3 - r) ^ n := by
    induction n with
    | zero =>
      refine ⟨1, 2, ?_⟩
      norm_num [hx0]
    | succ n ih =>
      obtain ⟨i, j, hi, hp, hm⟩ := ih
      have hsmall : 0 ≤ (r - 2) * (3 - r) ^ n ∧ (r - 2) * (3 - r) ^ n < 1 := by
        have hpow : (3 - r) ^ n ≤ 1 := pow_le_one₀ (sub_nonneg.mpr hhi.le) (by linarith)
        constructor
        · exact mul_nonneg (by linarith) (pow_nonneg (by linarith) _)
        · exact lt_of_le_of_lt (mul_le_of_le_one_right (by linarith) hpow) (by linarith)
      have hf : ⌊x n * Real.sqrt 5⌋ = j := by
        apply Int.floor_eq_iff.mpr
        change (j : ℝ) ≤ x n * r ∧ x n * r < (j : ℝ) + 1
        rw [← hm] at hsmall
        constructor <;> linarith [hsmall.1, hsmall.2]
      refine ⟨3 * i + j, 5 * i + 3 * j, ?_, ?_, ?_⟩
      · rw [hx, hf, hi]
        push_cast
        rfl
      · rw [hx, hf, pow_succ, ← mul_assoc, ← hp, hi]
        push_cast
        linear_combination -(i : ℝ) * hr2
      · rw [hx, hf, pow_succ, ← mul_assoc, ← hm, hi]
        push_cast
        linear_combination (i : ℝ) * hr2
  let gold := (1 + r) / 2
  have hgold : gold⁻¹ = (r - 1) / 2 := by
    apply inv_eq_of_mul_eq_one_right
    dsimp [gold]
    nlinarith
  have hp2 : 3 + r = 2 * gold ^ 2 := by dsimp [gold]; nlinarith
  have hm2 : 3 - r = 2 * (gold⁻¹) ^ 2 := by rw [hgold]; nlinarith
  have hp3 : r + 2 = gold ^ 3 := by
    rw [pow_succ, show gold ^ 2 = (3 + r) / 2 by linarith]
    dsimp [gold]
    nlinarith
  have hm3 : r - 2 = (gold⁻¹) ^ 3 := by
    rw [pow_succ, show (gold⁻¹) ^ 2 = (3 - r) / 2 by linarith, hgold]
    nlinarith
  -- Derive the closed form with a variable exponent before specializing.
  have closed (n : ℕ) :
      x (n + 1) = (2 ^ n / r) *
        (gold ^ (2 * (n + 1) + 3) + gold ^ (-((2 * (n + 1) + 3 : ℕ) : ℤ))) := by
    obtain ⟨_, j, _, hp, hm⟩ := orbit (n + 1)
    rw [hp3, hp2, mul_pow, pow_succ (2 : ℝ)] at hp
    rw [hm3, hm2, mul_pow, pow_succ (2 : ℝ)] at hm
    rw [zpow_neg, zpow_natCast, ← inv_pow, pow_add, pow_add, pow_mul, pow_mul,
      div_mul_eq_mul_div, eq_div_iff (show r ≠ 0 by linarith)]
    linear_combination (hp + hm) / 2
  exact closed 2006
