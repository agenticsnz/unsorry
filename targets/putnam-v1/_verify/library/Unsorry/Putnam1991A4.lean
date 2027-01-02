import Mathlib

section

open Filter Metric Topology Set

private abbrev P91 := EuclideanSpace ℝ (Fin 2)
private def D91 (n : ℕ) := (n+1)^2 * 2^n
private def N91 (n : ℕ) := 2 * (n+1)^2 * D91 n
private abbrev J91 := Σ n : ℕ, Fin 2 × Fin (N91 n)
private noncomputable def r91 (z : J91) := (D91 z.1 : ℝ)⁻¹

-- Level n has one horizontal and one vertical segment, with mesh 1 / D91 n.
private noncomputable def c91 (z : J91) : P91 :=
  WithLp.toLp 2 (fun i => if i = z.2.1 then (z.1:ℝ)+1
    else (z.2.2.val:ℝ) / D91 z.1 - ((z.1:ℝ)+1)^2)

private lemma sum91 : Summable (fun z => r91 z ^ 2) := by
  refine (summable_sigma_of_nonneg (fun _ => sq_nonneg _)).mpr ⟨fun _ => (hasSum_fintype _).summable, ?_⟩
  have h := (summable_geometric_of_lt_one
    (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num)).mul_left 4
  refine h.congr (fun n => ?_)
  simp only [r91, tsum_fintype, Finset.sum_const, Finset.card_univ, Fintype.card_prod,
    Fintype.card_fin, nsmul_eq_mul, N91, D91]
  push_cast
  rw [div_pow, one_pow]
  field_simp
  ring

private lemma escape91 (e : ℕ ≃ J91) : ¬ ∃ p, MapClusterPt p atTop (fun n => c91 (e n)) := by
  have ht : Tendsto (fun n => (e n).1) atTop atTop := by
    rw [← Nat.cofinite_eq_atTop]
    have h : Tendsto (fun z : J91 => z.1) cofinite cofinite := by
      apply Tendsto.cofinite_of_finite_preimage_singleton
      intro b
      refine (finite_range (fun y : Fin 2 × Fin (N91 b) => (⟨b,y⟩ : J91))).subset ?_
      rintro ⟨n,y⟩ (he : n = b)
      subst n
      exact ⟨y,rfl⟩
    exact h.comp e.injective.tendsto_cofinite
  have hb (z : J91) : (z.1:ℝ) ≤ ‖c91 z‖ := by
    have hh := PiLp.norm_apply_le (c91 z) z.2.1
    simp only [c91, WithLp.ofLp_toLp, if_true, Real.norm_eq_abs] at hh
    exact le_trans (by linarith [le_abs_self ((z.1:ℝ)+1)] : (z.1:ℝ) ≤ |(z.1:ℝ)+1|) hh
  have hn : Tendsto (fun n => ‖c91 (e n)‖) atTop atTop :=
    tendsto_atTop_mono (fun n => hb (e n)) (tendsto_natCast_atTop_atTop.comp ht)
  rintro ⟨p,hp⟩
  exact hp.frequently (continuous_norm.continuousAt.eventually
    (gt_mem_nhds (show ‖p‖ < ‖p‖ + 1 by linarith))) ((hn.eventually (eventually_ge_atTop (‖p‖+1))).mono fun _ h => not_lt.mpr h)

private lemma cover91 (n : ℕ) (i : Fin 2) (p : P91)
    (hx : p i = (n:ℝ)+1) (hy : |p (1-i)| < ((n:ℝ)+1)^2) :
    ∃ z, p ∈ closedBall (c91 z) (r91 z) := by
  let y := p (1-i)
  let u := ((n:ℝ)+1)^2
  let d : ℝ := D91 n
  have hd : 0 < d := by unfold d D91; positivity
  have hh : -u < y ∧ y < u := abs_lt.mp hy
  let k : ℕ := ⌊(y+u)*d⌋₊
  have hk : k < N91 n := by
    have he : (N91 n : ℝ) = (2*u) * d := by unfold N91 u d; push_cast; rfl
    apply (Nat.floor_lt (mul_nonneg (by linarith : 0 ≤ y+u) hd.le)).mpr
    rw [he]
    exact mul_lt_mul_of_pos_right (by linarith) hd
  have h₁ : (k:ℝ) ≤ (y+u)*d := Nat.floor_le (mul_nonneg (by linarith) hd.le)
  have h₂ : (y+u)*d < k+1 := Nat.lt_floor_add_one _
  have hb : |y - ((k:ℝ)/d - u)| ≤ d⁻¹ := by
    apply abs_le.mpr
    constructor <;> field_simp <;> linarith
  let z : J91 := ⟨n,i,⟨k,hk⟩⟩
  refine ⟨z, ?_⟩
  rw [mem_closedBall, EuclideanSpace.dist_eq, Fin.sum_univ_two]
  change _ ≤ d⁻¹
  have hi : c91 z i = (n:ℝ)+1 := by simp [c91,z]
  have hj : c91 z (1-i) = (k:ℝ)/d - u := by
    have he : 1-i ≠ i := by fin_cases i <;> decide
    simp [c91,z,he,u,d]
  have h₃ : dist (p i) (c91 z i) = 0 := by rw [hi,hx,dist_self]
  have h₄ : dist (p (1-i)) (c91 z (1-i)) ≤ d⁻¹ := by rw [hj, Real.dist_eq]; exact hb
  clear_value z
  fin_cases i
  · change dist (p 0) (c91 z 0) = 0 at h₃
    rw [h₃, zero_pow (by decide : (2:ℕ) ≠ 0), zero_add, Real.sqrt_sq dist_nonneg]
    exact h₄
  · change dist (p 1) (c91 z 1) = 0 at h₃
    rw [h₃, zero_pow (by decide : (2:ℕ) ≠ 0), add_zero, Real.sqrt_sq dist_nonneg]
    exact h₄

