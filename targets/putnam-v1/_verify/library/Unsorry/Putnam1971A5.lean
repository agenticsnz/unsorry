import Mathlib

section

private lemma coinCard (a b : ℤ) (ha : 1 < a) (hb : 1 < b) (cop : IsCoprime a b) :
    2 * ({s : ℕ | ¬∃ m n : ℕ, m*a+n*b = s}.ncard : ℤ) = (a-1)*(b-1) := by
  classical
  let R (x : ℤ) := ∃ m n : ℕ, m*a+n*b = x
  let F := a*b-a-b
  have hf : 0 ≤ F := by unfold F; nlinarith [show 2 ≤ a from ha,show 2 ≤ b from hb]
  have no : ¬R F := by
    rintro ⟨i,j,h⟩
    unfold F at h
    have d : a ∣ ((j:ℤ)+1)*b := ⟨b-1-i,by linarith⟩
    have lo := Int.le_of_dvd (by omega : (0:ℤ) < j+1) (cop.dvd_of_dvd_mul_right d)
    nlinarith
  have reflect (s : ℤ) : R (F-s) ↔ ¬R s := by
    constructor
    · rintro ⟨m,n,h⟩ ⟨u,v,g⟩
      exact no ⟨m+u,n+v,by push_cast; linarith⟩
    · intro h
      obtain ⟨x,y,e⟩ := cop
      let m := (x*s)%b
      let n := y*s+(x*s/b)*a
      have mb : m < b := Int.emod_lt_of_pos _ (by omega)
      have mp : 0 ≤ m := Int.emod_nonneg _ (by omega)
      have eq : m*a+n*b = s := by
        unfold m n
        linear_combination s * e + a * Int.emod_add_mul_ediv (x*s) b
      have neg : n < 0 := by
        by_contra! hn
        exact h ⟨m.toNat,n.toNat,by rw [Int.toNat_of_nonneg mp,Int.toNat_of_nonneg hn,eq]⟩
      refine ⟨(b-1-m).toNat,(-1-n).toNat,?_⟩
      rw [Int.toNat_of_nonneg (by omega),Int.toNat_of_nonneg (by omega)]
      unfold F
      linarith
  -- Reflection across the last gap exchanges gaps with represented values.
  let I := Finset.range (F.toNat+1)
  let U := I.filter fun s : ℕ => R s
  let W := I.filter fun s : ℕ => ¬ R s
  have gap : {s : ℕ | ¬R s} = (W:Set ℕ) := by
    ext s
    simp only [Set.mem_setOf_eq,Finset.mem_coe,W,I,Finset.mem_filter,Finset.mem_range]
    refine ⟨fun h => ⟨?_,h⟩,And.right⟩
    obtain ⟨i,j,e⟩ := (reflect s).mpr h
    have : 0 ≤ (i:ℤ)*a + (j:ℤ)*b := by positivity
    omega
  have eq (s : ℕ) (hs : s ∈ I) : R ↑(F.toNat-s) ↔ ¬R s := by
    rw [Nat.cast_sub (by unfold I at hs; exact Nat.le_of_lt_succ (Finset.mem_range.mp hs)),
      Int.toNat_of_nonneg hf, reflect]
  have card : W.card = U.card := by
    refine Finset.card_bij (fun s _ => F.toNat - s) ?_ ?_ ?_
    · intro s hs
      obtain ⟨g,h⟩ := Finset.mem_filter.mp hs
      exact Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.sub_le _ _)), (eq s g).mpr h⟩
    · intro s hs t ht e
      change F.toNat-s = F.toNat-t at e
      have p : s < F.toNat+1 := Finset.mem_range.mp (Finset.mem_filter.mp hs).1
      have q : t < F.toNat+1 := Finset.mem_range.mp (Finset.mem_filter.mp ht).1
      omega
    · intro s hs
      obtain ⟨g,h⟩ := Finset.mem_filter.mp hs
      have p : s < F.toNat+1 := Finset.mem_range.mp g
      exact ⟨F.toNat-s,Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.sub_le _ _)),
        fun e => (eq s g).mp e h⟩,Nat.sub_sub_self (Nat.le_of_lt_succ p)⟩
  have total : U.card + W.card = F.toNat + 1 :=
    (Finset.card_filter_add_card_filter_not (s := I) (fun s : ℕ => R s)).trans (Finset.card_range _)
  change 2 * ({s : ℕ | ¬R s}.ncard : ℤ) = _
  rw [gap,Set.ncard_coe_finset,show (a-1)*(b-1)=F+1 by unfold F; ring]
  omega

end

open Set MvPolynomial
abbrev putnam_1971_a5_solution : ℤ × ℤ := (11, 8)

theorem putnam_1971_a5 (a b : ℤ)
    (hab : a > 0 ∧ b > 0 ∧ a > b)
    (pab : ℤ → ℤ → Prop)
    (hpab : ∀ x y, pab x y ↔
      {s : ℕ | ¬∃ m n : ℕ, m*x + n*y = s}.ncard = 35 ∧
      ¬∃ m n : ℕ, m*x + n*y = 58) :
    pab a b ↔ a = putnam_1971_a5_solution.1 ∧ b = putnam_1971_a5_solution.2 := by
  rw [hpab]
  change _ ↔ a = 11 ∧ b = 8
  obtain ⟨ha,hb,gt⟩ := hab
  constructor
  · rintro ⟨size,miss⟩
    have hb' : 1 < b := by
      by_contra! h
      exact miss ⟨0,58,by rw [show b = 1 by omega]; norm_num⟩
    have cop : IsCoprime a b := by
      obtain ⟨k,hk⟩ := (Set.finite_of_ncard_ne_zero (show
        {s : ℕ | ¬∃ m n : ℕ, m*a+n*b = s}.ncard ≠ 0 by omega)).bddAbove
      have all (s : ℕ) (h : k < s) : ∃ m n : ℕ, m*a+n*b = s := by
        by_contra g
        exact h.not_ge (hk (show s ∈ {z : ℕ | ¬∃ m n : ℕ, m*a+n*b = z} from g))
      obtain ⟨u,v,e⟩ := all (k+1) (by omega)
      obtain ⟨w,z,d⟩ := all (k+2) (by omega)
      push_cast at e d
      exact ⟨(w:ℤ)-u,(z:ℤ)-v,by linarith⟩
    have h := coinCard a b (by omega) hb' cop
    rw [size] at h
    norm_num at h
    have ht : b ≤ 9 := by nlinarith
    have cases : (a=71 ∧ b=2) ∨ (a=36 ∧ b=3) ∨ (a=15 ∧ b=6) ∨ (a=11 ∧ b=8) := by
      interval_cases b <;> norm_num at h ⊢ <;> omega
    obtain ⟨x,y,eq⟩ := cop
    rcases cases with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|done
    · exact (miss ⟨0,29,by norm_num⟩).elim
    · omega
    · omega
    · exact done
  · rintro ⟨rfl,rfl⟩
    have cop : IsCoprime (11:ℤ) 8 := ⟨3,-4,by norm_num⟩
    have h := coinCard 11 8 (by decide) (by decide) cop
    constructor
    · omega
    · rintro ⟨m,n,e⟩
      omega
