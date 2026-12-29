import Mathlib

open MeasureTheory
noncomputable abbrev putnam_2007_a2_solution : ENNReal := 4

theorem putnam_2007_a2 :
  IsLeast
    {y | ∃ S : Set (Fin 2 → ℝ),
      Convex ℝ S ∧
      (∃ p ∈ S, p 0 > 0 ∧ p 1 > 0 ∧ p 0 * p 1 = 1) ∧
      (∃ p ∈ S, p 0 < 0 ∧ p 1 < 0 ∧ p 0 * p 1 = 1) ∧
      (∃ p ∈ S, p 0 < 0 ∧ p 1 > 0 ∧ p 0 * p 1 = -1) ∧
      (∃ p ∈ S, p 0 > 0 ∧ p 1 < 0 ∧ p 0 * p 1 = -1) ∧
    volume S = y} putnam_2007_a2_solution := by
  classical
  constructor
  · -- The four corners of the square give equality.
    refine ⟨Set.Icc (-1) (1 : Fin 2 → ℝ), convex_Icc _ _, ⟨![1, 1], ?_⟩,
      ⟨![-1, -1], ?_⟩, ⟨![-1, 1], ?_⟩, ⟨![1, -1], ?_⟩, ?_⟩
    all_goals norm_num [Set.mem_Icc, Pi.le_def, Fin.forall_fin_two, Real.volume_Icc_pi,
      Fin.prod_univ_two, putnam_2007_a2_solution]
  rintro _ ⟨S, hS, ⟨p, hp, hp₀, hp₁, hpp⟩, ⟨q, hq, hq₀, hq₁, hqq⟩,
    ⟨r, hr, hr₀, hr₁, hrr⟩, ⟨s, hs, hs₀, hs₁, hss⟩, rfl⟩
  -- Translate q to the origin and use the diagonal pq as a common base.
  let T := (fun x => x + q) ⁻¹' S
  let u := p - q
  let v := r - q
  let w := s - q
  let D : (Fin 2 → ℝ) →ₗ[ℝ] ℝ :=
    { toFun := fun x => u 0 * x 1 - u 1 * x 0
      map_add' := by intros; simp only [Pi.add_apply]; ring
      map_smul' := by intros; simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring }
  have hDet (x : Fin 2 → ℝ) : D x = u 0 * x 1 - u 1 * x 0 := rfl
  have hD : 8 ≤ D v + -D w := by
    have two {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (hab : a * b = 1) : 2 ≤ a + b := by
      nlinarith [sq_nonneg (a - b)]
    have h₁ : 2 ≤ p 0 * r 1 + p 1 * (-r 0) :=
      two (mul_pos hp₀ hr₁) (mul_pos hp₁ (neg_pos.mpr hr₀))
        (by linear_combination -(r 0 * r 1) * hpp - hrr)
    have h₂ : 2 ≤ (-q 0) * r 1 + (-q 1) * (-r 0) :=
      two (mul_pos (neg_pos.mpr hq₀) hr₁) (mul_pos (neg_pos.mpr hq₁) (neg_pos.mpr hr₀))
        (by linear_combination -(r 0 * r 1) * hqq - hrr)
    have h₃ : 2 ≤ p 0 * (-s 1) + p 1 * s 0 :=
      two (mul_pos hp₀ (neg_pos.mpr hs₁)) (mul_pos hp₁ hs₀)
        (by linear_combination -(s 0 * s 1) * hpp - hss)
    have h₄ : 2 ≤ (-q 0) * (-s 1) + (-q 1) * s 0 :=
      two (mul_pos (neg_pos.mpr hq₀) (neg_pos.mpr hs₁)) (mul_pos (neg_pos.mpr hq₁) hs₀)
        (by linear_combination -(s 0 * s 1) * hqq - hss)
    simp only [hDet, u, v, w, Pi.sub_apply]
    linarith only [h₁, h₂, h₃, h₄]
  -- Reflect a triangle through the midpoint of its opposite edge. The two
  -- pieces cover the parallelogram, so no area formula for triangles is needed.
  have triangle (x : Fin 2 → ℝ) (K : Set (Fin 2 → ℝ)) (hK : Convex ℝ K)
      (h0 : 0 ∈ K) (hu : u ∈ K) (hx : x ∈ K) :
      ENNReal.ofReal |D x| ≤ volume K + volume K := by
    have combine (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b ≤ 1) :
        a • u + b • x ∈ K := by
      have hc := hK.sum_mem (t := Finset.univ) (w := ![a, b, 1 - (a + b)])
        (z := ![u, x, 0])
        (by intro i _; fin_cases i <;> simp [ha, hb, sub_nonneg.mpr hab])
        (by simp [Fin.sum_univ_succ]; ring)
        (by intro i _; fin_cases i <;> simp [hu, hx, h0])
      simpa [Fin.sum_univ_succ] using hc
    let J := Neg.neg ⁻¹' ((fun y => y + (u + x)) ⁻¹' K)
    have hJ : volume J = volume K := by
      unfold J
      rw [Measure.measure_preimage_neg, measure_preimage_add_right]
    have cover : parallelepiped ![u, x] ⊆ K ∪ J := by
      intro y hy
      obtain ⟨t, ht, rfl⟩ := (mem_parallelepiped_iff _ _).mp hy
      simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one]
      rcases le_total (t 0 + t 1) 1 with ht' | ht'
      · exact Or.inl (combine _ _ (ht.1 0) (ht.1 1) ht')
      · right
        change -(t 0 • u + t 1 • x) + (u + x) ∈ K
        rw [show -(t 0 • u + t 1 • x) + (u + x) =
          (1 - t 0) • u + (1 - t 1) • x by module]
        exact combine _ _ (sub_nonneg.mpr (ht.2 0)) (sub_nonneg.mpr (ht.2 1)) (by linarith)
    have area : volume (parallelepiped ![u, x]) = ENNReal.ofReal |D x| := by
      rw [← addHaarMeasure_eq_volume_pi, ← Module.Basis.parallelepiped_basisFun,
        ← Module.Basis.addHaar, Measure.addHaar_parallelepiped, Pi.basisFun_det_apply,
        Matrix.det_fin_two]
      rfl
    rw [← area]
    exact (measure_mono cover).trans ((measure_union_le _ _).trans_eq (by rw [hJ]))
  have hT : Convex ℝ T := hS.translate_preimage_left q
  have h0 : (0 : Fin 2 → ℝ) ∈ T := by simpa [T] using hq
  have hu : u ∈ T := by simpa [T, u] using hp
  have hv : v ∈ T := by simpa [T, v] using hr
  have hw : w ∈ T := by simpa [T, w] using hs
  have hdu : D u = 0 := by rw [hDet]; ring
  let H := {x | 0 ≤ D x}
  let A := T ∩ H
  let B := T ∩ {x | D x ≤ 0}
  have ha : ENNReal.ofReal (D v) ≤ volume A + volume A := by
    by_cases h : 0 ≤ D v
    · rw [← abs_of_nonneg h]
      exact triangle v A (hT.inter (convex_halfSpace_ge D.isLinear 0))
        ⟨h0, le_of_eq (map_zero D).symm⟩ ⟨hu, hdu.ge⟩ ⟨hv, h⟩
    · rw [ENNReal.ofReal_of_nonpos (le_of_not_ge h)]
      exact zero_le _
  have hb : ENNReal.ofReal (-D w) ≤ volume B + volume B := by
    by_cases h : D w ≤ 0
    · rw [← abs_of_nonpos h]
      exact triangle w B (hT.inter (convex_halfSpace_le D.isLinear 0))
        ⟨h0, le_of_eq (map_zero D)⟩ ⟨hu, hdu.le⟩ ⟨hw, h⟩
    · rw [ENNReal.ofReal_of_nonpos (neg_nonpos.mpr (le_of_not_ge h))]
      exact zero_le _
  -- The two closed half-planes overlap only along a null line.
  have hsum : volume A + volume B ≤ volume S := by
    have hk : LinearMap.ker D ≠ ⊤ := by
      intro he
      have hzero (x : Fin 2 → ℝ) : D x = 0 := LinearMap.mem_ker.mp (by rw [he]; trivial)
      rw [hzero, hzero] at hD
      norm_num at hD
    have hnull := Measure.addHaar_submodule volume _ hk
    have hsub : B ⊆ (T \ H) ∪ (LinearMap.ker D : Set (Fin 2 → ℝ)) := by
      rintro x ⟨hx, hx'⟩
      rcases eq_or_lt_of_le (show D x ≤ 0 from hx') with he | he
      · exact Or.inr (LinearMap.mem_ker.mpr he)
      · exact Or.inl ⟨hx, not_le.mpr he⟩
    have hmeas : MeasurableSet H :=
      measurableSet_le measurable_const D.continuous_of_finiteDimensional.measurable
    calc
      _ ≤ volume (T ∩ H) + volume (T \ H) := by
        refine add_le_add le_rfl ((measure_mono hsub).trans ?_)
        exact (measure_union_le _ _).trans_eq (by rw [hnull, add_zero])
      _ = volume T := measure_inter_add_diff T hmeas
      _ = volume S := measure_preimage_add_right volume q S
  have h8 : (8 : ENNReal) ≤ volume S + volume S := by
    calc
      (8 : ENNReal) = ENNReal.ofReal 8 := by norm_num
      _ ≤ ENNReal.ofReal (D v + -D w) := ENNReal.ofReal_le_ofReal hD
      _ ≤ _ := ENNReal.ofReal_add_le.trans ((add_le_add ha hb).trans
        (by rw [add_add_add_comm]; exact add_le_add hsum hsum))
  by_contra! hlt
  have hlt' := ENNReal.add_lt_add hlt hlt
  exact (not_lt_of_ge h8) (by norm_num [putnam_2007_a2_solution] at hlt'; exact hlt')
