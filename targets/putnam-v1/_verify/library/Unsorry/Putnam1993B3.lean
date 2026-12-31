import Mathlib

section

open MeasureTheory Set Real Filter Topology

private noncomputable def a93 (n : ℕ) := 4*(n:ℝ) + 3
private noncomputable def b93 (n : ℕ) := 4*(n:ℝ) + 5
private noncomputable def w93 (n : ℕ) := 1 / a93 n - 1 / b93 n
private def Z93 := regionBetween (fun x : ℝ => 2*x) (fun _ => 1) (Ioo 0 (1/2))
private def T93 (n : ℕ) := {p : ℝ × ℝ | p.1 ∈ Ioo (0:ℝ) 1 ∧
  p.2 ∈ Ioc (2*p.1/b93 n) (2*p.1/a93 n)}

private lemma mz93 : MeasurableSet Z93 :=
  measurableSet_regionBetween (by fun_prop) measurable_const measurableSet_Ioo

private lemma mt93 (n : ℕ) : MeasurableSet (T93 n) :=
  measurableSet_region_between_oc (f := fun x : ℝ => 2*x/b93 n) (g := fun x : ℝ => 2*x/a93 n)
    (by fun_prop) (by fun_prop) measurableSet_Ioo

private lemma zero93 (x y : ℝ) :
    (x,y) ∈ Z93 ↔ x ∈ Ioo (0:ℝ) 1 ∧ y ∈ Ioo (0:ℝ) 1 ∧ round (x / y) = 0 := by
  simp only [Z93, regionBetween, mem_setOf_eq, mem_Ioo, round_eq_iff, Int.cast_zero]
  constructor
  · rintro ⟨⟨hx,_⟩,hy,hy'⟩
    have h : 0 < y := by linarith
    rw [mem_Ico, le_div_iff₀ h, div_lt_iff₀ h]
    exact ⟨⟨hx,by linarith⟩,⟨h,hy'⟩,by linarith,by linarith⟩
  · rintro ⟨⟨hx,_⟩,⟨hy,hy'⟩,_,hs⟩
    rw [div_lt_iff₀ hy] at hs
    exact ⟨⟨hx,by linarith⟩,by linarith,hy'⟩

private lemma strip93 (n : ℕ) (x y : ℝ) :
    (x,y) ∈ T93 n ↔ x ∈ Ioo (0:ℝ) 1 ∧ y ∈ Ioo (0:ℝ) 1 ∧
      round (x / y) = 2*((n:ℤ)+1) := by
  have ha : 2 < a93 n := by unfold a93; linarith [Nat.cast_nonneg (α := ℝ) n]
  have hb : 0 < b93 n := by unfold b93; positivity
  simp only [T93, mem_setOf_eq, mem_Ioc, round_eq_iff, mem_Ico, Int.cast_mul, Int.cast_ofNat,
    Int.cast_add, Int.cast_one, Int.cast_natCast, div_lt_iff₀ hb, le_div_iff₀ (by linarith : 0 < a93 n)]
  constructor
  · rintro ⟨hx,h₁,h₂⟩
    have hy : 0 < y := pos_of_mul_pos_left (lt_trans (by linarith [hx.1] : 0 < 2*x) h₁) hb.le
    have hh : y < 1 := by nlinarith [hx.2]
    rw [le_div_iff₀ hy, div_lt_iff₀ hy]
    unfold a93 b93 at *
    exact ⟨hx,⟨hy,hh⟩,by linarith,by linarith⟩
  · rintro ⟨hx,hy,h₁,h₂⟩
    rw [le_div_iff₀ hy.1] at h₁
    rw [div_lt_iff₀ hy.1] at h₂
    unfold a93 b93
    exact ⟨hx,by linarith,by linarith⟩

