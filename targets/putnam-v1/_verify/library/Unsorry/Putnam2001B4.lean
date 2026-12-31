import Mathlib

section

private lemma diffCoprime {p q : ℤ} (h : IsCoprime p q) :
    Int.gcd (p * q) (p ^ 2 - q ^ 2) = 1 := by
  apply Int.isCoprime_iff_gcd_eq_one.mp
  apply IsCoprime.mul_left
  · have e : IsCoprime (-(q ^ 2)) p := h.symm.pow_left.neg_left
    simpa only [sq, sub_eq_add_neg] using (e.mul_add_left_left p).symm
  · have e : IsCoprime (p ^ 2) q := h.pow_left
    simpa only [sq, sub_eq_add_neg, mul_neg] using (e.add_mul_left_left (-q)).symm

private lemma diffLarge {p q : ℤ} (hp : p ≠ 0) (hq : 0 < q) (h : p ^ 2 - q ^ 2 ≠ 0) :
    1 < (p ^ 2 - q ^ 2).natAbs := by
  have hp' : 0 < |p| := abs_pos.mpr hp
  rcases lt_trichotomy |p| q with hlt | he | hgt
  · have h1 : |p| + 1 ≤ q := by omega
    have h2 : p ^ 2 - q ^ 2 < -1 := by nlinarith [sq_abs p]
    omega
  · exact False.elim (h (by nlinarith [sq_abs p]))
  · have h1 : q + 1 ≤ |p| := by omega
    have h2 : 1 < p ^ 2 - q ^ 2 := by nlinarith [sq_abs p]
    omega

private def fracSize (x : ℚ) : ℕ := x.num.natAbs * x.den

private lemma fracGrowth (x : ℚ) (hx : x ≠ 0) (hx' : x - 1 / x ≠ 0) :
    fracSize x < fracSize (x - 1 / x) := by
  let p := x.num
  let q : ℤ := x.den
  have hp : p ≠ 0 := Rat.num_ne_zero.mpr hx
  have hq : 0 < q := by unfold q; exact_mod_cast x.den_pos
  have hd := mul_ne_zero hp hq.ne'
  have he : x - 1 / x = Rat.divInt (p ^ 2 - q ^ 2) (p * q) := by
    have h : x = (p : ℚ) / (q : ℚ) := by simpa [p, q] using x.num_div_den.symm
    rw [Rat.divInt_eq_div, h]
    push_cast
    have hp' : (p : ℚ) ≠ 0 := by exact_mod_cast hp
    have hq' : (q : ℚ) ≠ 0 := by exact_mod_cast hq.ne'
    field_simp
  have hn : p ^ 2 - q ^ 2 ≠ 0 := by
    intro h
    rw [he, h, Rat.divInt_eq_div, Int.cast_zero, zero_div] at hx'
    exact hx' rfl
  have hg : Int.gcd (p * q) (p ^ 2 - q ^ 2) = 1 := diffCoprime x.isCoprime_num_den
  have hs : (p * q).sign.natAbs = 1 := by
    rcases lt_or_gt_of_ne hd with h | h
    · rw [Int.sign_eq_neg_one_of_neg h]; rfl
    · rw [Int.sign_eq_one_of_pos h]; rfl
  have hden : (p * q).natAbs = fracSize x := by simp [p, q, fracSize, Int.natAbs_mul]
  rw [he]
  unfold fracSize
  rw [Rat.num_divInt, Rat.den_divInt, if_neg hd, hg, Nat.cast_one, Int.ediv_one, Nat.div_one,
    Int.natAbs_mul, hs, one_mul, hden]
  exact lt_mul_of_one_lt_left (show 0 < fracSize x by
    rw [← hden]
    exact Int.natAbs_pos.mpr hd) (diffLarge hp hq hn)

end

open Topology Filter Polynomial Set
abbrev putnam_2001_b4_solution : Prop := True

theorem putnam_2001_b4 (S : Set ℚ)
(hS : S = univ \ {-1, 0, 1})
(f : S → S)
(hf : ∀ x : S, f x = x - 1 / (x : ℚ))
: ⋂ n ∈ Ici 1, f^[n] '' univ = ∅ ↔ putnam_2001_b4_solution := by
  refine iff_true_intro ?_
  have growth (x : S) : fracSize x < fracSize (f x) := by
    have hx (z : S) : (z : ℚ) ≠ 0 := by
      have h := hS.subset z.property
      exact fun hz => h.2 (by simp [hz])
    have hfx := hx (f x)
    rw [hf] at hfx ⊢
    exact fracGrowth x (hx x) hfx
  have bound (n : ℕ) (x : S) : n ≤ fracSize (f^[n] x) := by
    induction n with
    | zero => exact Nat.zero_le _
    | succ n ih =>
      rw [Function.iterate_succ_apply']
      exact Nat.succ_le_of_lt (ih.trans_lt (growth _))
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro x hx
  obtain ⟨y, _, he⟩ := Set.mem_iInter₂.mp hx (fracSize x + 1) (Nat.succ_pos _)
  have h := bound (fracSize x + 1) y
  rw [he] at h
  exact Nat.not_succ_le_self _ h
