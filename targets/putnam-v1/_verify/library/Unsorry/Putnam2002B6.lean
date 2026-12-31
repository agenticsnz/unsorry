import Mathlib

section

open scoped Classical

variable {p : ℕ} [Fact p.Prime]

open Polynomial in
private lemma primeFieldProduct {K : Type} [Field K] (i : ZMod p →+* K) (u : K) :
    ∏ a, (u - i a) = u ^ p - u := by
  have hp := (Fact.out : p.Prime).one_lt
  have hm : (X ^ p - X : Polynomial (ZMod p)).Monic := by
    apply monic_X_pow_sub
    rw [degree_X]
    exact_mod_cast hp
  have hr : (X ^ p - X : Polynomial (ZMod p)).roots = Finset.univ.val := by
    simpa only [ZMod.card] using FiniteField.roots_X_pow_card_sub_X (ZMod p)
  have h : (∏ a : ZMod p, (X - C a)) = X ^ p - X := by
    have q := prod_multiset_X_sub_C_of_monic_of_roots_card_eq hm (by
      rw [hr, Finset.card_val, Finset.card_univ, ZMod.card,
        FiniteField.X_pow_card_sub_X_natDegree_eq _ hp])
    rw [hr] at q
    exact q
  have e := congrArg (eval₂RingHom i u) h
  rw [_root_.map_prod, _root_.map_sub, _root_.map_pow] at e
  simpa only [_root_.map_sub, coe_eval₂RingHom, eval₂_sub, eval₂_X, eval₂_C] using e

private lemma homogeneousProduct {R : Type} [CommRing R] [IsDomain R]
    (i : ZMod p →+* R) (x y : R) :
    ∏ a, (y - i a * x) = y ^ p - y * x ^ (p - 1) := by
  have hp := (Fact.out : p.Prime).one_lt
  by_cases hx : x = 0
  · simp [hx, Finset.prod_const, ZMod.card, zero_pow (show p - 1 ≠ 0 by omega)]
  let f := algebraMap R (FractionRing R)
  apply IsFractionRing.injective R (FractionRing R)
  have fx : f x ≠ 0 := (map_ne_zero_iff f (IsFractionRing.injective R _)).mpr hx
  change f _ = f _
  simp only [map_prod, map_sub, map_mul, map_pow]
  calc
    _ = ∏ a, ((f y / f x - (f.comp i) a) * f x) := by
      refine Finset.prod_congr rfl fun a _ => ?_
      rw [RingHom.comp_apply, sub_mul, div_mul_cancel₀ _ fx]
    _ = _ := by
      rw [Finset.prod_mul_distrib, primeFieldProduct, Finset.prod_const, Finset.card_univ,
        ZMod.card, sub_mul, div_pow, div_mul_cancel₀ _ (pow_ne_zero p fx)]
      congr 1
      rw [div_mul_eq_mul_div, div_eq_iff fx, mul_assoc, ← pow_succ, Nat.sub_add_cancel (by omega)]

