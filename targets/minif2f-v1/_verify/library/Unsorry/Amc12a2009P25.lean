import Mathlib

open BigOperators Real Nat Topology Rat

-- A reciprocal witness justifies cancellation even when the sign of r is unknown.
private lemma checkedQuotient {x y z : ℝ} (w : ℝ)
    (hw : y * w = 1) (hz : x = z * y) : x / y = z := by
  have hy : y ≠ 0 := by
    intro he
    rw [he, zero_mul] at hw
    exact zero_ne_one hw
  exact (div_eq_iff hy).mpr hz

-- All offsets in the following three lemmas are relative to the initial pair (1, r / 3).
private lemma recurrenceBlock2 (a : ℕ → ℝ) (r : ℝ) (hr : r ^ 2 = 3)
    (step : ∀ n, a (n + 2) = (a n + a (n + 1)) / (1 - a n * a (n + 1)))
    (h0 : a 0 = 1) (h1 : a 1 = r / 3) :
    a 4 = 0 ∧ a 6 = -2 - r ∧ a 7 = r / 3 := by
  have h2 : a 2 = 2 + r := by
    rw [step 0, h0, h1]
    apply checkedQuotient ((r + 3) / 2)
    · linear_combination (-1 / 6) * hr
    · linear_combination (1 / 3) * hr
  have h3 : a 3 = -2 - r := by
    rw [step 1, h1, h2]
    apply checkedQuotient (-r / 2)
    · linear_combination ((r + 2) / 6) * hr
    · linear_combination (-(r + 4) / 3) * hr
  have h4 : a 4 = 0 := by
    rw [step 2, h2, h3]
    apply checkedQuotient ((2 - r) / 4)
    · linear_combination (-(r + 2) / 4) * hr
    · ring
  have h5 : a 5 = -2 - r := by
    rw [step 3, h3, h4]
    simp
  have h6 : a 6 = -2 - r := by
    rw [step 4, h4, h5]
    simp
  have h7 : a 7 = r / 3 := by
    rw [step 5, h5, h6]
    apply checkedQuotient ((3 - 2 * r) / 6)
    · linear_combination ((2 * r + 5) / 6) * hr
    · linear_combination ((r + 4) / 3) * hr
  exact ⟨h4, h6, h7⟩

private lemma recurrenceBlock8 (a : ℕ → ℝ) (r : ℝ) (hr : r ^ 2 = 3)
    (step : ∀ n, a (n + 2) = (a n + a (n + 1)) / (1 - a n * a (n + 1)))
    (h6 : a 6 = -2 - r) (h7 : a 7 = r / 3) :
    a 9 = r - 2 ∧ a 10 = -r := by
  have h8 : a 8 = -1 := by
    rw [step 6, h6, h7]
    apply checkedQuotient ((3 - r) / 4)
    · linear_combination ((1 - r) / 12) * hr
    · linear_combination (1 / 3) * hr
  have h9 : a 9 = r - 2 := by
    rw [step 7, h7, h8]
    apply checkedQuotient ((3 - r) / 2)
    · linear_combination (-1 / 6) * hr
    · linear_combination (-1 / 3) * hr
  have h10 : a 10 = -r := by
    rw [step 8, h8, h9]
    apply checkedQuotient ((r + 1) / 2)
    · linear_combination (1 / 2) * hr
    · linear_combination hr
  exact ⟨h9, h10⟩

private lemma recurrenceBlock11 (a : ℕ → ℝ) (r : ℝ) (hr : r ^ 2 = 3)
    (step : ∀ n, a (n + 2) = (a n + a (n + 1)) / (1 - a n * a (n + 1)))
    (h9 : a 9 = r - 2) (h10 : a 10 = -r) :
    a 12 = 1 ∧ a 13 = -r / 3 := by
  have h11 : a 11 = -2 - r := by
    rw [step 9, h9, h10]
    apply checkedQuotient ((r + 2) / 2)
    · linear_combination (r / 2) * hr
    · linear_combination (r) * hr
  have h12 : a 12 = 1 := by
    rw [step 10, h10, h11]
    apply checkedQuotient ((1 - r) / 4)
    · linear_combination ((r + 1) / 4) * hr
    · linear_combination hr
  have h13 : a 13 = -r / 3 := by
    rw [step 11, h11, h12]
    apply checkedQuotient ((3 - r) / 6)
    · linear_combination (-1 / 6) * hr
    · linear_combination (1 / 3) * hr
  exact ⟨h12, h13⟩

theorem amc12a_2009_p25 (a : ℕ → ℝ) (h₀ : a 1 = 1) (h₁ : a 2 = 1 / Real.sqrt 3)
  (h₂ : ∀ n, 1 ≤ n → a (n + 2) = (a n + a (n + 1)) / (1 - a n * a (n + 1))) : abs (a 2009) = 0 := by
  -- Advancing twelve places negates r, so the invariant uses only its square.
  have block (m : ℕ) (hm : 1 ≤ m) (r : ℝ) (hr : r ^ 2 = 3)
      (h : a m = 1) (h' : a (m + 1) = r / 3) :
      a (m + 4) = 0 ∧ a (m + 12) = 1 ∧ a (m + 13) = -r / 3 := by
    let b := fun i => a (m + i)
    have step (i : ℕ) : b (i + 2) = (b i + b (i + 1)) / (1 - b i * b (i + 1)) :=
      h₂ (m + i) (by omega)
    obtain ⟨h4, h6, h7⟩ := recurrenceBlock2 b r hr step h h'
    obtain ⟨h9, h10⟩ := recurrenceBlock8 b r hr step h6 h7
    exact ⟨h4, recurrenceBlock11 b r hr step h9 h10⟩
  have cycle (k : ℕ) : ∃ r : ℝ, r ^ 2 = 3 ∧ a (12 * k + 1) = 1 ∧ a (12 * k + 2) = r / 3 := by
    induction k with
    | zero =>
      have hs := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
      refine ⟨Real.sqrt 3, hs, h₀, ?_⟩
      change a 2 = _
      rw [h₁]
      apply (div_eq_div_iff (by positivity) (by norm_num)).mpr
      linarith only [hs]
    | succ k ih =>
      obtain ⟨r, hr, h, h'⟩ := ih
      obtain ⟨_, h12, h13⟩ := block (12 * k + 1) (by omega) r hr h h'
      exact ⟨-r, by simpa using hr, h12, h13⟩
  -- The fourth offset in the block beginning at 12 * 167 + 1 is 2009.
  obtain ⟨r, hr, h, h'⟩ := cycle 167
  exact abs_eq_zero.mpr (block 2005 (by decide) r hr h h').1
