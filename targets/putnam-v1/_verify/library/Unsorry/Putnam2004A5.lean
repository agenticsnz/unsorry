import Mathlib

section

open scoped Classical

private noncomputable def mark (p : Prop) : ℕ := if p then 1 else 0

variable {P : Type} [Fintype P] [DecidableEq P]

private def toggle (q : P) (C : P → Prop) (t : P) : Prop :=
  if t = q then ¬C t else C t

private lemma halfCount (p q : P) (hne : p ≠ q) (A : (P → Prop) → Prop)
    (hinv : ∀ C, A (toggle q C) ↔ A C) :
    2 * (∑ C, mark (A C ∧ C p = C q)) = ∑ C, mark (A C) := by
  have inv : Function.Involutive (toggle q) := by
    intro C
    funext t
    by_cases h : t = q <;> simp [toggle, h]
  let E := inv.toPerm
  let F (C : P → Prop) := mark (A C ∧ C p = C q)
  have same : ∑ C, F (toggle q C) = ∑ C, F C :=
    Fintype.sum_equiv E _ _ (fun _ => rfl)
  change 2 * (∑ C, F C) = _
  rw [two_mul]
  conv_lhs => rhs; rw [← same]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun C _ => ?_
  unfold F
  rw [propext (hinv C)]
  by_cases h : A C <;> by_cases hp : C p <;> by_cases hq : C q <;>
    simp [mark, toggle, hne, h, hp, hq]

private lemma equalCount (p q : P) (h : p ≠ q) :
    2 * (∑ C : P → Prop, mark (C p = C q)) = Fintype.card (P → Prop) := by
  simpa [mark] using halfCount p q h (fun _ => True) (fun _ => Iff.rfl)

private lemma squareCount (p q r s : P)
    (hpq : p ≠ q) (hpr : p ≠ r) (hps : p ≠ s)
    (hqr : q ≠ r) (hqs : q ≠ s) (hrs : r ≠ s) :
    8 * (∑ C : P → Prop, mark ((C p = C q ∧ C p = C r) ∧ C p = C s)) =
      Fintype.card (P → Prop) := by
  have h₁ := equalCount p q hpq
  have h₂ := halfCount p r hpr (fun C => C p = C q)
    (by intro C; simp [toggle, hpr, hqr])
  have h₃ := halfCount p s hps (fun C => C p = C q ∧ C p = C r)
    (by intro C; simp [toggle, hps, hqs, hrs])
  rw [← h₁, ← h₂, ← h₃]
  ring

variable {m n : ℕ}

private def above (p : Fin m × Fin n) : Fin m × Fin n :=
  (⟨p.1.val - 1, by omega⟩, p.2)

private def leftOf (p : Fin m × Fin n) : Fin m × Fin n :=
  (p.1, ⟨p.2.val - 1, by omega⟩)

private def vert (C : Fin m × Fin n → Prop) (p : Fin m × Fin n) : Prop :=
  0 < p.1.val ∧ C p = C (above p)

private def horiz (C : Fin m × Fin n → Prop) (p : Fin m × Fin n) : Prop :=
  0 < p.2.val ∧ C p = C (leftOf p) ∧
    ¬(0 < p.1.val ∧ C p = C (above p) ∧ C p = C (above (leftOf p)))

private noncomputable def edgeCount (C : Fin m × Fin n → Prop) (p : Fin m × Fin n) :=
  mark (vert C p) + mark (horiz C p)

private lemma combineMarks (a b c : Prop) :
    (mark a + mark (b ∧ ¬(a ∧ c))) + mark ((a ∧ b) ∧ c) = mark a + mark b := by
  by_cases ha : a <;> by_cases hb : b <;> by_cases hc : c <;> simp [mark, ha, hb, hc]

