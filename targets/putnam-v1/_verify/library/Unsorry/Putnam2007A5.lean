import Mathlib

open Set Nat

theorem putnam_2007_a5 (G : Type*) [Group G] [Fintype G]
(p n : ℕ)
(hp : Nat.Prime p)
(hn : n = {g : G | orderOf g = p}.encard)
: n = 0 ∨ p ∣ (n + 1) := by
  classical
  by_cases hz : n = 0
  · exact Or.inl hz
  right
  letI : Fact p.Prime := ⟨hp⟩
  have hd : p ∣ Fintype.card G := by
    have hne : {g : G | orderOf g = p}.Nonempty := by
      by_contra he
      rw [Set.not_nonempty_iff_eq_empty.mp he, Set.encard_empty] at hn
      exact hz (by exact_mod_cast hn)
    obtain ⟨g, hg⟩ := hne
    rw [← show orderOf g = p from hg]
    exact orderOf_dvd_card (x := g)
  -- Rotate product-one tuples. Every nontrivial orbit has size p.
  let rot : Function.End (Equiv.Perm.vectorsProdEqOne G p) :=
    fun v => Equiv.Perm.VectorsProdEqOne.rotate v 1
  have hpow : ∀ k v, (rot ^ k) v = Equiv.Perm.VectorsProdEqOne.rotate v k := by
    intro k v
    induction k with
    | zero =>
      rw [pow_zero, Equiv.Perm.VectorsProdEqOne.rotate_zero]
      rfl
    | succ k ih =>
      rw [_root_.pow_succ']
      change rot ((rot ^ k) v) = _
      rw [ih]
      exact Equiv.Perm.VectorsProdEqOne.rotate_rotate v k 1
  have hrot : rot ^ p ^ 1 = 1 := by
    funext v
    rw [pow_one, hpow, Equiv.Perm.VectorsProdEqOne.rotate_length]
    rfl
  have hfix : p ∣ Fintype.card (Function.fixedPoints rot) := by
    apply Nat.modEq_zero_iff_dvd.mp
    refine (Equiv.Perm.card_fixedPoints_modEq hrot).symm.trans ?_
    rw [Nat.modEq_zero_iff_dvd, Equiv.Perm.VectorsProdEqOne.card]
    exact dvd_pow hd (by have := hp.one_lt; omega)
  -- The fixed tuples are constant, with entry a p-th root of unity.
  let roots : Set G := {g | g ^ p = 1}
  let constTuple : roots → Function.fixedPoints rot := fun g =>
    ⟨⟨List.Vector.replicate p g.val, (List.prod_replicate p g.val).trans g.property⟩,
      Subtype.ext (Subtype.ext (List.rotate_replicate g.val p 1))⟩
  have hb : Function.Bijective constTuple := by
    constructor
    · intro g h e
      exact Subtype.ext (List.replicate_right_injective hp.ne_zero
        (Subtype.ext_iff.mp (Subtype.ext_iff.mp (Subtype.ext_iff.mp e))))
    · intro v
      obtain ⟨g, hg⟩ := List.rotate_one_eq_self_iff_eq_replicate.mp
        (Subtype.ext_iff.mp (Subtype.ext_iff.mp v.property))
      rw [v.val.val.property] at hg
      have hgp : g ^ p = 1 := by
        rw [← List.prod_replicate, ← hg]
        exact v.val.property
      exact ⟨⟨g, hgp⟩, Subtype.ext (Subtype.ext (Subtype.ext hg.symm))⟩
  have hr : roots = insert 1 {g : G | orderOf g = p} := by
    ext g
    change g ^ p = 1 ↔ g = 1 ∨ orderOf g = p
    constructor
    · intro h
      exact or_iff_not_imp_left.mpr (orderOf_eq_prime h)
    · rintro (rfl | h)
      · exact one_pow _
      · rw [← h, pow_orderOf_eq_one]
  have hc : Fintype.card roots = n + 1 := by
    apply Nat.cast_injective (R := ℕ∞)
    rw [Set.coe_fintypeCard, hr, Set.encard_insert_of_notMem, Nat.cast_add, hn, Nat.cast_one]
    simp [hp.ne_one.symm]
  rw [← hc, Fintype.card_congr (Equiv.ofBijective constTuple hb)]
  exact hfix
