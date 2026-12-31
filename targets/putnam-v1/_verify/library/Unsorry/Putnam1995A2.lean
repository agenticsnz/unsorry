import Mathlib

section

open Set Real Filter Topology MeasureTheory

private noncomputable def gap95 (a x : ℝ) := √(√(x + a) - √x)

private lemma cont95 (a : ℝ) : Continuous (gap95 a) := by unfold gap95; fun_prop

private lemma zero95 {a : ℝ} (ha : 0 < a) : Tendsto (gap95 a) atTop (𝓝 0) := by
  have ht : Tendsto (fun x : ℝ => √(x + a) + √x) atTop atTop :=
    tendsto_atTop_mono (f := fun x : ℝ => √x) (fun x => le_add_of_nonneg_left (sqrt_nonneg _))
      Real.tendsto_sqrt_atTop
  have h := (tendsto_const_nhds (x := a) |>.div_atTop ht).sqrt
  rw [sqrt_zero] at h
  apply h.congr'
  filter_upwards [eventually_gt_atTop 0] with x hx
  unfold gap95
  congr 1
  rw [div_eq_iff (by positivity)]
  nlinarith [Real.sq_sqrt hx.le, Real.sq_sqrt (show 0 ≤ x + a by linarith)]

private lemma shift95 {b : ℝ} (hb : 0 < b) :
    Tendsto (fun t => ∫ x in (t - b)..t, gap95 b x) atTop (𝓝 0) := by
  refine Metric.tendsto_nhds.mpr fun ε he => ?_
  obtain ⟨M, hM⟩ := eventually_atTop.mp
    (Metric.tendsto_nhds.mp (zero95 hb) (ε / (2 * b)) (by positivity))
  filter_upwards [eventually_ge_atTop (M + b)] with t ht
  rw [dist_zero_right]
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (a := t - b) (b := t) (f := gap95 b) (C := ε / (2 * b)) (by
      intro x hx
      rw [uIoc_of_le (by linarith : t - b ≤ t)] at hx
      simpa only [dist_zero_right] using (hM x (by linarith [hx.1])).le)
  rw [show t - (t - b) = b by ring, abs_of_pos hb] at h
  exact h.trans_lt (by field_simp; linarith)