private lemma localEdgeBound (p : Fin m × Fin n) :
    8 * (∑ C, edgeCount C p) ≤ 7 * Fintype.card (Fin m × Fin n → Prop) := by
  have hu (hp : 0 < p.1.val) : p ≠ above p := by
    intro e
    have h := congrArg (fun q => q.1.val) e
    change p.1.val = p.1.val - 1 at h
    omega
  have hl (hp : 0 < p.2.val) : p ≠ leftOf p := by
    intro e
    have h := congrArg (fun q => q.2.val) e
    change p.2.val = p.2.val - 1 at h
    omega
  have hfalse : mark False = 0 := by simp [mark]
  by_cases h₁ : 0 < p.1.val <;> by_cases h₂ : 0 < p.2.val
  · have hd : p ≠ above (leftOf p) := by
      intro e
      have h := congrArg (fun q => q.1.val) e
      change p.1.val = p.1.val - 1 at h
      omega
    have huv : above p ≠ leftOf p := by
      intro e
      have h := congrArg (fun q => q.1.val) e
      change p.1.val - 1 = p.1.val at h
      omega
    have hud : above p ≠ above (leftOf p) := by
      intro e
      have h := congrArg (fun q => q.2.val) e
      change p.2.val = p.2.val - 1 at h
      omega
    have hvd : leftOf p ≠ above (leftOf p) := by
      intro e
      have h := congrArg (fun q => q.1.val) e
      change p.1.val = p.1.val - 1 at h
      omega
    have he (C : Fin m × Fin n → Prop) : edgeCount C p +
        mark ((C p = C (above p) ∧ C p = C (leftOf p)) ∧ C p = C (above (leftOf p))) =
        mark (C p = C (above p)) + mark (C p = C (leftOf p)) := by
      simp only [edgeCount, vert, horiz, h₁, h₂, true_and]
      exact combineMarks _ _ _
    have hs := Finset.sum_congr (s₁ := Finset.univ) rfl (fun C _ => he C)
    rw [Finset.sum_add_distrib, Finset.sum_add_distrib] at hs
    have sq := squareCount _ _ _ _ (hu h₁) (hl h₂) hd huv hud hvd
    have a := equalCount _ _ (hu h₁)
    have b := equalCount _ _ (hl h₂)
    omega
  · simp only [edgeCount, vert, horiz, h₁, h₂, true_and, false_and, hfalse, add_zero]
    have := equalCount _ _ (hu h₁)
    omega
  · simp only [edgeCount, vert, horiz, h₁, h₂, true_and, false_and, hfalse, zero_add,
      not_false_eq_true, and_true]
    have := equalCount _ _ (hl h₂)
    omega
  · simp [edgeCount, vert, horiz, h₁, h₂, hfalse]

private lemma restoreLeft (C D : Fin m × Fin n → Prop)
    (hv : ∀ p, vert C p → D p = D (above p))
    (hh : ∀ p, horiz C p → D p = D (leftOf p))
    (p : Fin m × Fin n) (hp : 0 < p.2.val) (he : C p = C (leftOf p)) :
    D p = D (leftOf p) := by
  suffices ∀ k, ∀ u : Fin m × Fin n, u.1.val = k → 0 < u.2.val →
      C u = C (leftOf u) → D u = D (leftOf u) from this _ p rfl hp he
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    intro u hu hx hc
    by_cases h : 0 < u.1.val ∧ C u = C (above u) ∧ C u = C (above (leftOf u))
    · obtain ⟨hpos, ha, hd⟩ := h
      have htop : C (above u) = C (leftOf (above u)) := ha.symm.trans hd
      have hlt : (above u).1.val < k := by
        change u.1.val - 1 < k
        omega
      exact (hv u ⟨hpos, ha⟩).trans ((ih _ hlt (above u) rfl hx htop).trans
        (hv (leftOf u) ⟨hpos, hc.symm.trans hd⟩).symm)
    · exact hh u ⟨hx, hc, h⟩

private lemma gridStep (C D : Fin m × Fin n → Prop)
    (hv : ∀ p, vert C p → D p = D (above p))
    (hh : ∀ p, horiz C p → D p = D (leftOf p))
    (p q : Fin m × Fin n) (hc : C p = C q)
    (ha : p.1.val = q.1.val ∧ Nat.dist p.2.val q.2.val = 1 ∨
      p.2.val = q.2.val ∧ Nat.dist p.1.val q.1.val = 1) :
    D p = D q := by
  unfold Nat.dist at ha
  rcases ha with ⟨h, hd⟩ | ⟨h, hd⟩
  · by_cases hl : p.2.val < q.2.val
    · have e : p = leftOf q := Prod.ext (Fin.ext h)
        (Fin.ext (show p.2.val = q.2.val - 1 by omega))
      subst p
      exact (restoreLeft C D hv hh q (by omega) hc.symm).symm
    · have e : q = leftOf p := Prod.ext (Fin.ext h.symm)
        (Fin.ext (show q.2.val = p.2.val - 1 by omega))
      subst q
      exact restoreLeft C D hv hh p (by omega) hc
  · by_cases hl : p.1.val < q.1.val
    · have e : p = above q := Prod.ext
        (Fin.ext (show p.1.val = q.1.val - 1 by omega)) (Fin.ext h)
      subst p
      exact (hv q ⟨by omega, hc.symm⟩).symm
    · have e : q = above p := Prod.ext
        (Fin.ext (show q.1.val = p.1.val - 1 by omega)) (Fin.ext h.symm)
      subst q
      exact hv p ⟨by omega, hc⟩

