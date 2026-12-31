import Mathlib

open Filter Topology Nat
abbrev putnam_1990_a4_solution : ℕ := 3

theorem putnam_1990_a4 : sInf {n : ℕ | ∃ S : Set (EuclideanSpace ℝ (Fin 2)), S.encard = n ∧ ∀ Q : EuclideanSpace ℝ (Fin 2), ∃ P ∈ S, Irrational (dist P Q)} = putnam_1990_a4_solution := by
  let good := {n : ℕ | ∃ S : Set (EuclideanSpace ℝ (Fin 2)), S.encard = n ∧ ∀ Q : EuclideanSpace ℝ (Fin 2), ∃ P ∈ S, Irrational (dist P Q)}
  change sInf good = 3
  have metric (A B : EuclideanSpace ℝ (Fin 2)) : dist A B ^ 2 = (A 0 - B 0)^2 + (A 1 - B 1)^2 := by
    simp only [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs]
  -- Avoid every number expressible as a rational plus or minus a square root of a rational.
  let U := Set.range (fun p : ℚ × ℚ => (p.1 : ℝ) + Real.sqrt p.2) ∪
    Set.range (fun p : ℚ × ℚ => (p.1 : ℝ) - Real.sqrt p.2)
  obtain ⟨t, ht⟩ : ∃ t : ℝ, t ∉ U := by
    by_contra! hall
    apply Cardinal.not_countable_real
    have hc : U.Countable := (Set.countable_range _).union (Set.countable_range _)
    exact hc.mono fun x _ => hall x
  have avoid (q r : ℚ) : (t - q)^2 ≠ (r : ℝ) := by
    intro h
    apply ht
    by_cases s : 0 ≤ t - q
    · left
      exact ⟨(q,r), by dsimp only; rw [← h, Real.sqrt_sq s]; ring⟩
    · right
      exact ⟨(q,r), by dsimp only; rw [← h, Real.sqrt_sq_eq_abs, abs_of_neg (not_le.mp s)]; ring⟩
  let X (x : ℝ) : EuclideanSpace ℝ (Fin 2) := !₂[x,0]
  have three : 3 ∈ good := by
    refine ⟨{X 0, X 1, X t}, ?_, ?_⟩
    · norm_num only [Nat.cast_ofNat]
      apply Set.encard_eq_three.mpr
      refine ⟨X 0, X 1, X t, ?_, ?_, ?_, rfl⟩
      · intro h
        have : (0:ℝ) = 1 := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 0) h
        exact zero_ne_one this
      · intro h
        have : (0:ℝ) = t := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 0) h
        exact avoid 0 0 (by simp [← this])
      · intro h
        have : (1:ℝ) = t := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 0) h
        exact avoid 1 0 (by simp [← this])
    intro Q
    by_contra! h
    obtain ⟨a,ha⟩ := exists_rat_of_not_irrational (h (X 0) (by simp))
    obtain ⟨b,hb⟩ := exists_rat_of_not_irrational (h (X 1) (by simp))
    obtain ⟨c,hc⟩ := exists_rat_of_not_irrational (h (X t) (by simp))
    have sq (x : ℝ) (y : ℚ) (hy : dist (X x) Q = y) :
        (y : ℝ)^2 = (x-Q 0)^2 + (0-Q 1)^2 := by
      rw [← hy, metric]
      rfl
    have e₁ := sq 0 a ha
    have e₂ := sq 1 b hb
    have e₃ := sq t c hc
    let q := (1+a^2-b^2)/2
    have xq : (q : ℝ) = Q 0 := by
      unfold q
      push_cast
      linarith
    apply avoid q (c^2-a^2+q^2)
    push_cast
    rw [xq]
    linarith
  -- On a perpendicular bisector choose a point at integral distance from both ends.
  have center (A B : EuclideanSpace ℝ (Fin 2)) (h : A ≠ B) : ∃ Q : EuclideanSpace ℝ (Fin 2), ∃ k : ℕ, dist A Q = k ∧ dist B Q = k := by
    obtain ⟨k,hk⟩ := exists_nat_gt (dist A B)
    have hd := dist_pos.mpr h
    have dpos : 0 < dist A B ^ 2 := by positivity
    let r := Real.sqrt ((k:ℝ)^2 / dist A B^2 - 1/4)
    have r2 : r^2 = (k:ℝ)^2 / dist A B^2 - 1/4 := by
      apply Real.sq_sqrt
      rw [sub_nonneg, le_div_iff₀ dpos]
      nlinarith
    have prod : dist A B^2 * (r^2 + 1/4) = (k:ℝ)^2 := by
      rw [r2, sub_add_cancel, mul_div_cancel₀ _ dpos.ne']
    let Q : EuclideanSpace ℝ (Fin 2) := !₂[(A 0+B 0)/2 + r*(A 1-B 1), (A 1+B 1)/2 - r*(A 0-B 0)]
    rw [metric] at prod
    refine ⟨Q,k,?_,?_⟩
    all_goals
      apply (sq_eq_sq₀ dist_nonneg (Nat.cast_nonneg k)).mp
      rw [metric, ← prod]
      simp [Q]
      ring
  apply le_antisymm (Nat.sInf_le three)
  obtain ⟨S,hS,h⟩ := Nat.sInf_mem (show good.Nonempty from ⟨3,three⟩)
  by_contra! hl
  rcases (by omega : sInf good = 0 ∨ sInf good = 1 ∨ sInf good = 2) with e|e|e
  · rw [e, Nat.cast_zero, Set.encard_eq_zero] at hS
    simpa [hS] using h (X 0)
  · rw [e, Nat.cast_one, Set.encard_eq_one] at hS
    obtain ⟨A,rfl⟩ := hS
    obtain ⟨P,hP,hp⟩ := h A
    rw [Set.mem_singleton_iff] at hP
    rw [hP, _root_.dist_self] at hp
    exact not_irrational_zero hp
  · rw [e, Nat.cast_ofNat, Set.encard_eq_two] at hS
    obtain ⟨A,B,hne,rfl⟩ := hS
    obtain ⟨Q,k,hA,hB⟩ := center A B hne
    obtain ⟨P,hP,hp⟩ := h Q
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hP
    rcases hP with rfl|rfl
    · exact hp ⟨k, by simpa using hA.symm⟩
    · exact hp ⟨k, by simpa using hB.symm⟩
