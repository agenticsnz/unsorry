import Mathlib

section

open scoped Classical

open Filter Topology

private lemma eliminateComponent (F G : ℝ → ℝ) {s r : ℝ} (hs : 0 < s) (hr : s < r)
    (hle : ∀ x, |F x| ≤ |G x|)
    (hstep : ∀ x, ∃ y, |F x| = s * |F y| ∧ |G x| = r * |G y|) (x : ℝ) : F x = 0 := by
  have hr' := hs.trans hr
  have h (n : ℕ) (z : ℝ) : |F z| ≤ (s / r) ^ n * |G z| := by
    induction n generalizing z with
    | zero => simpa using hle z
    | succ n ih =>
      obtain ⟨y, hy, hy'⟩ := hstep z
      rw [hy, hy', pow_succ]
      refine (mul_le_mul_of_nonneg_left (ih y) hs.le).trans_eq ?_
      field_simp
  have ht := (tendsto_pow_atTop_nhds_zero_of_lt_one (div_pos hs hr').le
    ((div_lt_one hr').mpr hr)).mul_const |G x|
  have hh := ge_of_tendsto ht (Eventually.of_forall fun n => h n x)
  simpa using hh

private lemma zeroFixed {g : ℝ → ℝ} {a b : ℝ} (hcont : Continuous g)
    (hg : ∀ x, g (g x) = a * g x + b * x) (ha : a < 1) (hab : a + b < 1) : g 0 = 0 := by
  have h : ∃ x, g x = x := by
    rcases le_total (g 0) 0 with h0 | h0
    · exact intermediate_value_univ₂ (a := 0) (b := g 0) hcont continuous_id h0
        (show g 0 ≤ g (g 0) by rw [hg]; nlinarith)
    · exact intermediate_value_univ₂ (a := g 0) (b := 0) hcont continuous_id
        (show g (g 0) ≤ g 0 by rw [hg]; nlinarith) h0
  obtain ⟨x, hx⟩ := h
  have he := hg x
  rw [hx, hx] at he
  have hx0 : x = 0 := (mul_eq_zero.mp
    (show (1 - (a + b)) * x = 0 by linarith)).resolve_left (sub_pos.mpr hab).ne'
  rwa [hx0] at hx

private lemma increasingOnto {g : ℝ → ℝ} {a b : ℝ} (hcont : Continuous g)
    (hg : ∀ x, g (g x) = a * g x + b * x) (ha : 0 < a) (hb : 0 < b)
    (h0 : g 0 = 0) (hm : Monotone g) : Function.Surjective g := by
  intro y
  rcases le_total 0 y with hy | hy
  · have h : 0 ≤ g (y / b) := h0 ▸ hm (div_nonneg hy hb.le)
    apply intermediate_value_univ 0 (g (y / b)) hcont
    exact ⟨by rwa [h0], by rw [hg, mul_div_cancel₀ _ hb.ne']; exact le_add_of_nonneg_left (mul_nonneg ha.le h)⟩
  · have h : g (y / b) ≤ 0 := h0 ▸ hm (div_nonpos_of_nonpos_of_nonneg hy hb.le)
    apply intermediate_value_univ (g (y / b)) 0 hcont
    exact ⟨by rw [hg, mul_div_cancel₀ _ hb.ne']; exact add_le_of_nonpos_left (mul_nonpos_of_nonneg_of_nonpos ha.le h),
      by rwa [h0]⟩

private lemma absoluteBounds {r s x y : ℝ} (hs : 0 < s) (hr : s < r) :
    (0 ≤ x * y → |s * (y - r * x)| ≤ |r * (y + s * x)|) ∧
    (x * y ≤ 0 → |y + s * x| ≤ |y - r * x|) := by
  have hr' := hs.trans hr
  have hsquare : 0 ≤ r ^ 2 - s ^ 2 := by nlinarith
  constructor
  · intro h
    rw [← sq_le_sq, ← sub_nonneg]
    have he : (r * (y + s * x)) ^ 2 - (s * (y - r * x)) ^ 2 =
        (r ^ 2 - s ^ 2) * y ^ 2 + 2 * r * s * (r + s) * (x * y) := by ring
    rw [he]
    exact add_nonneg (mul_nonneg hsquare (sq_nonneg _)) (mul_nonneg (by positivity) h)
  · intro h
    rw [← sq_le_sq, ← sub_nonneg]
    have he : (y - r * x) ^ 2 - (y + s * x) ^ 2 =
        (r ^ 2 - s ^ 2) * x ^ 2 + 2 * (r + s) * (-(x * y)) := by ring
    rw [he]
    exact add_nonneg (mul_nonneg hsquare (sq_nonneg _))
      (mul_nonneg (by positivity) (neg_nonneg.mpr h))

end

open Topology Filter Polynomial Set

theorem putnam_2001_b5 (a b : ℝ)
(g : ℝ → ℝ)
(abint : 0 < a ∧ a < 1 / 2 ∧ 0 < b ∧ b < 1 / 2)
(gcont : Continuous g)
(hg : ∀ x : ℝ, g (g x) = a * g x + b * x)
: ∃ c : ℝ, ∀ x : ℝ, g x = c * x := by
  obtain ⟨ha, ha', hb, hb'⟩ := abint
  have h0 := zeroFixed gcont hg (by linarith) (by linarith)
  have hinj : Function.Injective g := by
    intro x y h
    have hxy := hg x
    rw [h, hg y] at hxy
    exact mul_left_cancel₀ hb.ne' (add_left_cancel hxy.symm)
  let s := (Real.sqrt (a ^ 2 + 4 * b) - a) / 2
  let r := a + s
  have hsq := Real.sq_sqrt (show 0 ≤ a ^ 2 + 4 * b by positivity)
  have hs : 0 < s := by
    unfold s
    nlinarith [Real.sqrt_nonneg (a ^ 2 + 4 * b)]
  have hr : s < r := by unfold r; linarith
  have hr' := hs.trans hr
  have hprod : r * s = b := by
    unfold r s
    linarith
  let U (x : ℝ) := g x + s * x
  let V (x : ℝ) := g x - r * x
  have hu (x : ℝ) : U (g x) = r * U x := by
    unfold U
    rw [hg, mul_add r, ← mul_assoc r, hprod, show r = a + s from rfl]
    ring
  have hv (x : ℝ) : V (g x) = -s * V x := by
    unfold V
    rw [hg, ← hprod, show r = a + s from rfl]
    ring
  rcases gcont.strictMono_of_inj hinj with hm | hm
  · have onto := increasingOnto gcont hg ha hb h0 hm.monotone
    have hsign (x : ℝ) : 0 ≤ x * g x := by
      rcases le_total 0 x with h | h
      · exact mul_nonneg h (h0 ▸ hm.monotone h)
      · exact mul_nonneg_of_nonpos_of_nonpos h (h0 ▸ hm.monotone h)
    refine ⟨r, fun x => sub_eq_zero.mp ?_⟩
    have hstep (z : ℝ) : ∃ y, |s * V z| = s * |s * V y| ∧ |r * U z| = r * |r * U y| := by
      obtain ⟨y, rfl⟩ := onto z
      refine ⟨y, ?_⟩
      simp only [hu, hv, abs_mul, abs_neg, abs_of_pos hs, abs_of_pos hr', and_self]
    have h := eliminateComponent (fun z => s * V z) (fun z => r * U z) hs hr
      (fun z => (absoluteBounds hs hr).1 (hsign z)) hstep x
    exact (mul_eq_zero.mp h).resolve_left hs.ne'
  · have hsign (x : ℝ) : x * g x ≤ 0 := by
      rcases le_total 0 x with h | h
      · exact mul_nonpos_of_nonneg_of_nonpos h (h0 ▸ hm.antitone h)
      · exact mul_nonpos_of_nonpos_of_nonneg h (h0 ▸ hm.antitone h)
    have hstep (z : ℝ) : ∃ y, |U z| = r⁻¹ * |U y| ∧ |V z| = s⁻¹ * |V y| := by
      refine ⟨g z, ?_⟩
      rw [hu, hv, abs_mul, abs_mul, abs_neg, abs_of_pos hr', abs_of_pos hs,
        inv_mul_cancel_left₀ hr'.ne', inv_mul_cancel_left₀ hs.ne']
      exact ⟨rfl, rfl⟩
    refine ⟨-s, fun x => ?_⟩
    have h := eliminateComponent U V (inv_pos.mpr hr')
      (by simpa only [one_div] using one_div_lt_one_div_of_lt hs hr)
      (fun z => (absoluteBounds hs hr).2 (hsign z)) hstep x
    unfold U at h
    linarith