private lemma line91 (L : AffineSubspace ℝ P91) (hd : Module.finrank ℝ L.direction = 1) :
    ∃ z, (↑L ∩ closedBall (c91 z) (r91 z)).Nonempty := by
  obtain ⟨p,hp⟩ := L.nonempty_iff_ne_bot.mpr (by
    intro h
    rw [h, AffineSubspace.direction_bot] at hd
    simp at hd)
  obtain ⟨v,hv⟩ := Module.finrank_pos_iff_exists_ne_zero.mp (show 0 < Module.finrank ℝ L.direction by omega)
  have h : ∃ i, v.val i ≠ 0 := by
    by_contra! hn
    exact hv (Subtype.ext (by ext i; exact hn i))
  obtain ⟨i,hi⟩ := h
  let j := 1-i
  let a := v.val j / v.val i
  let b := p j - p i * a
  obtain ⟨n,hn⟩ := exists_nat_gt (|a|+|b|)
  let x := (n:ℝ)+1
  let t := (x-p i) / v.val i
  let q := t • v.val +ᵥ p
  have hq : q ∈ L := AffineSubspace.vadd_mem_of_mem_direction
    (L.direction.smul_mem t v.property) hp
  have hqi : q i = x := by
    change t * v.val i + p i = x
    unfold t
    field_simp
    ring
  have hqj : q j = x*a+b := by
    change t * v.val j + p j = _
    unfold t b a
    ring
  have hy : |q j| < x^2 := by
    rw [hqj]
    have h₁ : 1 ≤ x := by unfold x; linarith [Nat.cast_nonneg (α := ℝ) n]
    refine (abs_add_le _ _).trans_lt ?_
    rw [abs_mul, abs_of_nonneg (show 0 ≤ x by linarith)]
    have h₂ : |a|+|b| < x := by unfold x; linarith
    nlinarith [abs_nonneg b]
  obtain ⟨z,hz⟩ := cover91 n i q hqi hy
  exact ⟨z,q,hq,hz⟩

end

open Filter Metric Topology
abbrev putnam_1991_a4_solution : Prop := True

theorem putnam_1991_a4 :
    (∃ (c : ℕ → EuclideanSpace ℝ (Fin 2)) (r : ℕ → ℝ),
      (¬ ∃ p, MapClusterPt p atTop c) ∧
      (Summable <| fun i ↦ r i ^ 2) ∧
      (∀ L : AffineSubspace ℝ (EuclideanSpace ℝ (Fin 2)),
        Module.finrank ℝ L.direction = 1 → ∃ i, (↑L ∩ closedBall (c i) (r i)).Nonempty)) ↔
    putnam_1991_a4_solution := by
  refine iff_of_true ?_ trivial
  let emb (n : ℕ) : J91 := ⟨n,0,⟨0, by unfold N91 D91; positivity⟩⟩
  haveI : Infinite J91 := Infinite.of_injective emb (fun _ _ h => congrArg Sigma.fst h)
  obtain ⟨e⟩ : Nonempty (ℕ ≃ J91) := nonempty_equiv_of_countable
  refine ⟨fun n => c91 (e n), fun n => r91 (e n), escape91 e, e.summable_iff.mpr sum91, ?_⟩
  intro L hL
  obtain ⟨z,hz⟩ := line91 L hL
  use e.symm z
  simpa only [Equiv.apply_symm_apply] using hz
