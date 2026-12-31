import Mathlib

open Topology Filter Nat Set Function

theorem putnam_2000_b4 (f : ℝ → ℝ)
(hfcont : Continuous f)
(hf : ∀ x, f (2 * x ^ 2 - 1) = 2 * x * f x)
: ∀ x, x ∈ Icc (-1) 1 → f x = 0 := by
  have hfix : f (-1 / 2) = 0 := by
    have h := hf (-1 / 2)
    rw [show (2 : ℝ) * (-1 / 2) ^ 2 - 1 = -1 / 2 by norm_num] at h
    linarith
  have back (n : ℕ) (s : ℝ) (h : Real.cos (2 ^ n * s) = -1 / 2) :
      f (Real.cos s) = 0 ∧ Real.cos s ∈ Ioo (-1) 1 := by
    induction n generalizing s with
    | zero =>
      rw [pow_zero, one_mul] at h
      rw [h, hfix]
      norm_num
    | succ n ih =>
      rw [pow_succ, mul_assoc] at h
      obtain ⟨hz, hlow, hhigh⟩ := ih (2 * s) h
      rw [Real.cos_two_mul, hf] at hz
      rw [Real.cos_two_mul] at hlow hhigh
      have hc : 2 * Real.cos s ≠ 0 := by
        intro he
        have h0 : Real.cos s = 0 := by linarith
        rw [h0] at hlow
        norm_num at hlow
      exact ⟨(mul_eq_zero.mp hz).resolve_left hc, by nlinarith, by nlinarith⟩
  intro x hx
  let u := Real.arccos (-1 / 2)
  let t := Real.arccos x
  let p := 2 * Real.pi
  have hp : 0 < p := mul_pos (by norm_num) Real.pi_pos
  let k (n : ℕ) := ⌊(2 ^ n * t - u) / p⌋
  let s (n : ℕ) := (u + (k n : ℝ) * p) / 2 ^ n
  have hzero (n : ℕ) : f (Real.cos (s n)) = 0 := by
    apply (back n (s n) ?_).1
    unfold s p u
    rw [mul_div_cancel₀ _ (by positivity), Real.cos_add_int_mul_two_pi,
      Real.cos_arccos (by norm_num) (by norm_num)]
  have hlim : Tendsto s atTop (𝓝 t) := by
    have hsmall : Tendsto (fun n : ℕ => p / 2 ^ n) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop (tendsto_pow_atTop_atTop_of_one_lt (by norm_num))
    have hl : Tendsto (fun n : ℕ => t - p / 2 ^ n) atTop (𝓝 t) := by
      simpa only [sub_zero] using (tendsto_const_nhds (x := t)).sub hsmall
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le hl tendsto_const_nhds ?_ ?_
    · intro n
      have h : (2 ^ n * t - u) / p < (k n : ℝ) + 1 := Int.lt_floor_add_one _
      rw [div_lt_iff₀ hp] at h
      change t - p / 2 ^ n ≤ (u + (k n : ℝ) * p) / 2 ^ n
      rw [le_div_iff₀ (by positivity), sub_mul, div_mul_cancel₀ _ (by positivity)]
      linarith
    · intro n
      have h : (k n : ℝ) ≤ (2 ^ n * t - u) / p := Int.floor_le _
      rw [le_div_iff₀ hp] at h
      change (u + (k n : ℝ) * p) / 2 ^ n ≤ t
      rw [div_le_iff₀ (by positivity)]
      linarith
  have h := (hfcont.comp Real.continuous_cos).continuousAt.tendsto.comp hlim
  have he : f (Real.cos t) = 0 :=
    tendsto_nhds_unique h (tendsto_const_nhds.congr' (Eventually.of_forall fun n => (hzero n).symm))
  rwa [show Real.cos t = x from Real.cos_arccos hx.1 hx.2] at he
