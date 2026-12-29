import Mathlib

section

open Set MeasureTheory
open scoped Pointwise

-- Use vertical sections to compute the area of the coordinate triangle.
private lemma unitTriangleArea :
    volume (convexHull ℝ ({(0, 0), (1, 0), (0, 1)} : Set (ℝ × ℝ))) =
      ENNReal.ofReal (1 / 2) := by
  let T := {p : ℝ × ℝ | p.1 ∈ Icc (0 : ℝ) 1 ∧ p.2 ∈ Icc 0 (1 - p.1)}
  let V : Set (ℝ × ℝ) := {(0, 0), (1, 0), (0, 1)}
  have eq : convexHull ℝ V = T := by
    apply Set.Subset.antisymm
    · apply convexHull_min
      · simp [V, T, Set.insert_subset_iff, Set.mem_Icc]
      · rintro x ⟨⟨hx, hx'⟩, ⟨hy, hy'⟩⟩ y ⟨⟨hu, hu'⟩, ⟨hv, hv'⟩⟩ a b ha hb hab
        simp only [T, mem_setOf_eq, mem_Icc, Prod.fst_add, Prod.snd_add,
          Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
        refine ⟨⟨add_nonneg (mul_nonneg ha hx) (mul_nonneg hb hu), ?_⟩,
          add_nonneg (mul_nonneg ha hy) (mul_nonneg hb hv), ?_⟩
        · nlinarith [mul_le_mul_of_nonneg_left hx' ha, mul_le_mul_of_nonneg_left hu' hb]
        · nlinarith [mul_le_mul_of_nonneg_left hy' ha, mul_le_mul_of_nonneg_left hv' hb]
    · rintro ⟨x, y⟩ ⟨⟨hx, _⟩, hy, hy'⟩
      have hz : 0 ≤ 1 - x - y := sub_nonneg.mpr hy'
      have h := (convex_convexHull ℝ V).sum_mem (t := Finset.univ)
        (w := ![1 - x - y, x, y]) (z := ![(0, 0), (1, 0), (0, 1)])
        (by intro i _; fin_cases i <;> simp <;> assumption)
        (by simp [Fin.sum_univ_succ])
        (by intro i _; apply subset_convexHull; fin_cases i <;> simp [V])
      convert h using 1
      ext <;> simp [Fin.sum_univ_succ]
  have hm : MeasurableSet T := by
    exact (measurable_fst measurableSet_Icc).inter
      ((measurableSet_le measurable_const measurable_snd).inter
        (measurableSet_le measurable_snd (measurable_const.sub measurable_fst)))
  have slice (x : ℝ) : volume (Prod.mk x ⁻¹' T) =
      (Icc (0 : ℝ) 1).indicator (fun y => ENNReal.ofReal (1 - y)) x := by
    by_cases hx : x ∈ Icc (0 : ℝ) 1
    · rw [Set.indicator_of_mem hx, show Prod.mk x ⁻¹' T = Icc 0 (1 - x) by
          ext y; simp only [T, mem_preimage, mem_setOf_eq, hx, true_and], Real.volume_Icc, sub_zero]
    · rw [Set.indicator_of_notMem hx, show Prod.mk x ⁻¹' T = ∅ by
          ext y; simp only [T, mem_preimage, mem_setOf_eq, hx, false_and, notMem_empty], measure_empty]
  change volume (convexHull ℝ V) = _
  rw [eq]
  change (volume.prod volume) T = _
  rw [Measure.prod_apply hm]
  simp_rw [slice]
  rw [lintegral_indicator measurableSet_Icc,
    ← ofReal_integral_eq_lintegral_ofReal (f := fun x : ℝ => 1 - x)
      ((continuous_const.sub continuous_id).integrableOn_Icc)
      ((ae_restrict_iff' measurableSet_Icc).mpr
        (Filter.Eventually.of_forall fun _ hx => sub_nonneg.mpr hx.2))]
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le (by norm_num),
    intervalIntegral.integral_sub (by exact continuous_const.intervalIntegrable _ _)
      (by exact continuous_id.intervalIntegrable _ _), intervalIntegral.integral_const,
    integral_id]
  norm_num

private lemma triangleArea (A B C : ℝ × ℝ) :
    (volume (convexHull ℝ ({A, B, C} : Set (ℝ × ℝ)))).toReal =
      |(B.1 - A.1) * (C.2 - A.2) - (C.1 - A.1) * (B.2 - A.2)| / 2 := by
  let L : (ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ) :=
    { toFun := fun p => p.1 • (B - A) + p.2 • (C - A)
      map_add' := by intros; simp only [Prod.fst_add, Prod.snd_add, add_smul]; abel
      map_smul' := by intros; simp only [Prod.smul_fst, Prod.smul_snd, RingHom.id_apply,
        smul_add, smul_eq_mul, mul_smul] }
  have hd : LinearMap.det L =
      (B.1 - A.1) * (C.2 - A.2) - (C.1 - A.1) * (B.2 - A.2) := by
    rw [← LinearMap.det_toMatrix (Module.Basis.finTwoProd ℝ), Matrix.det_fin_two]
    simp [LinearMap.toMatrix_apply, Module.Basis.coe_finTwoProd_repr, L]
  let V : Set (ℝ × ℝ) := {(0, 0), (1, 0), (0, 1)}
  have he : ({A, B, C} : Set (ℝ × ℝ)) = A +ᵥ (L '' V) := by
    change _ = (fun p => A + p) '' (L '' V)
    simp only [V, Set.image_insert_eq, Set.image_singleton]
    simp [L]
  rw [he, convexHull_vadd, measure_vadd, ← L.image_convexHull,
    Measure.addHaar_image_linearMap, hd, unitTriangleArea, ENNReal.toReal_mul,
    ENNReal.toReal_ofReal (abs_nonneg _), ENNReal.toReal_ofReal (by norm_num)]
  ring

end

noncomputable abbrev putnam_2006_b1_solution : ℝ := 3 * Real.sqrt 3 / 2

theorem putnam_2006_b1 (curve : Set (ℝ × ℝ))
  (hcurve : curve = {(x, y) | x ^ 3 + 3 * x * y + y ^ 3 = 1})
  (equilateral : Set (ℝ × ℝ) → Prop)
  (hequilateral : ∀ S, equilateral S ↔ S.encard = 3 ∧
    ∃ d : ℝ, ∀ P ∈ S, ∀ Q ∈ S, P ≠ Q →
    Real.sqrt ((P.1 - Q.1)^2 + (P.2 - Q.2)^2) = d) :
  (∃! S : Set (ℝ × ℝ), S ⊆ curve ∧ equilateral S) ∧
  (∃ S : Set (ℝ × ℝ), S ⊆ curve ∧ equilateral S ∧ (MeasureTheory.volume (convexHull ℝ S)).toReal = putnam_2006_b1_solution) := by
  classical
  let t := Real.sqrt 3
  have ht : t ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have ht0 : 0 < t := Real.sqrt_pos_of_pos (by norm_num)
  let A : ℝ × ℝ := (-1, -1)
  let B : ℝ × ℝ := ((1 + t) / 2, (1 - t) / 2)
  let C : ℝ × ℝ := ((1 - t) / 2, (1 + t) / 2)
  let T : Set (ℝ × ℝ) := {A, B, C}
  -- Factoring the cubic leaves a line and one isolated point.
  have curve_iff (P : ℝ × ℝ) : P ∈ curve ↔ P = A ∨ P.1 + P.2 = 1 := by
    rcases P with ⟨x, y⟩
    rw [hcurve]
    change x ^ 3 + 3 * x * y + y ^ 3 = 1 ↔ (x, y) = (-1, -1) ∨ x + y = 1
    constructor
    · intro h
      have hz : (x + y - 1) * ((x + 1)^2 + (y + 1)^2 + (x - y)^2) = 0 := by
        linear_combination 2 * h
      rcases mul_eq_zero.mp hz with h₁ | h₂
      · exact Or.inr (sub_eq_zero.mp h₁)
      · left
        apply Prod.ext <;> dsimp <;> nlinarith [sq_nonneg (x - y), sq_nonneg (x + 1),
          sq_nonneg (y + 1)]
    · rintro (h | h)
      · cases h
        norm_num
      · rw [show y = 1 - x by linarith]
        ring
  let distSq (P Q : ℝ × ℝ) := (P.1 - Q.1)^2 + (P.2 - Q.2)^2
  have hT : T ⊆ curve ∧ equilateral T := by
    have hab : A ≠ B := fun h => by
      have := congrArg Prod.fst h
      dsimp [A, B] at this
      linarith
    have hac : A ≠ C := fun h => by
      have := congrArg Prod.snd h
      dsimp [A, C] at this
      linarith
    have hbc : B ≠ C := fun h => by
      have := congrArg Prod.fst h
      dsimp [B, C] at this
      linarith
    constructor
    · intro P hP
      rw [curve_iff]
      rcases (show P = A ∨ P = B ∨ P = C from hP) with rfl | rfl | rfl
      · exact Or.inl rfl
      · right; dsimp [B]; ring
      · right; dsimp [C]; ring
    · rw [hequilateral]
      refine ⟨Set.encard_eq_three.mpr ⟨A, B, C, hab, hac, hbc, rfl⟩, Real.sqrt 6, ?_⟩
      intro P hP Q hQ hne
      congr 1
      rcases (show P = A ∨ P = B ∨ P = C from hP) with rfl | rfl | rfl <;>
        rcases (show Q = A ∨ Q = B ∨ Q = C from hQ) with rfl | rfl | rfl <;>
        first | exact (hne rfl).elim | (dsimp [A, B, C]; linarith only [ht])
  refine ⟨⟨T, hT, ?_⟩, T, hT.1, hT.2, ?_⟩
  · rintro S ⟨hS, he⟩
    obtain ⟨hcard, d, hd⟩ := (hequilateral S).mp he
    have sq (P Q : ℝ × ℝ) (hP : P ∈ S) (hQ : Q ∈ S) (hne : P ≠ Q) :
        distSq P Q = d ^ 2 := by
      rw [← hd P hP Q hQ hne, Real.sq_sqrt (by positivity)]
    have line (P : ℝ × ℝ) (hP : P ∈ S) (hne : P ≠ A) : P.2 = 1 - P.1 := by
      linarith only [((curve_iff P).mp (hS hP)).resolve_left hne]
    obtain ⟨P, Q, R, hpq, hpr, hqr, heq⟩ := Set.encard_eq_three.mp hcard
    have hp : P ∈ S := by simp [heq]
    have hq : Q ∈ S := by simp [heq]
    have hr : R ∈ S := by simp [heq]
    -- Three distinct points on the line cannot be pairwise equidistant.
    have ha : A ∈ S := by
      by_contra h
      have lp := line P hp (by rintro rfl; contradiction)
      have lq := line Q hq (by rintro rfl; contradiction)
      have lr := line R hr (by rintro rfl; contradiction)
      have dx : P.1 ≠ Q.1 := fun e => hpq (Prod.ext e (by rw [lp, lq, e]))
      have dy : P.1 ≠ R.1 := fun e => hpr (Prod.ext e (by rw [lp, lr, e]))
      have dz : Q.1 ≠ R.1 := fun e => hqr (Prod.ext e (by rw [lq, lr, e]))
      have e₁ := sq P Q hp hq hpq
      have e₂ := sq P R hp hr hpr
      have e₃ := sq Q R hq hr hqr
      simp only [distSq, lp, lq, lr] at e₁ e₂ e₃
      have a : 2 * P.1 - Q.1 - R.1 = 0 := by
        apply (mul_eq_zero.mp (show (Q.1 - R.1) * (2 * P.1 - Q.1 - R.1) = 0 by
          linarith only [e₁, e₂])).resolve_left (sub_ne_zero.mpr dz)
      have b : 2 * Q.1 - P.1 - R.1 = 0 := by
        apply (mul_eq_zero.mp (show (P.1 - R.1) * (2 * Q.1 - P.1 - R.1) = 0 by
          linarith only [e₁, e₃])).resolve_left (sub_ne_zero.mpr dy)
      exact dx (by linarith only [a, b])
    obtain ⟨U, V, hau, hav, huv, huvS⟩ :
        ∃ U V, A ≠ U ∧ A ≠ V ∧ U ≠ V ∧ S = {A, U, V} := by
      rw [heq] at ha
      rcases (show A = P ∨ A = Q ∨ A = R from ha) with h | h | h
      · exact ⟨Q, R, h ▸ hpq, h ▸ hpr, hqr, by rw [h, heq]⟩
      · exact ⟨P, R, by rwa [h, ne_comm], by rwa [h], hpr, by rw [h, heq, Set.insert_comm]⟩
      · refine ⟨P, Q, by rwa [h, ne_comm], by rwa [h, ne_comm], hpq, ?_⟩
        rw [h, heq]
        ext Z
        simp only [Set.mem_insert_iff, Set.mem_singleton_iff]
        tauto
    have hu : U ∈ S := by simp [huvS]
    have hv : V ∈ S := by simp [huvS]
    have lu := line U hu hau.symm
    have lv := line V hv hav.symm
    have eu := sq A U ha hu hau
    have ev := sq A V ha hv hav
    have euv := sq U V hu hv huv
    simp only [distSq, A, lu, lv] at eu ev euv
    have hne : U.1 ≠ V.1 := fun e => huv (Prod.ext e (by rw [lu, lv, e]))
    have hsum : U.1 + V.1 - 1 = 0 :=
      (mul_eq_zero.mp (show (U.1 - V.1) * (U.1 + V.1 - 1) = 0 by
        linarith only [eu, ev])).resolve_left (sub_ne_zero.mpr hne)
    have hV : V.1 = 1 - U.1 := by linarith only [hsum]
    rw [hV] at euv
    have roots : (U.1 - (1 + t) / 2) * (U.1 - (1 - t) / 2) = 0 := by
      linarith only [euv, eu, ht]
    rcases mul_eq_zero.mp roots with h | h
    · have hB : U = B := Prod.ext (sub_eq_zero.mp h) (by dsimp [B]; linarith only [lu, h])
      have hC : V = C := by
        apply Prod.ext <;> dsimp [C] <;> linarith only [h, lv, hV]
      rw [huvS, hB, hC]
    · have hC : U = C := Prod.ext (sub_eq_zero.mp h) (by dsimp [C]; linarith only [lu, h])
      have hB : V = B := by
        apply Prod.ext <;> dsimp [B] <;> linarith only [h, lv, hV]
      rw [huvS, hB, hC, Set.pair_comm C B]
  · unfold T
    rw [triangleArea]
    dsimp [A, B, C]
    rw [show ((1 + t) / 2 - -1) * ((1 + t) / 2 - -1) -
        ((1 - t) / 2 - -1) * ((1 - t) / 2 - -1) = 3 * t by ring,
      abs_of_pos (by positivity)]
