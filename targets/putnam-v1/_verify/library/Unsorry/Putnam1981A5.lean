import Mathlib

open Topology Filter Set Polynomial Function
abbrev putnam_1981_a5_solution : Prop := True

theorem putnam_1981_a5 (Q : Polynomial ℝ → Polynomial ℝ)
(hQ : Q = fun P : Polynomial ℝ => (X^2 + 1)*P*(derivative P) + X*(P^2 + (derivative P)^2))
(n : Polynomial ℝ → ℝ)
(hn : n = fun P : Polynomial ℝ => ({x ∈ Ioi 1 | P.eval x = 0}.ncard : ℝ))
: (∀ P : Polynomial ℝ, {x : ℝ | (Q P).eval x = 0}.ncard ≥ 2*(n P) - 1) ↔ putnam_1981_a5_solution := by
  classical
  refine iff_of_true ?_ trivial
  intro P
  rw [hn]
  by_cases hp : P = 0
  · subst P
    simp only [eval_zero, and_true, Set.setOf_mem_eq,
      (Set.Ioi_infinite (1:ℝ)).ncard, Nat.cast_zero]
    linarith [Nat.cast_nonneg (α := ℝ) {x : ℝ | (Q 0).eval x = 0}.ncard]
  let A := Polynomial.derivative (X * P)
  let B := Polynomial.derivative P + X * P
  have factor : Q P = A * B := by
    unfold A B
    rw [hQ, derivative_mul, derivative_X]
    ring
  have ae (x : ℝ) : A.eval x = P.eval x + x * P.derivative.eval x := by
    simp [A, derivative_mul]
  have be (x : ℝ) : B.eval x = P.derivative.eval x + x * P.eval x := by simp [B]
  have nz : Q P ≠ 0 := by
    rw [factor]
    apply mul_ne_zero
    · intro h
      have e := congrArg (fun p : Polynomial ℝ => p.coeff P.natDegree) h
      change (derivative (X * P)).coeff P.natDegree = (0 : Polynomial ℝ).coeff _ at e
      rw [coeff_derivative, coeff_X_mul, coeff_zero] at e
      exact (mul_ne_zero (leadingCoeff_ne_zero.mpr hp) (by positivity)) e
    · intro h
      have e : derivative P = -(X * P) := eq_neg_of_add_eq_zero_left h
      have hd := natDegree_derivative_le P
      rw [e, natDegree_neg, natDegree_X_mul hp] at hd
      omega
  let roots := {x ∈ Ioi (1:ℝ) | P.eval x = 0}
  have fin : roots.Finite := (finite_setOf_isRoot hp).subset (fun _ h => h.2)
  let S := fin.toFinset
  have inS (x : ℝ) : x ∈ S ↔ 1 < x ∧ P.eval x = 0 := fin.mem_toFinset
  let Z := {x : ℝ | (Q P).eval x = 0}
  have zfin : Z.Finite := finite_setOf_isRoot nz
  -- The two factors come from differentiating xP and exp(x^2/2)P.
  have first (a b : ℝ) (lt : a < b) (ha : a * P.eval a = 0) (hb : P.eval b = 0) :
      ∃ x ∈ Ioo a b, A.eval x = 0 := by
    have e : (X * P).eval a = (X * P).eval b := by simp [ha,hb]
    obtain ⟨x,hx,d⟩ := exists_deriv_eq_zero lt (X * P).continuous.continuousOn e
    exact ⟨x,hx,((X * P).hasDerivAt x).deriv.symm.trans d⟩
  have second (a b : ℝ) (lt : a < b) (ha : P.eval a = 0) (hb : P.eval b = 0) :
      ∃ x ∈ Ioo a b, B.eval x = 0 := by
    let u (x : ℝ) := Real.exp (x^2/2) * P.eval x
    have du (x : ℝ) : HasDerivAt u (Real.exp (x^2/2) * B.eval x) x := by
      have d : HasDerivAt (fun y : ℝ => y^2/2) x x := by
        convert ((hasDerivAt_id' x).pow 2).div_const 2 using 1
        norm_num
      rw [be]
      convert d.exp.mul (P.hasDerivAt x) using 1
      ring
    obtain ⟨x,hx,d⟩ := exists_deriv_eq_zero lt
      (show Continuous u from continuous_iff_continuousAt.mpr fun y => (du y).continuousAt).continuousOn
      (by simp [u,ha,hb])
    rw [(du x).deriv] at d
    exact ⟨x,hx,(mul_eq_zero.mp d).resolve_left (Real.exp_pos _).ne'⟩
  have fromA (x) (hx : A.eval x = 0) : x ∈ Z := by
    change (Q P).eval x = 0
    rw [factor,eval_mul,hx,zero_mul]
  -- Add the roots in increasing order. Use one new zero for the first root,
  -- and two in the last open gap for every subsequent root.
  have build (s : Finset ℝ) (sub : s ⊆ S) :
      ∃ t : Finset ℝ, (t : Set ℝ) ⊆ Z ∧ 2*s.card ≤ t.card+1 ∧
        ∀ z ∈ t, ∃ y ∈ s, z < y := by
    induction s using Finset.induction_on_max with
    | h0 => exact ⟨∅, by simp⟩
    | step b s hb ih =>
      have hbS := (inS b).mp (sub (Finset.mem_insert_self b s))
      have sub' : s ⊆ S := (Finset.subset_insert b s).trans sub
      rcases s.eq_empty_or_nonempty with he|hne
      · subst s
        obtain ⟨x,hx,e⟩ := first 0 b (by linarith [hbS.1]) (by simp) hbS.2
        exact ⟨{x}, by simpa using fromA x e, by simp, by simpa using hx.2⟩
      let L := S.filter (· < b)
      have prev (i) (hi : i ∈ s) : i ∈ L := Finset.mem_filter.mpr ⟨sub' hi,hb i hi⟩
      have lp : L.Nonempty := hne.mono prev
      let a := L.max' lp
      obtain ⟨haS,lt⟩ := Finset.mem_filter.mp (L.max'_mem lp)
      have ha := (inS a).mp haS
      obtain ⟨x,hx,ex⟩ := first a b lt (by rw [ha.2,mul_zero]) hbS.2
      obtain ⟨y,hy,ey⟩ := second a b lt ha.2 hbS.2
      have yZ : y ∈ Z := by
        change (Q P).eval y = 0
        rw [factor,eval_mul,ey,mul_zero]
      have distinct : x ≠ y := by
        rintro rfl
        have no : P.eval x ≠ 0 := by
          intro h
          have incl := (inS x).mpr ⟨ha.1.trans hx.1,h⟩
          exact hx.1.not_ge (L.le_max' x (Finset.mem_filter.mpr ⟨incl,hx.2⟩))
        rw [ae] at ex
        rw [be] at ey
        have zero : (x^2-1)*P.eval x = 0 := by linear_combination x*ey - ex
        exact (mul_ne_zero (by nlinarith [ha.1.trans hx.1]) no) zero
      obtain ⟨t,tZ,tc,th⟩ := ih sub'
      have before (z) (hz : z ∈ t) : z < a := by
        obtain ⟨i,hi,e⟩ := th z hz
        exact e.trans_le (L.le_max' i (prev i hi))
      have xn : x ∉ t := fun e => lt_asymm hx.1 (before x e)
      have yn : y ∉ t := fun e => lt_asymm hy.1 (before y e)
      refine ⟨insert x (insert y t), ?_, ?_, ?_⟩
      · simp only [Finset.coe_insert, Set.insert_subset_iff]
        exact ⟨fromA _ ex,yZ,tZ⟩
      · rw [Finset.card_insert_of_notMem (show b ∉ s from fun h => lt_irrefl b (hb b h)),
          Finset.card_insert_of_notMem (by simp [distinct,xn]), Finset.card_insert_of_notMem yn]
        omega
      · intro z hz
        refine ⟨b, Finset.mem_insert_self _ _, ?_⟩
        simp only [Finset.mem_insert] at hz
        rcases hz with rfl|rfl|hz
        · exact hx.2
        · exact hy.2
        · exact (before z hz).trans lt
  obtain ⟨t,tZ,hc,_⟩ := build S (Finset.Subset.refl _)
  have hle := Set.ncard_le_ncard tZ zfin
  rw [Set.ncard_coe_finset] at hle
  have c : S.card = roots.ncard := (Set.ncard_eq_toFinset_card _ fin).symm
  have hn' : 2*roots.ncard ≤ Z.ncard+1 := by omega
  change (Z.ncard:ℝ) ≥ 2*(roots.ncard:ℝ)-1
  linarith [show (2:ℝ)*roots.ncard ≤ Z.ncard+1 by exact_mod_cast hn']
