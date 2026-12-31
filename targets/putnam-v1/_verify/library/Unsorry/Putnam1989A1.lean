import Mathlib

abbrev putnam_1989_a1_solution : ℕ∞ := 1

theorem putnam_1989_a1 (pdigalt : List ℕ → Prop)
    (hpdigalt : ∀ l, pdigalt l ↔ Odd l.length ∧ (∀ i, l.get i = if Even (i : ℕ) then 1 else 0)) :
    {p : ℕ | p.Prime ∧ pdigalt (Nat.digits 10 p)}.encard = putnam_1989_a1_solution := by
  have digits (k : ℕ) (l : List ℕ) (len : l.length = 2*k+1)
      (alt : ∀ i, l.get i = if Even (i : ℕ) then 1 else 0) :
      99 * Nat.ofDigits 10 l + 1 = 100^(k+1) := by
    induction k generalizing l with
    | zero =>
      match l with
      | [] => simp at len
      | [a] =>
        have ha : a = 1 := by simpa using alt ⟨0,by simp⟩
        simp [ha]
      | _::_::_ => simp at len
    | succ k ih =>
      match l with
      | [] => simp at len
      | [_] => simp at len
      | a::b::l =>
        have ha : a = 1 := by simpa using alt ⟨0,by simp⟩
        have hb : b = 0 := by simpa using alt ⟨1,by simp⟩
        have ht (i : Fin l.length) : l.get i = if Even (i : ℕ) then 1 else 0 := by
          simpa [List.get_eq_getElem, Nat.even_add] using
            alt ⟨i.val+2,by simp⟩
        have h := ih l (by simp only [List.length_cons] at len; omega) ht
        rw [ha,hb,Nat.ofDigits_cons,Nat.ofDigits_cons,pow_succ _ (k+1),← h]
        ring
  have only (p : ℕ) (hp : p.Prime) (ha : pdigalt (Nat.digits 10 p)) : p = 101 := by
    obtain ⟨⟨k,hk⟩,ht⟩ := (hpdigalt _).mp ha
    have eq := digits k _ hk ht
    rw [Nat.ofDigits_digits] at eq
    -- For at least three ones both factors of the difference of squares are too small.
    by_cases small : k < 2
    · interval_cases k <;> norm_num at eq <;> have := hp.two_le <;> omega
    let t : ℕ := 10^(k+1)
    have big : 1000 ≤ t :=
      Nat.pow_le_pow_right (by decide : 0 < 10) (show 3 ≤ k+1 by omega)
    have sq : t^2 = 99*p+1 := by
      unfold t
      rw [← pow_mul, mul_comm (k+1) 2, pow_mul,eq]
      rfl
    have upper : t+1 < p := by nlinarith
    have fact : (t-1)*(t+1) = 99*p := by
      have h : t-1+1 = t := Nat.sub_add_cancel (by omega)
      nlinarith
    have hdiv : p ∣ (t-1)*(t+1) := fact.symm ▸ dvd_mul_left _ _
    rcases hp.dvd_mul.mp hdiv with h | h
    · have := Nat.le_of_dvd (by omega : 0 < t-1) h
      omega
    · have := Nat.le_of_dvd (by omega : 0 < t+1) h
      omega
  have he : {p : ℕ | p.Prime ∧ pdigalt (Nat.digits 10 p)} = {101} := by
    ext p
    constructor
    · exact fun h => only p h.1 h.2
    · intro h
      rw [Set.mem_singleton_iff] at h
      subst p
      refine ⟨by norm_num, (hpdigalt _).mpr ?_⟩
      rw [show Nat.digits 10 101 = [1,0,1] by
        rw [Nat.digits_eq_cons_digits_div (by decide) (by decide),
          Nat.digits_eq_cons_digits_div (by decide) (by decide),
          Nat.digits_of_lt 10 _ (by decide) (by decide)]]
      exact ⟨⟨1,rfl⟩,by decide⟩
  rw [he, Set.encard_singleton]
