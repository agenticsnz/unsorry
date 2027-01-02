import Mathlib

section

open Set MeasureTheory Real Filter Topology

private noncomputable def H82 (u : ℝ) (z : ℝ × ℝ) :=
  if u ≤ z.1^2 + z.2^2 then exp (-z.1^2 - z.2^2) else 0

private lemma radial82 (r : ℝ) :
    ∫ x in Ioi r, x * exp (-x ^ 2) = exp (-r ^ 2) / 2 := by
  let f (x : ℝ) := -(exp (-x ^ 2)) / 2
  have h (x : ℝ) (_ : x ∈ Ici r) : HasDerivAt f (x * exp (-x ^ 2)) x := by
    convert (((((hasDerivAt_id' x).pow 2).neg).exp).neg.div_const 2) using 1
    simp only [Pi.neg_apply, Pi.pow_apply]
    ring
  have hi : Integrable (fun x : ℝ => x * exp (-x ^ 2)) := by
    simpa using integrable_mul_exp_neg_mul_sq (b := 1) one_pos
  have ht : Tendsto f atTop (𝓝 0) := by
    have he := tendsto_exp_atBot.comp
      (tendsto_neg_atTop_atBot.comp (tendsto_pow_atTop (by decide : (2:ℕ) ≠ 0) : Tendsto (fun x : ℝ => x^2) atTop atTop))
    simpa [f, Function.comp_def] using he.neg.div_const 2
  rw [integral_Ioi_of_hasDerivAt_of_tendsto' h hi.integrableOn ht]
  unfold f
  ring

private lemma tail82 {u : ℝ} (hu : 0 ≤ u) :
    ∫ z, H82 u z = π * exp (-u) := by
  let g (r : ℝ) := if u ≤ r^2 then r * exp (-r^2) else 0
  have hg : ∫ r in Ioi (0:ℝ), g r = exp (-u) / 2 := by
    have he : ∫ r in Ioi (0:ℝ), g r =
        ∫ r in Ioi (0:ℝ), (Ici (√u)).indicator (fun s => s * exp (-s^2)) r := by
      refine setIntegral_congr_fun measurableSet_Ioi (fun r hr => ?_)
      simp only [g, indicator, mem_Ici, sqrt_le_iff, (show 0 ≤ r from le_of_lt hr),
        true_and]
    rw [he, ← integral_Ici_eq_integral_Ioi, setIntegral_indicator measurableSet_Ici,
      inter_eq_right.mpr (Ici_subset_Ici.mpr (sqrt_nonneg _)), integral_Ici_eq_integral_Ioi,
      radial82, Real.sq_sqrt hu]
  rw [← integral_comp_polarCoord_symm, polarCoord_target]
  calc
    _ = (∫ r in Ioi 0, g r) * ∫ _ in Ioo (-π) π, (1:ℝ) := by
      rw [← setIntegral_prod_mul]
      congr with z : 1
      rw [polarCoord_symm_apply, smul_eq_mul, mul_one]
      have h : (z.1 * cos z.2)^2 + (z.1 * sin z.2)^2 = z.1^2 := by
        rw [mul_pow, mul_pow, ← mul_add, cos_sq_add_sin_sq, mul_one]
      simp only [H82, g, h, sub_eq_add_neg, ← neg_add, mul_ite, mul_zero]
    _ = _ := by
      rw [hg, setIntegral_const, Real.volume_real_Ioo_of_le (by linarith [pi_pos]), smul_eq_mul]
      ring

private noncomputable def W82 (m : ℤ) := exp (-(m:ℝ)^2)

private lemma weights82 :
    Summable W82 ∧ (∑' m, W82 m) = 2 * (∑' k : ℕ, exp (-(k:ℝ)^2)) - 1 := by
  have hs : Summable (fun k : ℕ => exp (-(k:ℝ)^2)) := by
    refine Summable.of_nonneg_of_le (fun k => (exp_pos _).le) (fun k => ?_) summable_exp_neg_nat
    apply exp_le_exp.mpr
    exact neg_le_neg (by exact_mod_cast (show k ≤ k^2 by simpa [sq] using Nat.le_mul_self k))
  have h₁ : Summable (fun k : ℕ => W82 k) := by simpa [W82] using hs
  have h₂ : Summable (fun k : ℕ => W82 (-k)) := by simpa [W82] using hs
  refine ⟨Summable.of_nat_of_neg h₁ h₂, ?_⟩
  rw [Summable.tsum_of_nat_of_neg h₁ h₂]
  simp [W82, two_mul]

private noncomputable def Q82 (z : ℤ × ℤ) := (z.1:ℝ)^2 + (z.2:ℝ)^2

private lemma plane82 :
    ∫ p, (∑' z : ℤ × ℤ, H82 (Q82 z) p) = π * (∑' m, W82 m)^2 := by
  have hv (z : ℤ × ℤ) : ∫ p, H82 (Q82 z) p = π * (W82 z.1 * W82 z.2) := by
    rw [tail82 (by unfold Q82; positivity)]
    unfold Q82 W82
    rw [← exp_add, neg_add]
  have hi (z : ℤ × ℤ) : Integrable (H82 (Q82 z)) := by
    by_contra hn
    have he := hv z
    rw [integral_undef hn] at he
    unfold W82 at he
    exact (by positivity : 0 < π * (exp (-(z.1:ℝ)^2) * exp (-(z.2:ℝ)^2))).ne he
  have hw : 0 ≤ W82 := fun _ => (exp_pos _).le
  have hs := weights82.1.mul_of_nonneg weights82.1 hw hw
  have hn : Summable (fun z : ℤ × ℤ => ∫ p, ‖H82 (Q82 z) p‖) := by
    have hnn (z : ℤ × ℤ) (p : ℝ × ℝ) : 0 ≤ H82 (Q82 z) p := by
      unfold H82
      split <;> positivity
    simp_rw [Real.norm_of_nonneg (hnn _ _), hv]
    exact hs.mul_left _
  rw [← integral_tsum_of_summable_integral_norm hi hn]
  simp_rw [hv]
  rw [tsum_mul_left, sq, ← weights82.1.tsum_mul_tsum weights82.1 hs]

private lemma lattice82 (z : ℝ × ℝ) :
    ({p : ℤ × ℤ | Q82 p ≤ z.1^2 + z.2^2}.ncard : ℝ) * exp (-z.1^2 - z.2^2) =
      ∑' p : ℤ × ℤ, H82 (Q82 p) z := by
  let s := {p : ℤ × ℤ | Q82 p ≤ z.1^2 + z.2^2}
  let r := z.1^2 + z.2^2 + 1
  have hb (k : ℤ) (hk : (k:ℝ)^2 ≤ z.1^2 + z.2^2) : k ∈ Icc ⌈-r⌉ ⌊r⌋ := by
    rw [mem_Icc, Int.ceil_le, Int.le_floor]
    unfold r
    constructor <;> nlinarith [sq_nonneg ((k:ℝ) + 1),sq_nonneg ((k:ℝ) - 1)]
  have hf : s.Finite := by
    refine ((finite_Icc ⌈-r⌉ ⌊r⌋).prod (finite_Icc ⌈-r⌉ ⌊r⌋)).subset ?_
    intro p hp
    change (p.1:ℝ)^2 + (p.2:ℝ)^2 ≤ z.1^2 + z.2^2 at hp
    exact ⟨hb _ (by nlinarith [sq_nonneg (p.2:ℝ)]), hb _ (by nlinarith [sq_nonneg (p.1:ℝ)])⟩
  rw [tsum_eq_sum (s := hf.toFinset)]
  · rw [Set.ncard_eq_toFinset_card _ hf, ← nsmul_eq_mul, ← Finset.sum_const]
    apply Finset.sum_congr rfl
    exact fun p hp => (if_pos (hf.mem_toFinset.mp hp)).symm
  · intro p hp
    exact if_neg (fun h => hp (hf.mem_toFinset.mpr h))

end

open Set Function Filter Topology Polynomial Real
noncomputable abbrev putnam_1982_b2_solution : Polynomial ℝ := C Real.pi * (2*X - 1)^2

theorem putnam_1982_b2 (A : ℝ × ℝ → ℕ)
(g I : ℝ)
(hA : A = fun (x, y) => {(m, n) : ℤ × ℤ | m^2 + n^2 ≤ x^2 + y^2}.ncard)
(hg : g = ∑' k : ℕ, Real.exp (-k^2))
(hI : I = ∫ y : ℝ, ∫ x : ℝ, A (x, y) * Real.exp (-x^2 - y^2))
: I = putnam_1982_b2_solution.eval g := by
  let F (p : ℝ × ℝ) := ∑' z, H82 (Q82 z) p
  have hi : MeasureTheory.Integrable F := by
    by_contra h
    have he : ∫ p, F p = π * (∑' m, W82 m)^2 := plane82
    rw [MeasureTheory.integral_undef h] at he
    have hp : 0 < ∑' m, W82 m := weights82.1.tsum_pos (fun _ => (exp_pos _).le) 0 (exp_pos _)
    exact (show 0 < π * (∑' m, W82 m)^2 by positivity).ne he
  have hh (x y : ℝ) : A (x,y) * exp (-x^2 - y^2) = F (x,y) := by
    rw [hA]
    simpa [Q82,F] using lattice82 (x,y)
  rw [hI]
  simp_rw [hh]
  rw [← MeasureTheory.integral_prod_symm F hi]
  refine plane82.trans ?_
  rw [weights82.2, hg]
  simp [putnam_1982_b2_solution]