private lemma calc93 {a b : ℝ} (ha : 0 < a) (hb : a < b) :
    volume {p : ℝ × ℝ | p.1 ∈ Ioo 0 1 ∧ p.2 ∈ Ioc (2*p.1/b) (2*p.1/a)}
      = ENNReal.ofReal (1/a - 1/b) := by
  let f (x : ℝ) := 2*x/b
  let g (x : ℝ) := 2*x/a
  have hf : Continuous f := by unfold f; fun_prop
  have hg : Continuous g := by unfold g; fun_prop
  have ht (x : ℝ) (hx : x ∈ Ioo (0:ℝ) 1) : f x ≤ g x :=
    div_le_div_of_nonneg_left (mul_nonneg (by norm_num) hx.1.le) ha hb.le
  have h : volume {p : ℝ × ℝ | p.1 ∈ Ioo 0 1 ∧ p.2 ∈ Ioc (f p.1) (g p.1)} =
      volume (regionBetween f g (Ioo 0 1)) := by
    rw [Measure.volume_eq_prod,
      Measure.prod_apply (measurableSet_region_between_oc hf.measurable hg.measurable measurableSet_Ioo),
      Measure.prod_apply (measurableSet_regionBetween hf.measurable hg.measurable measurableSet_Ioo)]
    apply lintegral_congr
    intro x
    by_cases hx : x ∈ Ioo (0:ℝ) 1
    · simp only [preimage, regionBetween, mem_setOf_eq, hx, true_and, setOf_mem_eq]
      rw [Real.volume_Ioc, Real.volume_Ioo]
    · simp only [preimage, regionBetween, mem_setOf_eq, hx, false_and]
  rw [h, Measure.volume_eq_prod, volume_regionBetween_eq_integral
    (hf.integrableOn_Icc.mono_set Ioo_subset_Icc_self)
    (hg.integrableOn_Icc.mono_set Ioo_subset_Icc_self) measurableSet_Ioo ht]
  congr 1
  rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le zero_le_one]
  simp only [Pi.sub_apply]
  rw [intervalIntegral.integral_sub (hg.intervalIntegrable _ _) (hf.intervalIntegrable _ _)]
  unfold f g
  rw [intervalIntegral.integral_div, intervalIntegral.integral_div, intervalIntegral.integral_const_mul,
    integral_id]
  norm_num

private lemma areaZ93 : volume Z93 = ENNReal.ofReal (1/4) := by
  have hf : Continuous (fun x : ℝ => 2*x) := by fun_prop
  rw [Z93, Measure.volume_eq_prod, volume_regionBetween_eq_integral
    (hf.integrableOn_Icc.mono_set Ioo_subset_Icc_self)
    (continuous_const.integrableOn_Icc.mono_set Ioo_subset_Icc_self) measurableSet_Ioo
    (fun x hx => by linarith [hx.2])]
  congr 1
  rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le (by norm_num : (0:ℝ) ≤ 1/2)]
  simp only [Pi.sub_apply]
  rw [intervalIntegral.integral_sub intervalIntegrable_const (hf.intervalIntegrable _ _),
    intervalIntegral.integral_const, smul_eq_mul, intervalIntegral.integral_const_mul, integral_id]
  norm_num

private lemma sum93 : HasSum w93 (1 - π / 4) := by
  have hu (n : ℕ) : 0 ≤ w93 n := by
    unfold w93 a93 b93
    exact sub_nonneg.mpr (one_div_le_one_div_of_le (by positivity) (by linarith))
  apply (hasSum_iff_tendsto_nat_of_nonneg hu _).mpr
  have ht : Tendsto (fun n : ℕ => 2*n+1) atTop atTop :=
    tendsto_atTop_mono (f := id) (fun n => by dsimp; omega) tendsto_id
  refine ((Real.tendsto_sum_pi_div_four.comp ht).const_sub 1).congr' ?_
  refine Eventually.of_forall (fun n => ?_)
  simp only [Function.comp_apply]
  induction n with
  | zero => simp
  | succ n ih =>
    rw [show 2*(n+1)+1 = 2*n+1+1+1 by omega, Finset.sum_range_succ, Finset.sum_range_succ,
      Finset.sum_range_succ (f := w93), ← ih]
    simp only [pow_succ, pow_mul, w93, a93, b93]
    push_cast
    ring

