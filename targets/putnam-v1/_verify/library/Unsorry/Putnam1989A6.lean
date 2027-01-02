import Mathlib

section

open Nat PowerSeries

private def pairs89 (l : List ℕ) : Prop :=
  ∀ i j : ℕ, i < j → j < l.length → l[i]? = some 1 → l[j]? = some 1 →
    (∀ k : ℕ, i < k → k < j → l[k]? = some 0) → Even (j-i-1)

private def first89 (l : List ℕ) : Prop :=
  ∀ j : ℕ, j < l.length → l[j]? = some 1 →
    (∀ k : ℕ, k < j → l[k]? = some 0) → Even j

private lemma cons89 (a : ℕ) (l : List ℕ) :
    pairs89 (a::l) ↔ pairs89 l ∧ (a = 1 → first89 l) := by
  constructor
  · intro h
    constructor
    · intro i j hij hj hi hj' hz
      rw [show j-i-1 = j+1-(i+1)-1 by omega]
      apply h (i+1) (j+1) (by omega) (by simp [hj]) (by simpa using hi) (by simpa using hj')
      rintro (_|k) hk hk'
      · omega
      simpa using hz k (by omega) (by omega)
    · rintro rfl j hj hj' hz
      simpa using h 0 (j+1) (by omega) (by simp [hj]) rfl (by simpa using hj') (by
        rintro (_|k) hk hk'
        · omega
        simpa using hz k (by omega))
  · rintro ⟨h,h'⟩ i (_|j) hij hj hi hj' hz
    · omega
    simp only [List.length_cons, Nat.succ_lt_succ_iff] at hj
    cases i with
    | zero =>
      simpa using h' (by simpa using hi) j hj (by simpa using hj') (fun k hk => by
        simpa using hz (k+1) (by omega) (by omega))
    | succ i =>
      simpa using h i j (by omega) hj (by simpa using hi) (by simpa using hj')
        (fun k hk hk' => by simpa using hz (k+1) (by omega) (by omega))

private lemma run89 (l : List ℕ) : first89 (0::0::l) ↔ first89 l := by
  constructor
  · intro h j hj hj' hz
    have hh := h (j+2) (by simpa using hj) (by simpa using hj') (by
      rintro (_|(_|k)) hk
      · rfl
      · rfl
      simpa using hz k (by omega))
    rw [Nat.even_iff] at hh ⊢
    omega
  · rintro h (_|(_|j)) hj hj' hz
    · simp at hj'
    · simp at hj'
    suffices Even j by exact this.add even_two
    apply h j (by simpa using hj) (by simpa using hj')
    intro k hk
    simpa using hz (k+2) (by omega)

private lemma one89 (l : List ℕ) : first89 (1::l) := by
  rintro (_|j) _ _ hz
  · simp
  have h := hz 0 (by omega)
  simp at h

private lemma bad89 (l : List ℕ) : ¬ first89 (0::1::l) := by
  intro h
  have ht := h 1 (by simp) rfl (by intro k hk; interval_cases k; rfl)
  simp at ht

private lemma equiv89 (l : List ℕ) :
    (∀ i j : Fin l.length, i < j → l.get i = 1 → l.get j = 1 →
      (∀ k, i < k → k < j → l.get k = 0) → Even (j.val-i.val-1)) ↔ pairs89 l := by
  constructor
  · intro h i j hij hj hi hj' hz
    have hi' : i < l.length := lt_trans hij hj
    apply h ⟨i,hi'⟩ ⟨j,hj⟩ hij (by simpa [List.getElem?_eq_getElem hi'] using hi)
      (by simpa [List.getElem?_eq_getElem hj] using hj')
    intro k hk hk'
    simpa [List.getElem?_eq_getElem k.isLt] using hz k hk hk'
  · intro h i j hij hi hj hz
    apply h i j hij j.isLt (by simp [← List.get_eq_getElem, hi])
      (by simp [← List.get_eq_getElem, hj])
    intro k hk hk'
    have he : k < l.length := lt_trans hk' j.isLt
    rw [List.getElem?_eq_getElem he]
    exact congrArg some (hz ⟨k,he⟩ hk hk')

private lemma square89 {F : Type*} [Field F] [Fintype F] (hc : Fintype.card F = 2)
    (f : PowerSeries F) : f ^ 2 = expand 2 (by decide) f := by
  haveI : CharP F 2 := charP_of_card_eq_prime hc
  have hf : frobenius F 2 = RingHom.id F := by
    ext x
    change x ^ 2 = x
    simpa only [hc] using FiniteField.pow_card x
  have he : PowerSeries.map (frobenius F 2) (expand 2 (by decide) f) = f ^ 2 :=
    MvPowerSeries.map_frobenius_expand 2 (by decide)
  rw [hf,PowerSeries.map_id] at he
  exact he.symm

end

open Nat
set_option synthInstance.maxSize 127

theorem putnam_1989_a6 (F : Type*) [Field F] [Fintype F]
(hF : Fintype.card F = 2)
(α : PowerSeries F)
(hα : ∀ n : ℕ, let bin := [1] ++ (digits 2 n) ++ [1]; PowerSeries.coeff n α = ite (∀ i j : Fin bin.length, i < j → bin.get i = 1 → bin.get j = 1 → (∀ k, i < k → k < j → bin.get k = 0) → Even ((j : ℕ) - (i : ℕ) - 1)) 1 0)
: (α ^ 3 + PowerSeries.X * α + 1 = 0) := by
  classical
  haveI : CharP F 2 := charP_of_card_eq_prime hF
  have ha (n : ℕ) : PowerSeries.coeff n α =
      if pairs89 (1 :: (digits 2 n ++ [1])) then 1 else 0 := by
    rw [hα]
    dsimp only
    split_ifs with h h' h'
    · rfl
    · exact (h' ((equiv89 _).mp h)).elim
    · exact (h ((equiv89 _).mpr h')).elim
    · rfl
  have h0 : PowerSeries.coeff 0 α = 1 := by
    rw [ha, if_pos]
    simp only [digits_zero,List.nil_append,pairs89,List.length_cons,List.length_nil]
    intro i j hij hj _ _ _
    rw [Nat.even_iff]
    omega
  have hne : α ≠ 0 := by
    intro h
    simp [h] at h0
  have ho (m : ℕ) : PowerSeries.coeff (2*m+1) α = PowerSeries.coeff m α := by
    rw [ha,ha,add_comm,digits_add 2 one_lt_two 1 m (by decide) (by simp)]
    simp only [List.cons_append,cons89,one89,implies_true,and_true]
  have he (m : ℕ) : PowerSeries.coeff (2*m) α = PowerSeries.coeff m (α^2) := by
    rw [square89 hF]
    obtain ⟨q,rfl|rfl⟩ : ∃ q, m = 2*q ∨ m = 2*q+1 := ⟨m/2,by omega⟩
    · rw [PowerSeries.coeff_expand_mul]
      by_cases hq : q = 0
      · simp [hq]
      rw [ha,ha,digits_base_mul one_lt_two (by omega),digits_base_mul one_lt_two (by omega)]
      simp [cons89,run89]
    · rw [PowerSeries.coeff_expand_of_not_dvd _ _ _ (by omega),ha,
        digits_base_mul one_lt_two (by omega),add_comm (2*q),
        digits_add 2 one_lt_two 1 q (by decide) (by simp)]
      simp [cons89,bad89]
  have hr : α = PowerSeries.X * α^2 + (α^2)^2 := by
    ext n
    rw [map_add,square89 hF (α^2)]
    obtain ⟨q,rfl|rfl⟩ : ∃ q, n = 2*q ∨ n = 2*q+1 := ⟨n/2,by omega⟩
    · rw [PowerSeries.coeff_expand_mul,he]
      cases q with
      | zero => simp
      | succ k =>
        rw [show 2*(k+1) = 2*k+1+1 by omega, PowerSeries.coeff_succ_X_mul,
          square89 hF α, PowerSeries.coeff_expand_of_not_dvd (m := 2*k+1) _ _ _ (by omega),zero_add]
    · rw [PowerSeries.coeff_expand_of_not_dvd _ _ _ (by omega),add_zero,ho,
        PowerSeries.coeff_succ_X_mul,square89 hF α,PowerSeries.coeff_expand_mul]
  apply mul_left_cancel₀ hne
  rw [mul_zero]
  calc
    _ = (PowerSeries.X * α^2 + (α^2)^2) + α := by ring
    _ = 0 := by
      rw [← hr]
      ext n
      rw [map_add,map_zero,CharTwo.add_self_eq_zero]
