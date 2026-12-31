import Mathlib

section

open Set MeasureTheory

private abbrev T79 := ℝ × ℝ

private lemma fold79 {S : Set T79} (f : T79 → T79) (hf : MeasurePreserving f)
    {a b : ℝ} (hab : |b| ≤ a)
    (h : ∀ p ∈ S, 0 ≤ (f p).1 ∧ 0 ≤ (f p).2 ∧ (f p).1 + a*(f p).2 < 1 ∧
      (f p).2 + b*(f p).1 < 1) : volume S ≤ 1 := by
  let B : Set T79 := Icc 0 1 ×ˢ Icc 0 1
  let U := B ∩ {p : T79 | p.1 + a*p.2 < 1}
  let g (p : T79) : T79 := (2-p.2,p.1)
  have hm : MeasurePreserving g :=
    ((volume.measurePreserving_sub_left (2:ℝ)).prod (MeasurePreserving.id (volume : Measure ℝ))).comp
      Measure.measurePreserving_swap
  have hu : MeasurableSet U := (measurableSet_Icc.prod measurableSet_Icc).inter
    (measurableSet_lt (by fun_prop) measurable_const)
  have hb : volume B = 1 := by
    change (volume.prod volume) (Icc (0:ℝ) 1 ×ˢ Icc (0:ℝ) 1) = 1
    rw [Measure.prod_prod]
    simp [Real.volume_Icc]
  have hs : S ⊆ (f ⁻¹' U) ∪ ((g ∘ f) ⁻¹' (B \ U)) := by
    intro p hp
    obtain ⟨hx,hy,hx',hy'⟩ := h p hp
    have ha := (abs_nonneg b).trans hab
    have hxl : (f p).1 ≤ 1 := by nlinarith
    by_cases he : (f p).2 ≤ 1
    · exact Or.inl ⟨⟨⟨hx,hxl⟩,⟨hy,he⟩⟩,hx'⟩
    have hl := (abs_le.mp hab).1
    have h1 : a < 1 := by nlinarith
    have h2 : (f p).2 < 1 + a*(f p).1 := by nlinarith
    have h3 : (f p).2 ≤ 2 := by nlinarith
    right
    change (2-(f p).2,(f p).1) ∈ B \ U
    refine ⟨⟨⟨by linarith,by linarith⟩,⟨hx,hxl⟩⟩,fun hu' => ?_⟩
    have hh : 2-(f p).2 + a*(f p).1 < 1 := hu'.2
    linarith
  calc
    _ ≤ _ := measure_mono hs
    _ ≤ volume (f ⁻¹' U) + volume ((g ∘ f) ⁻¹' (B \ U)) := measure_union_le _ _
    _ ≤ volume U + volume (B \ U) :=
      add_le_add (hf.measure_preimage_le _) ((hm.comp hf).measure_preimage_le _)
    _ = 1 := by rw [add_comm,← measure_union (show Disjoint (B \ U) U by exact disjoint_sdiff_left) hu,
      diff_union_of_subset (show U ⊆ B from inter_subset_left),hb]

private lemma sep79 {C : Set T79} (hc : IsClosed C) (hv : Convex ℝ C) (h0 : 0 ∈ C)
    {v : T79} (h : v ∉ C) (w : T79) (x y : T79 → ℝ)
    (hs : ∀ p, p = x p • v + y p • w) :
    ∃ a : ℝ, ∀ p ∈ C, x p + a*y p < 1 := by
  obtain ⟨f,t,hf,ht⟩ := geometric_hahn_banach_closed_point hv hc h
  have hp : 0 < f v := by simpa using (hf _ h0).trans ht
  refine ⟨f w / f v,fun p hmem => ?_⟩
  have he := congrArg f (hs p)
  rw [map_add,map_smul,map_smul,smul_eq_mul,smul_eq_mul] at he
  field_simp
  nlinarith [hf p hmem]

open scoped ENNReal

