import Mathlib

private lemma exists_color_of_sum_eq (k : ℕ) :
    ∀ (m : ℕ) (r : ℕ → ℕ), (∑ i ∈ Finset.Icc 1 k, r i) = m →
      ∃ color : Fin m → ℕ, (∀ v, color v ∈ Finset.Icc 1 k) ∧
        ∀ i ∈ Finset.Icc 1 k, (Finset.univ.filter (fun v : Fin m => color v = i)).card = r i := by
  induction k with
  | zero =>
    intro m r hsum
    have hm0 : m = 0 := by simpa using hsum.symm
    subst hm0
    exact ⟨Fin.elim0, fun v => Fin.elim0 v, fun i hi => by simp at hi⟩
  | succ k ih =>
    intro m r hsum
    have hIcc : Finset.Icc 1 (k + 1) = insert (k + 1) (Finset.Icc 1 k) := by
      ext x
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hnot : k + 1 ∉ Finset.Icc 1 k := by simp
    set m' := ∑ i ∈ Finset.Icc 1 k, r i
    have hm_eq : m' + r (k + 1) = m := by
      rw [hIcc, Finset.sum_insert hnot] at hsum
      omega
    obtain ⟨color', hcol'_mem, hcol'_card⟩ := ih m' r rfl
    let e : Fin m ≃ Fin m' ⊕ Fin (r (k + 1)) :=
      (finCongr hm_eq.symm).trans finSumFinEquiv.symm
    let color : Fin m → ℕ := fun v =>
      match e v with
      | Sum.inl v' => color' v'
      | Sum.inr _ => k + 1
    refine ⟨color, ?_, ?_⟩
    · intro v
      dsimp only [color]
      cases he : e v with
      | inl v' =>
        have hv' := hcol'_mem v'
        simp only [Finset.mem_Icc] at hv' ⊢
        omega
      | inr _ =>
        simp only [Finset.mem_Icc]
        omega
    · intro i hi
      rw [Finset.card_filter]
      have hsplit : (∑ v : Fin m, if color v = i then 1 else 0) =
          (∑ v' : Fin m', if color' v' = i then 1 else 0) +
          (∑ _t : Fin (r (k + 1)), if k + 1 = i then 1 else 0) := by
        rw [Fintype.sum_equiv e
          (fun v => if color v = i then 1 else 0)
          (fun x => if (match x with | Sum.inl v' => color' v' | Sum.inr _ => k + 1) = i
            then 1 else 0)
          (fun _ => rfl)]
        exact Fintype.sum_sum_type _
      rw [hsplit]
      by_cases hik : i = k + 1
      · subst hik
        have hzero : (∑ v' : Fin m', if color' v' = k + 1 then 1 else 0) = 0 := by
          apply Finset.sum_eq_zero
          intro v' _
          have hv' := hcol'_mem v'
          simp only [Finset.mem_Icc] at hv'
          rw [if_neg (by omega)]
        rw [hzero, zero_add]
        simp
      · have hi' : i ∈ Finset.Icc 1 k := by
          simp only [Finset.mem_Icc] at hi ⊢
          omega
        have hzero : (∑ _t : Fin (r (k + 1)), if k + 1 = i then 1 else 0) = 0 := by
          apply Finset.sum_eq_zero
          intro _ _
          rw [if_neg (Ne.symm hik)]
        rw [hzero, add_zero, ← Finset.card_filter]
        exact hcol'_card i hi'

private lemma peel_one_column (n m k : ℕ) (r : ℕ → ℕ) (A : Matrix (Fin m) (Fin n) ℕ)
    (hn : 0 < n)
    (hA : ∀ x y, A x y ∈ Finset.Icc 1 k)
    (hr : ∀ i ∈ Finset.Icc 1 k,
      (∑ x : Fin m, ∑ y : Fin n, if A x y = i then 1 else 0) = n * r i) :
    ∃ pick : Fin m → Fin n,
      ∀ i ∈ Finset.Icc 1 k, (∑ x : Fin m, if A x (pick x) = i then 1 else 0) = r i := by
  have hcard_eq : ∀ i,
      (Finset.univ.filter (fun p : Fin m × Fin n => A p.1 p.2 = i)).card =
        ∑ x : Fin m, ∑ y : Fin n, if A x y = i then 1 else 0 := by
    intro i
    rw [Finset.card_filter, Fintype.sum_prod_type]
  have hsum_nr : ∑ i ∈ Finset.Icc 1 k, n * r i = m * n := by
    calc ∑ i ∈ Finset.Icc 1 k, n * r i
        = ∑ i ∈ Finset.Icc 1 k,
            (Finset.univ.filter (fun p : Fin m × Fin n => A p.1 p.2 = i)).card := by
          refine Finset.sum_congr rfl fun i hi => ?_
          rw [hcard_eq i, hr i hi]
      _ = ∑ p : Fin m × Fin n, ∑ i ∈ Finset.Icc 1 k, if A p.1 p.2 = i then 1 else 0 := by
          simp_rw [Finset.card_filter]
          exact Finset.sum_comm
      _ = ∑ _p : Fin m × Fin n, 1 := by
          refine Finset.sum_congr rfl fun p _ => ?_
          rw [Finset.sum_ite_eq, if_pos (hA p.1 p.2)]
      _ = m * n := by
          simp [Fintype.card_prod]
  have hsum : (∑ i ∈ Finset.Icc 1 k, r i) = m := by
    apply Nat.eq_of_mul_eq_mul_left hn
    rw [Finset.mul_sum, hsum_nr, mul_comm]
  obtain ⟨color, hcol_mem, hcol_card⟩ := exists_color_of_sum_eq k m r hsum
  have he_nonempty : ∀ i ∈ Finset.Icc 1 k,
      Nonempty ({p : Fin m × Fin n // A p.1 p.2 = i} ≃ {v : Fin m // color v = i} × Fin n) := by
    intro i hi
    apply Fintype.card_eq.mp
    rw [Fintype.card_subtype, hcard_eq i, hr i hi, Fintype.card_prod,
      Fintype.card_subtype, hcol_card i hi, Fintype.card_fin, mul_comm]
  let e : ∀ i, i ∈ Finset.Icc 1 k →
      {p : Fin m × Fin n // A p.1 p.2 = i} ≃ {v : Fin m // color v = i} × Fin n :=
    fun i hi => Classical.choice (he_nonempty i hi)
  have he_cast : ∀ {i j : ℕ} (hi : i ∈ Finset.Icc 1 k) (hj : j ∈ Finset.Icc 1 k)
      (_ : i = j) (p : Fin m × Fin n) (hp1 : A p.1 p.2 = i) (hp2 : A p.1 p.2 = j),
      (e i hi ⟨p, hp1⟩).1.val = (e j hj ⟨p, hp2⟩).1.val := by
    rintro i _ hi hj rfl p hp1 hp2
    rfl
  let bucket : Fin m × Fin n → Fin m :=
    fun p => (e (A p.1 p.2) (hA p.1 p.2) ⟨p, rfl⟩).1.val
  have hbucket_col : ∀ p, color (bucket p) = A p.1 p.2 :=
    fun p => (e (A p.1 p.2) (hA p.1 p.2) ⟨p, rfl⟩).1.property
  have hbucket_card : ∀ v : Fin m,
      (Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)).card = n := by
    intro v
    rw [← Fintype.card_subtype]
    have heq : {p : Fin m × Fin n // bucket p = v} ≃ Fin n :=
      { toFun := fun ⟨p, hp⟩ =>
          (e (color v) (hcol_mem v) ⟨p, by rw [← hp, hbucket_col]⟩).2
        invFun := fun t =>
          ⟨((e (color v) (hcol_mem v)).symm (⟨v, rfl⟩, t)).val, by
            set q := (e (color v) (hcol_mem v)).symm (⟨v, rfl⟩, t)
            dsimp only [bucket]
            rw [he_cast (hA q.val.1 q.val.2) (hcol_mem v) q.property q.val rfl q.property]
            have hq : e (color v) (hcol_mem v) q = (⟨v, rfl⟩, t) :=
              (e (color v) (hcol_mem v)).apply_symm_apply (⟨v, rfl⟩, t)
            exact congrArg (fun z => z.1.val) hq⟩
        left_inv := fun ⟨p, hp⟩ => by
          apply Subtype.ext
          dsimp only
          have hp' : A p.1 p.2 = color v := by rw [← hp, hbucket_col]
          have h1 : (e (color v) (hcol_mem v) ⟨p, hp'⟩).1 = ⟨v, rfl⟩ := by
            apply Subtype.ext
            rw [← he_cast (hA p.1 p.2) (hcol_mem v) hp' p rfl hp']
            exact hp
          have hpair : (⟨v, rfl⟩, (e (color v) (hcol_mem v) ⟨p, hp'⟩).2) =
              e (color v) (hcol_mem v) ⟨p, hp'⟩ :=
            Prod.ext h1.symm rfl
          rw [hpair, Equiv.symm_apply_apply]
        right_inv := fun t => by
          dsimp only
          set q := (e (color v) (hcol_mem v)).symm (⟨v, rfl⟩, t)
          have hq : e (color v) (hcol_mem v) q = (⟨v, rfl⟩, t) :=
            (e (color v) (hcol_mem v)).apply_symm_apply (⟨v, rfl⟩, t)
          exact congrArg Prod.snd hq }
    rw [Fintype.card_congr heq, Fintype.card_fin]
  let N : Fin m → Finset (Fin m) := fun x => Finset.univ.image (fun y : Fin n => bucket (x, y))
  have hhall : ∀ s : Finset (Fin m), s.card ≤ (s.biUnion N).card := by
    intro s
    have hsub : s ×ˢ (Finset.univ : Finset (Fin n)) ⊆
        (s.biUnion N).biUnion
          (fun v => Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)) := by
      intro p hp
      rcases Finset.mem_product.mp hp with ⟨hpx, _⟩
      refine Finset.mem_biUnion.mpr ⟨bucket p, ?_, ?_⟩
      · exact Finset.mem_biUnion.mpr ⟨p.1, hpx, Finset.mem_image.mpr ⟨p.2, Finset.mem_univ _, rfl⟩⟩
      · simp
    have hle : (s ×ˢ (Finset.univ : Finset (Fin n))).card ≤
        ((s.biUnion N).biUnion
          (fun v => Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v))).card :=
      Finset.card_le_card hsub
    have hbound : ((s.biUnion N).biUnion
        (fun v => Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v))).card ≤
        ∑ v ∈ s.biUnion N, (Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)).card :=
      Finset.card_biUnion_le
    have hsum_v : ∑ v ∈ s.biUnion N,
        (Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)).card =
        (s.biUnion N).card * n := by
      calc ∑ v ∈ s.biUnion N,
            (Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)).card
          = ∑ _v ∈ s.biUnion N, n := Finset.sum_congr rfl fun v _ => hbucket_card v
        _ = (s.biUnion N).card * n := by rw [Finset.sum_const, smul_eq_mul]
    have hprod : (s ×ˢ (Finset.univ : Finset (Fin n))).card = s.card * n := by
      rw [Finset.card_product, Finset.card_univ, Fintype.card_fin]
    have hmul : s.card * n ≤ (s.biUnion N).card * n := by
      calc s.card * n = (s ×ˢ (Finset.univ : Finset (Fin n))).card := hprod.symm
        _ ≤ ((s.biUnion N).biUnion
              (fun v => Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v))).card := hle
        _ ≤ ∑ v ∈ s.biUnion N,
              (Finset.univ.filter (fun p : Fin m × Fin n => bucket p = v)).card := hbound
        _ = (s.biUnion N).card * n := hsum_v
    exact Nat.le_of_mul_le_mul_right hmul hn
  obtain ⟨f, hf_inj, hf_mem⟩ := (Finset.all_card_le_biUnion_card_iff_exists_injective N).mp hhall
  have hf_bij : Function.Bijective f := Finite.injective_iff_bijective.mp hf_inj
  have hex_y : ∀ x : Fin m, ∃ y : Fin n, bucket (x, y) = f x := by
    intro x
    obtain ⟨y, _, hy⟩ := Finset.mem_image.mp (hf_mem x)
    exact ⟨y, hy⟩
  let pick : Fin m → Fin n := fun x => Classical.choose (hex_y x)
  have hpick : ∀ x : Fin m, bucket (x, pick x) = f x :=
    fun x => Classical.choose_spec (hex_y x)
  refine ⟨pick, ?_⟩
  intro i hi
  calc (∑ x : Fin m, if A x (pick x) = i then 1 else 0)
      = ∑ x : Fin m, if color (f x) = i then 1 else 0 := by
        refine Finset.sum_congr rfl fun x _ => ?_
        rw [← hbucket_col (x, pick x), hpick x]
    _ = ∑ v : Fin m, if color v = i then 1 else 0 :=
        Fintype.sum_equiv (Equiv.ofBijective f hf_bij) _ _ (fun _ => rfl)
    _ = (Finset.univ.filter (fun v : Fin m => color v = i)).card :=
        (Finset.card_filter _ _).symm
    _ = r i := hcol_card i hi

