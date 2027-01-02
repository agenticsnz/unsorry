import Mathlib

section

-- With a prescribed sum and the outside entries fixed, the minimum
-- remaining denominator is bounded by the remaining length over the sum.
private lemma finiteEgypt (s : Finset (Fin 10)) (r : ℝ) (v : Fin 10 → ℕ+) :
    {t : Fin 10 → ℕ+ | (∑ i ∈ s, (1:ℝ)/(t i)) = r ∧ ∀ i ∉ s, t i = v i}.Finite := by
  classical
  induction s using Finset.eraseInduction generalizing r v with
  | _ s ih =>
    rcases s.eq_empty_or_nonempty with h | h
    · apply (Set.finite_singleton v).subset
      intro t ht
      exact show t = v from funext fun i => ht.2 i (by simp [h])
    let K : ℕ+ := ⟨⌊(s.card:ℝ)/r⌋₊ + 1, by omega⟩
    let T := {k : ℕ+ | k ≤ K}
    have ft : T.Finite := Set.finite_Iic K
    have family := s.finite_toSet.biUnion (fun i hi =>
      ft.biUnion (fun k _ => ih i hi (r - (1:ℝ)/k) (Function.update v i k)))
    apply family.subset
    rintro t ⟨e,hv⟩
    obtain ⟨i,hi,hmin⟩ := s.exists_min_image t h
    have p (j) : 0 < ((t j).val:ℝ) := by exact_mod_cast (t j).property
    have hr : 0 < r := e ▸ Finset.sum_pos (fun j _ => one_div_pos.mpr (p j)) h
    have bound : r ≤ (s.card:ℝ)/(t i) := by
      rw [← e]
      calc
        _ ≤ ∑ _j ∈ s, (1:ℝ)/(t i) := Finset.sum_le_sum fun j hj =>
          one_div_le_one_div_of_le (p i) (by exact_mod_cast (show (t i).val ≤ (t j).val from hmin j hj))
        _ = _ := by rw [Finset.sum_const, nsmul_eq_mul]; ring
    have hK : t i ∈ T := by
      have a := (le_div_iff₀ (p i)).mp bound
      have b : ((t i).val:ℝ) ≤ (s.card:ℝ)/r := (le_div_iff₀ hr).mpr (by linarith)
      exact show (t i).val ≤ ⌊(s.card:ℝ)/r⌋₊+1 from (Nat.le_floor b).trans (Nat.le_succ _)
    refine Set.mem_iUnion₂.mpr ⟨i,hi,Set.mem_iUnion₂.mpr ⟨t i,hK,?_,?_⟩⟩
    · rw [← e]
      exact eq_sub_iff_add_eq.mpr (Finset.sum_erase_add _ _ hi)
    · intro j hj
      by_cases hji : j = i
      · subst j; simp
      · rw [Function.update_of_ne hji]
        exact hv j fun a => hj (Finset.mem_erase.mpr ⟨hji,a⟩)

private lemma egyptPairs (a b : ℕ+) :
    (8/(a:ℝ) + 2/(b:ℝ) = 1) ↔
    (a.val,b.val) ∈ ({(9,18),(10,10),(12,6),(16,4),(24,3)} : Finset (ℕ × ℕ)) := by
  have pa : (0:ℝ) < a.val := by exact_mod_cast a.property
  have pb : (0:ℝ) < b.val := by exact_mod_cast b.property
  have eq : 8/(a:ℝ) + 2/(b:ℝ) = 1 ↔ 8*b.val + 2*a.val = a.val*b.val := by
    rw [div_add_div _ _ pa.ne' pb.ne', div_eq_iff (by positivity), one_mul]
    rw [mul_comm (a.val:ℝ) 2]
    norm_cast
  rw [eq]
  simp only [Finset.mem_insert,Finset.mem_singleton,Prod.mk.injEq]
  generalize a.val = u at *
  generalize b.val = v at *
  have h₁ : 0 < u := by exact_mod_cast pa
  have h₂ : 0 < v := by exact_mod_cast pb
  constructor
  · intro h
    have hu : 8 < u := by nlinarith
    have hv : 2 < v := by nlinarith
    have top : u ≤ 24 := by nlinarith [show 3 ≤ v from hv]
    interval_cases u <;> omega
  · rintro (g|g|g|g|g) <;> obtain ⟨rfl,rfl⟩ := g <;> norm_num

end

open Filter Topology
abbrev putnam_1997_a5_solution : Prop := True