-- A strict gap in the parameters gives a uniform positive integral on each [t, 2t].
private lemma positive95 {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (h : b < a) :
    ∀ᶠ t : ℝ in atTop, (a - b) / 8 ≤ ∫ x in t..2 * t, gap95 a x - gap95 b x := by
  obtain ⟨A, hA⟩ := eventually_atTop.mp ((zero95 ha).eventually (gt_mem_nhds zero_lt_one))
  obtain ⟨B, hB⟩ := eventually_atTop.mp ((zero95 hb).eventually (gt_mem_nhds zero_lt_one))
  filter_upwards [eventually_ge_atTop A, eventually_ge_atTop B,
    eventually_ge_atTop 1, eventually_ge_atTop a] with t htA htB ht1 hta
  have ht : 0 < t := by linarith
  have hc : Continuous (fun x => gap95 a x - gap95 b x) := (cont95 a).sub (cont95 b)
  have hi : (∫ _x in t..2 * t, (a - b) / (8 * t)) ≤
      ∫ x in t..2 * t, gap95 a x - gap95 b x := by
    apply intervalIntegral.integral_mono_on (by linarith) intervalIntegrable_const
      (hc.intervalIntegrable _ _)
    intro x hx
    have hx0 : 0 < x := ht.trans_le hx.1
    have ea : (gap95 a x) ^ 2 = √(x + a) - √x :=
      Real.sq_sqrt (sub_nonneg.mpr (Real.sqrt_le_sqrt (by linarith)))
    have eb : (gap95 b x) ^ 2 = √(x + b) - √x :=
      Real.sq_sqrt (sub_nonneg.mpr (Real.sqrt_le_sqrt (by linarith)))
    have he : a - b = (gap95 a x - gap95 b x) *
        ((gap95 a x + gap95 b x) * (√(x + a) + √(x + b))) := by
      rw [← mul_assoc, mul_comm (gap95 a x - gap95 b x), ← sq_sub_sq, ea, eb]
      nlinarith [Real.sq_sqrt (show 0 ≤ x + a by linarith),
        Real.sq_sqrt (show 0 ≤ x + b by linarith)]
    have le : gap95 b x ≤ gap95 a x := Real.sqrt_le_sqrt
      (sub_le_sub (Real.sqrt_le_sqrt (by linarith)) le_rfl)
    have la : √(x + a) ≤ 2 * t :=
      Real.sqrt_le_iff.mpr ⟨by positivity, by nlinarith [hx.2]⟩
    have lb : √(x + b) ≤ 2 * t :=
      Real.sqrt_le_iff.mpr ⟨by positivity, by nlinarith [hx.2]⟩
    rw [div_le_iff₀ (by positivity), he]
    refine mul_le_mul_of_nonneg_left ?_ (sub_nonneg.mpr le)
    have ls : gap95 a x + gap95 b x ≤ 2 := by
      linarith [hA x (htA.trans hx.1), hB x (htB.trans hx.1)]
    nlinarith [mul_le_mul_of_nonneg_right ls
      (show 0 ≤ √(x + a) + √(x + b) by positivity)]
  rw [intervalIntegral.integral_const, smul_eq_mul, show 2*t - t = t by ring] at hi
  convert hi using 1
  field_simp

private lemma criterion95 (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    (∃ l : ℝ, Tendsto (fun t : ℝ => ∫ x in Icc b t,
      gap95 a x - gap95 b (x - b)) atTop (𝓝 l)) ↔ a = b := by
  let G (t : ℝ) := ∫ x in b..t, gap95 a x - gap95 b x
  let H (t : ℝ) := ∫ x in (t - b)..t, gap95 b x
  let c := ∫ x in (0 : ℝ)..b, gap95 b x
  let I (t : ℝ) := ∫ x in Icc b t, gap95 a x - gap95 b (x - b)
  have he : ∀ᶠ t in atTop, I t = G t + H t - c := by
    filter_upwards [eventually_ge_atTop b] with t ht
    have shift : Continuous (fun x => gap95 b (x - b)) :=
      (cont95 b).comp (continuous_id.sub continuous_const)
    have hi (u v : ℝ) := (cont95 b).intervalIntegrable (μ := volume) u v
    unfold I G H c
    rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le ht,
      intervalIntegral.integral_sub ((cont95 a).intervalIntegrable _ _) (shift.intervalIntegrable _ _),
      intervalIntegral.integral_comp_sub_right (gap95 b), sub_self,
      intervalIntegral.integral_sub ((cont95 a).intervalIntegrable _ _) (hi _ _)]
    linarith [intervalIntegral.integral_add_adjacent_intervals (hi 0 (t-b)) (hi (t-b) t),
      intervalIntegral.integral_add_adjacent_intervals (hi 0 b) (hi b t)]
  have hH : Tendsto H atTop (𝓝 0) := shift95 hb
  constructor
  · rintro ⟨l, hl⟩
    have hI : Tendsto I atTop (𝓝 l) := hl
    have hG : Tendsto G atTop (𝓝 (l - 0 + c)) := by
      apply ((hI.sub hH).add_const c).congr'
      filter_upwards [he] with t ht
      linarith
    have ht : Tendsto (fun t : ℝ => 2 * t) atTop atTop :=
      tendsto_atTop_mono' _ (eventually_atTop.2 ⟨0, fun t ht => by
        change t ≤ 2 * t; linarith⟩) tendsto_id
    have hdiff : Tendsto (fun t : ℝ => ∫ x in t..2*t, gap95 a x - gap95 b x) atTop (𝓝 0) := by
      have hlim := (hG.comp ht).sub hG
      rw [sub_self] at hlim
      apply hlim.congr
      intro t
      have hi (u v : ℝ) := ((cont95 a).sub (cont95 b)).intervalIntegrable (μ := volume) u v
      change G (2*t) - G t = _
      unfold G
      linarith [intervalIntegral.integral_add_adjacent_intervals (hi b t) (hi t (2*t))]
    rcases lt_trichotomy a b with h | h | h
    · have hi := hdiff.neg
      rw [neg_zero] at hi
      have h' : Tendsto (fun t : ℝ => ∫ x in t..2*t, gap95 b x - gap95 a x) atTop (𝓝 0) := by
        apply hi.congr
        intro t
        rw [← intervalIntegral.integral_neg]
        simp
      linarith [ge_of_tendsto h' (positive95 hb ha h)]
    · exact h
    · linarith [ge_of_tendsto hdiff (positive95 ha hb h)]
  · rintro rfl
    refine ⟨0 - c, (hH.sub_const c).congr' ?_⟩
    filter_upwards [he] with t ht
    simpa [G, I] using ht.symm

end

open Filter Topology Real
abbrev putnam_1995_a2_solution : Set (ℝ × ℝ) := {x | let ⟨a,b⟩ := x; a = b}

theorem putnam_1995_a2 (habconv : (ℝ × ℝ) → Prop)
(habconv_def : habconv = fun ⟨a,b⟩ =>
∃ limit : ℝ, Tendsto (fun t : ℝ => ∫ x in (Set.Icc b t), (sqrt (sqrt (x + a) - sqrt x) - sqrt (sqrt x - sqrt (x - b)))) atTop (𝓝 limit))
: ∀ ab : ℝ × ℝ, ab.1 > 0 ∧ ab.2 > 0 → (habconv ab ↔ ab ∈ putnam_1995_a2_solution) := by
  rintro ⟨a, b⟩ ⟨ha, hb⟩
  rw [habconv_def]
  simpa [gap95, putnam_1995_a2_solution, sub_add_cancel] using criterion95 a b ha hb
