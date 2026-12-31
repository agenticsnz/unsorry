import Mathlib

section

open Real Set Filter Topology MeasureTheory

private noncomputable def d83 (x : ℝ) := min (x - ⌊x⌋) (⌈x⌉ - x)

private lemma value83 {x : ℝ} {k : ℕ} (hl : k ≤ x) (hu : x ≤ (k:ℝ)+1) :
    d83 x = min (x-k) (k+1-x) := by
  unfold d83
  rcases hl.eq_or_lt with hx | hx
  · subst x
    simp
  rcases hu.eq_or_lt with hx' | hx'
  · subst x
    simp
  have hf : ⌊x⌋ = (k:ℤ) := Int.floor_eq_iff.mpr (by push_cast; exact ⟨hl,hx'⟩)
  have hc : ⌈x⌉ = (k:ℤ)+1 := Int.ceil_eq_iff.mpr (by push_cast; constructor <;> linarith)
  rw [hf, hc]
  push_cast
  rfl

private lemma reciprocal83 {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (t : ℝ) :
    IntervalIntegrable (fun x => t / x) volume a b ∧
      ∫ x in a..b, t / x = t * log (b / a) := by
  constructor
  · refine (continuousOn_const.div continuousOn_id ?_).intervalIntegrable
    intro x hx
    exact (lt_of_lt_of_le (lt_min ha hb) hx.1).ne'
  · simp_rw [div_eq_mul_inv]
    rw [intervalIntegral.integral_const_mul, integral_inv_of_pos ha hb, div_eq_mul_inv b]

private lemma part83 {t : ℝ} (ht : 0 < t) {k : ℕ} (hk : 0 < k) :
    IntervalIntegrable (fun x => d83 (t/x)) volume (t/(k+1)) (t/k) ∧
      ∫ x in (t/(k+1))..(t/k), d83 (t/x) =
        t * log (((k:ℝ)+1/2)^2 / (k*(k+1))) := by
  let a := t / (k+1)
  let b := t / (k+1/2)
  let c := t / k
  have hp : (0:ℝ) < k := by positivity
  have ha : 0 < a := by unfold a; positivity
  have hb : 0 < b := by unfold b; positivity
  have hc : 0 < c := by unfold c; positivity
  have hab : a ≤ b :=
    div_le_div_of_nonneg_left ht.le (by positivity) (by linarith : (k:ℝ)+1/2 ≤ k+1)
  have hbc : b ≤ c :=
    div_le_div_of_nonneg_left ht.le hp (by linarith : (k:ℝ) ≤ k+1/2)
  have h₁ : EqOn (fun x => d83 (t/x)) (fun x => k+1-t/x) (uIcc a b) := by
    rw [uIcc_of_le hab]
    intro x hx
    have hx' : 0 < x := ha.trans_le hx.1
    have hxl : (k:ℝ)+1/2 ≤ t/x := (le_div_iff₀ hx').mpr
      (by rw [mul_comm]; exact (le_div_iff₀ (by positivity)).mp hx.2)
    have hxu : t/x ≤ (k:ℝ)+1 := (div_le_iff₀ hx').mpr
      (by rw [mul_comm]; exact (div_le_iff₀ (by positivity)).mp hx.1)
    exact (value83 (by linarith) hxu).trans (min_eq_right (by linarith))
  have h₂ : EqOn (fun x => d83 (t/x)) (fun x => t/x-k) (uIcc b c) := by
    rw [uIcc_of_le hbc]
    intro x hx
    have hx' : 0 < x := hb.trans_le hx.1
    have hxl : (k:ℝ) ≤ t/x := (le_div_iff₀ hx').mpr
      (by rw [mul_comm]; exact (le_div_iff₀ hp).mp hx.2)
    have hxu : t/x ≤ (k:ℝ)+1/2 := (div_le_iff₀ hx').mpr
      (by rw [mul_comm]; exact (div_le_iff₀ (by positivity)).mp hx.1)
    exact (value83 hxl (by linarith)).trans (min_eq_left (by linarith))
  obtain ⟨hi,hi'⟩ := reciprocal83 ha hb t
  obtain ⟨hj,hj'⟩ := reciprocal83 hb hc t
  have hu := (intervalIntegrable_congr (h₁.mono uIoc_subset_uIcc)).mpr
    (IntervalIntegrable.sub intervalIntegrable_const hi)
  have hv := (intervalIntegrable_congr (h₂.mono uIoc_subset_uIcc)).mpr
    (hj.sub intervalIntegrable_const)
  refine ⟨hu.trans hv, ?_⟩
  rw [← intervalIntegral.integral_add_adjacent_intervals hu hv,
    intervalIntegral.integral_congr h₁, intervalIntegral.integral_congr h₂,
    intervalIntegral.integral_sub intervalIntegrable_const hi, hi',
    intervalIntegral.integral_sub hj intervalIntegrable_const, hj',
    intervalIntegral.integral_const, intervalIntegral.integral_const, smul_eq_mul, smul_eq_mul]
  have he : (b-a) * (k+1) - (c-b) * k = 0 := by
    unfold a b c
    field_simp
    ring
  rw [show ((k:ℝ)+1/2)^2 / (k*(k+1)) = (c/b)/(b/a) by
        unfold a b c; field_simp,
      log_div (show c/b ≠ 0 by positivity) (show b/a ≠ 0 by positivity)]
  linarith

private noncomputable def W83 (n : ℕ) : ℝ :=
  ∏ k ∈ Finset.Icc 1 n, (2 * (k:ℝ) / (2 * k - 1)) * (2 * k / (2 * k + 1))

private noncomputable def G83 (n : ℕ) := (2 * (n:ℝ) + 1) / (n+1) / W83 n

private lemma wallis83 (n : ℕ) :
    G83 (n+1) = G83 n * (((n+1:ℕ):ℝ)+1/2)^2 / (((n+1:ℕ):ℝ)*((n+1:ℕ)+1:ℝ)) := by
  have hw : 0 < W83 n := by
    apply Finset.prod_pos
    intro k hk
    have h : (1:ℝ) ≤ k := by exact_mod_cast (Finset.mem_Icc.mp hk).1
    have : 0 < 2 * (k:ℝ) - 1 := by linarith
    have : 0 < (k:ℝ) := by linarith
    positivity
  unfold G83
  have he : W83 (n+1) = W83 n *
      (2 * ((n:ℝ)+1) / (2 * (n+1) - 1) * (2 * (n+1) / (2 * (n+1) + 1))) := by
    unfold W83
    rw [Finset.prod_Icc_succ_top (by omega : 1 ≤ n+1)]
    push_cast
    rfl
  rw [he]
  push_cast
  have hn : 0 < 2 * ((n:ℝ)+1) - 1 := by linarith [Nat.cast_nonneg (α := ℝ) n]
  field_simp
  ring

private lemma total83 {t : ℝ} (ht : 0 < t) (n : ℕ) :
    0 < G83 n ∧ IntervalIntegrable (fun x => d83 (t/x)) volume (t/(n+1)) t ∧
      ∫ x in (t/(n+1))..t, d83 (t/x) = t * log (G83 n) := by
  induction n with
  | zero => simp [G83, W83]
  | succ n ih =>
    obtain ⟨hp,hi,he⟩ := ih
    obtain ⟨hj,he'⟩ := part83 ht (Nat.succ_pos n)
    rw [wallis83, mul_div_assoc]
    push_cast at hj he' ⊢
    refine ⟨by positivity, hj.trans hi, ?_⟩
    rw [← intervalIntegral.integral_add_adjacent_intervals hj hi, he', he,
      log_mul hp.ne' (by positivity)]
    ring

end

open Nat Filter Topology Real
noncomputable abbrev putnam_1983_b5_solution : ℝ := log (4 / Real.pi)

theorem putnam_1983_b5 (dist_fun : ℝ → ℝ)
(hdist_fun : dist_fun = fun (x : ℝ) ↦ min (x - ⌊x⌋) (⌈x⌉ - x))
(fact : Tendsto (fun N ↦ ∏ n ∈ Finset.Icc 1 N, (2 * n / (2 * n - 1)) * (2 * n / (2 * n + 1)) : ℕ → ℝ) atTop (𝓝 (Real.pi / 2)))
: (Tendsto (fun n ↦ (1 / n) * ∫ x in (1)..n, dist_fun (n / x) : ℕ → ℝ) atTop (𝓝 putnam_1983_b5_solution)) := by
  have hw : Tendsto W83 atTop (𝓝 (Real.pi / 2)) := fact
  have htop : Tendsto (fun n : ℕ => (n:ℝ)+1) atTop atTop :=
    tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
  have hratio : Tendsto (fun n : ℕ => (2 * (n:ℝ) + 1) / (n+1)) atTop (𝓝 2) := by
    have h := htop.inv_tendsto_atTop.const_sub 2
    rw [sub_zero] at h
    exact h.congr' (Eventually.of_forall fun n => by simp only [Pi.inv_apply]; field_simp; ring)
  have hh : Tendsto (fun n => log (G83 n)) atTop (𝓝 putnam_1983_b5_solution) := by
    unfold putnam_1983_b5_solution
    rw [show 4 / Real.pi = 2 / (Real.pi / 2) by ring]
    exact (hratio.div hw (by positivity)).log (by positivity)
  apply (tendsto_add_atTop_iff_nat 1).mp
  refine hh.congr' (Eventually.of_forall (fun n => ?_))
  have ht : 0 < (n:ℝ)+1 := by positivity
  have h := (total83 ht n).2.2
  rw [div_self ht.ne'] at h
  rw [hdist_fun]
  push_cast
  change log (G83 n) = 1 / ((n:ℝ)+1) * ∫ x in (1:ℝ)..(n+1), d83 ((n+1)/x)
  rw [h]
  field_simp
