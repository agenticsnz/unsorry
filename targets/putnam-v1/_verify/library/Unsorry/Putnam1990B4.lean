import Mathlib

section

open Equiv Equiv.Perm Set

private lemma merge90 {X : Type*} [Finite X] [DecidableEq X] (f : Perm X) (x y : X)
    (h : ¬ f.SameCycle x y) :
    {z | f.SameCycle x z} ⊂ {z | (swap x y * f).SameCycle x z} := by
  let g := swap x y * f
  have hs {z : X} (hz : f.SameCycle x z) : g.SameCycle x z := by
    obtain ⟨n,rfl⟩ := hz.exists_nat_pow_eq
    clear hz
    induction n with
    | zero => simp only [pow_zero,one_apply]; exact SameCycle.refl _ _
    | succ n ih =>
      rw [pow_succ', Perm.mul_apply]
      by_cases he : f ((f ^ n) x) = x
      · rw [he]
      have hn : f ((f ^ n) x) ≠ y := by
        intro he'
        exact h (he' ▸ (sameCycle_apply_right.mpr (sameCycle_pow_right.mpr (SameCycle.refl f x))))
      have hh := sameCycle_apply_right.mpr ih
      rw [show g ((f^n) x) = f ((f^n) x) from swap_apply_of_ne_of_ne he hn] at hh
      exact hh
  have hh := sameCycle_apply_right.mpr (hs (sameCycle_symm_apply_right.mpr (SameCycle.refl f x)))
  have he : g (f.symm x) = y := by simp [g]
  rw [he] at hh
  exact ⟨fun _ hz => hs hz, fun ht => h (ht hh)⟩

private lemma max90 {G : Type*} [Fintype G] [Group G] (a b : G) :
    ∃ f : Perm (G × Bool), (∀ z, (f z).1 = z.1 * (if z.2 then a else b)) ∧
      (∀ z y, f.SameCycle (1,false) z → z.1 = y.1 → f.SameCycle (1,false) y) := by
  classical
  let X := G × Bool
  let w (i : Bool) := if i then a else b
  let f₀ : Perm X := {
    toFun := fun z => (z.1 * w z.2, z.2)
    invFun := fun z => (z.1 * (w z.2)⁻¹, z.2)
    left_inv := by rintro ⟨x,i⟩; simp
    right_inv := by rintro ⟨x,i⟩; simp }
  let S : Finset (Perm X) := Finset.univ.filter (fun f => ∀ z, (f z).1 = z.1 * w z.2)
  let p : X := (1,false)
  let orbit (f : Perm X) := {z | f.SameCycle p z}
  obtain ⟨f,hf,hm⟩ := Finset.exists_max_image S (fun f => (orbit f).ncard)
    ⟨f₀,Finset.mem_filter.mpr ⟨Finset.mem_univ _,fun _ => rfl⟩⟩
  have hstep := (Finset.mem_filter.mp hf).2
  refine ⟨f,hstep,?_⟩
  intro x y hx he
  by_contra hn
  let g : Perm X := swap x y * f
  have hg : g ∈ S := by
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _,fun z => ?_⟩
    rw [← hstep z]
    change (swap x y (f z)).1 = _
    rw [swap_apply_def]
    split_ifs <;> grind
  have h := merge90 f x y (fun h => hn (hx.trans h))
  have ho : orbit f = {z | f.SameCycle x z} :=
    Set.ext (fun _ => ⟨fun hh => hx.symm.trans hh,fun hh => hx.trans hh⟩)
  have hp : g.SameCycle x p := h.1 hx.symm
  have hg' : orbit g = {z | g.SameCycle x z} :=
    Set.ext (fun _ => ⟨fun hh => hp.trans hh,fun hh => hp.symm.trans hh⟩)
  exact (not_lt.mpr (hm g hg)) (ncard_lt_ncard (by rw [ho,hg']; exact h) (toFinite _))

private lemma all90 {G : Type*} [Fintype G] [Group G] {a b : G}
    (hgen : Subgroup.closure ({a,b} : Set G) = ⊤) :
    ∃ f : Perm (G × Bool), (∀ z, (f z).1 = z.1 * (if z.2 then a else b)) ∧
      f.IsCycleOn (Finset.univ : Finset (G × Bool)) := by
  obtain ⟨f,hs,hm⟩ := max90 a b
  let P (x : G) := f.SameCycle (1,false) (x,false)
  have step (i : Bool) (x : G) (h : P x) : P (x * (if i then a else b)) := by
    have h' : f.SameCycle (1,false) (x,i) := hm (x,false) (x,i) h rfl
    exact hm (f (x,i)) _ (sameCycle_apply_right.mpr h') (hs (x,i))
  let S : Submonoid G := {
    carrier := {g | ∀ x, P x → P (x*g)}
    one_mem' := fun x hx => by simpa using hx
    mul_mem' := by
      intro u v hu hv x hx
      rw [← mul_assoc]
      exact hv _ (hu x hx) }
  let H : Subgroup G := {S with
    inv_mem' := by
      intro g hg
      change g⁻¹ ∈ S
      rw [← one_mul g⁻¹, ← pow_one g, ← pow_orderOf_eq_one g, ← pow_sub g (orderOf_pos g)]
      exact S.pow_mem hg _ }
  have hH : Subgroup.closure ({a,b} : Set G) ≤ H := by
    rw [Subgroup.closure_le]
    rintro g (rfl|h)
    · exact step true
    · rw [mem_singleton_iff] at h
      subst g
      exact step false
  rw [hgen] at hH
  have he (z : G × Bool) : f.SameCycle (1,false) z := by
    have hh : ∀ x, P x → P (x*z.1) := hH (Subgroup.mem_top z.1)
    have ht := hh 1 (SameCycle.refl _ _)
    rw [one_mul] at ht
    exact hm (z.1,false) z ht rfl
  refine ⟨f,hs,?_,fun x _ y _ => (he x).symm.trans (he y)⟩
  rw [Finset.coe_univ]
  exact f.bijective.bijOn_univ

private lemma tour90 {G : Type*} [Fintype G] [Group G] (a b : G)
    (hgen : Subgroup.closure ({a,b} : Set G) = ⊤) (n : ℕ) (hn : n = Fintype.card G) :
    ∃ g : ℕ → G, (∀ x : G, {i : Fin (2*n) | g i = x}.encard = 2) ∧
      (∀ i : Fin (2*n), g ((i+1) % (2*n)) = g i * a ∨ g ((i+1) % (2*n)) = g i * b) := by
  classical
  obtain ⟨f,hf,hcy⟩ := all90 hgen
  let p : G × Bool := (1,false)
  let h (k : ℕ) := (f ^ k) p
  have hc : (Finset.univ : Finset (G × Bool)).card = 2*n := by simp [hn, mul_comm]
  have hiff (i j : ℕ) : h i = h j ↔ i % (2*n) = j % (2*n) := by
    have hh := hcy.pow_apply_eq_pow_apply (Finset.mem_univ p) (m := i) (n := j)
    rw [hc] at hh
    exact hh
  have he : Function.Bijective (fun i : Fin (2*n) => h i) := by
    constructor
    · intro i j hij
      have hh := (hiff i j).mp hij
      rw [Nat.mod_eq_of_lt i.isLt,Nat.mod_eq_of_lt j.isLt] at hh
      exact Fin.ext hh
    · intro z
      obtain ⟨k,hk,hk'⟩ := hcy.exists_pow_eq (Finset.mem_univ p) (Finset.mem_univ z)
      rw [hc] at hk
      exact ⟨⟨k,hk⟩,hk'⟩
  refine ⟨fun k => (h k).1,?_,?_⟩
  · intro x
    have ht : {z : G × Bool | z.1 = x} = {(x,false),(x,true)} := by
      ext ⟨y,i⟩
      cases i <;> simp
    have hh := encard_preimage_of_bijective he {z : G × Bool | z.1 = x}
    exact hh.trans (by rw [ht, encard_pair (by simp)])
  intro i
  have hstep : h ((i.val+1) % (2*n)) = f (h i) := by
    have hh := (hiff ((i.val+1) % (2*n)) (i.val+1)).mpr (Nat.mod_mod _ _)
    rw [hh]
    exact congrArg (fun e : Perm (G × Bool) => e p) (pow_succ' f i.val)
  dsimp only
  rw [hstep,hf]
  cases (h i).2 <;> simp

end

open Filter Topology Nat
abbrev putnam_1990_b4_solution : Prop := True

theorem putnam_1990_b4 : (∀ (G : Type*) (_ : Fintype G) (_ : Group G) (n : ℕ) (a b : G), (n = Fintype.card G ∧ G = Subgroup.closure {a, b} ∧ G ≠ Subgroup.closure {a} ∧ G ≠ Subgroup.closure {b}) → (∃ g : ℕ → G, (∀ x : G, {i : Fin (2 * n) | g i = x}.encard = 2)
  ∧ (∀ i : Fin (2 * n), (g ((i + 1) % (2 * n)) = g i * a) ∨ (g ((i + 1) % (2 * n)) = g i * b))) ↔ putnam_1990_b4_solution) := by
  intro G _ _ n a b
  refine iff_of_true ?_ trivial
  intro h
  have hg : Subgroup.closure ({a,b} : Set G) = ⊤ :=
    Subgroup.eq_top_of_card_eq _ (congrArg Nat.card h.2.1.symm)
  exact tour90 a b hg n h.1