private lemma brualdi_ch9_13_aux : ∀ (n m k : ℕ) (r : ℕ → ℕ) (A : Matrix (Fin m) (Fin n) ℕ),
    0 < n →
    (∀ x y, A x y ∈ Finset.Icc 1 k) →
    (∀ i ∈ Finset.Icc 1 k, (∑ x : Fin m, ∑ y : Fin n, if A x y = i then 1 else 0) = n * r i) →
    ∃ (rσ : Fin m → Equiv.Perm (Fin n)),
      ∀ j : Fin n, ∀ i ∈ Finset.Icc 1 k,
      (∑ x : Fin m, if A x ((rσ x) j) = i then 1 else 0) = r i := by
  intro n
  induction n with
  | zero =>
    intro _ _ _ _ hn
    omega
  | succ n' ih =>
    intro m k r A hn hA hr
    cases n' with
    | zero =>
      refine ⟨fun _ => Equiv.refl (Fin (0 + 1)), ?_⟩
      intro j i hi
      have hj : j = 0 := Fin.ext (by omega)
      subst hj
      have h1 := hr i hi
      simp only [zero_add, one_mul] at h1
      simp only [Equiv.refl_apply]
      rw [← h1]
      refine Finset.sum_congr rfl fun x _ => ?_
      rw [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    | succ n'' =>
      obtain ⟨pick, hpick⟩ := peel_one_column (n'' + 2) m k r A hn hA hr
      let swap : Fin m → Equiv.Perm (Fin (n'' + 2)) :=
        fun x => Equiv.swap (0 : Fin (n'' + 2)) (pick x)
      let A' : Matrix (Fin m) (Fin (n'' + 1)) ℕ :=
        fun x j' => A x ((swap x) j'.succ)
      have hA' : ∀ x j', A' x j' ∈ Finset.Icc 1 k := fun x j' => hA x _
      have hr' : ∀ i ∈ Finset.Icc 1 k,
          (∑ x : Fin m, ∑ y : Fin (n'' + 1), if A' x y = i then 1 else 0) = (n'' + 1) * r i := by
        intro i hi
        have htot : (∑ x : Fin m, ∑ y : Fin (n'' + 2), if A x y = i then 1 else 0) =
            (∑ x : Fin m, if A x (pick x) = i then 1 else 0) +
            (∑ x : Fin m, ∑ y : Fin (n'' + 1), if A' x y = i then 1 else 0) := by
          rw [← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [← Fintype.sum_equiv (swap x)
            (fun y => if A x ((swap x) y) = i then 1 else 0)
            (fun y => if A x y = i then 1 else 0) (fun _ => rfl)]
          rw [Fin.sum_univ_succ]
          simp [swap, A']
        rw [hr i hi, hpick i hi] at htot
        have hadd : r i + (n'' + 1) * r i =
            r i + (∑ x : Fin m, ∑ y : Fin (n'' + 1), if A' x y = i then 1 else 0) := by
          calc r i + (n'' + 1) * r i = (n'' + 2) * r i := by ring
            _ = r i + (∑ x : Fin m, ∑ y : Fin (n'' + 1), if A' x y = i then 1 else 0) := htot
        exact (Nat.add_left_cancel hadd).symm
      obtain ⟨rσ', hrσ'⟩ := ih m k r A' (Nat.succ_pos n'') hA' hr'
      let lift : Equiv.Perm (Fin (n'' + 1)) → Equiv.Perm (Fin (n'' + 2)) := fun σ =>
        { toFun := Fin.cases 0 (fun j' => (σ j').succ)
          invFun := Fin.cases 0 (fun j' => (σ.symm j').succ)
          left_inv := fun j => Fin.cases rfl (fun j' => by simp) j
          right_inv := fun j => Fin.cases rfl (fun j' => by simp) j }
      refine ⟨fun x => (lift (rσ' x)).trans (swap x), ?_⟩
      intro j i hi
      refine Fin.cases ?_ ?_ j
      · simpa [lift, swap] using hpick i hi
      · intro j'
        simpa [lift, A'] using hrσ' j' i hi

theorem brualdi_ch9_13 (n m k : ℕ) (r : ℕ → ℕ) (A : Matrix (Fin m) (Fin n) ℕ)
    (hn : n > 0) (hm : m > 0)(hk : k ≥ 1)
    (hA : ∀ i j, A i j ∈ Finset.Icc 1 k)
    (hr : ∀ i ∈ Finset.Icc 1 k, (∑ x : Fin m, ∑ y : Fin n, if A x y = i then 1 else 0) = n * r i) :
    ∃ (rσ : Fin m → Equiv.Perm (Fin n)),
      ∀ j : Fin n, ∀ i ∈ Finset.Icc 1 k,
      (∑ x : Fin m, if A x ((rσ x) j) = i then 1 else 0) = r i :=
  (fun _ _ => brualdi_ch9_13_aux n m k r A hn hA hr) hm hk
