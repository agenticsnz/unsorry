import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

-- Half the determinant of the doubled Gram matrix, expressed in squared distances.
private def gramHalf {R : Type*} [CommRing R] (x y z u v w : R) : R :=
  let a := x + y - u
  let b := y + z - v
  let c := z + x - w
  4 * x * y * z + a * b * c - x * b ^ 2 - y * c ^ 2 - z * a ^ 2

private theorem planar_gram (o p q r : EuclideanSpace ℝ (Fin 2)) :
    gramHalf (dist p o ^ 2) (dist q o ^ 2) (dist r o ^ 2)
      (dist p q ^ 2) (dist q r ^ 2) (dist r p ^ 2) = 0 := by
  -- Translate the origin to o before expanding the determinant.
  let x := p - o
  let y := q - o
  let z := r - o
  have det (a b c : EuclideanSpace ℝ (Fin 2)) :
      gramHalf (‖a‖ ^ 2) (‖b‖ ^ 2) (‖c‖ ^ 2)
        (‖a - b‖ ^ 2) (‖b - c‖ ^ 2) (‖c - a‖ ^ 2) = 0 := by
    simp only [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two, Real.norm_eq_abs,
      sq_abs, PiLp.sub_apply, gramHalf]
    ring
  simpa only [x, y, z, dist_eq_norm, sub_sub_sub_cancel_right] using det x y z

private lemma odd_sq_mod_four (n : ℤ) (hn : Odd n) : (n : ZMod 4) ^ 2 = 1 := by
  obtain ⟨k, rfl⟩ := hn
  push_cast
  generalize (k : ZMod 4) = x
  revert x
  decide

theorem putnam_1993_b5 :
  ¬∃ p : Fin 4 → (EuclideanSpace ℝ (Fin 2)),
    ∀ i j, i ≠ j →
      (∃ n : ℤ, dist (p i) (p j) = n ∧ Odd n) := by
  rintro ⟨p, hp⟩
  obtain ⟨a, ha, oa⟩ := hp 1 0 (by decide)
  obtain ⟨b, hb, ob⟩ := hp 2 0 (by decide)
  obtain ⟨c, hc, oc⟩ := hp 3 0 (by decide)
  obtain ⟨d, hd, od⟩ := hp 1 2 (by decide)
  obtain ⟨e, he, oe⟩ := hp 2 3 (by decide)
  obtain ⟨f, hf, of'⟩ := hp 3 1 (by decide)
  have h := planar_gram (p 0) (p 1) (p 2) (p 3)
  rw [ha, hb, hc, hd, he, hf] at h
  have hz : gramHalf (a ^ 2) (b ^ 2) (c ^ 2) (d ^ 2) (e ^ 2) (f ^ 2) = 0 := by
    simp only [gramHalf] at h ⊢
    exact_mod_cast h
  -- All six squared lengths are 1 modulo 4, but the determinant expression is 2.
  have h4 := congrArg (fun t : ℤ => (t : ZMod 4)) hz
  simp only [gramHalf, Int.cast_sub, Int.cast_add, Int.cast_mul, Int.cast_ofNat,
    Int.cast_pow, Int.cast_zero, odd_sq_mod_four _ oa, odd_sq_mod_four _ ob,
    odd_sq_mod_four _ oc, odd_sq_mod_four _ od, odd_sq_mod_four _ oe,
    odd_sq_mod_four _ of'] at h4
  exact absurd h4 (by decide)
