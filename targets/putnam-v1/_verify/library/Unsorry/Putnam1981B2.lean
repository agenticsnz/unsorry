import Mathlib

open Topology Filter Set Polynomial Function
noncomputable abbrev putnam_1981_b2_solution : ℝ := 12 - 8 * Real.sqrt 2

theorem putnam_1981_b2 (P : ℝ × ℝ × ℝ → Prop)
    (hP : P = fun (r, s, t) => 1 ≤ r ∧ r ≤ s ∧ s ≤ t ∧ t ≤ 4)
    (f : ℝ × ℝ × ℝ → ℝ)
    (hf : f = fun (r, s, t) => (r - 1)^2 + (s/r - 1)^2 + (t/s - 1)^2 + (4/t - 1)^2) :
    IsLeast {y | ∃ r s t, P (r, s, t) ∧ f (r, s, t) = y} putnam_1981_b2_solution := by
  subst P f
  let q := Real.sqrt 2
  have hq : q ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hp : 0 < q := Real.sqrt_pos.mpr (by norm_num)
  have hl : 1 ≤ q := by nlinarith
  have hu : q ≤ 2 := by nlinarith
  constructor
  · refine ⟨q, 2, 2 * q, ⟨hl, hu, by linarith, by linarith⟩, ?_⟩
    change (q - 1) ^ 2 + (2 / q - 1) ^ 2 + (2 * q / 2 - 1) ^ 2 +
      (4 / (2 * q) - 1) ^ 2 = 12 - 8 * q
    rw [show 2 / q = q by apply (div_eq_iff hp.ne').mpr; nlinarith,
      show 4 / (2 * q) = q by apply (div_eq_iff (by positivity)).mpr; nlinarith]
    nlinarith
  -- The four ratios have product four. First bound their sum, then the cost.
  have bound (a b c d : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
      (hd : 0 < d) (prod : a * b * c * d = 4) :
      12 - 8 * q ≤ (a - 1)^2 + (b - 1)^2 + (c - 1)^2 + (d - 1)^2 := by
    have h1 : 4 * a * b ≤ (a + b) ^ 2 := by nlinarith [sq_nonneg (a - b)]
    have h2 : 4 * c * d ≤ (c + d) ^ 2 := by nlinarith [sq_nonneg (c - d)]
    have h3 : 8 ≤ (a + b) * (c + d) := by
      have h := mul_le_mul h1 h2 (by positivity) (by positivity)
      nlinarith [show 0 < (a + b) * (c + d) by positivity]
    have h4 : 4 * q ≤ a + b + c + d := by
      nlinarith [sq_nonneg (a + b - (c + d))]
    nlinarith [mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr h4),
      sq_nonneg (a - q), sq_nonneg (b - q), sq_nonneg (c - q), sq_nonneg (d - q)]
  rintro _ ⟨r, s, t, ⟨hr, hrs, hst, _⟩, rfl⟩
  have hr0 : 0 < r := by linarith
  have hs0 : 0 < s := by linarith
  have ht0 : 0 < t := by linarith
  exact bound r (s / r) (t / s) (4 / t) hr0 (by positivity) (by positivity)
    (by positivity) (by field_simp)
