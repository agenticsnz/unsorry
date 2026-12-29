import Mathlib

section

open Filter Topology

private lemma compareAtZero (f g : ℝ → ℝ) (hf : Continuous f) (hg : Continuous g)
    (h : ∀ x ≠ 0, |f x| ≤ |g x|) : |f 0| ≤ |g 0| := by
  have hh : (fun x => |f x|) ≤ᶠ[𝓝[≠] (0 : ℝ)] (fun x => |g x|) := by
    filter_upwards [self_mem_nhdsWithin] with x hx using h x hx
  exact le_of_tendsto_of_tendsto hf.abs.continuousWithinAt hg.abs.continuousWithinAt hh

private lemma leadingBound {a b c A B C : ℝ}
    (h : ∀ x : ℝ, |a * x ^ 2 + b * x + c| ≤ |A * x ^ 2 + B * x + C|) :
    |a| ≤ |A| := by
  have h₀ := compareAtZero (fun t => a + b * t + c * t ^ 2)
    (fun t => A + B * t + C * t ^ 2) (by fun_prop) (by fun_prop) (by
      intro t ht
      have e := mul_le_mul_of_nonneg_left (h t⁻¹) (abs_nonneg (t ^ 2))
      rw [← abs_mul, ← abs_mul] at e
      have iden (x y z : ℝ) :
          t ^ 2 * (x * t⁻¹ ^ 2 + y * t⁻¹ + z) = x + y * t + z * t ^ 2 := by
        field_simp
      rwa [iden, iden] at e)
  simpa using h₀

end

open MvPolynomial

theorem putnam_2003_a4 (a b c A B C : ℝ)
(aAne0 : a ≠ 0 ∧ A ≠ 0)
(hle : ∀ x : ℝ, |a * x ^ 2 + b * x + c| ≤ |A * x ^ 2 + B * x + C|)
: |b ^ 2 - 4 * a * c| ≤ |B ^ 2 - 4 * A * C| := by
  have hA := aAne0.2
  change |discrim a b c| ≤ |discrim A B C|
  by_cases hd : 0 ≤ discrim A B C
  · obtain ⟨r, hr⟩ := exists_quadratic_eq_zero hA
      (show ∃ s, discrim A B C = s * s from ⟨_, (Real.mul_self_sqrt hd).symm⟩)
    have hroot : a * (r * r) + b * r + c = 0 := by
      have h := hle r
      rw [sq, hr, abs_zero] at h
      exact abs_nonpos_iff.mp h
    have hs := compareAtZero (fun t => 2 * a * r + b + a * t)
      (fun t => 2 * A * r + B + A * t) (by fun_prop) (by fun_prop) (by
        intro t ht
        have e := hle (r + t)
        rw [show a * (r + t) ^ 2 + b * (r + t) + c = t * (2 * a * r + b + a * t)
              by linear_combination hroot,
            show A * (r + t) ^ 2 + B * (r + t) + C = t * (2 * A * r + B + A * t)
              by linear_combination hr, abs_mul, abs_mul] at e
        exact le_of_mul_le_mul_left e (abs_pos.mpr ht))
    simp only [mul_zero, add_zero] at hs
    rw [discrim_eq_sq_of_quadratic_eq_zero hroot, discrim_eq_sq_of_quadratic_eq_zero hr,
      abs_of_nonneg (sq_nonneg _), abs_of_nonneg (sq_nonneg _)]
    exact sq_le_sq.mpr hs
  · have hn := lt_of_not_ge hd
    have both (x : ℝ) :
        |A * (a * x ^ 2 + b * x + c)| ≤ A * (A * x ^ 2 + B * x + C) := by
      have hq : 0 ≤ A * (A * x ^ 2 + B * x + C) := by
        unfold discrim at hn
        nlinarith [sq_nonneg (2 * A * x + B)]
      exact (show |A * (a * x ^ 2 + b * x + c)| ≤ |A * (A * x ^ 2 + B * x + C)| by
        rw [abs_mul, abs_mul]
        exact mul_le_mul_of_nonneg_left (hle x) (abs_nonneg A)).trans_eq (abs_of_nonneg hq)
    have hplus : discrim (A * (A + a)) (A * (B + b)) (A * (C + c)) ≤ 0 := by
      apply discrim_le_zero
      intro x
      linarith [(abs_le.mp (both x)).1]
    have hminus : discrim (A * (A - a)) (A * (B - b)) (A * (C - c)) ≤ 0 := by
      apply discrim_le_zero
      intro x
      linarith [(abs_le.mp (both x)).2]
    rw [abs_of_neg hn, abs_le]
    constructor
    · let t := -B / (2 * A)
      have e : 4 * A * (A * t ^ 2 + B * t + C) = -discrim A B C := by
        unfold t discrim
        field_simp
        ring
      have h : |4 * a * (a * t ^ 2 + b * t + c)| ≤ |4 * A * (A * t ^ 2 + B * t + C)| := by
        simp only [abs_mul]
        exact mul_le_mul (mul_le_mul_of_nonneg_left (leadingBound hle) (abs_nonneg _))
          (hle t) (abs_nonneg _) (by positivity)
      rw [e, abs_of_pos (neg_pos.mpr hn)] at h
      have h' := (abs_le.mp h).2
      unfold discrim at h' ⊢
      nlinarith [sq_nonneg (2 * a * t + b)]
    · apply le_of_mul_le_mul_left _ (sq_pos_of_ne_zero hA)
      unfold discrim at hplus hminus ⊢
      linarith
