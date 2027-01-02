import Mathlib

section

open Set

private def S95 (n : ℕ) := {M : Matrix (Fin 3) (Fin n) ℤ |
  ∀ j : Fin n, {M i j | i : Fin 3} = {1,2,3}}
private def R95 (n : ℕ) (M : Matrix (Fin 3) (Fin n) ℤ) := {∑ j, M i j | i : Fin 3}
private def B95 (n : ℕ) := {M : S95 n | (R95 n M.val).encard = 1}
private def G95 (n : ℕ) := {M : S95 n | (R95 n M.val).encard = 3 ∧
  (∃ a b c : ℤ, {a,b,c} = R95 n M.val ∧ b = a+1 ∧ c = a+2)}

private def drop95 {n : ℕ} (M : S95 (n+1)) : S95 n :=
  ⟨Matrix.of (fun i j => M.val i j.succ),fun j => M.property j.succ⟩

private lemma constant95 {n : ℕ} (M : B95 (n+1)) :
    ∃ z : ℤ, (∀ i, M.val.val i 0 + ∑ j : Fin n, (drop95 M.val).val i j = z) ∧
      R95 n (drop95 M.val).val = {z-3,z-2,z-1} := by
  obtain ⟨z,hz⟩ := encard_eq_one.mp M.property
  have h (i : Fin 3) : M.val.val i 0 + ∑ j : Fin n, (drop95 M.val).val i j = z := by
    have hh : (∑ j, M.val.val i j) ∈ R95 (n+1) M.val.val := ⟨i,rfl⟩
    rw [hz,mem_singleton_iff,Fin.sum_univ_succ] at hh
    exact hh
  refine ⟨z,h,?_⟩
  ext x
  have he : x ∈ R95 n (drop95 M.val).val ↔ z-x ∈ {M.val.val i 0 | i : Fin 3} := by
    constructor
    · rintro ⟨i,rfl⟩
      exact ⟨i,by linarith [h i]⟩
    · rintro ⟨i,hi⟩
      exact ⟨i,by linarith [h i]⟩
  rw [he,M.val.property 0]
  simp only [mem_insert_iff,mem_singleton_iff]
  omega

