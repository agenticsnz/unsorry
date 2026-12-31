import Mathlib

section

open Polynomial

private lemma eulerSingle (R : ℂ[X]) (c : ℂ) (hR : R ≠ 0)
    (h : R = X^2 * (C c * derivative (derivative R))) :
    ∀ z : ℂ, R.eval z = 0 → z = 0 := by
  have hc (n : ℕ) (hn : R.coeff n ≠ 0) :
      c * ((n : ℂ) * ((n : ℂ)-1)) = 1 := by
    have e := congrArg (fun p : ℂ[X] => p.coeff n) h
    by_cases hn' : 2 ≤ n
    · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hn'
      dsimp only at e
      rw [add_comm 2 k, coeff_X_pow_mul, coeff_C_mul, coeff_derivative, coeff_derivative] at e
      rw [add_comm 2 k] at hn ⊢
      apply mul_left_cancel₀ hn
      push_cast at *
      linear_combination -e
    · simp [coeff_X_pow_mul', hn'] at e
      contradiction
  have hd : R.coeff R.natDegree ≠ 0 := leadingCoeff_ne_zero.mpr hR
  have hm : R = C R.leadingCoeff * X^R.natDegree := by
    ext n
    rw [coeff_C_mul_X_pow]
    split_ifs with he
    · subst n; rfl
    by_contra hn
    have en := hc n hn
    have ed := hc _ hd
    have cp : c ≠ 0 := by intro he; simp [he] at en
    have prod := mul_left_cancel₀ cp (en.trans ed.symm)
    have hnat : n*n + R.natDegree = R.natDegree*R.natDegree + n := by
      exact_mod_cast (show (n:ℂ)*n + R.natDegree = (R.natDegree:ℂ)*R.natDegree + n by
        linear_combination prod)
    have h2 : 2 ≤ n := by
      by_contra! hlt
      interval_cases n <;> norm_num at en
    have h3 : 2 ≤ R.natDegree := h2.trans (le_natDegree_of_ne_zero hn)
    rcases lt_or_gt_of_ne he with hh|hh
    · nlinarith
    · nlinarith
  intro z hz
  by_contra hz'
  rw [hm, eval_mul, eval_C, eval_pow, eval_X] at hz
  exact mul_ne_zero (leadingCoeff_ne_zero.mpr hR) (pow_ne_zero _ hz') hz

private lemma simpleRoots71 (P Q : ℂ[X]) (hQ : Q.natDegree = 2)
    (e : P = Q * derivative (derivative P)) (hp : P ≠ 0)
    (x y : ℂ) (hne : x ≠ y) (hx : P.eval x = 0) (hy : P.eval y = 0)
    (z : ℂ) : rootMultiplicity z P ≤ 1 := by
  by_contra! h
  have hs := (one_lt_rootMultiplicity_iff_isRoot_iterate_derivative hp).mp h
  have hd : (derivative P).IsRoot z := hs 1 le_rfl
  have h0 : P.IsRoot z := hs 0 (by decide)
  have hne' : Q * derivative (derivative P) ≠ 0 := e ▸ hp
  have hm := rootMultiplicity_mul (x := z) hne'
  rw [← e, derivative_rootMultiplicity_of_root hd, derivative_rootMultiplicity_of_root h0] at hm
  have hq : rootMultiplicity z Q = 2 := by omega
  have hv := pow_rootMultiplicity_dvd Q z
  rw [hq] at hv
  obtain ⟨B,hB⟩ := hv
  have hbn : B ≠ 0 := by intro hb; simp [hB, hb] at hQ
  rw [hB, natDegree_mul (pow_ne_zero _ (X_sub_C_ne_zero _)) hbn,
    natDegree_pow, natDegree_X_sub_C] at hQ
  have hb := eq_C_of_natDegree_eq_zero (show B.natDegree = 0 by omega)
  have he := congrArg (taylor z) e
  have dt (p : ℂ[X]) : taylor z (derivative p) = derivative (taylor z p) := by
    simp [taylor_apply, derivative_comp]
  rw [taylor_mul, hB, hb, taylor_mul, taylor_pow, map_sub, taylor_X, taylor_C,
    add_sub_cancel_right, taylor_C, dt, dt, mul_assoc] at he
  have only := eulerSingle _ _ (mt (taylor_eq_zero z P).mp hp) he
  have hx' := only (x-z) (by rw [taylor_eval, sub_add_cancel, hx])
  have hy' := only (y-z) (by rw [taylor_eval, sub_add_cancel, hy])
  exact hne ((sub_eq_zero.mp hx').trans (sub_eq_zero.mp hy').symm)

end

open Filter Topology Metric

theorem putnam_1999_b2 (P Q : Polynomial ℂ)
  (hQ : Q.natDegree = 2)
  (hP : ∀ x : ℂ, P.eval x = (Q.eval x) * (Polynomial.derivative^[2] P).eval x) :
  (∃ x1 x2, x1 ≠ x2 ∧ P.eval x1 = 0 ∧ P.eval x2 = 0) →
  (∃ f : Fin (P.natDegree) → ℂ,
    (∀ i j, i ≠ j → f i ≠ f j) ∧
    (∀ i, P.eval (f i) = 0)) := by
  classical
  rintro ⟨x,y,hne,hx,hy⟩
  by_cases hp : P = 0
  · subst P
    simp
  have e : P = Q * Polynomial.derivative (Polynomial.derivative P) := by
    apply Polynomial.funext
    intro t
    rw [Polynomial.eval_mul]
    exact hP t
  have nodup : P.roots.Nodup := by
    rw [Multiset.nodup_iff_count_le_one]
    intro z
    rw [Polynomial.count_roots]
    exact simpleRoots71 _ _ hQ e hp x y hne hx hy z
  have card : P.roots.toFinset.card = P.natDegree :=
    (Multiset.toFinset_card_of_nodup nodup).trans
      (IsAlgClosed.splits P).natDegree_eq_card_roots.symm
  let g := (Finset.equivFinOfCardEq card).symm
  refine ⟨fun i => (g i).val, fun i j hij he => hij (g.injective (Subtype.ext he)), ?_⟩
  exact fun i => (Polynomial.mem_roots hp).mp (Multiset.mem_toFinset.mp (g i).property)