private lemma alongList {X : Type} [Inhabited X] (D : X → Prop) (s : List X) (hs : s ≠ [])
    (h : ∀ i ∈ Finset.range (s.length - 1), D s[i]! = D s[i+1]!) :
    D (s.head hs) = D (s.getLast hs) := by
  have hl : 0 < s.length := List.length_pos_of_ne_nil hs
  have eq (k : ℕ) (hk : k < s.length) : D s[0]! = D s[k]! := by
    induction k with
    | zero => rfl
    | succ k ih => exact (ih (by omega)).trans (h k (Finset.mem_range.mpr (by omega)))
  rw [List.head_eq_getElem hs, List.getLast_eq_getElem hs, ← getElem!_pos s 0 hl,
    ← getElem!_pos s (s.length - 1) (by omega)]
  exact eq _ (by omega)

private lemma agreeAcross {a b c d : Prop} (h : (a = b) = (c = d)) :
    (a = c) = (b = d) := by
  simp only [eq_iff_iff] at h ⊢
  tauto

private lemma encodingBound (V H : P → Prop) (u l : P → P) (con : P → P → Prop)
    (hrefl : ∀ p, con p p)
    (hprop : ∀ D : P → Prop, (∀ p, V p → D p = D (u p)) →
      (∀ p, H p → D p = D (l p)) → ∀ p q, con p q → D p = D q) :
    Fintype.card P ≤ {R : Set P | ∃ p ∈ R, ∀ q, q ∈ R ↔ con p q}.ncard +
      ∑ p, (mark (V p) + mark (H p)) := by
  let R : Set (Set P) := {T | ∃ p ∈ T, ∀ q, q ∈ T ↔ con p q}
  have hrep (T : R) : ∃ p, ∀ q, q ∈ T.val ↔ con p q := by
    obtain ⟨p, _, h⟩ := T.property
    exact ⟨p, h⟩
  choose rep hrep' using hrep
  -- Record one bit per region and one comparison bit per retained edge.
  let code (f : P → Prop) : (R → Prop) × ({p // V p} → Prop) × ({p // H p} → Prop) :=
    (fun T => f (rep T), fun p => f p.val = f (u p.val), fun p => f p.val = f (l p.val))
  have hinj : Function.Injective code := by
    intro f g he
    have a : ∀ T, f (rep T) = g (rep T) := congrFun (congrArg Prod.fst he)
    have b : ∀ p : {p // V p}, (f p.val = f (u p.val)) = (g p.val = g (u p.val)) :=
      congrFun (congrArg (fun z => z.2.1) he)
    have d : ∀ p : {p // H p}, (f p.val = f (l p.val)) = (g p.val = g (l p.val)) :=
      congrFun (congrArg (fun z => z.2.2) he)
    have heq := hprop (fun p => f p = g p) (fun p hp => agreeAcross (b ⟨p, hp⟩))
      (fun p hp => agreeAcross (d ⟨p, hp⟩))
    funext p
    let T : R := ⟨{q | con p q}, p, hrefl p, fun _ => Iff.rfl⟩
    have hpt := (hrep' T p).mp (show p ∈ T.val from hrefl p)
    exact (heq (rep T) p hpt).mp (a T)
  have hc := Fintype.card_le_of_injective code hinj
  simp only [Fintype.card_prod, Fintype.card_fun, Fintype.card_prop, ← pow_add] at hc
  have h := (Nat.pow_le_pow_iff_right (by decide : 1 < 2)).mp hc
  have size (A : P → Prop) : Fintype.card {p // A p} = ∑ p, mark (A p) := by
    rw [Fintype.card_subtype, Finset.card_filter]
    rfl
  have hr : Fintype.card R = R.ncard := by rw [← Nat.card_eq_fintype_card, Nat.card_coe_set_eq]
  rw [size V, size H, ← Finset.sum_add_distrib, hr] at h
  exact h

private lemma sumEdgeBound (hp : ∃ p : Fin m × Fin n, p.1.val = 0 ∧ p.2.val = 0) :
    8 * (∑ C : Fin m × Fin n → Prop, ∑ p, edgeCount C p) <
      m * n * (7 * 2 ^ (m * n)) := by
  obtain ⟨p, h₁, h₂⟩ := hp
  have strict : 8 * (∑ C, edgeCount C p) < 7 * Fintype.card (Fin m × Fin n → Prop) := by
    have he (C : Fin m × Fin n → Prop) : edgeCount C p = 0 := by
      simp [edgeCount, vert, horiz, h₁, h₂, mark]
    simp only [he, Finset.sum_const_zero, mul_zero]
    positivity
  have h := Finset.sum_lt_sum (s := Finset.univ)
    (fun i _ => localEdgeBound (m := m) (n := n) i) ⟨p, Finset.mem_univ p, strict⟩
  rw [Finset.sum_comm, Finset.mul_sum]
  simpa only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, Fintype.card_fun,
    Fintype.card_prop, Fintype.card_prod, Fintype.card_fin] using h

end

open Nat Topology Filter

theorem putnam_2004_a5 (m n : ℕ)
(mnpos : Inhabited (Fin m × Fin n))
(adj : (Fin m × Fin n) → (Fin m × Fin n) → Prop)
(connected : (Fin m × Fin n → Prop) → (Fin m × Fin n) → (Fin m × Fin n) → Prop)
(cmr : (Fin m × Fin n → Prop) → ℕ)
(hadj : adj = fun (⟨a, _⟩, ⟨b, _⟩) (⟨c, _⟩, ⟨d, _⟩) ↦ a = c ∧ Nat.dist b d = 1 ∨ b = d ∧ Nat.dist a c = 1)
(hconnected : connected = fun C P Q ↦ ∃ (S : List (Fin m × Fin n)) (hS : S ≠ []),
      S.head hS = P ∧ S.getLast hS = Q ∧ (∃ p : Prop, ∀ i ∈ Finset.range S.length, C S[i]! = p) ∧ (∀ i ∈ Finset.range (S.length - 1), adj S[i]! S[i+1]!))
(hcmr : cmr = fun C ↦ {R : Set (Fin m × Fin n) | ∃ P ∈ R, ∀ Q, Q ∈ R ↔ connected C P Q}.ncard)
: (∑ C : Fin m × Fin n → Prop, cmr C > 2 ^ (m * n) * (m * n / (8 : ℚ))) := by
  classical
  have per (C : Fin m × Fin n → Prop) : m * n ≤ cmr C + ∑ p, edgeCount C p := by
    rw [hcmr, show m * n = Fintype.card (Fin m × Fin n) by simp]
    apply encodingBound (vert C) (horiz C) above leftOf (connected C)
    · intro p
      rw [hconnected]
      exact ⟨[p], by simp, rfl, rfl, ⟨C p, by simp⟩, by simp⟩
    · intro D hv hh p q h
      rw [hconnected] at h
      obtain ⟨S, hS, rfl, rfl, ⟨c, hc⟩, he⟩ := h
      refine alongList D S hS fun i hi => ?_
      have hlt := Finset.mem_range.mp hi
      have same := (hc i (Finset.mem_range.mpr (by omega))).trans
        (hc (i + 1) (Finset.mem_range.mpr (by omega))).symm
      have e := he i hi
      rw [hadj] at e
      exact gridStep C D hv hh _ _ same e
  obtain ⟨x, y⟩ := mnpos.default
  have origin : ∃ p : Fin m × Fin n, p.1.val = 0 ∧ p.2.val = 0 :=
    ⟨(⟨0, Nat.zero_lt_of_lt x.isLt⟩, ⟨0, Nat.zero_lt_of_lt y.isLt⟩), rfl, rfl⟩
  have h := Finset.sum_le_sum (s := Finset.univ) (fun C _ => per C)
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, Finset.sum_add_distrib,
    Fintype.card_fun, Fintype.card_prop, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin] at h
  have total : 2 ^ (m * n) * (m * n) < 8 * ∑ C, cmr C := by
    linarith only [h, sumEdgeBound origin]
  have cast : (2 : ℚ) ^ (m * n) * (m * n : ℚ) < 8 * (∑ C, (cmr C : ℚ)) := by
    exact_mod_cast total
  push_cast
  linarith only [cast]
