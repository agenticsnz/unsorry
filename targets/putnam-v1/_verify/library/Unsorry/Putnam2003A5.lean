import Mathlib

section

open scoped Classical

open Finset

private def steps {L : ℕ} (y : Fin L → ℤ) (i : ℕ) := if h : i < L then y ⟨i, h⟩ else 0

private def heightAt (p : ℕ → ℤ) (t : ℕ) := ∑ i ∈ range t, p i

private lemma heightStep (p : ℕ → ℤ) (k : ℕ) :
    heightAt p (k + 1) = heightAt p k + p k := sum_range_succ _ _

private lemma heightCongr {p q : ℕ → ℤ} {t : ℕ} (h : ∀ i < t, p i = q i) :
    heightAt p t = heightAt q t :=
  sum_congr rfl fun i hi => h i (mem_range.mp hi)

private def balanced {L : ℕ} (y : Fin L → ℤ) : Prop :=
  Set.range y ⊆ {-1, 1} ∧ ∑ k, y k = 0 ∧ ∀ j, ∑ k, (if k ≤ j then y k else 0) ≥ 0

private def allowed {L : ℕ} (y : Fin L → ℤ) : Prop :=
  ¬∃ i j, i < j ∧ y i = 1 ∧ (∀ k ∈ Set.Ioc i j, y k = -1) ∧
    Even (j.val - i.val) ∧ ∑ k, (if k ≤ j then y k else 0) = 0

private lemma heightFin {L : ℕ} (p : ℕ → ℤ) (j : Fin L) :
    (∑ k : Fin L, if k ≤ j then p k.val else 0) = heightAt p (j.val + 1) := by
  have he : (range L).filter (fun i => i ≤ j.val) = range (j.val + 1) := by
    ext i
    simp only [mem_filter, mem_range]
    omega
  change (∑ k : Fin L, if k.val ≤ j.val then p k.val else 0) = _
  rw [Fin.sum_univ_eq_sum_range (fun i => if i ≤ j.val then p i else 0), ← sum_filter, he]
  rfl

private lemma nonnegative {L : ℕ} {y : Fin L → ℤ} (hy : balanced y) (k : ℕ) (hk : k ≤ L) :
    0 ≤ heightAt (steps y) k := by
  cases k with
  | zero => simp [heightAt]
  | succ i =>
    rw [← heightFin (steps y) (⟨i, hk⟩ : Fin L)]
    simpa [steps] using hy.2.2 ⟨i, hk⟩

-- Index each return by the number of steps taken.
private def badEnd (p : ℕ → ℤ) (t : ℕ) : Prop :=
  ∃ i j : ℕ, t = j + 1 ∧ i < j ∧ p i = 1 ∧
    (∀ k, i < k → k ≤ j → p k = -1) ∧ Even (j - i) ∧ heightAt p t = 0

private def wrap (p : ℕ → ℤ) (d : ℕ) : ℕ → ℤ
  | 0 => 1
  | i + 1 => if i < d then p i else if i = d then -1 else p (i - 1)

private lemma wrapBefore (p : ℕ → ℤ) {i d : ℕ} (h : i < d) : wrap p d (i + 1) = p i := by
  simp [wrap, h]

private lemma wrapAfter (p : ℕ → ℤ) {i d : ℕ} (h : d ≤ i) : wrap p d (i + 2) = p i := by
  rw [wrap, if_neg (by omega), if_neg (by omega), Nat.add_sub_cancel]

private lemma heightBefore (p : ℕ → ℤ) {k d : ℕ} (h : k ≤ d) :
    heightAt (wrap p d) (k + 1) = 1 + heightAt p k := by
  induction k with
  | zero => simp [heightAt, wrap]
  | succ k ih =>
    rw [heightStep _ (k + 1), ih (by omega), wrapBefore p h, heightStep]
    ring

