import Mathlib

section

open Set Equiv
private abbrev M86 (n : ℕ) := Matrix (Fin n) (Fin n) ℤ
private abbrev V86 (n : ℕ) := Fin n → ℤ
private def T86 (n : ℕ) := Icc (-1 : V86 n) 1
private def D86 (n : ℕ) := Icc (0 : V86 n) 1 \ {0,1}
private def R86 {n : ℕ} (r : V86 n) : M86 n := Matrix.of fun i _ => r i
private def C86 {n : ℕ} (c : V86 n) : M86 n := Matrix.of fun _ j => c j
private def B86 {n : ℕ} (p : V86 n × V86 n) : M86 n :=
  Matrix.of fun i j => p.1 i + p.2 j - 1
private def F86 (n : ℕ) := {A : M86 n |
  (∀ i j, A i j ∈ ({-1,0,1} : Set ℤ)) ∧
  ∃ S : ℤ, ∀ σ : Perm (Fin n), ∑ i, A i (σ i) = S}

private lemma rect86 {n : ℕ} {A : M86 n} (ha : A ∈ F86 n) (i j k l : Fin n) :
    A i j + A k l = A k j + A i l := by
  by_cases hi : i = k
  · rw [hi]
  by_cases hj : j = l
  · rw [hj,add_comm]
  let e := swap i j
  have hne : j ≠ e k := by
    rw [show j = e i from (swap_apply_left i j).symm] -- use injectivity at the two rows
    exact e.injective.ne hi
  let σ := e.trans (swap (e k) l)
  have h₁ : σ i = j := by
    change swap (e k) l (e i) = j
    rw [show e i = j from swap_apply_left i j, swap_apply_of_ne_of_ne hne hj]
  have h₂ : σ k = l := swap_apply_left _ _
  let τ := (swap i k).trans σ
  let s := ((Finset.univ : Finset (Fin n)).erase i).erase k
  have hs (u : Perm (Fin n)) :
      A i (u i) + A k (u k) + (∑ t ∈ s, A t (u t)) = ∑ t, A t (u t) := by
    unfold s
    rw [add_assoc, Finset.add_sum_erase _ (fun t => A t (u t))
      (Finset.mem_erase.mpr ⟨Ne.symm hi, Finset.mem_univ _⟩),
      Finset.add_sum_erase _ (fun t => A t (u t)) (Finset.mem_univ _)]
  have he : ∑ t ∈ s, A t (τ t) = ∑ t ∈ s, A t (σ t) := by
    apply Finset.sum_congr rfl
    intro t ht
    simp only [s, Finset.mem_erase] at ht
    simp [τ, swap_apply_of_ne_of_ne ht.2.1 ht.1]
  obtain ⟨S,hS⟩ := ha.2
  have h := (hs σ).trans ((hS σ).trans ((hS τ).symm.trans (hs τ).symm))
  rw [he, show τ i = l by simp [τ,h₂], show τ k = j by simp [τ,h₁], h₁,h₂] at h
  linarith

private lemma bounds86 {n : ℕ} {A : M86 n} (ha : A ∈ F86 n) (i j : Fin n) :
    -1 ≤ A i j ∧ A i j ≤ 1 := by
  have h := ha.1 i j
  simp only [mem_insert_iff,mem_singleton_iff] at h
  omega

private lemma bit86 {n : ℕ} {f : V86 n} (h : f ∈ D86 n) (i : Fin n) :
    0 ≤ f i ∧ f i ≤ 1 := ⟨h.1.1 i,h.1.2 i⟩

private lemma both86 {n : ℕ} {f : V86 n} (h : f ∈ D86 n) :
    (∃ i, f i = 0) ∧ ∃ i, f i = 1 := by
  constructor
  · by_contra! hh
    have he : f = 1 := by
      funext i
      change f i = 1
      have := bit86 h i
      specialize hh i
      omega
    exact h.2 (by simp [he])
  · by_contra! hh
    have he : f = 0 := by
      funext i
      change f i = 0
      have := bit86 h i
      specialize hh i
      omega
    exact h.2 (by simp [he])

