import Mathlib

theorem putnam_1993_a3 (c : ℕ → ℕ → ℕ)
(hc : ∀ n ≥ 1, ∀ m ≥ 1, c n m = {f : Finset (Fin n) → Fin m | ∀ A B : Finset (Fin n), f (A ∩ B) = min (f A) (f B)}.encard)
: ∀ n ≥ 1, ∀ m ≥ 1, c n m = ∑' j : Set.Icc 1 m, (j : ℤ) ^ n := by
  classical
  intro n hn m hm
  letI : NeZero m := ⟨by omega⟩
  let P := {f : Finset (Fin n) → Fin m | ∀ A B, f (A ∩ B) = min (f A) (f B)}
  let D := Σ j : Set.Icc 1 m, Fin n → Fin j.val
  let cap (j : Set.Icc 1 m) : Fin m := ⟨j.val-1, by have := j.property.2; omega⟩
  let val (j : Set.Icc 1 m) (x : Fin j.val) : Fin m := ⟨x.val, x.isLt.trans_le j.property.2⟩
  have bound (j : Set.Icc 1 m) (x : Fin j.val) : val j x ≤ cap j := by
    change x.val ≤ j.val-1
    omega
  -- The value on a set is the minimum of its cap and its missing coordinates.
  let F (d : D) (A : Finset (Fin n)) : Fin m :=
    min (cap d.1) (Aᶜ.inf fun i => val d.1 (d.2 i))
  have lower (d : D) (A : Finset (Fin n)) (x : Fin m) :
      x ≤ F d A ↔ x ≤ cap d.1 ∧ ∀ i ∉ A, x ≤ val d.1 (d.2 i) := by
    simp [F]
  have meet (d : D) (A B : Finset (Fin n)) : F d (A ∩ B) = min (F d A) (F d B) := by
    apply eq_of_forall_le_iff
    intro x
    simp only [le_min_iff, lower, Finset.mem_inter]
    grind
  let encode (d : D) : P := ⟨F d, meet d⟩
  have top (d : D) : F d Finset.univ = cap d.1 := by
    apply eq_of_forall_le_iff
    simp [lower]
  have coordinate (d : D) (i : Fin n) :
      F d (Finset.univ.erase i) = val d.1 (d.2 i) := by
    apply eq_of_forall_le_iff
    intro x
    simp [lower]
    exact fun h => h.trans (bound _ _)
  have inj : Function.Injective encode := by
    rintro ⟨j,g⟩ ⟨k,h⟩ e
    have he (A : Finset (Fin n)) : F ⟨j,g⟩ A = F ⟨k,h⟩ A := congrFun (congrArg Subtype.val e) A
    have t := he Finset.univ
    rw [top, top] at t
    have jk : j = k := by
      have e' : j.val-1 = k.val-1 := congrArg Fin.val t
      have hj := j.property.1
      have hk := k.property.1
      apply Subtype.ext
      omega
    subst k
    have gh : g = h := by
      funext i
      have w := he (Finset.univ.erase i)
      rw [coordinate, coordinate] at w
      have e' := congrArg Fin.val w
      exact Fin.ext e'
    rw [gh]
  have surj : Function.Surjective encode := by
    intro p
    let f := p.val
    have inter (A B : Finset (Fin n)) : f (A ∩ B) = min (f A) (f B) := p.property A B
    let j : Set.Icc 1 m := ⟨(f Finset.univ).val+1, Nat.succ_pos _, (f Finset.univ).isLt⟩
    have small (i : Fin n) : f (Finset.univ.erase i) ≤ f Finset.univ := by
      apply min_eq_left_iff.mp
      rw [← inter, Finset.inter_univ]
    let g (i : Fin n) : Fin j.val := ⟨(f (Finset.univ.erase i)).val,
      Nat.lt_succ_of_le (small i)⟩
    let d : D := ⟨j,g⟩
    refine ⟨d, Subtype.ext ?_⟩
    funext A
    change F d A = f A
    suffices h : ∀ S : Finset (Fin n), F d Sᶜ = f Sᶜ by simpa using h Aᶜ
    intro S
    induction S using Finset.induction_on with
    | empty =>
      rw [Finset.compl_empty, top]
      rfl
    | @insert i S _ ih =>
      have e : (insert i S)ᶜ = Finset.univ.erase i ∩ Sᶜ := by
        ext x
        simp
      rw [e, meet, inter, ih, coordinate]
  have card : c n m = Fintype.card D := by
    have h := hc n hn m hm
    change (c n m : ℕ∞) = P.encard at h
    rw [Set.encard, ← ENat.card_congr (Equiv.ofBijective encode ⟨inj,surj⟩),
      ENat.card_eq_coe_fintype_card] at h
    exact_mod_cast h
  rw [card, tsum_fintype]
  simp [D, Fintype.card_sigma]
