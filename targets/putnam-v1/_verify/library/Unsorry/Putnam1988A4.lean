import Mathlib

section

private abbrev Plane88 := EuclideanSpace ℝ (Fin 2)

private lemma unit88 (P Q : Plane88)
    (h : (P 0 - Q 0) ^ 2 + (P 1 - Q 1) ^ 2 = 1) : dist P Q = 1 := by
  have e : dist P Q ^ 2 = 1 := by
    simpa only [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs] using h
  nlinarith [dist_nonneg (x := P) (y := Q)]

private lemma forced88 (color : Plane88 → Fin 3)
    (proper : ∀ P Q, dist P Q = 1 → color P ≠ color Q)
    (x y : ℝ) (h : x ^ 2 + y ^ 2 = 3) : color 0 = color !₂[x, y] := by
  let k := Real.sqrt 3
  have hk : k ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  let A : Plane88 := !₂[x, y]
  let B : Plane88 := !₂[x / 2 + k * y / 6, y / 2 - k * x / 6]
  let C : Plane88 := !₂[x / 2 - k * y / 6, y / 2 + k * x / 6]
  have hb : dist 0 B = 1 := by
    apply unit88
    simp [B]
    linear_combination h / 3 + (x ^ 2 + y ^ 2) / 36 * hk
  have hc : dist 0 C = 1 := by
    apply unit88
    simp [C]
    linear_combination h / 3 + (x ^ 2 + y ^ 2) / 36 * hk
  have hab : dist A B = 1 := by
    apply unit88
    simp [A, B]
    linear_combination h / 3 + (x ^ 2 + y ^ 2) / 36 * hk
  have hac : dist A C = 1 := by
    apply unit88
    simp [A, C]
    linear_combination h / 3 + (x ^ 2 + y ^ 2) / 36 * hk
  have hbc : dist B C = 1 := by
    apply unit88
    simp [B, C]
    linear_combination h / 3 + (x ^ 2 + y ^ 2) / 9 * hk
  have unique : ∀ a b c d : Fin 3, a ≠ c → a ≠ d → b ≠ c → b ≠ d → c ≠ d → a = b := by
    decide
  exact unique _ _ _ _ (proper _ _ hb) (proper _ _ hc) (proper _ _ hab)
    (proper _ _ hac) (proper _ _ hbc)

private noncomputable def stripe88 (x : ℝ) : Fin 3 :=
  ⟨(⌊3 * x / 2⌋ % 3).toNat, by omega⟩

private lemma narrow88 {x y : ℝ} (hc : stripe88 x = stripe88 y)
    (hd : (x - y) ^ 2 ≤ 1) : (x - y) ^ 2 < 4 / 9 := by
  have xl := Int.floor_le (3 * x / 2)
  have xu := Int.lt_floor_add_one (3 * x / 2)
  have yl := Int.floor_le (3 * y / 2)
  have yu := Int.lt_floor_add_one (3 * y / 2)
  have h1 : ⌊3 * x / 2⌋ < ⌊3 * y / 2⌋ + 3 := by
    exact_mod_cast (show (⌊3 * x / 2⌋ : ℝ) < ⌊3 * y / 2⌋ + 3 by nlinarith)
  have h2 : ⌊3 * y / 2⌋ < ⌊3 * x / 2⌋ + 3 := by
    exact_mod_cast (show (⌊3 * y / 2⌋ : ℝ) < ⌊3 * x / 2⌋ + 3 by nlinarith)
  have hm := congrArg Fin.val hc
  simp only [stripe88] at hm
  have he : ⌊3 * x / 2⌋ = ⌊3 * y / 2⌋ := by omega
  rw [he] at xl xu
  nlinarith [mul_pos (show 0 < 2 / 3 - (x - y) by linarith)
    (show 0 < 2 / 3 + (x - y) by linarith)]

end

open Set Filter Topology
abbrev putnam_1988_a4_solution : Prop × Prop := (True, False)

theorem putnam_1988_a4 (p : ℕ → Prop)
    (hp : ∀ n, p n ↔
      ∀ color : (EuclideanSpace ℝ (Fin 2)) → Fin n,
        ∃ p q : EuclideanSpace ℝ (Fin 2),
          color p = color q ∧ dist p q = 1) :
    (let (a, b) := putnam_1988_a4_solution; (p 3 ↔ a) ∧ (p 9 ↔ b)) := by
  constructor
  · refine iff_true_intro ?_
    rw [hp]
    intro color
    by_contra h
    have proper : ∀ P Q, dist P Q = 1 → color P ≠ color Q :=
      fun P Q hd hc => h ⟨P, Q, hc, hd⟩
    let y := Real.sqrt 11 / 2
    have hy : y ^ 2 = 11 / 4 := by
      unfold y
      rw [div_pow, Real.sq_sqrt (by norm_num)]
      norm_num
    have hl := forced88 color proper (-(1 / 2)) y (by linarith)
    have hr := forced88 color proper (1 / 2) y (by linarith)
    apply proper _ _ _ (hl.symm.trans hr)
    apply unit88
    norm_num
  · refine iff_false_intro ?_
    rw [hp]
    let color (P : Plane88) : Fin 9 := finProdFinEquiv (stripe88 (P 0), stripe88 (P 1))
    intro h
    obtain ⟨P, Q, he, hd⟩ := h color
    have hxy := Prod.mk.inj (finProdFinEquiv.injective he)
    have dist2 := congrArg (fun x : ℝ => x ^ 2) hd
    simp only [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs, one_pow] at dist2
    have hx := narrow88 hxy.1 (by linarith [sq_nonneg (P 1 - Q 1)])
    have hy := narrow88 hxy.2 (by linarith [sq_nonneg (P 0 - Q 0)])
    linarith
