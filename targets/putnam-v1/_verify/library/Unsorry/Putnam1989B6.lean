import Mathlib

section

open Set MeasureTheory Filter Topology

private def D89 (n : ℕ) (a : ℝ) : Set (Fin n → ℝ) :=
  {x | StrictMono x ∧ ∀ i, x i ∈ Ioo a 1}

private lemma meas89 (n : ℕ) (a : ℝ) : MeasurableSet (D89 n a) := by
  have h : D89 n a = (⋂ i, ⋂ j, ⋂ (_ : i < j), {x : Fin n → ℝ | x i < x j}) ∩
      (⋂ i, {x : Fin n → ℝ | x i ∈ Ioo a 1}) := by
    ext x
    simp [D89,StrictMono]
  rw [h]
  exact (MeasurableSet.iInter fun i => MeasurableSet.iInter fun j => MeasurableSet.iInter
    fun _ => measurableSet_lt (measurable_pi_apply i) (measurable_pi_apply j)).inter
      (MeasurableSet.iInter fun i => (measurable_pi_apply i) measurableSet_Ioo)

private lemma consD89 {a t : ℝ} {n : ℕ} {x : Fin n → ℝ} :
    Fin.cons t x ∈ D89 (n+1) a ↔ t ∈ Ioo a 1 ∧ x ∈ D89 n t := by
  constructor
  · rintro ⟨h,h'⟩
    refine ⟨by simpa using h' 0,?_,?_⟩
    · intro i j hij
      simpa using h (Fin.succ_lt_succ_iff.mpr hij)
    · intro i
      exact ⟨by simpa using h (Fin.succ_pos i),by simpa using (h' i.succ).2⟩
  rintro ⟨ht,h,h'⟩
  constructor
  · intro i j
    cases i using Fin.cases <;> cases j using Fin.cases
    · simp
    · rename_i j
      simpa using (h' j).1
    · simp
    · rename_i i j
      simpa using (show i < j → x i < x j from fun hij => h hij)
  intro i
  cases i using Fin.cases with
  | zero => simpa using ht
  | succ i => simpa using (show x i ∈ Ioo a 1 from ⟨ht.1.trans (h' i).1,(h' i).2⟩)

private lemma int89 {n : ℕ} (a : ℝ) {f : (Fin n → ℝ) → ℝ} (hf : Continuous f) :
    IntegrableOn f (D89 n a) := by
  have h := hf.continuousOn.integrableOn_compact (μ := volume)
    (isCompact_Icc (a := fun _ : Fin n => a) (b := fun _ => (1:ℝ)))
  exact h.mono_set (fun x hx => ⟨fun i => (hx.2 i).1.le,fun i => (hx.2 i).2.le⟩)

private lemma slice89 {n : ℕ} {a : ℝ} (ha : a ≤ 1) {f : (Fin (n+1) → ℝ) → ℝ}
    (hf : Continuous f) :
    ∫ x in D89 (n+1) a, f x = ∫ t in a..1, ∫ y in D89 n t, f (Fin.cons t y) := by
  let g := (D89 (n+1) a).indicator f
  have hg : Integrable g := (int89 a hf).integrable_indicator (meas89 _ _)
  have hp := (volume_preserving_piFinSuccAbove (fun _ : Fin (n+1) => ℝ) 0).symm
  have he : (∫ x, g x) = ∫ t, ∫ y : Fin n → ℝ, g (Fin.cons t y) := by
    rw [← hp.integral_comp']
    refine (integral_prod (μ := volume) (ν := volume) _
      ((hp.integrable_comp_emb (MeasurableEquiv.measurableEmbedding _)).mpr hg)).trans ?_
    simp only [Function.comp_apply,MeasurableEquiv.piFinSuccAbove_symm_apply,Fin.insertNthEquiv,
      Fin.insertNth_zero,Equiv.coe_fn_mk,Fin.zero_succAbove,cast_eq]
  rw [← integral_indicator (meas89 _ _),he,intervalIntegral.integral_of_le ha,
    integral_Ioc_eq_integral_Ioo,← integral_indicator measurableSet_Ioo]
  congr 1
  ext t
  by_cases h : t ∈ Ioo a 1
  · rw [indicator_of_mem h,← integral_indicator (meas89 _ _)]
    congr 1
    ext y
    by_cases hy : y ∈ D89 n t
    · exact (indicator_of_mem (consD89.mpr ⟨h,hy⟩) f).trans
        (indicator_of_mem hy (fun y => f (Fin.cons t y))).symm
    · have hh : Fin.cons t y ∉ D89 (n+1) a := fun hh => hy (consD89.mp hh).2
      exact (indicator_of_notMem hh f).trans (indicator_of_notMem hy (fun y => f (Fin.cons t y))).symm
  · rw [indicator_of_notMem h]
    have hg' : (fun y : Fin n → ℝ => g (Fin.cons t y)) = fun _ => 0 :=
      funext fun _ => indicator_of_notMem (fun hh => h (consD89.mp hh).1) f
    rw [hg']
    simp

private lemma mass89 (n : ℕ) (a : ℝ) (ha : a ≤ 1) :
    volume.real (D89 n a) = (1-a)^n / (n.factorial:ℝ) := by
  induction n generalizing a with
  | zero =>
    have h : D89 0 a = univ := by
      ext x
      simp [D89,StrictMono]
    have h₀ : volume (univ : Set (Fin 0 → ℝ)) = 1 :=
      Measure.pi_empty_univ (fun _ : Fin 0 => (volume : Measure ℝ))
    simp [h,measureReal_def,h₀]
  | succ n ih =>
    have he := slice89 (n := n) (f := fun _ => (1:ℝ)) ha continuous_const
    simp only [setIntegral_const,smul_eq_mul,mul_one] at he
    rw [he]
    have h : (∫ t in a..1, volume.real (D89 n t)) =
        ∫ t in a..1, (1-t)^n/(n.factorial:ℝ) := by
      apply intervalIntegral.integral_congr
      intro t ht
      rw [uIcc_of_le ha] at ht
      exact ih t ht.2
    rw [h,intervalIntegral.integral_div,
      intervalIntegral.integral_comp_sub_left (fun t => t^n) (1:ℝ),integral_pow,
      sub_self,zero_pow (by omega),sub_zero,Nat.factorial_succ]
    push_cast
    field_simp

private noncomputable def W89 {n : ℕ} (f : ℝ → ℝ) (a : ℝ) (x : Fin n → ℝ) :=
  ∑ i, (x i - Fin.cons (α := fun _ => ℝ) a x i.castSucc) * f (x i)

private lemma wcont89 {n : ℕ} {f : ℝ → ℝ} (hf : Continuous f) (a : ℝ) :
    Continuous (W89 (n := n) f a) := by
  have hc (i : Fin (n+1)) : Continuous (fun x : Fin n → ℝ => Fin.cons (α := fun _ => ℝ) a x i) := by
    cases i using Fin.cases with
    | zero => simp [continuous_const]
    | succ j => simp [continuous_apply]
  unfold W89
  exact continuous_finset_sum _ fun i _ =>
    ((continuous_apply i).sub (hc _)).mul (hf.comp (continuous_apply i))

private lemma wcons89 {n : ℕ} (f : ℝ → ℝ) (a t : ℝ) (x : Fin n → ℝ) :
    W89 f a (Fin.cons (α := fun _ => ℝ) t x) = (t-a)*f t + W89 f t x := by
  unfold W89
  rw [Fin.sum_univ_succ]
  simp

private lemma wsnoc89 {n : ℕ} {f : ℝ → ℝ} (hf : f 1 = 0) (x : Fin n → ℝ) :
    W89 f 0 (Fin.snoc (α := fun _ => ℝ) x 1) = W89 f 0 x := by
  have hc (i : Fin (n+1)) : Fin.cons (α := fun _ => ℝ) 0 (Fin.snoc (α := fun _ => ℝ) x 1) i.castSucc = Fin.cons (α := fun _ => ℝ) 0 x i := by
    cases i using Fin.cases with
    | zero => simp
    | succ i => simp
  unfold W89
  rw [Fin.sum_univ_castSucc]
  simp [hc,hf]

private noncomputable def H89 (f : ℝ → ℝ) (n : ℕ) (a : ℝ) :=
  ∫ t in a..1, f t * (1-t)^n

private noncomputable def J89 (f : ℝ → ℝ) (n : ℕ) (a : ℝ) :=
  ((1-a)^n * H89 f 0 a - H89 f n a) / (n.factorial:ℝ)

private lemma dh89 {f : ℝ → ℝ} (hf : Continuous f) (n : ℕ) (a : ℝ) :
    HasDerivAt (H89 f n) (-(f a * (1-a)^n)) a := by
  have h : Continuous (fun t => f t * (1-t)^n) := by fun_prop
  exact intervalIntegral.integral_hasDerivAt_left (h.intervalIntegrable _ _)
    h.aestronglyMeasurable.stronglyMeasurableAtFilter h.continuousAt

private lemma dj89 {f : ℝ → ℝ} (hf : Continuous f) (n : ℕ) (a : ℝ) :
    HasDerivAt (J89 f (n+1)) (-((1-a)^n * H89 f 0 a) / (n.factorial:ℝ)) a := by
  have hd := (((((hasDerivAt_id' a).const_sub 1).pow (n+1)).mul
    (dh89 hf 0 a)).sub (dh89 hf (n+1) a)).div_const ((n+1).factorial:ℝ)
  convert hd using 1
  simp only [Pi.pow_apply,Nat.add_sub_cancel,Nat.factorial_succ,Nat.cast_mul,Nat.cast_add,Nat.cast_one,
    pow_zero,mul_one]
  field_simp
  ring

private lemma rec89 {f : ℝ → ℝ} (hf : Continuous f) (n : ℕ) (a : ℝ) :
    (∫ t in a..1, (t-a)*f t*((1-t)^n/(n.factorial:ℝ)) + J89 f n t) =
    J89 f (n+1) a := by
  let P (t : ℝ) := -(J89 f (n+1) t) - (t-a) * H89 f n t / (n.factorial:ℝ)
  have h (t : ℝ) : HasDerivAt P ((t-a)*f t*((1-t)^n/(n.factorial:ℝ)) + J89 f n t) t := by
    convert (dj89 hf n t).neg.sub ((((hasDerivAt_id' t).sub_const a).mul
      (dh89 hf n t)).div_const (n.factorial:ℝ)) using 1
    dsimp only [J89]
    ring
  have hc (j : ℕ) : Continuous (H89 f j) :=
    continuous_iff_continuousAt.mpr fun t => (dh89 hf j t).continuousAt
  have hj : Continuous (J89 f n) := by unfold J89; fun_prop
  have hd : Continuous (fun t => (t-a)*f t*((1-t)^n/(n.factorial:ℝ)) + J89 f n t) := by fun_prop
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => h x) (hd.intervalIntegrable _ _)]
  simp [P,J89,H89]

private lemma ordered89 {f : ℝ → ℝ} (hf : Continuous f) (n : ℕ) (a : ℝ) (ha : a ≤ 1) :
    (∫ x in D89 n a, W89 f a x) = J89 f n a := by
  induction n generalizing a with
  | zero => simp [W89,J89]
  | succ n ih =>
    rw [slice89 ha (wcont89 hf _),← rec89 hf]
    apply intervalIntegral.integral_congr
    intro t ht
    rw [uIcc_of_le ha] at ht
    simp_rw [wcons89]
    have hm : volume (D89 n t) < ⊤ := by
      apply lt_of_le_of_lt (measure_mono (t := Icc (fun _ => t) (fun _ => (1:ℝ))) ?_)
        isCompact_Icc.measure_lt_top
      exact fun x hx => ⟨fun i => (hx.2 i).1.le,fun i => (hx.2 i).2.le⟩
    rw [integral_add (integrableOn_const (C := (t-a)*f t) hm.ne).integrable (int89 _ (wcont89 hf t)).integrable,setIntegral_const,
      smul_eq_mul,mass89 n t ht.2,ih t ht.2,mul_comm]

private lemma normal89 {f : ℝ → ℝ} (hf : Continuous f) (n : ℕ) :
    (∫ x, W89 f 0 x ∂ProbabilityTheory.cond (volume : Measure (Fin n → ℝ)) (D89 n 0)) =
    ∫ t in (0:ℝ)..1, f t * (1-(1-t)^n) := by
  rw [ProbabilityTheory.cond,integral_smul_measure,ENNReal.toReal_inv,← measureReal_def,
    mass89 n 0 zero_le_one,smul_eq_mul,ordered89 hf n 0 zero_le_one]
  have hh : Continuous (fun t => f t * (1-t)^n) := by fun_prop
  simp only [J89,sub_zero,one_pow,H89,pow_zero,mul_one,mul_sub]
  rw [intervalIntegral.integral_sub (hf.intervalIntegrable _ _) (hh.intervalIntegrable _ _)]
  field_simp

private lemma bounds89 {n : ℕ} [NeZero n] (x : Fin n → ℝ) :
    (0 < x 0 ∧ x (-1) < 1 ∧ StrictMono x) ↔ x ∈ D89 n 0 := by
  constructor
  · rintro ⟨h₀,h₁,h⟩
    refine ⟨h,fun i => ⟨h₀.trans_le (h.monotone (Fin.zero_le i)),
      lt_of_le_of_lt (h.monotone ?_) h₁⟩⟩
    suffices ∀ (m : ℕ) [NeZero m] (j : Fin m), j ≤ -1 from this n i
    rintro (_|m) h j
    · exact (Fin.elim0 j)
    · rw [show (-1 : Fin (m+1)) = Fin.last m from (eq_neg_iff_add_eq_zero.mpr
        (Fin.last_add_one m)).symm]
      exact Fin.le_last _
  · rintro ⟨h,h'⟩
    exact ⟨(h' 0).1,(h' (-1)).2,h⟩

private lemma expectation89 (n : ℕ) {f : ℝ → ℝ} (hf : ContinuousOn f (Icc 0 1)) :
    (∫ x, W89 f 0 x ∂ProbabilityTheory.cond (volume : Measure (Fin n → ℝ)) (D89 n 0)) =
    ∫ t in (0:ℝ)..1, f t * (1-(1-t)^n) := by
  let c (t : ℝ) := min (max t 0) 1
  let g := f ∘ c
  have hg : Continuous g := hf.comp_continuous (by unfold c; fun_prop)
    (fun t => ⟨le_min (le_max_right _ _) zero_le_one,min_le_right _ _⟩)
  have he {t : ℝ} (ht : t ∈ Icc (0:ℝ) 1) : g t = f t := by
    simp [g,c,max_eq_left ht.1,min_eq_left ht.2]
  refine Eq.trans ?_ ((normal89 hg n).trans ?_)
  · rw [ProbabilityTheory.cond,integral_smul_measure,integral_smul_measure]
    congr 1
    apply setIntegral_congr_fun (meas89 _ _)
    intro x hx
    unfold W89
    exact Finset.sum_congr rfl fun i _ => by rw [he ⟨(hx.2 i).1.le,(hx.2 i).2.le⟩]
  · apply intervalIntegral.integral_congr
    intro t ht
    rw [uIcc_of_le zero_le_one] at ht
    dsimp only
    rw [he ht]

end

open Nat Filter Topology Set ProbabilityTheory

theorem putnam_1989_b6 (n : ℕ) [NeZero n]
    (I : (Fin n → ℝ) → Fin (n + 2) → ℝ)
    (I_def : ∀ x, I x = Fin.cons 0 (Fin.snoc x 1))
    (X : Set (Fin n → ℝ))
    (X_def : ∀ x, x ∈ X ↔ 0 < x 0 ∧ x (-1) < 1 ∧ StrictMono x)
    (S : (ℝ → ℝ) → (Fin (n + 2) → ℝ) → ℝ)
    (S_def : ∀ f x, S f x = ∑ i : Fin n.succ, (x i.succ - x i.castSucc) * f (x i.succ)) :
    ∃ P : Polynomial ℝ,
      P.degree = n ∧
      (∀ t ∈ Icc 0 1, P.eval t ∈ Icc 0 1) ∧
      (∀ f : ℝ → ℝ, f 1 = 0 → ContinuousOn f (Icc 0 1) →
        ∫ x, S f (I x) ∂ℙ[|X] = ∫ t in (0)..1, f t * P.eval t) := by
  let P : Polynomial ℝ := 1 - (1-Polynomial.X)^n
  have hdeg : (1-(Polynomial.X : Polynomial ℝ)).degree = 1 := by
    rw [Polynomial.degree_sub_eq_right_of_degree_lt] <;> simp
  have hp : ((1-(Polynomial.X : Polynomial ℝ))^n).degree = n := by
    rw [Polynomial.degree_pow,hdeg,nsmul_one]
  have he (t : ℝ) : P.eval t = 1-(1-t)^n := by simp [P]
  refine ⟨P,?_,?_,?_⟩
  · unfold P
    rw [Polynomial.degree_sub_eq_right_of_degree_lt, hp]
    rw [hp,Polynomial.degree_one]
    exact_mod_cast (NeZero.pos n)
  · intro t ht
    rw [he]
    have ha : 0 ≤ 1-t := by linarith [ht.2]
    exact ⟨sub_nonneg.mpr (pow_le_one₀ ha (by linarith [ht.1])),sub_le_self _ (pow_nonneg ha _)⟩
  intro f hf hf'
  have hX : X = D89 n 0 := Set.ext fun x => (X_def x).trans (bounds89 x)
  have hs (x : Fin n → ℝ) : S f (I x) = W89 f 0 x := by
    rw [S_def,I_def,← wsnoc89 hf x]
    simp only [W89,Fin.cons_succ]
  simp_rw [hX,hs,he]
  exact expectation89 n hf'
