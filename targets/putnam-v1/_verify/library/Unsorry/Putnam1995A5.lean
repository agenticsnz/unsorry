import Mathlib

open Filter Topology Real
abbrev putnam_1995_a5_solution : Prop := True

theorem putnam_1995_a5 :
  putnam_1995_a5_solution ↔
  (∀ (n : ℕ) (x : Fin n → (ℝ → ℝ)) (a : Fin n → Fin n → ℝ),
    (0 < n) →
    (∀ i, Differentiable ℝ (x i)) →
    (∀ i j, a i j > 0) →
    (∀ t i, (deriv (x i)) t = ∑ j : Fin n, (a i j) * ((x j) t)) →
    (∀ i, Tendsto (x i) atTop (𝓝 0)) →
    ¬(∀ b : Fin n → ℝ, (∀ t : ℝ, ∑ i : Fin n, (b i) * ((x i) t) = 0) →
      (∀ i, b i = 0))) := by
  refine iff_of_true trivial ?_
  intro n x a hn dx ha eq lim independent
  -- Initial values of decaying solutions form a subspace containing all time shifts.
  let sol (y : Fin n → ℝ → ℝ) :=
    (∀ i t, HasDerivAt (y i) (∑ j, a i j * y j t) t) ∧
    ∀ i, Tendsto (y i) atTop (𝓝 0)
  let V : Submodule ℝ (Fin n → ℝ) := {
    carrier := {v | ∃ y, sol y ∧ ∀ i, y i 0 = v i}
    zero_mem' := by
      refine ⟨fun _ _ => 0, ⟨?_,fun _ => tendsto_const_nhds⟩, fun _ => rfl⟩
      intro i t
      simpa using hasDerivAt_const t (0:ℝ)
    add_mem' := by
      rintro u v ⟨y,⟨hy,ly⟩,ey⟩ ⟨z,⟨hz,lz⟩,ez⟩
      refine ⟨fun i t => y i t + z i t, ⟨?_,?_⟩, fun i => by simp [ey,ez]⟩
      · intro i t
        simpa only [mul_add, Finset.sum_add_distrib] using (hy i t).add (hz i t)
      · intro i
        simpa using (ly i).add (lz i)
    smul_mem' := by
      rintro c v ⟨y,⟨hy,ly⟩,ey⟩
      refine ⟨fun i t => c * y i t, ⟨?_,?_⟩, fun i => by simp [ey]⟩
      · intro i t
        simpa only [Finset.mul_sum, mul_left_comm c] using (hy i t).const_mul c
      · intro i
        simpa using (ly i).const_mul c
  }
  have shift (t : ℝ) : (fun i => x i t) ∈ V := by
    refine ⟨fun i s => x i (s+t), ⟨?_,?_⟩,fun _ => by simp⟩
    · intro i s
      have e := ((dx i (s+t)).hasDerivAt).comp s ((hasDerivAt_id' s).add_const t)
      simpa only [Function.comp_def, eq, mul_one] using e
    · exact fun i => (lim i).comp (tendsto_atTop_add_const_right _ t tendsto_id)
  -- A solution starting at all ones cannot reach one half in any component.
  have outside : (fun _ : Fin n => (1:ℝ)) ∉ V := by
    rintro ⟨y, ⟨dy,ly⟩, ey⟩
    let D := Set.Ici (0:ℝ) ∩ ⋃ i, {s | y i s ≤ 1/2}
    have diff (i) : Differentiable ℝ (y i) := fun t => (dy i t).differentiableAt
    have closed : IsClosed D := isClosed_Ici.inter (isClosed_iUnion_of_finite fun i =>
      isClosed_le (diff i).continuous continuous_const)
    have ne : D.Nonempty := by
      let i : Fin n := ⟨0,hn⟩
      obtain ⟨t, ht, he⟩ := ((eventually_ge_atTop (0:ℝ)).and
        ((ly i).eventually (gt_mem_nhds (by norm_num : (0:ℝ) < 1/2)))).exists
      exact ⟨t,ht,Set.mem_iUnion.mpr ⟨i,le_of_lt he⟩⟩
    have first := closed.isLeast_csInf ne ⟨0,fun _ h => h.1⟩
    have hp : 0 ≤ sInf D := first.1.1
    obtain ⟨i,hi⟩ := Set.mem_iUnion.mp first.1.2
    change y i (sInf D) ≤ 1/2 at hi
    have mono : MonotoneOn (y i) (Set.Icc 0 (sInf D)) := by
      apply monotoneOn_of_deriv_nonneg (convex_Icc _ _) (diff i).continuous.continuousOn
        (diff i).differentiableOn
      rw [interior_Icc]
      intro t ht
      rw [(dy i t).deriv]
      refine Finset.sum_nonneg fun j _ => mul_nonneg (ha i j).le ?_
      have gt : 1/2 < y j t := by
        by_contra! h
        exact ht.2.not_ge (first.2 ⟨ht.1.le,Set.mem_iUnion.mpr ⟨j,h⟩⟩)
      linarith
    have g := mono (Set.left_mem_Icc.mpr hp) (Set.right_mem_Icc.mpr hp) hp
    linarith [ey i]
  obtain ⟨L,hL,ker⟩ := Submodule.exists_le_ker_of_notMem outside
  let b (i : Fin n) := L (Pi.single i 1)
  have rep (u : Fin n → ℝ) : (∑ i, b i * u i) = L u := by
    have e : ∑ i, u i • (Pi.single i 1 : Fin n → ℝ) = u := by
      ext j
      simp [Finset.sum_apply, Pi.single_apply]
    calc
      _ = L (∑ i, u i • (Pi.single i 1 : Fin n → ℝ)) := by
        simp only [map_sum, map_smul, smul_eq_mul, b, mul_comm]
      _ = _ := congrArg L e
  have hz := independent b fun t => (rep (fun i => x i t)).trans (ker (shift t))
  exact hL (by rw [← rep]; simp [hz])