private lemma deletion95 (n : ℕ) : (B95 (n+1)).encard ≤ (G95 n).encard := by
  let f (M : B95 (n+1)) : G95 n := ⟨drop95 M.val, by
    obtain ⟨z,_,hz⟩ := constant95 M
    constructor
    · rw [hz,encard_insert_of_notMem (by simp),encard_insert_of_notMem (by simp),
        encard_singleton]
      norm_num
    · exact ⟨z-3,z-2,z-1,hz.symm,by omega,by omega⟩⟩
  apply ENat.card_le_card_of_injective (f := f)
  intro M N h
  have he : (drop95 M.val).val = (drop95 N.val).val := congrArg (fun x : G95 n => x.val.val) h
  obtain ⟨u,hu,hu'⟩ := constant95 M
  obtain ⟨v,hv,hv'⟩ := constant95 N
  rw [he,hv'] at hu'
  have ha : v-3 ∈ ({u-3,u-2,u-1} : Set ℤ) := by rw [← hu']; simp
  have hb : u-3 ∈ ({v-3,v-2,v-1} : Set ℤ) := by rw [hu']; simp
  simp only [mem_insert_iff,mem_singleton_iff] at ha hb
  have hc : u = v := by omega
  apply Subtype.ext
  apply Subtype.ext
  ext i j
  cases j using Fin.cases with
  | zero =>
    have hi := hu i
    rw [he,hc] at hi
    exact add_right_cancel (hi.trans (hv i).symm)
  | succ j => exact congrArg (fun P => P i j) he

private lemma upper95 (n : ℕ) : (B95 n).encard ≤ (4:ℕ∞)^(3*n) := by
  have hb (M : B95 n) (i : Fin 3) (j : Fin n) : 1 ≤ M.val.val i j ∧ M.val.val i j ≤ 3 := by
    have h : M.val.val i j ∈ {M.val.val k j | k : Fin 3} := ⟨i,rfl⟩
    rw [M.val.property j] at h
    simp only [mem_insert_iff,mem_singleton_iff] at h
    omega
  let f (M : B95 n) (i : Fin 3) (j : Fin n) : Fin 4 :=
    ⟨(M.val.val i j).toNat,by have := hb M i j; omega⟩
  have hi : Function.Injective f := by
    intro M N h
    apply Subtype.ext
    apply Subtype.ext
    ext i j
    have he := congrArg Fin.val (congrFun (congrFun h i) j)
    dsimp [f] at he
    have := hb M i j
    have := hb N i j
    omega
  have hh := ENat.card_le_card_of_injective hi
  rw [ENat.card_eq_coe_fintype_card (α := Fin 3 → Fin n → Fin 4)] at hh
  rw [mul_comm 3 n, pow_mul]
  rw [Fintype.card_fun,Fintype.card_fun,Fintype.card_fin,Fintype.card_fin,Fintype.card_fin,
    Nat.cast_pow,Nat.cast_pow,Nat.cast_ofNat] at hh
  exact hh

private def col95 : Fin 6 → Fin 3 → ℤ :=
  ![![1,2,3],![1,3,2],![2,1,3],![2,3,1],![3,1,2],![3,2,1]]

private lemma cols95 (k : Fin 6) :
    {col95 k i | i : Fin 3} = {1,2,3} ∧ {4-col95 k i | i : Fin 3} = {1,2,3} := by
  constructor <;> ext x <;> fin_cases k <;>
    simp [col95,Fin.exists_fin_succ] <;> omega

private def key95 {n : ℕ} (w : Fin n → Fin 6) (i : Fin 3) : Fin (3*n+1) :=
  ⟨(∑ j, col95 (w j) i).toNat, by
    have hb : (∑ j, col95 (w j) i) ≤ ∑ _j : Fin n, (3:ℤ) :=
      Finset.sum_le_sum (fun j _ => (show ∀ k l, col95 k l ≤ 3 by decide) _ _)
    simp at hb
    omega⟩

private lemma keyeq95 {n : ℕ} {u v : Fin n → Fin 6} (h : key95 u = key95 v)
    (i : Fin 3) : ∑ j, col95 (u j) i = ∑ j, col95 (v j) i := by
  have hb (w : Fin n → Fin 6) : 0 ≤ ∑ j, col95 (w j) i :=
    Finset.sum_nonneg (fun _ _ => (show ∀ k l, 0 ≤ col95 k l by decide) _ _)
  have he := congrArg Fin.val (congrFun h i)
  dsimp [key95] at he
  have := hb u
  have := hb v
  omega

private def join95 {n : ℕ} (u v : Fin n → Fin 6) (h : key95 u = key95 v) : B95 (n+n) := by
  let M : Matrix (Fin 3) (Fin (n+n)) ℤ := Matrix.of fun i =>
    Fin.append (fun j => col95 (u j) i) (fun j => 4 - col95 (v j) i)
  have hM : M ∈ S95 (n+n) := by
    intro j
    cases j using Fin.addCases with
    | left j => simpa [M,Fin.append_left] using (cols95 (u j)).1
    | right j => simpa only [M,Matrix.of_apply,Fin.append_right] using (cols95 (v j)).2
  refine ⟨⟨M,hM⟩,encard_eq_one.mpr ⟨(n:ℤ)*4,?_⟩⟩
  have he (i : Fin 3) : ∑ j, M i j = (n:ℤ)*4 := by
    rw [Fin.sum_univ_add]
    simp only [M,Matrix.of_apply,Fin.append_left,Fin.append_right]
    simp [Finset.sum_sub_distrib, keyeq95 h i]
  ext x
  constructor
  · rintro ⟨i,rfl⟩
    exact mem_singleton_iff.mpr (he i)
  · rintro rfl
    exact ⟨0,he 0⟩

private lemma many95 {n k : ℕ} (hk : (3*n+1)^3*k < 6^n) :
    (k:ℕ∞)^2 < (B95 (n+n)).encard := by
  obtain ⟨z,hz⟩ := Fintype.exists_lt_card_fiber_of_mul_lt_card (key95 (n := n))
    (n := k) (by simpa [Fintype.card_fun] using hk)
  let T := Finset.univ.filter (fun w : Fin n → Fin 6 => key95 w = z)
  have hs (w : T) : key95 w.val = z := (Finset.mem_filter.mp w.property).2
  let f (w : T × T) : B95 (n+n) := join95 w.1.val w.2.val ((hs w.1).trans (hs w.2).symm)
  have hi : Function.Injective f := by
    intro p q hpq
    have he : (f p).val.val = (f q).val.val := congrArg (fun x : B95 (n+n) => x.val.val) hpq
    have hc : ∀ j k, (∀ i, col95 j i = col95 k i) → j = k := by decide
    apply Prod.ext
    · apply Subtype.ext
      funext j
      apply hc
      intro i
      have h := congrArg (fun P => P i (Fin.castAdd n j)) he
      simpa [f,join95] using h
    · apply Subtype.ext
      funext j
      apply hc
      intro i
      have h := congrArg (fun P => P i (Fin.natAdd n j)) he
      simp only [f,join95,Matrix.of_apply,Fin.append_right] at h
      exact sub_right_inj.mp h
  apply lt_of_lt_of_le _ (ENat.card_le_card_of_injective hi)
  rw [ENat.card_eq_coe_fintype_card,Fintype.card_prod,Fintype.card_coe]
  have ht : k < T.card := hz
  have hl : k^2 < T.card * T.card := by
    rw [← sq]
    exact Nat.pow_lt_pow_left ht (by decide)
  exact_mod_cast hl

private lemma large95 {m d : ℕ} (h : (3*m+1)^3*4^d < (6:ℕ)^m) :
    (4:ℕ∞)^(d*2) < (B95 (m+m)).encard := by
  have hlt := many95 (n := m) (k := 4^d) h
  rw [Nat.cast_pow,Nat.cast_ofNat,← pow_mul] at hlt
  exact hlt

private lemma count95 : ∃ n ≥ 1995, (G95 n).encard ≥ 4 * (B95 n).encard := by
  by_contra! h
  have hu (n : ℕ) (hn : 1995 ≤ n) : (B95 n).encard ≤ (4:ℕ∞)^(n+3990) := by
    induction n,hn using Nat.le_induction with
    | base => rw [show 1995+3990=3*1995 by decide]; exact upper95 1995
    | succ m hm ih =>
      calc
        _ ≤ (G95 m).encard := deletion95 m
        _ ≤ 4 * (B95 m).encard := (h m hm).le
        _ ≤ 4 * (4:ℕ∞)^(m+3990) := mul_le_mul_right ih 4
        _ = (4:ℕ∞)^(m+1+3990) := by rw [show m+1+3990 = m+3990+1 by omega,pow_succ' _ (m+3990)]
  have hk : (3*10000+1)^3*4^11995 < (6:ℕ)^10000 := by decide +kernel
  have hh := hu (10000+10000) (by decide)
  rw [show 10000+10000+3990 = 11995*2 by decide] at hh
  exact (not_lt_of_ge hh) (large95 (m := 10000) (d := 11995) hk)

end

open Filter Topology Real

theorem putnam_1995_a6 (SM : (n : ℕ) → Set (Matrix (Fin 3) (Fin n) ℤ))
(Srowsums : (n : ℕ) → Matrix (Fin 3) (Fin n) ℤ → Set ℤ)
(sumsprog : (Set ℤ) → Prop)
(hSM : ∀ n, SM n = {M : Matrix (Fin 3) (Fin n) ℤ | ∀ j : Fin n, {M i j | i : Fin 3} = {1, 2, 3}})
(hSrowsums : ∀ n M, Srowsums n M = {∑ j : Fin n, M i j | i : Fin 3})
(hsumsprog : ∀ sums, sumsprog sums ↔ sums.encard = 3 ∧ (∃ a b c : ℤ, {a, b, c} = sums ∧ b = a + 1 ∧ c = a + 2))
: ∃ n ≥ 1995, {M : (SM n) | sumsprog (Srowsums n M)}.encard ≥ 4 * {M : (SM n) | (Srowsums n M).encard = 1}.encard := by
  have h₁ : SM = S95 := funext hSM
  have h₂ : Srowsums = R95 := funext fun n => funext (hSrowsums n)
  subst SM
  subst Srowsums
  simp_rw [hsumsprog]
  exact count95
