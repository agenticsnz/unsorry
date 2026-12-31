import Mathlib

section

open Set Topology Filter
open scoped Classical

private lemma rolle61 (g : ℝ → ℝ) (hd : Differentiable ℝ g) (hper : g 0 = g 1)
    (hb : g 0 = 0 ∨ deriv g 0 = 0) (s : Finset (Set.Ico (0 : ℝ) 1))
    (hs : ∀ t ∈ s, g t = 0) :
    ∃ u : Finset (Set.Ico (0 : ℝ) 1),
      Disjoint s u ∧ u.card = s.card ∧ ∀ t ∈ u, deriv g t = 0 := by
  classical
  -- Choose one critical point in the gap after each zero.
  have pick (x : ↥s) : ∃ z : Ico (0 : ℝ) 1, deriv g z = 0 ∧
      (x.val < z ∨ (z.val = 0 ∧ g 0 ≠ 0)) ∧
      ∀ y : ↥s, x.val < y.val → 0 < z.val ∧ z < y.val := by
    let later := s.filter (x.val < ·)
    by_cases h : later.Nonempty
    · let b := later.min' h
      have hbmem : b ∈ s ∧ x.val < b := Finset.mem_filter.mp (later.min'_mem h)
      obtain ⟨z, ⟨hxz, hzb⟩, hz⟩ := exists_deriv_eq_zero (show x.val.val < b.val from hbmem.2)
        hd.continuous.continuousOn ((hs _ x.property).trans (hs _ hbmem.1).symm)
      have hpos := lt_of_le_of_lt x.val.property.1 hxz
      refine ⟨⟨z, hpos.le, hzb.trans b.property.2⟩, hz, Or.inl hxz, ?_⟩
      intro y hxy
      have hby : b ≤ y.val := later.min'_le _ (Finset.mem_filter.mpr ⟨y.property, hxy⟩)
      exact ⟨hpos, hzb.trans_le (show b.val ≤ y.val.val from hby)⟩
    · -- For the last gap use the endpoint 1, or the critical point 0.
      have hlast (y : ↥s) (hxy : x.val < y.val) : False :=
        h ⟨y.val, Finset.mem_filter.mpr ⟨y.property, hxy⟩⟩
      by_cases h0 : g 0 = 0
      · obtain ⟨z, ⟨hxz, hz1⟩, hz⟩ := exists_deriv_eq_zero x.val.property.2
          hd.continuous.continuousOn ((hs _ x.property).trans (h0.symm.trans hper))
        exact ⟨⟨z, x.val.property.1.trans hxz.le, hz1⟩, hz, Or.inl hxz,
          fun y hxy => (hlast y hxy).elim⟩
      · exact ⟨⟨0, le_rfl, zero_lt_one⟩, hb.resolve_left h0, Or.inr ⟨rfl, h0⟩,
          fun y hxy => (hlast y hxy).elim⟩
  choose f hf hafter hsep using pick
  have hne (x y : ↥s) (hlt : x.val < y.val) : f x ≠ f y := by
    obtain ⟨hpos, hxy⟩ := hsep x y hlt
    intro he
    rw [he] at hpos hxy
    rcases hafter y with hy | hy
    · exact lt_asymm hxy hy
    · exact hpos.ne' hy.1
  have hinj : Function.Injective f := by
    intro x y he
    rcases lt_trichotomy x.val y.val with h | h | h
    · exact (hne x y h he).elim
    · exact Subtype.ext h
    · exact (hne y x h he.symm).elim
  refine ⟨s.attach.image f, Finset.disjoint_left.mpr ?_, ?_, ?_⟩
  · intro z hz hz'
    obtain ⟨x, -, rfl⟩ := Finset.mem_image.mp hz'
    rcases hafter x with hx | hx
    · exact lt_irrefl (f x) (hsep x ⟨f x, hz⟩ hx).2
    · exact hx.2 ((congrArg g hx.1.symm).trans (hs _ hz))
  · rw [Finset.card_image_of_injective _ hinj, Finset.card_attach]
  · intro z hz
    obtain ⟨x, -, rfl⟩ := Finset.mem_image.mp hz
    exact hf x

private abbrev PeriodPoint := Set.Ico (0 : ℝ) 1

private def finiteOrderZeros (g : ℝ → ℝ) : Prop :=
  {t : PeriodPoint | g t = 0}.Finite ∧ ∀ t : PeriodPoint, ∃ n, iteratedDeriv n g t ≠ 0

private def recordsOrders (mult : (ℝ → ℝ) → ℝ → ℕ) : Prop :=
  ∀ g : ℝ → ℝ, ∀ t : ℝ, (∃ c : ℕ, iteratedDeriv c g t ≠ 0) →
    iteratedDeriv (mult g t) g t ≠ 0 ∧ ∀ k < mult g t, iteratedDeriv k g t = 0

private def betweenRoots (g : ℝ → ℝ) : Prop :=
  ∀ s : Finset PeriodPoint, (∀ t ∈ s, g t = 0) →
    ∃ u : Finset PeriodPoint, Disjoint s u ∧ u.card = s.card ∧ ∀ t ∈ u, deriv g t = 0

private lemma descendRoots {g : ℝ → ℝ} (hr : betweenRoots g) (hd : finiteOrderZeros (deriv g)) :
    finiteOrderZeros g := by
  constructor
  · by_contra hinf
    obtain ⟨s, hs, hn⟩ := Set.Infinite.exists_subset_card_eq hinf (hd.1.toFinset.card + 1)
    obtain ⟨u, _, hu, hz⟩ := hr s fun t ht => hs ht
    have hsub : u ⊆ hd.1.toFinset := fun t ht => hd.1.mem_toFinset.mpr (hz t ht)
    have hcard := Finset.card_le_card hsub
    omega
  · intro t
    obtain ⟨n, hn⟩ := hd.2 t
    exact ⟨n + 1, by rwa [iteratedDeriv_succ']⟩

private lemma nonzeroOrder {mult : (ℝ → ℝ) → ℝ → ℕ} (hm : recordsOrders mult)
    {g : ℝ → ℝ} {t : ℝ} (h : g t ≠ 0) : mult g t = 0 := by
  by_contra! he
  have hn := (hm g t ⟨0, by simpa only [iteratedDeriv_zero]⟩).2 0 (Nat.pos_of_ne_zero he)
  exact h (by simpa only [iteratedDeriv_zero] using hn)

private lemma orderStep {mult : (ℝ → ℝ) → ℝ → ℕ} (hm : recordsOrders mult)
    {g : ℝ → ℝ} {t : ℝ} (h : g t = 0) (hx : ∃ c, iteratedDeriv c (deriv g) t ≠ 0) :
    mult g t = mult (deriv g) t + 1 := by
  obtain ⟨hd, hl⟩ := hm (deriv g) t hx
  rw [← iteratedDeriv_succ'] at hd
  obtain ⟨hg, hk⟩ := hm g t ⟨_, hd⟩
  apply le_antisymm
  · exact le_of_not_gt fun e => hd (hk _ e)
  · cases he : mult g t with
    | zero => rw [he, iteratedDeriv_zero] at hg; contradiction
    | succ k =>
      rw [he, iteratedDeriv_succ'] at hg
      exact Nat.succ_le_succ (le_of_not_gt fun e => hg (hl _ e))

private lemma totalStep {mult : (ℝ → ℝ) → ℝ → ℕ} (hm : recordsOrders mult)
    {g : ℝ → ℝ} (hr : betweenRoots g) (hd : finiteOrderZeros (deriv g)) :
    (∑' t : PeriodPoint, mult g t) ≤ ∑' t : PeriodPoint, mult (deriv g) t := by
  let s := (descendRoots hr hd).1.toFinset
  have hs (t : PeriodPoint) : t ∈ s ↔ g t = 0 := Set.Finite.mem_toFinset _
  obtain ⟨u, hsu, hu, hz⟩ := hr s (fun t ht => (hs t).mp ht)
  let v := (s ∪ u) ∪ hd.1.toFinset
  have h₁ (t : PeriodPoint) (ht : t ∉ s) : mult g t = 0 :=
    nonzeroOrder hm (mt (hs t).mpr ht)
  have h₂ (t : PeriodPoint) (ht : t ∉ v) : mult (deriv g) t = 0 :=
    nonzeroOrder hm (fun h => ht (Finset.mem_union_right _ (hd.1.mem_toFinset.mpr h)))
  rw [tsum_eq_sum h₁, tsum_eq_sum h₂]
  refine le_trans ?_ (Finset.sum_le_sum_of_subset_of_nonneg
    (show s ∪ u ⊆ v from Finset.subset_union_left) (fun _ _ _ => Nat.zero_le _))
  rw [Finset.sum_union hsu]
  calc
    _ = ∑ t ∈ s, (mult (deriv g) t + 1) :=
      Finset.sum_congr rfl fun t ht => orderStep hm ((hs t).mp ht) (hd.2 t)
    _ = (∑ t ∈ s, mult (deriv g) t) + ∑ _ ∈ u, 1 := by
      rw [Finset.sum_add_distrib, Finset.sum_const, Finset.sum_const, hu]
    _ ≤ _ := by
      refine Nat.add_le_add_left (Finset.sum_le_sum fun t ht => ?_) _
      have h := (hm (deriv g) t (hd.2 t)).1
      exact Nat.pos_of_ne_zero fun he => h (by rw [he, iteratedDeriv_zero]; exact hz t ht)

private lemma simpleOrderTotal {mult : (ℝ → ℝ) → ℝ → ℕ} (hm : recordsOrders mult)
    {g : ℝ → ℝ} (s : Finset PeriodPoint) (hs : ∀ t : PeriodPoint, t ∈ s ↔ g t = 0)
    (hd : ∀ t : ℝ, g t = 0 → deriv g t ≠ 0) :
    finiteOrderZeros g ∧ (∑' t : PeriodPoint, mult g t) = s.card := by
  constructor
  · constructor
    · exact s.finite_toSet.subset (fun t ht => (hs t).mpr ht)
    · intro t
      by_cases hz : g t = 0
      · exact ⟨1, by rw [iteratedDeriv_one]; exact hd t hz⟩
      · exact ⟨0, by rwa [iteratedDeriv_zero]⟩
  · rw [tsum_eq_sum (s := s) (fun t ht => nonzeroOrder hm (mt (hs t).mpr ht))]
    have ho (t) (ht : t ∈ s) : mult g t = 1 := by
      have h := (hs t).mp ht
      have h' := hd t h
      rw [orderStep hm h ⟨0, by rwa [iteratedDeriv_zero]⟩, nonzeroOrder hm h']
    rw [Finset.sum_congr rfl ho]
    simp

private lemma simpleAt61 (N : ℕ) (g : ℝ → ℝ) (c : ℝ)
    (hclose : ∀ t, |g t / c - Real.sin (2 * Real.pi * N * t)| < 1/2)
    (hder : ∀ t, |deriv g t / (c * (2 * Real.pi * N)) - Real.cos (2 * Real.pi * N * t)| < 1/2)
    (t : ℝ) (ht : g t = 0) : deriv g t ≠ 0 := by
  intro he
  have hh := hclose t
  have hk := hder t
  rw [ht, zero_div, zero_sub, abs_neg, abs_lt] at hh
  rw [he, zero_div, zero_sub, abs_neg, abs_lt] at hk
  nlinarith [Real.sin_sq_add_cos_sq (2 * Real.pi * N * t),
    mul_pos (sub_pos.mpr hh.2) (sub_pos.mpr hh.1),
    mul_pos (sub_pos.mpr hk.2) (sub_pos.mpr hk.1)]

private lemma finishCount61 (f : ℝ → ℝ) (mult : (ℝ → ℝ) → ℝ → ℕ) (M : ℕ → ℕ) (r : ℕ)
    (hm : recordsOrders mult)
    (hM : ∀ k, M k = ∑' t : PeriodPoint, mult (iteratedDeriv k f) t)
    (hb : ∀ k, betweenRoots (iteratedDeriv k f))
    (hlarge : ∀ᶠ k : ℕ in atTop, finiteOrderZeros (iteratedDeriv (4*k) f) ∧ M (4*k) = r) :
    (∀ i j : ℕ, i ≤ j → M i ≤ M j) ∧ Tendsto M atTop (𝓝 r) := by
  obtain ⟨K, hK⟩ := eventually_atTop.mp hlarge
  have hall (j : ℕ) : finiteOrderZeros (iteratedDeriv j f) := by
    have hj : j ≤ 4 * (K + j) := by omega
    apply Nat.decreasingInduction' (P := fun n => finiteOrderZeros (iteratedDeriv n f)) _ hj
      (hK (K + j) (by omega)).1
    intro k _ _ hk
    rw [iteratedDeriv_succ] at hk
    exact descendRoots (hb k) hk
  have hmono : Monotone M := by
    apply monotone_nat_of_le_succ
    intro k
    have hk := hall (k + 1)
    rw [iteratedDeriv_succ] at hk
    rw [hM, hM, iteratedDeriv_succ]
    exact totalStep hm (hb k) hk
  refine ⟨fun _ _ hij => hmono hij, tendsto_const_nhds.congr' ?_⟩
  filter_upwards [eventually_ge_atTop (4 * K)] with j hj
  exact le_antisymm ((hK K le_rfl).2.symm.le.trans (hmono hj))
    ((hmono (by omega : j ≤ 4 * j)).trans (hK j (by omega)).2.le)

private lemma existsCellRoot61 {w : ℝ} (hw : 0 < w) (g : ℝ → ℝ)
    (hd : Differentiable ℝ g) (c : ℝ) (hc : c ≠ 0)
    (hclose : ∀ t, |g t / c - Real.sin (w * t)| < 1/2) (j : ℕ) :
    ∃ t, w * t - j * Real.pi ∈ Ioo (-(Real.pi / 2)) (Real.pi / 2) ∧ g t = 0 := by
  let f := fun t => (-1 : ℝ)^j * (g t / c)
  have hshift (t : ℝ) : |f t - Real.sin (w * t - j * Real.pi)| < 1/2 := by
    unfold f
    rw [Real.sin_sub_nat_mul_pi, ← mul_sub, abs_mul, abs_neg_one_pow, one_mul]
    exact hclose t
  let a := (j * Real.pi - Real.pi / 2) / w
  let b := (j * Real.pi + Real.pi / 2) / w
  have ha : w * a - j * Real.pi = -(Real.pi / 2) := by
    unfold a
    rw [mul_div_cancel₀ _ hw.ne']
    ring
  have hb : w * b - j * Real.pi = Real.pi / 2 := by
    unfold b
    rw [mul_div_cancel₀ _ hw.ne']
    ring
  have hab : a ≤ b := by
    apply le_of_mul_le_mul_left _ hw
    linarith only [ha, hb, Real.pi_pos]
  have hsign : 0 ∈ Ioo (f a) (f b) := by
    have h₁ := (abs_lt.mp (hshift a)).2
    have h₂ := (abs_lt.mp (hshift b)).1
    rw [ha, Real.sin_neg, Real.sin_pi_div_two] at h₁
    rw [hb, Real.sin_pi_div_two] at h₂
    exact ⟨by linarith only [h₁], by linarith only [h₂]⟩
  have hf : Continuous f := continuous_const.mul (hd.continuous.div_const c)
  obtain ⟨t, ⟨hat, htb⟩, ht⟩ := intermediate_value_Ioo hab hf.continuousOn hsign
  refine ⟨t, ?_, ?_⟩
  · rw [← ha, ← hb]
    exact ⟨sub_lt_sub_right (mul_lt_mul_of_pos_left hat hw) _,
      sub_lt_sub_right (mul_lt_mul_of_pos_left htb hw) _⟩
  · have hratio : g t / c = 0 := (mul_eq_zero.mp ht).resolve_left (by positivity)
    exact (div_eq_zero_iff.mp hratio).resolve_right hc

private lemma uniqueCellRoot61 {w : ℝ} (hw : 0 < w) (g : ℝ → ℝ)
    (hd : Differentiable ℝ g) (c : ℝ)
    (hclose : ∀ t, |g t / c - Real.sin (w * t)| < 1/2)
    (hder : ∀ t, |deriv g t / (c * w) - Real.cos (w * t)| < 1/2) (j : ℕ)
    {x y : ℝ} (hx : w * x - j * Real.pi ∈ Icc (-(Real.pi / 2)) (Real.pi / 2))
    (hy : w * y - j * Real.pi ∈ Icc (-(Real.pi / 2)) (Real.pi / 2))
    (hgx : g x = 0) (hgy : g y = 0) : x = y := by
  have hsin (t : ℝ) (ht : g t = 0) : |Real.sin (w * t - j * Real.pi)| < 1/2 := by
    rw [Real.sin_sub_nat_mul_pi, abs_mul, abs_neg_one_pow, one_mul]
    simpa only [ht, zero_div, zero_sub, abs_neg] using hclose t
  wlog hxy : x < y generalizing x y
  · rcases lt_or_eq_of_le (le_of_not_gt hxy) with hyx | hyx
    · exact (this hy hx hgy hgx hyx).symm
    · exact hyx.symm
  obtain ⟨z, ⟨hxz, hzy⟩, hz⟩ :=
    exists_deriv_eq_zero hxy hd.continuous.continuousOn (hgx.trans hgy.symm)
  have h₁ := sub_lt_sub_right (mul_lt_mul_of_pos_left hxz hw) (j * Real.pi)
  have h₂ := sub_lt_sub_right (mul_lt_mul_of_pos_left hzy hw) (j * Real.pi)
  have hmem : w * z - j * Real.pi ∈ Icc (-(Real.pi / 2)) (Real.pi / 2) :=
    ⟨hx.1.trans h₁.le, h₂.le.trans hy.2⟩
  have hs : |Real.sin (w * z - j * Real.pi)| < 1/2 := abs_lt.mpr
    ⟨(abs_lt.mp (hsin x hgx)).1.trans (Real.strictMonoOn_sin hx hmem h₁),
     (Real.strictMonoOn_sin hmem hy h₂).trans (abs_lt.mp (hsin y hgy)).2⟩
  have hcos : |Real.cos (w * z - j * Real.pi)| < 1/2 := by
    rw [Real.cos_sub_nat_mul_pi, abs_mul, abs_neg_one_pow, one_mul]
    simpa only [hz, zero_div, zero_sub, abs_neg] using hder z
  have hs₂ := pow_lt_pow_left₀ hs (abs_nonneg _) (by decide : (2 : ℕ) ≠ 0)
  have hc₂ := pow_lt_pow_left₀ hcos (abs_nonneg _) (by decide : (2 : ℕ) ≠ 0)
  rw [sq_abs] at hs₂ hc₂
  linarith only [hs₂, hc₂, Real.sin_sq_add_cos_sq (w * z - j * Real.pi)]

private lemma countRoots61 {N : ℕ} (hN : N > 0) (g : ℝ → ℝ)
    (hd : Differentiable ℝ g) (hg0 : g 0 = 0) (hg1 : g 1 = 0)
    (c : ℝ) (hc : c ≠ 0)
    (hclose : ∀ t, |g t / c - Real.sin (2 * Real.pi * N * t)| < 1/2)
    (hder : ∀ t, |deriv g t / (c * (2 * Real.pi * N)) -
      Real.cos (2 * Real.pi * N * t)| < 1/2) :
    ∃ s : Finset (Set.Ico (0:ℝ) 1), (∀ t : Set.Ico (0:ℝ) 1, t ∈ s ↔ g t = 0) ∧
      s.card = 2*N := by
  let w := 2 * Real.pi * N
  have hw : 0 < w := by unfold w; positivity
  choose r hcell hzero using existsCellRoot61 hw g hd c hc hclose
  have heq (j : ℕ) (x : ℝ)
      (hx : w * x - j * Real.pi ∈ Icc (-(Real.pi / 2)) (Real.pi / 2)) (hg : g x = 0) :
      r j = x :=
    uniqueCellRoot61 hw g hd c hclose hder j (Ioo_subset_Icc_self (hcell j)) hx (hzero j) hg
  have hr : StrictMono r := by
    apply strictMono_nat_of_lt_succ
    intro j
    apply lt_of_mul_lt_mul_left _ hw.le
    have h := (hcell (j+1)).1
    push_cast at h
    linarith only [(hcell j).2, h]
  have hcenter : (0 : ℝ) ∈ Icc (-(Real.pi / 2)) (Real.pi / 2) :=
    ⟨neg_nonpos.mpr (by positivity), by positivity⟩
  have hr0 : r 0 = 0 := heq 0 0 (by simpa using hcenter) hg0
  have hr1 : r (2*N) = 1 := by
    apply heq _ _ _ hg1
    rw [show w * 1 - (↑(2*N : ℕ) : ℝ) * Real.pi = 0 by unfold w; push_cast; ring]
    exact hcenter
  have hcover (t : ℝ) (ht : 0 ≤ t) (hgt : g t = 0) : ∃ j, r j = t := by
    let u := (w * t + Real.pi / 2) / Real.pi
    have hu : 0 ≤ u := by unfold u; positivity
    have hl := (le_div_iff₀ Real.pi_pos).mp (Nat.floor_le hu)
    have hu' := (div_lt_iff₀ Real.pi_pos).mp (Nat.lt_floor_add_one u)
    refine ⟨⌊u⌋₊, heq _ t ⟨?_, ?_⟩ hgt⟩
    · linarith only [hl]
    · linarith only [hu']
  let e : Fin (2*N) ↪ Set.Ico (0:ℝ) 1 :=
    ⟨fun i => ⟨r i, hr0 ▸ hr.monotone (Nat.zero_le i.val), (hr i.isLt).trans_eq hr1⟩,
      fun _ _ h => Fin.ext (hr.injective (congrArg Subtype.val h))⟩
  refine ⟨Finset.univ.map e, ?_, by simp⟩
  intro t
  rw [Finset.mem_map]
  constructor
  · rintro ⟨i, _, rfl⟩
    exact hzero i
  · intro hgt
    obtain ⟨j, hj⟩ := hcover t t.2.1 hgt
    have hjlt : j < 2*N := hr.lt_iff_lt.mp (by rw [hj, hr1]; exact t.2.2)
    exact ⟨⟨j, hjlt⟩, Finset.mem_univ _, Subtype.ext hj⟩

private lemma step61 {N : ℕ} (a : Icc 1 N → ℝ) (n : ℕ) (t : ℝ) :
    HasDerivAt (fun x => ∑ j : Icc 1 N, a j * (2 * Real.pi * j) ^ n *
      Real.sin (2 * Real.pi * j * x + n * (Real.pi / 2)))
      (∑ j : Icc 1 N, a j * (2 * Real.pi * j) ^ (n + 1) *
        Real.sin (2 * Real.pi * j * t + ↑(n + 1 : ℕ) * (Real.pi / 2))) t := by
  apply HasDerivAt.fun_sum
  intro j _
  let w := 2 * Real.pi * j
  change HasDerivAt (fun x => a j * w ^ n * Real.sin (w * x + n * (Real.pi / 2)))
    (a j * w ^ (n + 1) * Real.sin (w * t + ↑(n + 1 : ℕ) * (Real.pi / 2))) t
  rw [Nat.cast_add, Nat.cast_one, add_mul, one_mul, ← add_assoc, Real.sin_add_pi_div_two]
  convert ((((hasDerivAt_id' t).const_mul w).add_const (n * (Real.pi / 2))).sin.const_mul
    (a j * w ^ n)) using 1
  ring

private lemma iter61 {N : ℕ} (a : Icc 1 N → ℝ) (f : ℝ → ℝ)
    (hf : ∀ t, f t = ∑ j : Icc 1 N, a j * Real.sin (2 * Real.pi * j * t))
    (n : ℕ) (t : ℝ) :
    iteratedDeriv n f t = ∑ j : Icc 1 N, a j * (2 * Real.pi * j) ^ n *
      Real.sin (2 * Real.pi * j * t + n * (Real.pi / 2)) := by
  induction n generalizing t with
  | zero => simpa using hf t
  | succ n ih =>
    rw [iteratedDeriv_succ, funext ih]
    exact (step61 a n t).deriv

private lemma hasDeriv61 {N : ℕ} (a : Icc 1 N → ℝ) (f : ℝ → ℝ)
    (hf : ∀ t, f t = ∑ j : Icc 1 N, a j * Real.sin (2 * Real.pi * j * t))
    (n : ℕ) (t : ℝ) :
    HasDerivAt (iteratedDeriv n f)
      (∑ j : Icc 1 N, a j * (2 * Real.pi * j) ^ (n + 1) *
        Real.sin (2 * Real.pi * j * t + ↑(n + 1 : ℕ) * (Real.pi / 2))) t := by
  rw [funext (iter61 a f hf n)]
  exact step61 a n t

private lemma smaller61 {ι : Type} [Fintype ι] (a w : ι → ℝ) (p : ι)
    (ha : a p ≠ 0) (hp : 0 < w p) (hw : ∀ j, 0 ≤ w j) (hlt : ∀ j, j ≠ p → w j < w p) :
    ∀ᶠ n : ℕ in atTop, ∀ b : ι → ℝ, (∀ j, |b j| ≤ 1) →
      |(∑ j, a j * w j ^ n * b j) / (a p * w p ^ n) - b p| < 1 / 2 := by
  classical
  let s := Finset.univ.erase p
  let r := fun (j : ι) (n : ℕ) => a j * w j ^ n / (a p * w p ^ n)
  have hr (j : ι) (hj : j ∈ s) : Tendsto (fun n => |r j n|) atTop (𝓝 0) := by
    have h := tendsto_pow_atTop_nhds_zero_of_lt_one (div_nonneg (hw j) hp.le)
      ((div_lt_one hp).mpr (hlt j (Finset.mem_erase.mp hj).1))
    simpa only [r, mul_div_mul_comm, div_pow, mul_zero, abs_zero] using
      (h.const_mul (a j / a p)).abs
  have hs : Tendsto (fun n => ∑ j ∈ s, |r j n|) atTop (𝓝 0) := by
    simpa only [Finset.sum_const_zero] using tendsto_finset_sum
      (f := fun j n => |r j n|) (a := fun _ => (0 : ℝ)) s hr
  filter_upwards [hs.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1 / 2))] with n hn
  intro b hb
  have hsum : (∑ j, a j * w j ^ n * b j) / (a p * w p ^ n) = ∑ j, r j n * b j := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun j _ => by dsimp [r]; ring
  have hrp : r p n = 1 := div_self (mul_ne_zero ha (pow_ne_zero n hp.ne'))
  rw [hsum, ← Finset.sum_erase_add _ _ (Finset.mem_univ p), hrp, one_mul, add_sub_cancel_right]
  refine lt_of_le_of_lt ((Finset.abs_sum_le_sum_abs _ _).trans ?_) hn
  exact Finset.sum_le_sum fun j _ => by
    rw [abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (hb j)

private lemma dominant61 {N : ℕ} (hN : N > 0) (a : Icc 1 N → ℝ) (f : ℝ → ℝ)
    (haN : a ⟨N, by simp; omega⟩ ≠ 0)
    (hf : ∀ t, f t = ∑ j : Icc 1 N, a j * Real.sin (2 * Real.pi * j * t)) :
    ∀ᶠ k : ℕ in atTop, ∃ c : ℝ, c ≠ 0 ∧
      (∀ t, |iteratedDeriv (4*k) f t / c - Real.sin (2 * Real.pi * N * t)| < 1/2) ∧
      (∀ t, |deriv (iteratedDeriv (4*k) f) t / (c * (2 * Real.pi * N)) -
        Real.cos (2 * Real.pi * N * t)| < 1/2) := by
  let p : Icc 1 N := ⟨N, by simp; omega⟩
  let w := fun j : Icc 1 N => 2 * Real.pi * j
  have hp : 0 < w p := by change 0 < 2 * Real.pi * N; positivity
  have hw : ∀ j, 0 ≤ w j := by intro j; dsimp [w]; positivity
  have hlt : ∀ j, j ≠ p → w j < w p := by
    intro j hj
    apply mul_lt_mul_of_pos_left _ (by positivity)
    exact Nat.cast_lt.mpr (lt_of_le_of_ne j.property.2 (fun h => hj (Subtype.ext h)))
  have hbound := smaller61 a w p haN hp hw hlt
  have hfour : Tendsto (fun k : ℕ => 4 * k) atTop atTop :=
    tendsto_atTop_mono (fun k => by dsimp; omega) tendsto_id
  have hsucc : Tendsto (fun k : ℕ => 4 * k + 1) atTop atTop :=
    tendsto_atTop_mono (fun k => by dsimp; omega) tendsto_id
  filter_upwards [hfour.eventually hbound, hsucc.eventually hbound] with k hk hk'
  refine ⟨a p * w p ^ (4*k), mul_ne_zero haN (pow_ne_zero _ hp.ne'), ?_, ?_⟩
  · intro t
    rw [iter61 a f hf]
    have h := hk (fun j => Real.sin (w j * t + ↑(4*k : ℕ) * (Real.pi / 2)))
      (fun _ => Real.abs_sin_le_one _)
    dsimp only at h
    have e : ↑(4*k : ℕ) * (Real.pi / 2) = k * (2 * Real.pi) := by push_cast; ring
    rw [e, Real.sin_add_nat_mul_two_pi] at h
    rw [e]
    exact h
  · intro t
    rw [(hasDeriv61 a f hf _ _).deriv]
    have h := hk' (fun j => Real.sin (w j * t + ↑(4*k + 1 : ℕ) * (Real.pi / 2)))
      (fun _ => Real.abs_sin_le_one _)
    dsimp only at h
    have e : ↑(4*k + 1 : ℕ) * (Real.pi / 2) = k * (2 * Real.pi) + Real.pi / 2 := by
      push_cast; ring
    rw [e, ← add_assoc (w p * t), Real.sin_add_pi_div_two, Real.cos_add_nat_mul_two_pi,
      pow_succ (w p), ← mul_assoc (a p)] at h
    rw [e]
    exact h

end

open Topology Filter Nat Set Function

theorem putnam_2000_b3 (N : ℕ) (hN : N > 0)
  (a : Icc 1 N → ℝ)
  (f : ℝ → ℝ)
  (mult : (ℝ → ℝ) → ℝ → ℕ)
  (M : ℕ → ℕ)
  (haN : a ⟨N, by simp; omega⟩ ≠ 0)
  (hf : ∀ t, f t = ∑ j : Icc 1 N, a j * Real.sin (2 * Real.pi * j * t))
  (hmult : ∀ g : ℝ → ℝ, ∀ t : ℝ, (∃ c : ℕ, iteratedDeriv c g t ≠ 0) → (iteratedDeriv (mult g t) g t ≠ 0 ∧ ∀ k < (mult g t), iteratedDeriv k g t = 0))
  (hM : ∀ k, M k = ∑' t : Ico (0 : ℝ) 1, mult (iteratedDeriv k f) t) :
  ((∀ i j : ℕ, i ≤ j → M i ≤ M j) ∧ Tendsto M atTop (𝓝 (2 * N))) := by
  have hd (k : ℕ) : Differentiable ℝ (iteratedDeriv k f) :=
    fun t => (hasDeriv61 a f hf k t).differentiableAt
  have hper (k : ℕ) : iteratedDeriv k f 0 = iteratedDeriv k f 1 := by
    rw [iter61 a f hf, iter61 a f hf]
    apply Finset.sum_congr rfl
    intro j _
    rw [mul_zero, zero_add, mul_one, mul_comm (2 * Real.pi), add_comm,
      Real.sin_add_nat_mul_two_pi]
  have hzero (k : ℕ) (he : Even k) : iteratedDeriv k f 0 = 0 := by
    obtain ⟨m, rfl⟩ := he
    rw [iter61 a f hf]
    refine Finset.sum_eq_zero fun j _ => ?_
    rw [mul_zero, zero_add, Nat.cast_add,
      show ((m : ℝ) + m) * (Real.pi / 2) = m * Real.pi by ring,
      Real.sin_nat_mul_pi, mul_zero]
  have hb (k : ℕ) : betweenRoots (iteratedDeriv k f) := by
    apply rolle61 _ (hd k) (hper k)
    rcases Nat.even_or_odd k with he | ho
    · exact Or.inl (hzero _ he)
    · right
      rw [← iteratedDeriv_succ]
      exact hzero _ (by obtain ⟨m, hm⟩ := ho; exact ⟨m + 1, by omega⟩)
  apply finishCount61 f mult M (2 * N) hmult hM hb
  filter_upwards [dominant61 hN a f haN hf] with k hk
  obtain ⟨c, hc, hclose, hder⟩ := hk
  have hz := hzero (4 * k) ⟨2 * k, by omega⟩
  obtain ⟨s, hs, hcard⟩ := countRoots61 hN _ (hd _) hz ((hper _).symm.trans hz) c hc hclose hder
  obtain ⟨hfin, htotal⟩ := simpleOrderTotal (mult := mult) hmult s hs
    (simpleAt61 N _ c hclose hder)
  exact ⟨hfin, (hM _).trans (htotal.trans hcard)⟩