theorem putnam_1997_a5 (N : (n : ℕ+) → Set (Fin n → ℕ+))
(hN : N = fun (n : ℕ+) => {t : Fin n → ℕ+ | (∑ i : Fin n, (1 : ℝ)/(t i) = 1) })
: Odd (N 10).ncard ↔ putnam_1997_a5_solution := by
  classical
  subst N
  let S := {t : Fin 10 → ℕ+ | (∑ i, (1:ℝ)/(t i)) = 1}
  have finite : S.Finite := by
    simpa [S] using finiteEgypt Finset.univ 1 (fun _ => 1)
  letI : Fintype S := finite.fintype
  -- Cycle the first eight positions and swap the last two.
  let σ : Equiv.Perm (Fin 10) :=
    ⟨![1,2,3,4,5,6,7,0,9,8], ![7,0,1,2,3,4,5,6,9,8],
      by intro i; fin_cases i <;> rfl, by intro i; fin_cases i <;> rfl⟩
  let F : Function.End S := fun t =>
    ⟨t.val ∘ σ, (Equiv.sum_comp σ (fun i => (1:ℝ)/(t.val i))).trans t.property⟩
  have cycle : F ^ (2^3 : ℕ) = 1 := by
    funext t
    apply Subtype.ext
    funext i
    fin_cases i <;> rfl
  let W (a b : ℕ+) (i : Fin 10) := if i.val < 8 then a else b
  let R : Finset (ℕ × ℕ) := {(9,18),(10,10),(12,6),(16,4),(24,3)}
  have cond (a b) : W a b ∈ S ↔ (a.val,b.val) ∈ R := by
    rw [← show (8/(a:ℝ)+2/(b:ℝ)=1) ↔ (a.val,b.val) ∈ R from egyptPairs a b]
    change (∑ i, (1:ℝ)/(W a b i)) = 1 ↔ _
    have e : (∑ i, (1:ℝ)/(W a b i)) = 8/(a:ℝ)+2/(b:ℝ) := by
      norm_num [Fin.sum_univ_succ,W]
      ring
    rw [e]
  have form (t : F.fixedPoints) : t.val.val = W (t.val.val 0) (t.val.val 8) := by
    let u := t.val.val
    have h (i : Fin 10) : u (σ i) = u i :=
      congrArg (fun v : S => v.val i) (show F t.val = t.val from t.property)
    have h1 : u 1 = u 0 := h 0
    have h2 : u 2 = u 0 := (h 1).trans h1
    have h3 : u 3 = u 0 := (h 2).trans h2
    have h4 : u 4 = u 0 := (h 3).trans h3
    have h5 : u 5 = u 0 := (h 4).trans h4
    have h6 : u 6 = u 0 := (h 5).trans h5
    have h7 : u 7 = u 0 := (h 6).trans h6
    have h9 : u 9 = u 8 := h 8
    funext i
    fin_cases i
    · rfl
    · exact h1
    · exact h2
    · exact h3
    · exact h4
    · exact h5
    · exact h6
    · exact h7
    · rfl
    · exact h9
  let g : F.fixedPoints → R := fun t =>
    ⟨((t.val.val 0).val, (t.val.val 8).val),
      (cond _ _).mp ((form t) ▸ t.val.property : W (t.val.val 0) (t.val.val 8) ∈ S)⟩
  have bij : Function.Bijective g := by
    constructor
    · intro t u h
      have e := Prod.mk.inj (congrArg Subtype.val h)
      apply Subtype.ext
      apply Subtype.ext
      rw [form t, form u, show t.val.val 0 = u.val.val 0 from Subtype.ext e.1,
        show t.val.val 8 = u.val.val 8 from Subtype.ext e.2]
    · rintro ⟨⟨a,b⟩,h⟩
      have pos : 0 < a ∧ 0 < b := by
        simp only [R, Finset.mem_insert,Finset.mem_singleton,Prod.mk.injEq] at h
        omega
      let v : S := ⟨W ⟨a,pos.1⟩ ⟨b,pos.2⟩,(cond _ _).mpr h⟩
      have fixed : F v = v := by
        apply Subtype.ext
        funext i
        fin_cases i <;> rfl
      exact ⟨⟨v,fixed⟩,rfl⟩
  have count : Fintype.card F.fixedPoints = 5 := by
    rw [Fintype.card_congr (Equiv.ofBijective g bij), Fintype.card_coe]
    decide
  have parity := Equiv.Perm.card_fixedPoints_modEq (p := 2) (n := 3) cycle
  rw [count] at parity
  refine iff_of_true ?_ trivial
  change Odd S.ncard
  rw [← Nat.card_coe_set_eq, Nat.card_eq_fintype_card, Nat.odd_iff]
  exact parity