private lemma combined93 : volume (Z93 ∪ ⋃ n, T93 n) = ENNReal.ofReal (5/4 - π/4) := by
  have hd : Pairwise (fun i j => Disjoint (T93 i) (T93 j)) := by
    intro i j hij
    refine disjoint_left.mpr ?_
    rintro ⟨x,y⟩ hi hj
    have ei := ((strip93 i x y).mp hi).2.2
    have ej := ((strip93 j x y).mp hj).2.2
    omega
  have he : Disjoint Z93 (⋃ n, T93 n) := by
    refine disjoint_left.mpr ?_
    rintro ⟨x,y⟩ hz h
    obtain ⟨n,hn⟩ := mem_iUnion.mp h
    have ez := ((zero93 x y).mp hz).2.2
    have en := ((strip93 n x y).mp hn).2.2
    omega
  have hv (n : ℕ) : volume (T93 n) = ENNReal.ofReal (w93 n) :=
    calc93 (a := a93 n) (b := b93 n) (by unfold a93; positivity) (by unfold a93 b93; linarith)
  have hu (n : ℕ) : 0 ≤ w93 n := by
    unfold w93 a93 b93
    exact sub_nonneg.mpr (one_div_le_one_div_of_le (by positivity) (by linarith))
  rw [measure_union' he mz93, measure_iUnion hd mt93, areaZ93]
  simp_rw [hv]
  rw [← ENNReal.ofReal_tsum_of_nonneg hu sum93.summable, sum93.tsum_eq,
    ← ENNReal.ofReal_add (by norm_num) (by linarith [Real.pi_lt_four])]
  congr 1
  ring

private lemma both93 (x y : ℝ) :
    (x,y) ∈ Z93 ∪ ⋃ n, T93 n ↔ x ∈ Ioo (0:ℝ) 1 ∧ y ∈ Ioo (0:ℝ) 1 ∧ Even (round (x/y)) := by
  simp only [mem_union, zero93, mem_iUnion, strip93]
  constructor
  · rintro (⟨hx,hy,h⟩|⟨n,hx,hy,h⟩)
    · exact ⟨hx,hy,by rw [h]; exact Even.zero⟩
    · exact ⟨hx,hy,by rw [h]; exact even_two_mul _⟩
  · rintro ⟨hx,hy,k,hk⟩
    have h₁ := (round_eq_iff.mp hk).2
    push_cast at h₁
    have h : 0 ≤ (k:ℝ) ∨ (k:ℝ) ≤ -1 := by
      exact_mod_cast (by omega : 0 ≤ k ∨ k ≤ -1)
    have h₀ := div_pos hx.1 hy.1
    have hk' : 0 ≤ k := by exact_mod_cast (show 0 ≤ (k:ℝ) by rcases h with h|h <;> linarith)
    by_cases hz : k = 0
    · exact Or.inl ⟨hx,hy,by omega⟩
    · exact Or.inr ⟨k.toNat-1,hx,hy,by omega⟩

private lemma volume93 :
    volume {p : Fin 2 → ℝ | 0 < p ∧ p < 1 ∧ Even (round (p 0 / p 1))} =
      ENNReal.ofReal (5/4 - π/4) := by
  have hm := mz93.union (MeasurableSet.iUnion mt93)
  rw [← combined93, ← (volume_preserving_finTwoArrow ℝ).measure_preimage hm.nullMeasurableSet]
  apply measure_congr
  have h : (Set.pi univ (fun _ : Fin 2 => Ioo (0:ℝ) 1)) =ᵐ[volume]
      Icc (0 : Fin 2 → ℝ) 1 := Measure.univ_pi_Ioo_ae_eq_Icc
  filter_upwards [h] with p hp
  have hs : (p 0 ∈ Ioo (0:ℝ) 1 ∧ p 1 ∈ Ioo (0:ℝ) 1) ↔ p ∈ Icc (0 : Fin 2 → ℝ) 1 := by
    simpa only [Set.mem_pi, mem_univ, forall_true_left, Fin.forall_fin_two] using
      (show p ∈ (Set.pi univ (fun _ : Fin 2 => Ioo (0:ℝ) 1)) ↔ p ∈ Icc (0 : Fin 2 → ℝ) 1 from
        Iff.of_eq hp)
  apply propext
  change (0 < p ∧ p < 1 ∧ Even (round (p 0 / p 1))) ↔ (p 0,p 1) ∈ Z93 ∪ ⋃ n, T93 n
  rw [both93]
  constructor
  · rintro ⟨h₀,h₁,he⟩
    obtain ⟨ha,hb⟩ := hs.mpr ⟨h₀.le,h₁.le⟩
    exact ⟨ha,hb,he⟩
  · rintro ⟨ha,hb,he⟩
    obtain ⟨hl,hu⟩ := hs.mp ⟨ha,hb⟩
    exact ⟨lt_of_le_not_ge hl (fun h => not_lt.mpr (h 0) ha.1),
      lt_of_le_not_ge hu (fun h => not_lt.mpr (h 0) ha.2),he⟩

end

abbrev putnam_1993_b3_solution : ℚ × ℚ := (5 / 4, -1 / 4)

theorem putnam_1993_b3 :
  let (r, s) := putnam_1993_b3_solution;
  (MeasureTheory.volume
    {p : Fin 2 → ℝ | 0 < p ∧ p < 1 ∧ Even (round (p 0 / p 1))}
  ).toReal
  = r + s * Real.pi := by
  dsimp only [putnam_1993_b3_solution]
  rw [volume93, ENNReal.toReal_ofReal (by linarith [Real.pi_lt_four] : (0:ℝ) ≤ 5/4 - Real.pi/4)]
  norm_num
  ring