private lemma heightAfter (p : ℕ → ℤ) {k d : ℕ} (h : d ≤ k) :
    heightAt (wrap p d) (k + 2) = heightAt p k := by
  induction k, h using Nat.le_induction with
  | base =>
    rw [heightStep _ (d + 1), heightBefore p le_rfl]
    simp [wrap]
  | succ j hj ih =>
    rw [heightStep _ (j + 2), ih, wrapAfter p hj, heightStep]

private lemma firstHeight {L : ℕ} {y : Fin L → ℤ} (hy : balanced y) {d : ℕ} (hd : d ≤ L)
    {t : ℕ} (ht : t < d + 2) (ht₀ : 0 < t) : 0 < heightAt (wrap (steps y) d) t := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero ht₀.ne'
  rw [heightBefore _ (show k ≤ d by omega)]
  exact add_pos_of_pos_of_nonneg zero_lt_one (nonnegative hy k (by omega))

private lemma wrapBalanced {L : ℕ} {y : Fin L → ℤ} (hy : balanced y) {d : ℕ} (hd : d ≤ L) :
    balanced (fun i : Fin (L + 2) => wrap (steps y) d i.val) := by
  have values (i : ℕ) (hi : i < L) : steps y i ∈ ({-1, 1} : Set ℤ) := by
    rw [steps, dif_pos hi]
    exact hy.1 ⟨_, rfl⟩
  refine ⟨?_, ?_, ?_⟩
  · rintro _ ⟨⟨i, hi⟩, rfl⟩
    change wrap (steps y) d i ∈ _
    cases i with
    | zero => simp [wrap]
    | succ i =>
      rw [wrap]
      split_ifs with h e
      · exact values i (by omega)
      · simp
      · exact values (i - 1) (by omega)
  · rw [Fin.sum_univ_eq_sum_range]
    change heightAt _ (L + 2) = 0
    rw [heightAfter _ hd]
    exact (Finset.sum_fin_eq_sum_range y).symm.trans hy.2.1
  · intro j
    rw [heightFin]
    by_cases h : j.val + 1 < d + 2
    · exact (firstHeight hy hd h (by omega)).le
    · have e : j.val + 1 = (j.val - 1) + 2 := by omega
      rw [e, heightAfter _ (show d ≤ j.val - 1 by omega)]
      exact nonnegative hy _ (by omega)

private lemma atCut {p : ℕ → ℤ} {d : ℕ} (hd : d = 0 ∨ badEnd p d) :
    heightAt p d = 0 := by
  rcases hd with rfl | ⟨_, _, _, _, _, _, _, h⟩
  · simp [heightAt]
  · exact h

private lemma oddFirst {p : ℕ → ℤ} {d : ℕ} (hd : d = 0 ∨ badEnd p d) :
    ¬badEnd (wrap p d) (d + 2) := by
  rintro ⟨i, j, hj, hij, hi, hdown, he, _⟩
  rw [Nat.even_iff] at he
  rcases hd with rfl | ⟨l, r, hr, hl, hu, hfall, hpar, _⟩
  · omega
  have heq : i = l + 1 := by
    rcases lt_trichotomy i (l + 1) with e | e | e
    · have h := hdown (l + 1) e (by omega)
      rw [wrapBefore _ (by omega : l < d), hu] at h
      omega
    · exact e
    · have h : wrap p d i = -1 := by
        by_cases hh : i = d + 1
        · rw [hh]
          simp [wrap]
        · rw [show i = i - 1 + 1 by omega, wrapBefore _ (by omega : i - 1 < d)]
          exact hfall _ (by omega) (by omega)
      omega
  rw [Nat.even_iff] at hpar
  omega

-- Lift the prefix through the last forbidden return, leaving the suffix unchanged.
private noncomputable def cutAt {L : ℕ} (y : Fin L → ℤ) :=
  Nat.findGreatest (fun d => d = 0 ∨ badEnd (steps y) d) L

private lemma cutBound {L : ℕ} (y : Fin L → ℤ) : cutAt y ≤ L := Nat.findGreatest_le _