private lemma mooreProduct {R : Type} [CommRing R] [IsDomain R] [CharP R p]
    (i : ZMod p →+* R) (x y z : R) :
    x * ((∏ a, (y - i a * x)) * (∏ b, ∏ a, (z - i b * y - i a * x))) =
      x * y ^ p * z ^ (p ^ 2) - x * z ^ p * y ^ (p ^ 2)
      - y * x ^ p * z ^ (p ^ 2) + y * z ^ p * x ^ (p ^ 2)
      + z * x ^ p * y ^ (p ^ 2) - z * y ^ p * x ^ (p ^ 2) := by
  have hp := (Fact.out : p.Prime).pos
  let F (t : R) := t ^ p - t * x ^ (p - 1)
  have step (b : ZMod p) : ∏ a, (z - i b * y - i a * x) = F z - i b * F y := by
    rw [homogeneousProduct]
    dsimp [F]
    rw [sub_pow_char, mul_pow, ← map_pow, ZMod.pow_card]
    ring
  have mulF (t : R) : x * F t = x * t ^ p - t * x ^ p := by
    unfold F
    rw [mul_sub, mul_left_comm x t, ← pow_succ', Nat.sub_add_cancel hp]
  have powF (t : R) : F t ^ p = t ^ (p ^ 2) - t ^ p * (x ^ (p - 1)) ^ p := by
    unfold F
    rw [sub_pow_char, mul_pow, ← pow_mul, sq p]
  have xp : x ^ p * (x ^ (p - 1)) ^ p = x ^ (p ^ 2) := by
    rw [← mul_pow, ← pow_succ', Nat.sub_add_cancel hp, ← pow_mul, sq p]
  simp only [step, homogeneousProduct]
  change x * (F y * (F z ^ p - F z * F y ^ (p - 1))) = _
  rw [mul_sub (F y), mul_left_comm (F y) (F z), ← pow_succ', Nat.sub_add_cancel hp,
    mul_sub x, ← mul_assoc x, ← mul_assoc x, mulF, mulF, powF, powF]
  linear_combination (y * z ^ p - z * y ^ p) * xp

open MvPolynomial

private abbrev FormIndex (q : ℕ) := Unit ⊕ ZMod q ⊕ (ZMod q × ZMod q)

private noncomputable def linearForm : FormIndex p → MvPolynomial (Fin 3) ℤ
  | .inl _ => X 0
  | .inr (.inl a) => X 1 - C (a.val : ℤ) * X 0
  | .inr (.inr (b, a)) => X 2 - C (b.val : ℤ) * X 1 - C (a.val : ℤ) * X 0

private lemma linearFormInjective : Function.Injective (linearForm (p := p)) := by
  intro u v h
  have h₀ := congrArg (eval ![(1 : ℤ), 0, 0]) h
  have h₁ := congrArg (eval ![(0 : ℤ), 1, 0]) h
  have h₂ := congrArg (eval ![(0 : ℤ), 0, 1]) h
  rcases u with ⟨⟩ | a | ⟨b, a⟩ <;> rcases v with ⟨⟩ | c | ⟨d, c⟩ <;>
    simp only [linearForm, map_sub, map_mul, eval_X, eval_C] at h₀ h₁ h₂ <;>
    simp [-ZMod.natCast_val] at h₀ h₁ h₂ ⊢
  · exact ZMod.val_injective p h₀
  · exact ⟨ZMod.val_injective p h₁, ZMod.val_injective p h₀⟩

private lemma linearFormShape (u : FormIndex p) :
    ∃ a b c : ℤ, linearForm u = C a * X 0 + C b * X 1 + C c * X 2 := by
  rcases u with ⟨⟩ | a | ⟨b, a⟩
  · exact ⟨1, 0, 0, by simp [linearForm]⟩
  · refine ⟨-(a.val : ℤ), 1, 0, ?_⟩
    simp [linearForm]
    ring
  · refine ⟨-(a.val : ℤ), -(b.val : ℤ), 1, ?_⟩
    simp [linearForm]
    ring

end

open Nat Set Topology Filter Matrix MvPolynomial

theorem putnam_2002_b6 (p : ℕ)
(hp : Nat.Prime p)
(M : Matrix (Fin 3) (Fin 3) (MvPolynomial (Fin 3) ℤ))
(hM : M = fun (r c : Fin 3) => ((X c)^(p^(r : ℕ)) : MvPolynomial (Fin 3) ℤ))
(cong : ℕ → MvPolynomial (Fin 3) ℤ × MvPolynomial (Fin 3) ℤ → Prop)
(hcong : cong = fun p : ℕ => fun (f, g) => ∀ n : Fin 3 →₀ ℕ, Int.ModEq p (f.coeff n) (g.coeff n))
: ∃ S : Finset (MvPolynomial (Fin 3) ℤ), cong p ((det M), (∏ s ∈ S, s)) ∧ ∀ s ∈ S, (∃ a b c : ℤ, s = (C a)*(X 0) + (C b)*(X 1) + (C c)*(X 2)) := by
  letI : Fact p.Prime := ⟨hp⟩
  let S := Finset.univ.image (linearForm (p := p))
  refine ⟨S, ?_, ?_⟩
  · have heq : MvPolynomial.map (Int.castRingHom (ZMod p)) (det M) =
        MvPolynomial.map (Int.castRingHom (ZMod p)) (∏ s ∈ S, s) := by
      unfold S
      rw [Finset.prod_image linearFormInjective.injOn, map_prod,
        Fintype.prod_sum_type, Fintype.prod_sum_type, Fintype.prod_prod_type,
        Fintype.prod_unique, hM, det_fin_three]
      simp only [linearForm, map_mul, map_add, map_sub, map_pow, map_C, map_X,
        Int.coe_castRingHom, Int.cast_natCast, ZMod.natCast_zmod_val,
        Fin.val_zero, Fin.val_one, show (2 : Fin 3).val = 2 from rfl, pow_zero, pow_one]
      exact (mooreProduct (C (σ := Fin 3) (R := ZMod p)) (X 0) (X 1) (X 2)).symm
    rw [hcong]
    intro n
    apply (ZMod.intCast_eq_intCast_iff _ _ p).mp
    simpa only [MvPolynomial.coeff_map, Int.coe_castRingHom] using
      congrArg (MvPolynomial.coeff n) heq
  · intro s hs
    obtain ⟨u, _, rfl⟩ := Finset.mem_image.mp hs
    exact linearFormShape u