private lemma splits86 (n : ℕ) [NeZero n] :
    F86 n = (R86 '' T86 n ∪ C86 '' T86 n) ∪ B86 '' (D86 n ×ˢ D86 n) := by
  ext A
  constructor
  · intro ha
    obtain ⟨⟨k,l⟩,_,hkl⟩ := Finset.exists_min_image Finset.univ
      (fun z : Fin n × Fin n => A z.1 z.2) Finset.univ_nonempty
    have hm (i j) : A k l ≤ A i j := hkl (i,j) (Finset.mem_univ _)
    by_cases hr : ∀ i, A i l = A k l
    · left; right
      refine ⟨fun j => A k j, ⟨fun j => (bounds86 ha k j).1,fun j => (bounds86 ha k j).2⟩, ?_⟩
      ext i j
      change A k j = A i j
      linarith [rect86 ha i j k l, hr i]
    by_cases hc : ∀ j, A k j = A k l
    · left; left
      refine ⟨fun i => A i l, ⟨fun i => (bounds86 ha i l).1,fun i => (bounds86 ha i l).2⟩, ?_⟩
      ext i j
      change A i l = A i j
      linarith [rect86 ha i j k l, hc j]
    push Not at hr hc
    obtain ⟨u,hu⟩ := hr
    obtain ⟨v,hv⟩ := hc
    have hu' := lt_of_le_of_ne (hm u l) (Ne.symm hu)
    have hv' := lt_of_le_of_ne (hm k v) (Ne.symm hv)
    have hmin : A k l = -1 := by
      have := rect86 ha u v k l
      have := bounds86 ha u v
      have := bounds86 ha k l
      omega
    right
    refine ⟨(fun i => A i l + 1,fun j => A k j + 1),⟨?_,?_⟩,?_⟩
    · refine ⟨⟨fun i => ?_,fun i => ?_⟩, ?_⟩
      · change 0 ≤ A i l + 1
        linarith [(bounds86 ha i l).1]
      · change A i l + 1 ≤ 1
        have := rect86 ha i v k l
        have := bounds86 ha i v
        omega
      simp only [mem_insert_iff,mem_singleton_iff]
      rintro (h|h)
      · have he : A u l + 1 = 0 := congrFun h u
        omega
      · have he : A k l + 1 = 1 := congrFun h k
        omega
    · refine ⟨⟨fun j => ?_,fun j => ?_⟩, ?_⟩
      · change 0 ≤ A k j + 1
        linarith [(bounds86 ha k j).1]
      · change A k j + 1 ≤ 1
        have := rect86 ha u j k l
        have := bounds86 ha u j
        omega
      simp only [mem_insert_iff,mem_singleton_iff]
      rintro (h|h)
      · have he : A k v + 1 = 0 := congrFun h v
        omega
      · have he : A k l + 1 = 1 := congrFun h l
        omega
    · ext i j
      change A i l + 1 + (A k j + 1) - 1 = A i j
      linarith [rect86 ha i j k l]
  · rintro ((⟨r,hr,rfl⟩|⟨c,hc,rfl⟩)|⟨⟨r,c⟩,⟨hr,hc⟩,rfl⟩)
    · refine ⟨fun i _ => ?_,∑ i, r i,fun _ => rfl⟩
      have h₁ : -1 ≤ r i := hr.1 i
      have h₂ : r i ≤ 1 := hr.2 i
      simp only [R86, Matrix.of_apply, mem_insert_iff,mem_singleton_iff]
      omega
    · refine ⟨fun _ j => ?_,∑ j, c j,fun σ => Equiv.sum_comp σ c⟩
      have h₁ : -1 ≤ c j := hc.1 j
      have h₂ : c j ≤ 1 := hc.2 j
      simp only [C86, Matrix.of_apply, mem_insert_iff,mem_singleton_iff]
      omega
    · refine ⟨fun i j => ?_,(∑ i, r i) + (∑ j, c j) - ∑ _i : Fin n, (1:ℤ), ?_⟩
      · simp only [B86, Matrix.of_apply, mem_insert_iff,mem_singleton_iff]
        have := bit86 (f := r) hr i
        have := bit86 (f := c) hc j
        omega
      intro σ
      simp only [B86, Matrix.of_apply, Finset.sum_sub_distrib, Finset.sum_add_distrib, Equiv.sum_comp σ c]