private lemma cutSpec {L : ℕ} (y : Fin L → ℤ) :
    cutAt y = 0 ∨ badEnd (steps y) (cutAt y) :=
  Nat.findGreatest_spec (P := fun d => d = 0 ∨ badEnd (steps y) d)
    (Nat.zero_le L) (Or.inl rfl)

private noncomputable def encodeWalk {L : ℕ} (y : Fin L → ℤ) (i : Fin (L + 2)) : ℤ :=
  wrap (steps y) (cutAt y) i.val

private lemma wrapAllowed {L : ℕ} {y : Fin L → ℤ} (hy : balanced y) :
    allowed (encodeWalk y) := by
  let p := steps y
  let d := cutAt y
  have hd : d ≤ L := cutBound y
  have hcut : d = 0 ∨ badEnd p d := cutSpec y
  have hz := atCut hcut
  rintro ⟨i, j, hij, hi, hdown, heven, hsum⟩
  have hi' : wrap p d i.val = 1 := hi
  have hfall (k : ℕ) (hl : i.val < k) (hr : k ≤ j.val) : wrap p d k = -1 :=
    hdown ⟨k, by omega⟩ ⟨hl, hr⟩
  have hzero : heightAt (wrap p d) (j.val + 1) = 0 :=
    (heightFin (wrap p d) j).symm.trans hsum
  rcases lt_trichotomy (j.val + 1) (d + 2) with h | h | h
  · exact (firstHeight hy hd h (by omega)).ne' hzero
  · apply oddFirst hcut
    exact ⟨i.val, j.val, h.symm, hij, hi', hfall, heven, h ▸ hzero⟩
  · have hstart : d + 2 ≤ i.val := by
      by_contra h'
      have he := hfall (d + 2) (by omega) (by omega)
      rw [wrapAfter _ le_rfl] at he
      have hpos : 0 ≤ heightAt p (d + 1) := nonnegative hy _ (by omega)
      rw [heightStep, hz, he] at hpos
      omega
    have hone : p (i.val - 2) = 1 := by
      rw [← wrapAfter p (show d ≤ i.val - 2 by omega), Nat.sub_add_cancel (by omega)]
      exact hi'
    have hlast : heightAt p (j.val - 1) = 0 := by
      rw [← heightAfter _ (show d ≤ j.val - 1 by omega), show j.val - 1 + 2 = j.val + 1 by omega]
      exact hzero
    have bad : badEnd p (j.val - 1) := by
      refine ⟨i.val - 2, j.val - 2, by omega, by omega, hone, ?_, ?_, hlast⟩
      · intro k h₁ h₂
        rw [← wrapAfter p (show d ≤ k by omega)]
        exact hfall _ (by omega) (by omega)
      · rw [show j.val - 2 - (i.val - 2) = j.val - i.val by omega]
        exact heven
    have impossible : j.val - 1 ≤ d := Nat.le_findGreatest
      (P := fun t => t = 0 ∨ badEnd p t) (show j.val - 1 ≤ L by omega) (Or.inr bad)
    omega

private lemma cutLe {L : ℕ} {x y : Fin L → ℤ} (hy : balanced y)
    (h : encodeWalk x = encodeWalk y) : cutAt y ≤ cutAt x := by
  by_contra! hlt
  have hpos := firstHeight hy (cutBound y) (t := cutAt x + 2) (by omega) (by omega)
  have he : heightAt (wrap (steps x) (cutAt x)) (cutAt x + 2) =
      heightAt (wrap (steps y) (cutAt y)) (cutAt x + 2) := by
    refine heightCongr fun i hi => ?_
    have := cutBound x
    exact congrFun h ⟨i, by omega⟩
  rw [heightAfter _ le_rfl, atCut (cutSpec x)] at he
  exact hpos.ne he

