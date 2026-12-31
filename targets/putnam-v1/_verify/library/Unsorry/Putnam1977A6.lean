import Mathlib

section

open Set Filter Topology

private lemma zero77 {g : ℝ → ℝ} (hg : Continuous g)
    (hz : ∀ x ∈ Icc (0:ℝ) 1, ∫ t in (0:ℝ)..x, g t = 0) :
    ∀ x ∈ Icc (0:ℝ) 1, g x = 0 := by
  have he : EqOn g (fun _ => (0:ℝ)) (Ioo 0 1) := by
    intro x hx
    have hder := intervalIntegral.integral_hasDerivAt_right (hg.intervalIntegrable 0 x)
      hg.aestronglyMeasurable.stronglyMeasurableAtFilter hg.continuousAt
    have hh : (fun _ : ℝ => (0:ℝ)) =ᶠ[𝓝 x] (fun u => ∫ t in (0:ℝ)..u, g t) := by
      filter_upwards [Ioo_mem_nhds hx.1 hx.2] with u hu
      exact (hz u (Ioo_subset_Icc_self hu)).symm
    exact (hder.congr_of_eventuallyEq hh).unique (hasDerivAt_const x 0)
  have hc := he.closure hg continuous_const
  rw [closure_Ioo (by norm_num : (0:ℝ) ≠ 1)] at hc
  exact fun _ h => hc h

private noncomputable def F77 (f : ℝ × ℝ → ℝ) (p : ℝ × ℝ) :=
  ∫ x in (0:ℝ)..p.1, ∫ y in (0:ℝ)..p.2, f (x,y)

private lemma cont77 {f : ℝ × ℝ → ℝ} (hf : Continuous f) (a b : ℝ) :
    Continuous (fun x => ∫ y in a..b, f (x,y)) :=
  intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun x y => f (x,y)) hf a b

