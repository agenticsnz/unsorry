import Mathlib

section

open Nat Finset

private lemma block84 (k : ℕ) :
    ∃ d : ℕ, (5*k+1)*(5*k+2)*(5*k+3)*(5*k+4) = 2*d ∧ 2 ∣ d ∧ d ≡ 2 [MOD 5] := by
  have h (n : ℕ) : 2 ∣ n*(n+1) := by
    rcases (show 2 ∣ n ∨ 2 ∣ n+1 by omega) with h | h
    · exact dvd_mul_of_dvd_left h _
    · exact dvd_mul_of_dvd_right h _
  obtain ⟨u,hu⟩ := h (5*k+1)
  obtain ⟨v,hv⟩ := h (5*k+3)
  let d := 2 * (u*v)
  have he : (5*k+1)*(5*k+2)*(5*k+3)*(5*k+4) = 2*d := by
    rw [mul_assoc _ (5*k+3),hu,hv]
    dsimp [d]
    ring
  refine ⟨d,he,dvd_mul_right _ _,?_⟩
  have hc : 2*d ≡ 1*2*3*4 [MOD 5] := by
    rw [← he]
    have h' (i : ℕ) : 5*k+i ≡ i [MOD 5] := by unfold ModEq; omega
    exact (((h' 1).mul (h' 2)).mul (h' 3)).mul (h' 4)
  unfold ModEq at *
  omega

private lemma groups84 (m : ℕ) :
    ∃ r : ℕ, (5*m)! = 10^m * m ! * r ∧ r ≡ 2^m [MOD 5] ∧ (0 < m → 2 ∣ r) := by
  induction m with
  | zero => exact ⟨1, by simp, by simp [ModEq], by simp⟩
  | succ m ih =>
    obtain ⟨r,hr,hr',_⟩ := ih
    obtain ⟨d,hd,h₂,h₅⟩ := block84 m
    refine ⟨r*d,?_,by rw [pow_succ]; exact hr'.mul h₅,fun _ => dvd_mul_of_dvd_right h₂ _⟩
    rw [show 5*(m+1) = 5*m+5 by omega, factorial_succ, factorial_succ, factorial_succ,
      factorial_succ, factorial_succ,hr,pow_succ,factorial_succ]
    calc
      _ = (5*m+1)*(5*m+2)*(5*m+3)*(5*m+4) * ((5*m+5)*(10^m*m !*r)) := by ring
      _ = _ := by rw [hd]; ring

private lemma exp84 {m n : ℕ} (h : m ≡ n [MOD 4]) : 2^m ≡ 2^n [MOD 5] := by
  have hc (k : ℕ) : 2^k ≡ 2^(k%4) [MOD 5] := by
    calc
      _ = 2^(k%4) * (2^4)^(k/4) := by rw [← pow_mul, ← pow_add, Nat.mod_add_div]
      _ ≡ 2^(k%4) * 1^(k/4) [MOD 5] :=
        (ModEq.refl _).mul ((show 2^4 ≡ 1 [MOD 5] by decide).pow _)
      _ = _ := by simp
  exact (hc m).trans (by rw [show m%4=n%4 from h]; exact (hc n).symm)

private lemma sums84 (n : ℕ) (s : Finset ℕ) (hs : ∑ i ∈ s, i = n) :
    ∃ k u : ℕ, (∑ i ∈ s, 5^i)! = 10^k*u ∧ u ≡ 2^n [MOD 5] ∧
      (n = 0 → u = 1) ∧ (0 < n → 2 ∣ u) := by
  induction n using Nat.strong_induction_on generalizing s with
  | h n ih =>
    let t := s.erase 0
    let w := t.image (fun i => i-1)
    have ht (i : ℕ) (hi : i ∈ t) : 0 < i := Nat.pos_of_ne_zero (mem_erase.mp hi).1
    have hin : Set.InjOn (fun i : ℕ => i-1) (t : Set ℕ) := by
      intro i hi j hj h
      have := ht i hi
      have := ht j hj
      dsimp at h
      omega
    have hn : (∑ i ∈ w, i) + w.card = n := by
      dsimp only [w]
      rw [sum_image hin,Finset.card_image_of_injOn hin, ← hs]
      calc
        _ = ∑ i ∈ t, (i-1+1) := by simp [sum_add_distrib]
        _ = ∑ i ∈ t, i := sum_congr rfl (fun i hi => Nat.sub_add_cancel (ht i hi))
        _ = _ := by
          by_cases h0 : 0 ∈ s
          · simpa [t] using sum_erase_add _ (fun i : ℕ => i) h0
          · simp [t,erase_eq_of_notMem h0]
    let m := ∑ i ∈ w, 5^i
    have hm : 5*m = ∑ i ∈ t, 5^i := by
      dsimp only [m,w]
      rw [sum_image hin, Finset.mul_sum]
      apply sum_congr rfl
      intro i hi
      rw [← _root_.pow_succ',Nat.sub_add_cancel (ht i hi)]
    have hcases : (∑ i ∈ s, 5^i) = 5*m ∨ (∑ i ∈ s, 5^i) = 5*m+1 := by
      rw [hm]
      by_cases h0 : 0 ∈ s
      · right
        simpa [t] using (sum_erase_add _ (fun i : ℕ => 5^i) h0).symm
      · left
        simp [t,erase_eq_of_notMem h0]
    by_cases hw : w = ∅
    · have hm0 : m = 0 := by simp [m,hw]
      have hn0 : n = 0 := by simpa [hw] using hn.symm
      refine ⟨0,1,?_,by simp [hn0,ModEq],by simp,by simp [hn0]⟩
      rcases hcases with h | h <;> simp [h,hm0]
    have hw' := Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hw)
    have hm' : 0 < m := sum_pos (by intros; positivity) (nonempty_iff_ne_empty.mpr hw)
    have hc : m ≡ w.card [MOD 4] := by
      have h : m ≡ ∑ _i ∈ w, 1 [MOD 4] :=
        Nat.ModEq.sum (fun i _ => by simpa using (show 5 ≡ 1 [MOD 4] by decide).pow i)
      simpa using h
    obtain ⟨k,u,hku,hu,_,_⟩ := ih (∑ i ∈ w, i) (by omega) w rfl
    obtain ⟨r,hr,h₅,h₂⟩ := groups84 m
    have hfac : (5*m)! = 10^(m+k)*(u*r) := by
      change m ! = _ at hku
      rw [hr,hku,pow_add]
      ring
    have hmod : u*r ≡ 2^n [MOD 5] := by
      rw [← hn,pow_add]
      exact hu.mul (h₅.trans (exp84 hc))
    have he : 2 ∣ u*r := dvd_mul_of_dvd_right (h₂ hm') _
    rcases hcases with h | h
    · exact ⟨m+k,u*r,by rw [h,hfac],hmod,by omega,fun _ => he⟩
    refine ⟨m+k,(5*m+1)*(u*r),?_,?_,by omega,fun _ => dvd_mul_of_dvd_right he _⟩
    · rw [h,factorial_succ,hfac]
      ring
    · simpa using (show 5*m+1 ≡ 1 [MOD 5] by unfold ModEq; omega).mul hmod

private def g84 (s : ℕ) : ℕ :=
  if s = 0 then 1 else if s%4 = 0 then 6 else if s%4 = 1 then 2 else if s%4 = 2 then 4 else 8

private lemma last84 (n u : ℕ) (hu : u ≡ 2^n [MOD 5]) (h0 : n = 0 → u = 1)
    (h₂ : 0 < n → 2 ∣ u) : u % 10 = g84 n ∧ u % 10 ≠ 0 := by
  by_cases h : n = 0
  · simp [h0 h,h,g84]
  have hp := h₂ (by omega)
  have hc := hu.trans (exp84 (n := n%4) (by simp [ModEq]))
  unfold ModEq at hc
  simp only [g84, if_neg h]
  rcases (show n%4 = 0 ∨ n%4 = 1 ∨ n%4 = 2 ∨ n%4 = 3 by omega) with e|e|e|e <;>
    rw [e] at hc ⊢ <;> norm_num at hc ⊢ <;> omega

private lemma find84 (k u : ℕ) (hu : u%10 ≠ 0) :
    (digits 10 (10^k*u)).find? (fun d => d ≠ 0) = some (u%10) := by
  have hu' : 0 < u := by omega
  induction k with
  | zero =>
    rw [pow_zero,one_mul,digits_of_two_le_of_pos (by decide) hu']
    simp [hu]
  | succ k ih =>
    rw [pow_succ',mul_assoc,digits_base_mul (by decide) (by positivity)]
    simpa using ih

end

open Topology Filter Function Nat
abbrev putnam_1984_a6_solution : ℕ := 4

-- The original nested quantifier names the injection proof ha, used in the proof below.
set_option linter.unusedVariables false in
theorem putnam_1984_a6 (f : ℕ → ℕ)
    (hf : ∀ n, some (f n) = (Nat.digits 10 (n !)).find? (fun d ↦ d ≠ 0))
    (IsPeriodicFrom : ℕ → (ℕ → ℕ) → ℕ → Prop)
    (IsPeriodicFrom_def : ∀ x f p, IsPeriodicFrom x f p ↔ Periodic (f ∘ (· + x)) p)
    (P : ℕ → (ℕ → ℕ) → ℕ → Prop)
    (P_def : ∀ x g p, P x g p ↔ if p = 0 then (∀ q > 0, ¬ IsPeriodicFrom x g q) else
        IsLeast {q | 0 < q ∧ IsPeriodicFrom x g q} p) :
    ∃ g : ℕ → ℕ,
      (∀ᵉ (k > 0) (a : Fin k → ℕ) (ha : Injective a), f (∑ i, 5 ^ (a i)) = g (∑ i, a i)) ∧
      P 1 g putnam_1984_a6_solution := by
  refine ⟨g84,?_,?_⟩
  · intro k _ a ha
    let s := Finset.univ.image a
    have hs : ∑ i ∈ s, i = ∑ i, a i := Finset.sum_image ha.injOn
    obtain ⟨t,u,hf',hu,h0,h₂⟩ := sums84 _ s hs
    have hs' : ∑ i ∈ s, 5^i = ∑ i, 5^(a i) := Finset.sum_image ha.injOn
    rw [hs'] at hf'
    obtain ⟨he,hne⟩ := last84 _ u hu h0 h₂
    apply Option.some.inj
    rw [hf,hf',find84 _ _ hne,he]
  rw [P_def]
  simp only [putnam_1984_a6_solution,OfNat.ofNat_ne_zero,if_false]
  constructor
  · refine ⟨by decide,(IsPeriodicFrom_def _ _ _).mpr ?_⟩
    intro n
    simp only [Function.comp_apply, g84]
    split_ifs <;> omega
  · intro q hq
    obtain ⟨hp,ht⟩ := hq
    have h := (IsPeriodicFrom_def _ _ _).mp ht 0
    by_contra! h'
    interval_cases q <;> revert h <;> decide