private lemma inject86 (n : ℕ) : InjOn B86 (D86 n ×ˢ D86 n) := by
  rintro ⟨r,c⟩ ⟨hr,hc⟩ ⟨s,d⟩ ⟨hs,hd⟩ he
  have h (i j : Fin n) : r i + c j - 1 = s i + d j - 1 := congrFun (congrFun he i) j
  obtain ⟨i,hi⟩ := (both86 (f := r) hr).1
  obtain ⟨k,hk⟩ := (both86 (f := s) hs).1
  have hc' : c = d := by
    funext j
    have h₁ := h i j
    have h₂ := h k j
    have h₃ := bit86 (f := s) hs i
    have h₄ := bit86 (f := r) hr k
    omega
  subst d
  have he' : r = s := by
    funext j
    linarith [h j i]
  rw [he']

private lemma dis86 (n : ℕ) : Disjoint (R86 '' T86 n ∪ C86 '' T86 n)
    (B86 '' (D86 n ×ˢ D86 n)) := by
  apply disjoint_left.mpr
  rintro A ha ⟨⟨r,c⟩,⟨hr,hc⟩,rfl⟩
  obtain ⟨⟨i,hi⟩,⟨j,hj⟩⟩ := both86 (f := r) hr
  obtain ⟨⟨k,hk⟩,⟨l,hl⟩⟩ := both86 (f := c) hc
  rcases ha with ⟨u,_,hu⟩|⟨u,_,hu⟩
  · have h₁ : u i = r i + c k - 1 := congrFun (congrFun hu i) k
    have h₂ : u i = r i + c l - 1 := congrFun (congrFun hu i) l
    omega
  · have h₁ : u k = r i + c k - 1 := congrFun (congrFun hu i) k
    have h₂ : u k = r j + c k - 1 := congrFun (congrFun hu j) k
    omega

private lemma count86 (n : ℕ) [NeZero n] :
    (F86 n).ncard + 3 = 3 ^ n + 3 ^ n + (2 ^ n - 2) * (2 ^ n - 2) := by
  have hT : (T86 n).Finite := finite_Icc _ _
  have hD : (D86 n).Finite := (finite_Icc (0:V86 n) 1).diff
  have hR : Function.Injective (R86 (n := n)) := by
    intro r s h
    funext i
    exact congrFun (congrFun h i) 0
  have hC : Function.Injective (C86 (n := n)) := by
    intro r s h
    funext j
    exact congrFun (congrFun h 0) j
  have ht : (T86 n).ncard = 3^n := by
    rw [T86, ← Finset.coe_Icc, ncard_coe_finset, Pi.card_Icc]
    norm_num [Int.card_Icc]
    rfl
  have hd : (D86 n).ncard = 2^n-2 := by
    rw [D86, ncard_diff (by
      intro u hu
      simp only [mem_insert_iff,mem_singleton_iff] at hu
      rcases hu with rfl|rfl <;> simp) (by simp), ncard_pair (by exact zero_ne_one)]
    rw [← Finset.coe_Icc, ncard_coe_finset, Pi.card_Icc]
    norm_num [Int.card_Icc]
    rfl
  let u (a : ℤ) : M86 n := R86 (fun _ => a)
  have hu : Function.Injective u := fun _ _ h => congrFun (congrFun h 0) 0
  have he : R86 '' T86 n ∩ C86 '' T86 n = u '' Icc (-1:ℤ) 1 := by
    ext A
    constructor
    · rintro ⟨⟨r,hr,rfl⟩,⟨c,_,hc⟩⟩
      refine ⟨r 0,⟨hr.1 0, hr.2 0⟩,?_⟩
      ext i j
      exact (show c 0 = r 0 from congrFun (congrFun hc 0) 0).symm.trans
        (show c 0 = r i from congrFun (congrFun hc i) 0)
    · rintro ⟨a,ha,rfl⟩
      exact ⟨⟨fun _ => a,⟨fun _ => ha.1,fun _ => ha.2⟩,rfl⟩,
        ⟨fun _ => a,⟨fun _ => ha.1,fun _ => ha.2⟩,rfl⟩⟩
  have hint : (R86 '' T86 n ∩ C86 '' T86 n).ncard = 3 := by
    rw [he, ncard_image_of_injective _ hu, ← Finset.coe_Icc, ncard_coe_finset]
    decide
  have h := ncard_union_add_ncard_inter _ _ (hT.image R86) (hT.image C86)
  rw [hint, ncard_image_of_injective _ hR, ncard_image_of_injective _ hC,ht] at h
  rw [splits86, ncard_union_eq (dis86 n) ((hT.image R86).union (hT.image C86))
    ((hD.prod hD).image B86), ncard_image_of_injOn (inject86 n), ncard_prod, hd]
  omega

end

open  Real Equiv
abbrev putnam_1986_a4_solution : ℚ × ℚ × ℚ × ℚ × ℚ × ℚ × ℚ := (1, 4, 2, 3, -4, 2, 1)

theorem putnam_1986_a4 (f : ℕ → ℕ)
  (hf : f = fun n ↦
    Set.ncard {A : Matrix (Fin n) (Fin n) ℤ |
    (∀ i j : Fin n, A i j ∈ ({-1, 0, 1} : Set ℤ)) ∧
    ∃ S : ℤ, ∀ ϕ : Perm (Fin n), ∑ i : Fin n, A i (ϕ i) = S}) :
  let (a1, b1, a2, b2, a3, b3, a4) := putnam_1986_a4_solution;
  (∀ n > 0, f n = a1 * b1 ^ n + a2 * b2 ^ n + a3 * b3 ^ n + a4) := by
  dsimp only [putnam_1986_a4_solution]
  intro n hn
  haveI : NeZero n := ⟨hn.ne'⟩
  rw [hf]
  have h := count86 n
  have h₂ : 2 ≤ 2^n := by
    simpa using (Nat.pow_le_pow_right (by decide : 0 < 2) hn)
  have h' := congrArg (fun x : ℕ => (x:ℚ)) h
  dsimp only at h'
  rw [Nat.cast_add, Nat.cast_add, Nat.cast_add, Nat.cast_mul, Nat.cast_sub h₂] at h'
  push_cast at h'
  change ((F86 n).ncard : ℚ) = _
  rw [show (4:ℚ)^n = ((2:ℚ)^n)^2 by rw [← pow_mul, Nat.mul_comm, pow_mul]; norm_num]
  norm_num
  linarith