private lemma encodeInjective {L : ℕ} {x y : Fin L → ℤ} (hx : balanced x) (hy : balanced y)
    (h : encodeWalk x = encodeWalk y) : x = y := by
  have hc := le_antisymm (cutLe hx h.symm) (cutLe hy h)
  funext i
  have he (k : ℕ) (hk : k < L + 2) : wrap (steps x) (cutAt x) k =
      wrap (steps y) (cutAt x) k := by
    conv_rhs => rw [hc]
    exact congrFun h ⟨k, hk⟩
  rcases lt_or_ge i.val (cutAt x) with hi | hi
  · have e := he (i.val + 1) (by omega)
    simpa only [wrapBefore _ hi, steps, dif_pos i.isLt, Fin.eta] using e
  · have e := he (i.val + 2) (by omega)
    simpa only [wrapAfter _ hi, steps, dif_pos i.isLt, Fin.eta] using e

private lemma shortWalk (x : Fin 2 → ℤ) (hx : balanced x) : x = ![1, -1] := by
  have hmem : x 0 ∈ ({-1, 1} : Set ℤ) := hx.1 ⟨0, rfl⟩
  have hsum := hx.2.1
  have hpos := hx.2.2 0
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hmem
  norm_num [Fin.sum_univ_two] at hpos hsum
  funext i
  fin_cases i <;> simp <;> omega

private lemma walkMap (L : ℕ) :
    ∃ f : (Fin (L + 2) → ℤ) → (Fin L → ℤ), ∀ y, balanced y →
      ∃! x, (balanced x ∧ allowed x) ∧ f x = y := by
  let f (x : Fin (L + 2) → ℤ) :=
    if h : ∃ y, balanced y ∧ encodeWalk y = x then h.choose else (fun _ => 0)
  refine ⟨f, fun y hy => ?_⟩
  have hb : balanced (encodeWalk y) := wrapBalanced hy (cutBound y)
  refine ⟨encodeWalk y, ⟨⟨hb, wrapAllowed hy⟩, ?_⟩, ?_⟩
  · have h : ∃ z, balanced z ∧ encodeWalk z = encodeWalk y := ⟨y, hy, rfl⟩
    unfold f
    rw [dif_pos h]
    exact encodeInjective h.choose_spec.1 hy h.choose_spec.2
  · rintro x ⟨⟨hx, _⟩, he⟩
    by_cases h : ∃ z, balanced z ∧ encodeWalk z = x
    · unfold f at he
      rw [dif_pos h] at he
      rw [← he]
      exact h.choose_spec.2.symm
    · by_cases hl : L = 0
      · subst L
        exact (shortWalk x hx).trans (shortWalk (encodeWalk y) hb).symm
      · unfold f at he
        rw [dif_neg h] at he
        let i : Fin L := ⟨0, by omega⟩
        have hmem : y i ∈ ({-1, 1} : Set ℤ) := hy.1 ⟨i, rfl⟩
        rw [← he] at hmem
        norm_num at hmem

end

open MvPolynomial Set

-- The two original "fun m" binders occur only in the inferred types of the paths.
set_option linter.unusedVariables false in
theorem putnam_2003_a5 (n : ℕ) (npos : n > 0)
(dyckpath : (m : ℕ) → Set ((Fin (2 * m)) → ℤ))
(hdyckpath : dyckpath = fun m ↦ {p |
      range p ⊆ {-1, 1} ∧ ∑ k, p k = 0 ∧ ∀ j, ∑ k, ite (k ≤ j) (p k) 0 ≥ 0})
(noevenreturn : (m : ℕ) → Set ((Fin (2 * m)) → ℤ))
(hnoevenreturn : noevenreturn = fun m ↦ {p |
      ¬∃ i j, i < j ∧ p i = 1 ∧ (∀ k ∈ Ioc i j, p k = -1) ∧
            Even (j.1 - i.1) ∧ ∑ k, ite (k ≤ j) (p k) 0 = 0})
      : ∃ f : ((Fin (2 * n)) → ℤ) → (Fin (2 * (n - 1)) → ℤ),
            ∀ y ∈ dyckpath (n - 1), ∃! x, x ∈ dyckpath n ∩ noevenreturn n ∧ f x = y := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero npos.ne'
  subst dyckpath
  subst noevenreturn
  exact walkMap (2 * k)
