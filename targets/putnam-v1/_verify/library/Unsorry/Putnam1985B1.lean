import Mathlib

open Set Filter Topology Real Polynomial Function
abbrev putnam_1985_b1_solution : Fin 5 → ℤ := fun i ↦ i - 2

theorem putnam_1985_b1 (p : (Fin 5 → ℤ) → (Polynomial ℝ))
(hp : p = fun m ↦ ∏ i : Fin 5, ((X : Polynomial ℝ) - m i))
(numnzcoeff : Polynomial ℝ → ℕ)
(hnumnzcoeff : numnzcoeff = fun p ↦ {j ∈ Finset.range (p.natDegree + 1) | coeff p j ≠ 0}.card)
: (Injective putnam_1985_b1_solution ∧ ∀ m : Fin 5 → ℤ, Injective m → numnzcoeff (p putnam_1985_b1_solution) ≤ numnzcoeff (p m)) := by
  classical
  have num (q : Polynomial ℝ) : numnzcoeff q = q.support.card := by
    rw [hnumnzcoeff]
    apply congrArg Finset.card
    ext i
    rw [Finset.mem_filter, mem_support_iff]
    exact and_iff_right_of_imp (fun h => supp_subset_range_natDegree_succ (mem_support_iff.mpr h))
  have hu : numnzcoeff (p putnam_1985_b1_solution) ≤ 3 := by
    have form : p putnam_1985_b1_solution = X^5 - 5 * X^3 + 4 * X := by
      simp [hp, Fin.prod_univ_succ, putnam_1985_b1_solution]
      ring
    rw [num, form]
    have hs : ((X^5 - 5 * X^3 + 4 * X : Polynomial ℝ).support) ⊆ {1,3,5} := by
      intro i hi
      by_contra he
      simp at he
      simp [mem_support_iff, coeff_X_pow, coeff_X, Ne.symm he.1, he.2.1, he.2.2] at hi
    exact (Finset.card_le_card hs).trans (by decide)
  constructor
  · intro i j h
    simp [putnam_1985_b1_solution] at h
    exact Fin.ext h
  intro m hm
  apply hu.trans
  rw [num]
  let u (i : Fin 5) : ℝ := m i
  have inj : Injective u := fun _ _ h => hm (Int.cast_injective h)
  have root (i : Fin 5) : (p m).eval (u i) = 0 := by
    rw [hp, eval_prod]
    exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [u])
  obtain ⟨i,hi⟩ : ∃ i, u i ≠ 0 := by
    by_contra! h
    exact (by decide : (0 : Fin 5) ≠ 1) (inj ((h 0).trans (h 1).symm))
  obtain ⟨j,hj,hij⟩ : ∃ j, u j ≠ 0 ∧ |u i| ≠ |u j| := by
    by_contra! h
    have hs : Finset.univ.image u ⊆ {0,u i,-u i} := by
      intro x hx
      obtain ⟨k,_,rfl⟩ := Finset.mem_image.mp hx
      by_cases hk : u k = 0
      · simp [hk]
      rcases abs_eq_abs.mp (h k hk).symm with he | he <;> simp [he]
    have ht := Finset.card_le_card hs
    rw [Finset.card_image_of_injective _ inj, Finset.card_univ, Fintype.card_fin] at ht
    have := (Finset.card_insert_le 0 ({u i,-u i} : Finset ℝ))
    have := Finset.card_insert_le (u i) ({-u i} : Finset ℝ)
    have := Finset.card_singleton (-u i)
    omega
  have nz : p m ≠ 0 := by
    rw [hp]
    apply Finset.prod_ne_zero_iff.mpr
    intro k _
    simpa using (X_sub_C_ne_zero (m k : ℝ))
  have pos : 0 < (p m).support.card := Finset.card_pos.mpr
    ⟨_,natDegree_mem_support_of_nonzero nz⟩
  by_contra! hs
  have two : (p m).support.card = 2 := by
    by_contra he
    obtain ⟨e,he⟩ := Finset.card_eq_one.mp (show (p m).support.card = 1 by omega)
    have hn := mem_support_iff.mp (show e ∈ (p m).support by simp [he])
    have hr := root i
    rw [eval_eq_sum, sum_def, he, Finset.sum_singleton] at hr
    exact (mul_ne_zero hn (pow_ne_zero e hi)) hr
  obtain ⟨a,b,hab,hsup⟩ := Finset.card_eq_two.mp two
  -- A binomial has at most one possible absolute value for a nonzero real root.
  have impossible (a b : ℕ) (hab : a < b) (he : (p m).support = {a,b}) : False := by
    have hb := mem_support_iff.mp (show b ∈ (p m).support by simp [he])
    have equation (k : Fin 5) (hk : u k ≠ 0) :
        (p m).coeff b * u k ^ (b-a) = -(p m).coeff a := by
      have hr := root k
      rw [eval_eq_sum, sum_def, he, Finset.sum_pair hab.ne] at hr
      apply mul_right_cancel₀ (pow_ne_zero a hk)
      rw [mul_assoc, ← pow_add, Nat.sub_add_cancel hab.le]
      linarith
    have eq := mul_left_cancel₀ hb ((equation i hi).trans (equation j hj).symm)
    apply hij
    apply (pow_left_inj₀ (abs_nonneg _) (abs_nonneg _) (Nat.sub_ne_zero_of_lt hab)).mp
    rw [← abs_pow, ← abs_pow, eq]
  rcases hab.lt_or_gt with lt | gt
  · exact impossible a b lt hsup
  · exact impossible b a gt (by rw [Finset.pair_comm]; exact hsup)