private lemma side79 {C : Set T79} {v : ℝ≥0∞}
    (f : T79 → T79) (hf : MeasurePreserving f)
    (hq : v = volume (C ∩ {p | 0 ≤ (f p).1 ∧ 0 ≤ (f p).2}))
    (hq' : v = volume (C ∩ {p | 0 ≤ (f p).1 ∧ (f p).2 ≤ 0}))
    {a b c : ℝ} (h₁ : ∀ p ∈ C, (f p).1+a*(f p).2 < 1)
    (h₂ : ∀ p ∈ C, (f p).2+b*(f p).1 < 1)
    (h₃ : ∀ p ∈ C, -(f p).2+c*(f p).1 < 1)
    (hm : max |b| |c| ≤ |a|) : v ≤ 1 := by
  rcases le_total 0 a with ha|ha
  · rw [hq]
    rw [abs_of_nonneg ha] at hm
    apply fold79 f hf (le_trans (le_max_left _ _) hm)
    exact fun p hp => ⟨hp.2.1,hp.2.2,h₁ p hp.1,h₂ p hp.1⟩
  rw [hq']
  rw [abs_of_nonpos ha] at hm
  have hneg : MeasurePreserving (fun p => ((f p).1,-(f p).2)) :=
    ((MeasurePreserving.id (volume : Measure ℝ)).prod
      (Measure.measurePreserving_neg (volume : Measure ℝ))).comp hf
  apply fold79 _ hneg (le_trans (le_max_right _ _) hm)
  intro p hp
  exact ⟨hp.2.1,neg_nonneg.mpr hp.2.2,by simpa using h₁ p hp.1,h₃ p hp.1⟩

end

open Set Topology Filter Polynomial MeasureTheory

theorem putnam_1979_b5 (C : Set (ℝ × ℝ))
(hC : IsClosed C ∧ Convex ℝ C ∧ (0,0) ∈ C)
(hCnint : ∀ a b : ℤ, (a ≠ 0 ∨ b ≠ 0) → ((a : ℝ), (b : ℝ)) ∉ C)
(hCeven : volume (C ∩ {p : ℝ × ℝ | p.1 ≥ 0 ∧ p.2 ≥ 0}) = volume (C ∩ {p : ℝ × ℝ | p.1 ≥ 0 ∧ p.2 ≤ 0}) ∧ volume (C ∩ {p : ℝ × ℝ | p.1 ≥ 0 ∧ p.2 ≤ 0}) = volume (C ∩ {p : ℝ × ℝ | p.1 ≤ 0 ∧ p.2 ≥ 0}) ∧ volume (C ∩ {p : ℝ × ℝ | p.1 ≤ 0 ∧ p.2 ≥ 0}) = volume (C ∩ {p : ℝ × ℝ | p.1 ≤ 0 ∧ p.2 ≤ 0}))
: volume C ≤ 4 := by
  let U := C ∩ {p : T79 | 0 ≤ p.1 ∧ 0 ≤ p.2}
  let V := C ∩ {p : T79 | 0 ≤ p.1 ∧ p.2 ≤ 0}
  let W := C ∩ {p : T79 | p.1 ≤ 0 ∧ 0 ≤ p.2}
  let Z := C ∩ {p : T79 | p.1 ≤ 0 ∧ p.2 ≤ 0}
  obtain ⟨hu,hv,hw⟩ := hCeven
  change volume U = volume V at hu
  change volume V = volume W at hv
  change volume W = volume Z at hw
  suffices volume U ≤ 1 by
    have hs : C ⊆ (U ∪ V) ∪ (W ∪ Z) := by
      intro p hp
      rcases le_total 0 p.1 with h|h <;> rcases le_total 0 p.2 with h'|h'
      · exact Or.inl (Or.inl ⟨hp,h,h'⟩)
      · exact Or.inl (Or.inr ⟨hp,h,h'⟩)
      · exact Or.inr (Or.inl ⟨hp,h,h'⟩)
      · exact Or.inr (Or.inr ⟨hp,h,h'⟩)
    apply (measure_mono hs).trans
    apply (measure_union_le _ _).trans
    apply (add_le_add (measure_union_le _ _) (measure_union_le _ _)).trans
    rw [← hw,← hv,← hu]
    exact (add_le_add (add_le_add this this) (add_le_add this this)).trans (by norm_num)
  obtain ⟨hc,hcv,h0⟩ := hC
  have h₁ : ((1:ℝ), (0:ℝ)) ∉ C := by simpa using hCnint 1 0 (by simp)
  have h₂ : ((-1:ℝ), (0:ℝ)) ∉ C := by simpa using hCnint (-1) 0 (by simp)
  have h₃ : ((0:ℝ), (1:ℝ)) ∉ C := by simpa using hCnint 0 1 (by simp)
  have h₄ : ((0:ℝ), (-1:ℝ)) ∉ C := by simpa using hCnint 0 (-1) (by simp)
  obtain ⟨a,ha⟩ := sep79 hc hcv h0 h₁ (0,1) Prod.fst Prod.snd (by intro p; ext <;> simp)
  obtain ⟨b,hb⟩ := sep79 hc hcv h0 h₂ (0,1) (fun p => -p.1) Prod.snd
    (by intro p; ext <;> simp)
  obtain ⟨c,hc'⟩ := sep79 hc hcv h0 h₃ (1,0) Prod.snd Prod.fst (by intro p; ext <;> simp)
  obtain ⟨d,hd⟩ := sep79 hc hcv h0 h₄ (1,0) (fun p => -p.2) Prod.fst
    (by intro p; ext <;> simp)
  have hs : MeasurePreserving (Prod.swap : T79 → T79) := Measure.measurePreserving_swap
  have hn : MeasurePreserving (fun p : T79 => (-p.1,p.2)) :=
    (Measure.measurePreserving_neg (volume : Measure ℝ)).prod (MeasurePreserving.id volume)
  rcases le_total (max |c| |d|) (max |a| |b|) with hx|hy
  · rcases le_total |b| |a| with h|h
    · rw [max_eq_left h] at hx
      exact side79 (C := C) id (MeasurePreserving.id volume) rfl hu ha hc' hd hx
    rw [max_eq_right h] at hx
    refine side79 (C := C) _ hn ?_ ?_ hb (b := -c) (c := -d) ?_ ?_ ?_
    · simpa [W] using hu.trans hv
    · simpa [Z] using hu.trans (hv.trans hw)
    · simpa using hc'
    · simpa using hd
    · simpa using hx
  rcases le_total |d| |c| with h|h
  · rw [max_eq_left h] at hy
    refine side79 (C := C) _ hs ?_ ?_ hc' ha hb hy
    · simp [U,and_comm]
    · simpa [W,and_comm] using hu.trans hv
  rw [max_eq_right h] at hy
  refine side79 (C := C) _ (hn.comp hs) ?_ ?_ hd (b := -a) (c := -b) ?_ ?_ ?_
  · simpa [V,and_comm] using hu
  · simpa [Z,and_comm] using hu.trans (hv.trans hw)
  · simpa using ha
  · simpa using hb
  · simpa using hy