private lemma rect77 {f : ℝ × ℝ → ℝ} (hf : Continuous f)
    (hs : ∀ a b s : ℝ, 0 ≤ a → 0 ≤ b → 0 ≤ s → a+s ≤ 1 → b+s ≤ 1 →
      a = 0 ∨ b = 0 → ∫ x in a..a+s, ∫ y in b..b+s, f (x,y) = 0)
    (p : ℝ × ℝ) (hp : p ∈ Icc (0:ℝ) 1 ×ˢ Icc (0:ℝ) 1) : F77 f p = 0 := by
  have hc : Continuous (F77 f) := by
    unfold F77
    fun_prop
  let S := (Icc (0:ℝ) 1 ×ˢ Icc (0:ℝ) 1) ∩ {q | F77 f q = F77 f p}
  have hS : IsCompact S := (isCompact_Icc.prod isCompact_Icc).inter_right
    (isClosed_eq hc continuous_const)
  obtain ⟨⟨a,b⟩,⟨⟨ha,hb⟩,hv⟩,hm⟩ := hS.exists_isMinOn
    (show S.Nonempty from ⟨p,hp,rfl⟩)
    (show Continuous (fun q : ℝ × ℝ => q.1 + q.2) by fun_prop).continuousOn
  change F77 f (a,b) = F77 f p at hv
  change a ∈ Icc (0:ℝ) 1 at ha
  change b ∈ Icc (0:ℝ) 1 at hb
  rw [← hv]
  rcases ha.1.eq_or_lt with h|ha'
  · simp [F77, ← h]
  rcases hb.1.eq_or_lt with h|hb'
  · simp [F77, ← h]
  rcases le_total b a with h|h
  · have he := hs (a-b) 0 b (by linarith) le_rfl hb'.le (by linarith [ha.2])
      (by linarith [hb.2]) (Or.inr rfl)
    rw [sub_add_cancel, zero_add] at he
    have hq : F77 f (a-b,b) = F77 f (a,b) := by
      have hw := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
        ((cont77 hf 0 b).intervalIntegrable 0 (a-b))
        ((cont77 hf 0 b).intervalIntegrable (a-b) a)
      rw [he, add_zero] at hw
      exact hw
    have hh : a+b ≤ a-b+b := (isMinOn_iff.mp hm) (a-b,b)
      ⟨⟨⟨by dsimp; linarith, by dsimp; linarith [ha.2]⟩,hb⟩,hq.trans hv⟩
    linarith
  · have he := hs 0 (b-a) a le_rfl (by linarith) ha'.le (by linarith [ha.2])
      (by linarith [hb.2]) (Or.inl rfl)
    rw [sub_add_cancel, zero_add] at he
    have hq : F77 f (a,b-a) = F77 f (a,b) := by
      have he' (x : ℝ) : (∫ y in (0:ℝ)..(b-a), f (x,y)) +
          (∫ y in (b-a)..b, f (x,y)) = ∫ y in (0:ℝ)..b, f (x,y) := by
        have hfx : Continuous (fun y => f (x,y)) := by fun_prop
        exact intervalIntegral.integral_add_adjacent_intervals
          (hfx.intervalIntegrable _ _) (hfx.intervalIntegrable _ _)
      have hw := intervalIntegral.integral_add (μ := MeasureTheory.volume)
        ((cont77 hf 0 (b-a)).intervalIntegrable 0 a)
        ((cont77 hf (b-a) b).intervalIntegrable 0 a)
      simp_rw [he',he,add_zero] at hw
      exact hw.symm
    have hh : a+b ≤ a+(b-a) := (isMinOn_iff.mp hm) (a,b-a)
      ⟨⟨ha,⟨by dsimp; linarith, by dsimp; linarith [hb.2]⟩⟩,hq.trans hv⟩
    linarith

end

open RingHom Set Nat
abbrev putnam_1977_a6_solution : Prop := True

theorem putnam_1977_a6 (X : Set (ℝ × ℝ))
(hX : X = Set.prod (Icc 0 1) (Icc 0 1))
(room : (ℝ × ℝ) → ℝ)
(hroom : room = fun (a,b) ↦ min (min a (1 - a)) (min b (1 - b)))
: ((∀ f : (ℝ × ℝ) → ℝ, Continuous f → (∀ P ∈ X, ∫ x in (P.1 - room P)..(P.1 + room P), ∫ y in (P.2 - room P)..(P.2 + room P), f (x, y) = 0) → (∀ P ∈ X, f P = 0)) ↔ putnam_1977_a6_solution) := by
  refine iff_of_true ?_ trivial
  rw [hX]
  intro f hf h
  have hs (a b s : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 ≤ s)
      (h₁ : a+s ≤ 1) (h₂ : b+s ≤ 1) (h₀ : a = 0 ∨ b = 0) :
      ∫ x in a..a+s, ∫ y in b..b+s, f (x,y) = 0 := by
    let p := (a + s/2,b + s/2)
    have hp : p ∈ Icc (0:ℝ) 1 ×ˢ Icc (0:ℝ) 1 := by
      exact ⟨⟨by dsimp [p]; linarith,by dsimp [p]; linarith⟩,
        ⟨by dsimp [p]; linarith,by dsimp [p]; linarith⟩⟩
    have hr : room p = s/2 := by
      rw [hroom]
      dsimp [p]
      apply le_antisymm
      · rcases h₀ with h'|h'
        · exact (min_le_left _ _).trans ((min_le_left _ _).trans (by linarith))
        · exact (min_le_right _ _).trans ((min_le_left _ _).trans (by linarith))
      · simp only [le_min_iff]
        exact ⟨⟨by linarith, by linarith⟩,by linarith,by linarith⟩
    have he := h p hp
    rw [hr, show p.1 - s/2 = a by dsimp [p]; ring, show p.1 + s/2 = a+s by dsimp [p]; ring,
      show p.2 - s/2 = b by dsimp [p]; ring, show p.2 + s/2 = b+s by dsimp [p]; ring] at he
    exact he
  rintro ⟨a,b⟩ ⟨ha,hb⟩
  have hx (y : ℝ) (hy : y ∈ Icc 0 1) : (∫ t in (0:ℝ)..y, f (a,t)) = 0 :=
    zero77 (cont77 hf 0 y) (fun x hx => rect77 hf hs (x,y) ⟨hx,hy⟩) a ha
  exact zero77 (g := fun t => f (a,t)) (by fun_prop) hx b hb
