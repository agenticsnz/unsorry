import Mathlib

set_option linter.unusedVariables false

/-!
# EGMO 2022 Problem 5

`f(n, 2k)` — число покрытий доски `n x 2k` домино. Ответ: `n` нечётно и
`f(n, 2k)` нечётно при всех `k > 0` тогда и только тогда, когда `n = 2^m - 1`.

Схема (официальное решение):
- CLAIM 0: `n = 1` — единственное покрытие, мощность нечётна.
- CLAIM A (`n` нечётное): отражение относительно центральной строки — инволюция
  на покрытиях; неподвижные покрытия соответствуют покрытиям доски `(n-1)/2 x 2k`.
- CLAIM B (`n` чётное): отражение относительно диагонали — инволюция на покрытиях
  квадрата без неподвижных точек, мощность чётна.
- Индукция по `n` собирает ответ: числа Мерсенна.
-/

universe u

namespace Unsorry.Egmo2022P5

/-! ## Постановка цели (инлайн `goals/egmo-2022-p5.lean`) -/

structure Domino (n k : ℕ) where
  carrier : Finset (Fin n × Fin (2 * k))
  card : carrier.card = 2
  position : ∀ i ∈ carrier, ∀ j ∈ carrier, i ≠ j →
    (i.1.val = j.1.val ∧ (i.2.val + 1 = j.2.val ∨ j.2.val + 1 = i.2.val)) ∨
    (i.2.val = j.2.val ∧ (i.1.val + 1 = j.1.val ∨ j.1.val + 1 = i.1.val))
noncomputable instance {n k} : Fintype (Domino n k) :=
  Fintype.ofInjective Domino.carrier <| by
    rintro ⟨carrier, _⟩ ⟨carrier', _⟩ (rfl : carrier = carrier')
    rfl
structure PerfectCover (n k : ℕ) where
  d_set : Finset (Domino n k)
  d_card : d_set.card = n * k
  covers : ∀ i : Fin n × Fin (2 * k), ∃ d ∈ d_set, i ∈ d.carrier
noncomputable instance {n k} : Fintype (PerfectCover n k) :=
  Fintype.ofInjective PerfectCover.d_set <| by
    rintro ⟨d, _⟩ ⟨d', _⟩ (rfl : d = d')
    rfl
noncomputable instance {n k} : DecidableEq (Domino n k) := Classical.decEq _
noncomputable instance {n k} : DecidableEq (PerfectCover n k) := Classical.decEq _

/-- Носитель определяет домино (proof irrelevance полей-доказательств). -/
theorem domino_ext {n k : ℕ} {d d' : Domino n k} (h : d.carrier = d'.carrier) : d = d' := by
  obtain ⟨c, hc, hp⟩ := d
  obtain ⟨c', hc', hp'⟩ := d'
  subst h
  rfl

/-- `d_set` определяет покрытие. -/
theorem perfectCover_ext {n k : ℕ} {P P' : PerfectCover n k} (h : P.d_set = P'.d_set) :
    P = P' := by
  obtain ⟨s, h1, h2⟩ := P
  obtain ⟨s', h1', h2'⟩ := P'
  subst h
  rfl

/-! ## Паритетный тулбокс (инлайн EgmoDev1) -/

attribute [local instance] Fintype.ofFinite

/-- Вспомогательное: чётность по сильной индукции на мощности. -/
private theorem even_card_aux : ∀ (n : ℕ) {α : Type u} [Fintype α] (f : α → α),
    Fintype.card α = n → Function.Involutive f → (∀ x, f x ≠ x) →
    Even (Fintype.card α) := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro α _ f hcard hinv hfix
    classical
    rcases isEmpty_or_nonempty α with hempty | hx₀
    · have h0 : Fintype.card α = 0 := Fintype.card_eq_zero
      exact ⟨0, by rw [h0]⟩
    obtain ⟨x₀⟩ := hx₀
    set p : Finset α := {x₀, f x₀} with hp
    have hpcard : p.card = 2 := by
      rw [Finset.card_insert_of_notMem
        (by intro h; exact hfix x₀ (Finset.mem_singleton.mp h).symm),
        Finset.card_singleton]
    set r : Finset α := Finset.univ \ p with hr
    have hfuniv : (Finset.univ : Finset α).card = n := by
      rw [Finset.card_univ]; exact hcard
    have hrcard : r.card = n - 2 := by
      rw [hr, Finset.card_sdiff_of_subset (by simp), hfuniv, hpcard]
    -- f переводит остаток в остаток
    have hmap : ∀ y : {x : α // x ∈ r}, f y.val ∈ r := by
      rintro ⟨x, hx⟩
      have hxP : x ∉ p := by simpa [hr] using hx
      refine Finset.mem_sdiff.mpr ⟨Finset.mem_univ _, ?_⟩
      intro hfp
      simp only [hp, Finset.mem_insert, Finset.mem_singleton] at hfp
      rcases hfp with hfp | hfp
      · have hfx : x = f x₀ := by rw [← hinv x, hfp]
        exact hxP (by simp [hp, hfx])
      · have hxx : x = x₀ := hinv.injective hfp
        exact hxP (by simp [hp, hxx])
    have hginv : Function.Involutive (fun y : {x : α // x ∈ r} =>
        (⟨f y.val, hmap y⟩ : {x : α // x ∈ r})) := by
      intro y
      exact Subtype.ext (hinv y.val)
    have hfix' : ∀ y : {x : α // x ∈ r},
        (fun z : {x : α // x ∈ r} => (⟨f z.val, hmap z⟩ : {x : α // x ∈ r})) y ≠ y := by
      rintro ⟨x, hx⟩ hxy
      exact hfix x (congrArg Subtype.val hxy)
    -- применяем IH к остатку
    have hn2 : 2 ≤ n := by
      have hle := Finset.card_le_card (Finset.subset_univ p)
      omega
    have hlt : n - 2 < n := by omega
    obtain ⟨m, hm⟩ := ih (n - 2) hlt (fun y : {x : α // x ∈ r} =>
      (⟨f y.val, hmap y⟩ : {x : α // x ∈ r}))
      ((Fintype.card_of_subtype r (p := fun x => x ∈ r) (fun _ => Iff.rfl)).trans hrcard)
      hginv hfix'
    refine ⟨m + 1, ?_⟩
    have hcard' : Fintype.card α = Fintype.card {x : α // x ∈ r} + 2 := by
      have hsd := Finset.card_sdiff_add_card_eq_card (s := p) (t := Finset.univ) (by simp)
      rw [← Finset.card_univ, ← hsd, ← hr,
        ← Fintype.card_of_subtype r (p := fun x => x ∈ r) (fun _ => Iff.rfl), hpcard]
    omega

/-- Инволюция без неподвижных точек на конечном типе: мощность чётна. -/
theorem even_card_of_involutive {α : Type u} [Fintype α] {f : α → α}
    (hinv : Function.Involutive f) (hfix : ∀ x, f x ≠ x) : Even (Fintype.card α) :=
  even_card_aux (Fintype.card α) f rfl hinv hfix

/-- Чётность мощности конечного типа с инволюцией равна чётности мощности
подтипа неподвижных точек. -/
theorem odd_card_iff_odd_fixed {α : Type u} [Fintype α] {f : α → α}
    (hinv : Function.Involutive f) :
    Odd (Fintype.card α) ↔ Odd (Fintype.card {x : α // f x = x}) := by
  -- БЕЗ classical: иначе синтез даёт Subtype.fintype-термы, не совпадающие со statement
  have hginv : Function.Involutive (fun y : {x : α // ¬f x = x} =>
      (⟨f y.val, fun h => y.property (hinv.injective h)⟩ : {x : α // ¬f x = x})) := by
    intro y
    exact Subtype.ext (hinv y.val)
  have hfix' : ∀ y : {x : α // ¬f x = x},
      (⟨f y.val, fun h => y.property (hinv.injective h)⟩ : {x : α // ¬f x = x}) ≠ y := by
    intro y h
    exact y.property (Subtype.ext_iff.mp h)
  obtain ⟨m, hm⟩ := even_card_of_involutive (α := {x : α // ¬f x = x}) hginv hfix'
  have hFle : Fintype.card {x : α // f x = x} ≤ Fintype.card α :=
    Fintype.card_subtype_le _
  have hadd : Fintype.card {x : α // f x = x} + m + m = Fintype.card α := by
    have hc := Fintype.card_subtype_compl (p := fun x : α => f x = x)
    have hle := Fintype.card_subtype_le (p := fun x : α => f x = x)
    omega
  have hparity : Fintype.card α % 2 = Fintype.card {x : α // f x = x} % 2 := by
    omega
  have key1 : ∀ k c A : Nat, c + m + m = A → A = 2 * k + 1 → c = 2 * (k - m) + 1 := by
    intro k c A h1 h2
    omega
  have key2 : ∀ k c A : Nat, c = 2 * k + 1 → c + m + m = A → A = 2 * (k + m) + 1 := by
    intro k c A h1 h2
    omega
  constructor
  · intro hodd
    obtain ⟨k, hk⟩ := hodd
    exact ⟨k - m, key1 k _ _ hadd hk⟩
  · intro hodd
    obtain ⟨k, hk⟩ := hodd
    exact ⟨k + m, key2 k _ _ hk hadd⟩

/-- Попарно непересекающиеся 2-элементные множества, покрывающие `S`:
`2 * |F| = |S|`. -/
theorem two_mul_card_of_pairwise_cover {β : Type u} [DecidableEq β] (S : Finset β)
    (F : Finset (Finset β)) (hsub : ∀ T ∈ F, T ⊆ S) (hcard : ∀ T ∈ F, T.card = 2)
    (hdisj : ∀ T₁ ∈ F, ∀ T₂ ∈ F, T₁ ≠ T₂ → Disjoint T₁ T₂)
    (hcover : ∀ x ∈ S, ∃ T ∈ F, x ∈ T) : 2 * F.card = S.card := by
  classical
  have key : ∀ (G : Finset (Finset β)), (∀ T ∈ G, T ⊆ S) → (∀ T ∈ G, T.card = 2) →
      (∀ T₁ ∈ G, ∀ T₂ ∈ G, T₁ ≠ T₂ → Disjoint T₁ T₂) →
      2 * G.card = (G.biUnion id).card := by
    intro G
    induction G using Finset.induction_on with
    | empty => intro _ _ _; simp
    | insert T G hT ih =>
      intro hsubG hcardG hdisjG
      have hih := ih (fun U hU => hsubG U (Finset.mem_insert_of_mem hU))
        (fun U hU => hcardG U (Finset.mem_insert_of_mem hU))
        (fun U₁ hU₁ U₂ hU₂ hne => hdisjG U₁ (Finset.mem_insert_of_mem hU₁) U₂
          (Finset.mem_insert_of_mem hU₂) hne)
      have hT2 : T.card = 2 := hcardG T (Finset.mem_insert_self T G)
      have hd : Disjoint T (G.biUnion id) := by
        rw [Finset.disjoint_iff_inter_eq_empty, Finset.eq_empty_iff_forall_notMem]
        intro x hx
        obtain ⟨hxT, hb⟩ := Finset.mem_inter.mp hx
        simp only [Finset.mem_biUnion, id_eq] at hb
        obtain ⟨U, hU, hxU⟩ := hb
        have hTU : T = U := by
          by_contra hne
          exact Finset.eq_empty_iff_forall_notMem.mp
            (Finset.disjoint_iff_inter_eq_empty.mp
              (hdisjG T (Finset.mem_insert_self T G) U
                (Finset.mem_insert_of_mem hU) hne)) x
            (Finset.mem_inter.mpr ⟨hxT, hxU⟩)
        exact hT (hTU.symm ▸ hU)
      have hcc := Finset.card_union_add_card_inter T (G.biUnion id)
      rw [Finset.disjoint_iff_inter_eq_empty.mp hd, Finset.card_empty] at hcc
      rw [Finset.card_insert_of_notMem hT, Finset.biUnion_insert, id_eq]
      omega
  have hSU : S = F.biUnion id := by
    ext x
    simp only [Finset.mem_biUnion, id_eq]
    constructor
    · intro hx; exact hcover x hx
    · rintro ⟨T, hT, hxT⟩; exact hsub T hT hxT
  rw [hSU]
  exact key F hsub hcard hdisj

/-! ## Покрытие: клетки покрыты ровно одним домино -/

/-- Если в семействе 2-элементных множеств есть пара с общей точкой,
biUnion строго меньше `2 * |G|`. -/
theorem biUnion_lt_of_non_disjoint {β : Type u} [DecidableEq β]
    (G : Finset (Finset β)) (hcard : ∀ T ∈ G, T.card = 2)
    (hpair : ∃ x, ∃ T₁ ∈ G, ∃ T₂ ∈ G, T₁ ≠ T₂ ∧ x ∈ T₁ ∧ x ∈ T₂) :
    (G.biUnion id).card < 2 * G.card := by
  classical
  revert hpair hcard
  induction G using Finset.induction_on with
  | empty => intro _ hpair; exact absurd hpair (by simp)
  | insert T G hT ih =>
    intro hcard hpair
    have hT2 : T.card = 2 := hcard T (Finset.mem_insert_self T G)
    have hTg : (insert T G).card = G.card + 1 :=
      Finset.card_insert_of_notMem hT
    have hle : (G.biUnion id).card ≤ 2 * G.card := by
      have h1 : (G.biUnion id).card ≤ ∑ U ∈ G, U.card := Finset.card_biUnion_le
      have h3 : ∀ U ∈ G, U.card = 2 := fun U hU => hcard U (Finset.mem_insert_of_mem hU)
      have h2 : ∑ U ∈ G, U.card = 2 * G.card := by
        rw [Finset.sum_congr rfl h3, Finset.sum_const, smul_eq_mul]
        ring
      omega
    -- biUnion вставки — объединение T с biUnion G (терм-связка для omega)
    have hU : ((insert T G).biUnion id).card = (T ∪ G.biUnion id).card := by
      rw [Finset.biUnion_insert, id_eq]
    obtain ⟨x, T₁, h₁, T₂, h₂, hne, hx₁, hx₂⟩ := hpair
    simp only [Finset.mem_insert] at h₁ h₂
    rcases h₁ with rfl | h₁'
    · rcases h₂ with rfl | h₂'
      · exact absurd rfl hne
      · -- x ∈ T₁ ∩ T₂, T₂ ∈ G: пересечение с biUnion G сокращает biUnion
        have hxb : x ∈ T₁ ∩ G.biUnion id :=
          Finset.mem_inter.mpr ⟨hx₁, Finset.mem_biUnion.mpr ⟨T₂, h₂', hx₂⟩⟩
        have h1 : 1 ≤ (T₁ ∩ G.biUnion id).card := Finset.one_le_card.mpr ⟨x, hxb⟩
        have h2 := Finset.card_union_add_card_inter T₁ (G.biUnion id)
        rw [hU, hTg]
        omega
    · rcases h₂ with rfl | h₂'
      · -- симметричный случай: x ∈ T₁ ∩ T₂, T₁ ∈ G
        have hxb : x ∈ T₂ ∩ G.biUnion id :=
          Finset.mem_inter.mpr ⟨hx₂, Finset.mem_biUnion.mpr ⟨T₁, h₁', hx₁⟩⟩
        have h1 : 1 ≤ (T₂ ∩ G.biUnion id).card := Finset.one_le_card.mpr ⟨x, hxb⟩
        have h2 := Finset.card_union_add_card_inter T₂ (G.biUnion id)
        rw [hU, hTg]
        omega
      · -- пара внутри G: ih
        have hih := ih (fun U hU2 => hcard U (Finset.mem_insert_of_mem hU2))
          ⟨x, T₁, h₁', T₂, h₂', hne, hx₁, hx₂⟩
        have hcl : (T ∪ G.biUnion id).card ≤ T.card + (G.biUnion id).card :=
          Finset.card_union_le T (G.biUnion id)
        rw [hU, hTg]
        omega

/-- Каждая клетка покрыта ровно одним домино. -/
theorem covers_unique {n k : ℕ} (P : PerfectCover n k) :
    ∀ d₁ ∈ P.d_set, ∀ d₂ ∈ P.d_set, ∀ x : Fin n × Fin (2 * k),
      x ∈ d₁.carrier → x ∈ d₂.carrier → d₁ = d₂ := by
  classical
  set F : Finset (Finset (Fin n × Fin (2 * k))) :=
    P.d_set.image (fun d : Domino n k => d.carrier) with hF
  have hcardF : ∀ T ∈ F, T.card = 2 := by
    intro T hT
    simp only [hF, Finset.mem_image] at hT
    obtain ⟨d, hd, rfl⟩ := hT
    exact d.card
  have hbiU : F.biUnion id = (Finset.univ : Finset (Fin n × Fin (2 * k))) := by
    ext x
    simp only [Finset.mem_biUnion, id_eq, Finset.mem_univ, iff_true]
    simp only [hF, Finset.mem_image]
    obtain ⟨d, hd, hxd⟩ := P.covers x
    exact ⟨d.carrier, ⟨d, hd, rfl⟩, hxd⟩
  have hcardbiU : (F.biUnion id).card = 2 * F.card := by
    rw [hbiU]
    have h1 : (Finset.univ : Finset (Fin n × Fin (2 * k))).card = n * (2 * k) := by simp
    have h2 : n * (2 * k) = 2 * (n * k) := by ring
    rw [h1, h2, ← P.d_card,
      Finset.card_image_of_injective _ (fun d d' h => domino_ext h)]
  intro d₁ h₁ d₂ h₂ x hx₁ hx₂
  by_contra hne
  have hpair : ∃ z, ∃ T₁ ∈ F, ∃ T₂ ∈ F, T₁ ≠ T₂ ∧ z ∈ T₁ ∧ z ∈ T₂ :=
    ⟨x, d₁.carrier, by simp only [hF, Finset.mem_image]; exact ⟨d₁, h₁, rfl⟩,
      d₂.carrier, by simp only [hF, Finset.mem_image]; exact ⟨d₂, h₂, rfl⟩,
      fun h => hne (domino_ext h), hx₁, hx₂⟩
  have hlt := biUnion_lt_of_non_disjoint F hcardF hpair
  omega

/-! ## CLAIM A: зеркало относительно центральной строки -/

/-- Зеркалирование клетки `(i, j) -> (n-1-i, j)`. -/
def mirror_cell {n k : ℕ} (x : Fin n × Fin (2 * k)) : Fin n × Fin (2 * k) :=
  (⟨n - 1 - x.1.val, by have := x.1.isLt; omega⟩, x.2)

theorem mirror_cell_involutive {n k : ℕ} :
    Function.Involutive (mirror_cell (n := n) (k := k)) := by
  intro x
  have h1 : x.1.val < n := x.1.isLt
  have h2 : (mirror_cell (mirror_cell x)).1.val = n - 1 - (mirror_cell x).1.val := rfl
  have h3 : (mirror_cell x).1.val = n - 1 - x.1.val := rfl
  have h4 : (mirror_cell (mirror_cell x)).1.val = x.1.val := by
    rw [h2, h3]
    omega
  exact Prod.ext (Fin.ext h4) rfl

theorem mirror_cell_injective {n k : ℕ} :
    Function.Injective (mirror_cell (n := n) (k := k)) :=
  mirror_cell_involutive.injective

/-- Зеркальный образ домино. -/
noncomputable def mirror_domino {n k : ℕ} (d : Domino n k) : Domino n k :=
  Domino.mk (d.carrier.image (mirror_cell (n := n) (k := k)))
    (by
      rw [Finset.card_image_of_injective _ mirror_cell_injective]
      exact d.card)
    (by
      intro i' hi' j' hj' hne
      simp only [Finset.mem_image] at hi' hj'
      obtain ⟨i, hi, rfl⟩ := hi'
      obtain ⟨j, hj, rfl⟩ := hj'
      have hij : i ≠ j := by
        intro h
        exact hne (by rw [h])
      -- числовые образы координат (все дефиниционные)
      have hv1 : (mirror_cell i).1.val = n - 1 - i.1.val := rfl
      have hv2 : (mirror_cell i).2.val = i.2.val := rfl
      have hv3 : (mirror_cell j).1.val = n - 1 - j.1.val := rfl
      have hv4 : (mirror_cell j).2.val = j.2.val := rfl
      have hi1 : i.1.val < n := i.1.isLt
      have hj1 : j.1.val < n := j.1.isLt
      rw [hv1, hv2, hv3, hv4]
      rcases d.position i hi j hj hij with ⟨e1, e2⟩ | ⟨e1, e2⟩
      · -- горизонтальное: зеркало сохраняет строку и соседство по столбцам
        refine Or.inl ⟨?_, ?_⟩
        · omega
        · exact e2
      · -- вертикальное: столбец сохранён, соседство по строкам зеркалится
        refine Or.inr ⟨e1, ?_⟩
        omega)

/-- Носитель зеркального домино — образ носителя. -/
theorem mirror_domino_carrier {n k : ℕ} (d : Domino n k) :
    (mirror_domino d).carrier = d.carrier.image (mirror_cell (n := n) (k := k)) := rfl

theorem mirror_domino_injective {n k : ℕ} :
    Function.Injective (mirror_domino (n := n) (k := k)) := by
  intro d₁ d₂ h
  apply domino_ext
  have h2 := congrArg Domino.carrier h
  rw [mirror_domino_carrier, mirror_domino_carrier] at h2
  exact Finset.image_injective mirror_cell_injective h2

theorem mirror_domino_involutive {n k : ℕ} :
    Function.Involutive (mirror_domino (n := n) (k := k)) := by
  intro d
  apply domino_ext
  rw [mirror_domino_carrier, mirror_domino_carrier, Finset.image_image]
  ext x
  constructor
  · intro hx
    obtain ⟨y, hy, hxy⟩ := Finset.mem_image.mp hx
    have hxz : x = y := by
      rw [← hxy]
      exact mirror_cell_involutive y
    rw [hxz]
    exact hy
  · intro hx
    exact Finset.mem_image.mpr ⟨x, hx, mirror_cell_involutive x⟩

/-- Зеркальный образ покрытия. -/
noncomputable def mirror_cover {n k : ℕ} (P : PerfectCover n k) : PerfectCover n k :=
  PerfectCover.mk (P.d_set.image (mirror_domino (n := n) (k := k)))
    (by
      rw [Finset.card_image_of_injective _ mirror_domino_injective]
      exact P.d_card)
    (by
      intro x
      obtain ⟨d, hd, hx⟩ := P.covers (mirror_cell x)
      refine ⟨mirror_domino d, Finset.mem_image_of_mem _ hd, ?_⟩
      rw [mirror_domino_carrier]
      exact Finset.mem_image.mpr ⟨mirror_cell x, hx, mirror_cell_involutive x⟩)

theorem mirror_cover_carrier {n k : ℕ} (P : PerfectCover n k) :
    (mirror_cover P).d_set = P.d_set.image (mirror_domino (n := n) (k := k)) := rfl

theorem mirror_cover_involutive {n k : ℕ} :
    Function.Involutive (mirror_cover (n := n) (k := k)) := by
  intro P
  apply perfectCover_ext
  rw [mirror_cover_carrier, mirror_cover_carrier, Finset.image_image]
  ext d
  constructor
  · intro hx
    obtain ⟨y, hy, hxy⟩ := Finset.mem_image.mp hx
    have hdz : d = y := by
      rw [← hxy]
      exact mirror_domino_involutive y
    rw [hdz]
    exact hy
  · intro hd
    exact Finset.mem_image.mpr ⟨d, hd, mirror_domino_involutive d⟩

/-! ## CLAIM B: диагональное отражение (чётная доска 2k x 2k) -/

/-- Диагональное отражение клетки `(i,j) -> (j,i)` на доске `2k x 2k`. -/
def diag_cell {k : ℕ} (x : Fin (2 * k) × Fin (2 * k)) : Fin (2 * k) × Fin (2 * k) :=
  (x.2, x.1)

theorem diag_cell_involutive {k : ℕ} :
    Function.Involutive (diag_cell (k := k)) := fun _ => Prod.ext rfl rfl

theorem diag_cell_injective {k : ℕ} :
    Function.Injective (diag_cell (k := k)) := diag_cell_involutive.injective

/-- Диагональный образ домино: горизонтальное домино переходит в вертикальное
и наоборот. -/
noncomputable def diag_domino {k : ℕ} (d : Domino (2 * k) k) : Domino (2 * k) k :=
  Domino.mk (d.carrier.image (diag_cell (k := k)))
    (by
      rw [Finset.card_image_of_injective _ diag_cell_injective]
      exact d.card)
    (by
      intro i' hi' j' hj' hne
      simp only [Finset.mem_image] at hi' hj'
      obtain ⟨i, hi, rfl⟩ := hi'
      obtain ⟨j, hj, rfl⟩ := hj'
      have hij : i ≠ j := by
        intro h
        exact hne (by rw [h])
      rcases d.position i hi j hj hij with ⟨e1, e2⟩ | ⟨e1, e2⟩
      · -- горизонтальное исходное -> вертикальное диагональное
        exact Or.inr ⟨e1, e2⟩
      · -- вертикальное исходное -> горизонтальное диагональное
        exact Or.inl ⟨e1, e2⟩)

/-- Носитель диагонального домино — образ носителя. -/
theorem diag_domino_carrier {k : ℕ} (d : Domino (2 * k) k) :
    (diag_domino d).carrier = d.carrier.image (diag_cell (k := k)) := rfl

theorem diag_domino_injective {k : ℕ} :
    Function.Injective (diag_domino (k := k)) := by
  intro d₁ d₂ h
  apply domino_ext
  have h2 := congrArg Domino.carrier h
  rw [diag_domino_carrier, diag_domino_carrier] at h2
  exact Finset.image_injective diag_cell_injective h2

theorem diag_domino_involutive {k : ℕ} :
    Function.Involutive (diag_domino (k := k)) := by
  intro d
  apply domino_ext
  rw [diag_domino_carrier, diag_domino_carrier, Finset.image_image]
  ext x
  constructor
  · intro hx
    obtain ⟨y, hy, hxy⟩ := Finset.mem_image.mp hx
    have hxy' : x = y := by
      rw [← hxy]
      exact diag_cell_involutive y
    rw [hxy']
    exact hy
  · intro hx
    exact Finset.mem_image.mpr ⟨x, hx, diag_cell_involutive x⟩

/-- Диагональный образ покрытия. -/
noncomputable def diag_cover {k : ℕ} (P : PerfectCover (2 * k) k) : PerfectCover (2 * k) k :=
  PerfectCover.mk (P.d_set.image (diag_domino (k := k)))
    (by
      rw [Finset.card_image_of_injective _ diag_domino_injective]
      exact P.d_card)
    (by
      intro x
      obtain ⟨d, hd, hx⟩ := P.covers (diag_cell x)
      refine ⟨diag_domino d, Finset.mem_image_of_mem _ hd, ?_⟩
      rw [diag_domino_carrier]
      exact Finset.mem_image.mpr ⟨diag_cell x, hx, diag_cell_involutive x⟩)

theorem diag_cover_carrier {k : ℕ} (P : PerfectCover (2 * k) k) :
    (diag_cover P).d_set = P.d_set.image (diag_domino (k := k)) := rfl

theorem diag_cover_involutive {k : ℕ} :
    Function.Involutive (diag_cover (k := k)) := by
  intro P
  apply perfectCover_ext
  rw [diag_cover_carrier, diag_cover_carrier, Finset.image_image]
  ext d
  constructor
  · intro hx
    obtain ⟨y, hy, hxy⟩ := Finset.mem_image.mp hx
    have hdz : d = y := by
      rw [← hxy]
      exact diag_domino_involutive y
    rw [hdz]
    exact hy
  · intro hd
    exact Finset.mem_image.mpr ⟨d, hd, diag_domino_involutive d⟩

/-- Две различные диагональные клетки не соседствуют. -/
theorem diag_pair_not_position {k : ℕ} (x y : Fin (2 * k) × Fin (2 * k))
    (hx : x.1.val = x.2.val) (hy : y.1.val = y.2.val) :
    ¬ ((x.1.val = y.1.val ∧ (x.2.val + 1 = y.2.val ∨ y.2.val + 1 = x.2.val)) ∨
      (x.2.val = y.2.val ∧ (x.1.val + 1 = y.1.val ∨ y.1.val + 1 = x.1.val))) := by
  rintro (⟨h1, h2⟩ | ⟨h1, h2⟩) <;> omega

/-- У диагонального отражения нет неподвижных покрытий (при `k > 0`). -/
theorem diag_cover_no_fixed {k : ℕ} (hk : 0 < k) (P : PerfectCover (2 * k) k)
    (hfix : diag_cover P = P) : False := by
  set x₀ : Fin (2 * k) × Fin (2 * k) := (⟨0, by omega⟩, ⟨0, by omega⟩) with hx₀def
  have hdiagx₀ : diag_cell x₀ = x₀ := rfl
  obtain ⟨d, hd, hx⟩ := P.covers x₀
  -- diag d ∈ P.d_set (следствие hfix)
  have h1 := congrArg PerfectCover.d_set hfix
  rw [diag_cover_carrier] at h1
  have himg : ∀ e ∈ P.d_set, diag_domino e ∈ P.d_set := by
    intro e he
    have h2 : diag_domino e ∈ P.d_set.image (diag_domino (k := k)) :=
      Finset.mem_image_of_mem _ he
    rw [h1] at h2
    exact h2
  -- (0,0) ∈ diag d.carrier: диагональная клетка самосопряжена
  have hxdiag : x₀ ∈ (diag_domino d).carrier := by
    rw [diag_domino_carrier]
    exact Finset.mem_image.mpr ⟨x₀, hx, diag_cell_involutive x₀⟩
  have hdd : d = diag_domino d :=
    covers_unique P d hd (diag_domino d) (himg d hd) x₀ hx hxdiag
  -- носитель d — пара различных клеток
  obtain ⟨a, b, hab, hcar⟩ := Finset.card_eq_two.mp d.card
  -- вторая клетка диагональна -> противоречие с диагональной первой
  have hmem : ∀ z : Fin (2 * k) × Fin (2 * k), z ∈ d.carrier → x₀ ≠ z →
      z.1.val = z.2.val → False := by
    intro z hz hne hzdiag
    exact diag_pair_not_position x₀ z rfl hzdiag (d.position x₀ hx z hz hne)
  rcases Finset.mem_insert.mp (hcar ▸ hx) with hx0 | hx1
  · -- x₀ = a, вторая клетка — b
    rw [← hx0] at hab hcar
    have hb : b ∈ d.carrier := by
      rw [hcar]
      exact Finset.mem_insert_of_mem (Finset.mem_singleton_self b)
    have hbd : b ∈ (diag_domino d).carrier := hdd ▸ hb
    obtain ⟨w, hw, hwb⟩ := Finset.mem_image.mp hbd
    rcases Finset.mem_insert.mp (hcar ▸ hw) with hw0 | hw1
    · rw [hw0, hdiagx₀] at hwb
      exact hab hwb
    · rw [Finset.mem_singleton.mp hw1] at hwb
      have hbd1 : (diag_cell b).1 = b.2 := rfl
      have hbd2 := congrArg Prod.fst hwb
      exact hmem b hb hab (congrArg Fin.val (hbd2.symm.trans hbd1))
  · -- x₀ = b, вторая клетка — a
    rw [← Finset.mem_singleton.mp hx1] at hab hcar
    have ha : a ∈ d.carrier := by
      rw [hcar]
      exact Finset.mem_insert_self _ _
    have had : a ∈ (diag_domino d).carrier := hdd ▸ ha
    obtain ⟨w, hw, hwa⟩ := Finset.mem_image.mp had
    rcases Finset.mem_insert.mp (hcar ▸ hw) with hw0 | hw1
    · rw [hw0] at hwa
      have had1 : (diag_cell a).1 = a.2 := rfl
      have had2 := congrArg Prod.fst hwa
      exact hmem a ha (Ne.symm hab) (congrArg Fin.val (had2.symm.trans had1))
    · rw [Finset.mem_singleton.mp hw1, hdiagx₀] at hwa
      exact hab hwa.symm

/-! ## CLAIM A: неподвижные точки зеркала (n = 2m+1) -/

/-- В зеркально-замкнутом покрытии образ любого домино лежит в `d_set`. -/
theorem mirror_domino_mem_of_fixed {n k : ℕ} (P : PerfectCover n k)
    (hfix : (mirror_cover P).d_set = P.d_set) {d : Domino n k} (hd : d ∈ P.d_set) :
    mirror_domino d ∈ P.d_set := by
  rw [← hfix, mirror_cover_carrier]
  exact Finset.mem_image_of_mem _ hd

/-- В зеркально-замкнутом покрытии домино, трогающее центральную строку
(`n = 2m+1`, `m ≥ 1`), целиком лежит в строке `m` (горизонтально). -/
theorem fixed_center_domino {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set) (d : Domino (2 * m + 1) k)
    (hd : d ∈ P.d_set) (z : Fin (2 * m + 1) × Fin (2 * k))
    (hz : z ∈ d.carrier) (hzc : z.1.val = m) :
    ∀ w ∈ d.carrier, w.1.val = m := by
  intro w hw
  by_cases hzw : z = w
  · rw [← hzw]
    exact hzc
  · have hpos := d.position z hz w hw hzw
    rcases hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · -- горизонтальная форма: та же строка
      omega
    · -- вертикальная форма: w.1.val = m ± 1 — противоречие с зеркальной замкнутостью
      have hmc : mirror_cell z = z := by
        have hv : (mirror_cell z).1.val = z.1.val := by
          have h1 : (mirror_cell z).1.val = 2 * m + 1 - 1 - z.1.val := rfl
          omega
        exact Prod.ext (Fin.ext hv) rfl
      have hz' : z ∈ (mirror_domino d).carrier := by
        rw [mirror_domino_carrier]
        exact Finset.mem_image.mpr ⟨z, hz, hmc⟩
      have hu := covers_unique P d hd (mirror_domino d)
        (mirror_domino_mem_of_fixed P hfix hd) z hz hz'
      have huwc : w ∈ d.carrier := hw
      rw [hu] at hw
      rw [mirror_domino_carrier] at hw
      simp only [Finset.mem_image] at hw
      obtain ⟨y, hy, hxy⟩ := hw
      have hwy : w.1.val = 2 * m + 1 - 1 - y.1.val := by
        rw [← hxy]
        rfl
      have hyl : y.1.val < 2 * m + 1 := y.1.isLt
      have hwl : w.1.val < 2 * m + 1 := w.1.isLt
      by_cases hzy : z = y
      · -- y = z: тогда w.1.val = 2m - m = m, но вертикальная форма даёт m ± 1
        have hyy : z.1.val = y.1.val :=
          congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) hzy
        omega
      have hposy := d.position z hz y hy hzy
      rcases hposy with ⟨p1, p2⟩ | ⟨p1, p2⟩
      · omega
      · -- y в строке m ± 1: z, w, y — три различные клетки при card = 2
        have hyz : y.1.val ≠ z.1.val := by omega
        have hwz : w.1.val ≠ z.1.val := by omega
        have hwy2 : w.1.val ≠ y.1.val := by omega
        have hne_yz : y ≠ z := by
          intro h; exact hyz (congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) h)
        have hne_wz : w ≠ z := by
          intro h; exact hwz (congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) h)
        have hne_wy : w ≠ y := by
          intro h; exact hwy2 (congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) h)
        have hcard3 : 3 ≤ d.carrier.card := by
          have hsub : ({z, w, y} : Finset (Fin (2 * m + 1) × Fin (2 * k))) ⊆ d.carrier := by
            intro x hx
            simp only [Finset.mem_insert, Finset.mem_singleton] at hx
            rcases hx with rfl | rfl | rfl
            · exact hz
            · exact huwc
            · exact hy
          have hnw : z ∉ ({w, y} : Finset (Fin (2 * m + 1) × Fin (2 * k))) := by
            intro h
            simp only [Finset.mem_insert, Finset.mem_singleton] at h
            rcases h with h' | h'
            · exact hne_wz h'.symm
            · exact hne_yz h'.symm
          have hcnt : ({z, w, y} : Finset (Fin (2 * m + 1) × Fin (2 * k))).card = 3 := by
            have h1 : ({w, y} : Finset (Fin (2 * m + 1) × Fin (2 * k))).card = 2 := by
              rw [Finset.card_insert_of_notMem (fun h => hne_wy (Finset.mem_singleton.mp h)),
                  Finset.card_singleton]
            rw [Finset.card_insert_of_notMem hnw]
            omega
          have := Finset.card_le_card hsub
          omega
        have hdc : d.carrier.card = 2 := d.card
        omega

/-- Клетка верхней половины как клетка доски `2m+1 x 2k`. -/
def up_cell {m k : ℕ} (x : Fin m × Fin (2 * k)) : Fin (2 * m + 1) × Fin (2 * k) :=
  (⟨x.1.val, by have := x.1.isLt; omega⟩, x.2)

theorem up_cell_eq {m k : ℕ} (x : Fin m × Fin (2 * k)) : (up_cell x).2.val = x.2.val := rfl

/-- Спуск домино с носителем в верхней половине на доску `m x 2k`. -/
noncomputable def down_domino {m k : ℕ} (d : Domino (2 * m + 1) k)
    (h : ∀ z ∈ d.carrier, z.1.val < m) : Domino m k :=
  Domino.mk
    (d.carrier.attach.image (fun p : {z // z ∈ d.carrier} =>
      ((⟨p.val.1.val, h p.val p.property⟩, p.val.2) : Fin m × Fin (2 * k))))
    (by
      have hinj : Function.Injective (fun p : {z // z ∈ d.carrier} =>
          ((⟨p.val.1.val, h p.val p.property⟩, p.val.2) : Fin m × Fin (2 * k))) := by
        intro p q hpq
        have h1 : p.val.1.val = q.val.1.val := by
          have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.1.val) hpq
          simpa using h9
        have h2 : p.val.2.val = q.val.2.val := by
          have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.2.val) hpq
          simpa using h9
        exact Subtype.ext (Prod.ext (Fin.val_injective h1) (Fin.val_injective h2))
      rw [Finset.card_image_of_injective _ hinj, Finset.card_attach]
      exact d.card)
    (by
      intro i hi j hj hij
      simp only [Finset.mem_image] at hi hj
      obtain ⟨p, hp, rfl⟩ := hi
      obtain ⟨q, hq, rfl⟩ := hj
      have hpvq : p.val ≠ q.val := by
        intro he
        exact hij (congrArg (fun r : {z // z ∈ d.carrier} =>
          ((⟨r.val.1.val, h r.val r.property⟩, r.val.2) : Fin m × Fin (2 * k)))
          (Subtype.ext he))
      exact d.position p.val p.property q.val q.property hpvq)

theorem down_domino_carrier {m k : ℕ} (d : Domino (2 * m + 1) k)
    (h : ∀ z ∈ d.carrier, z.1.val < m) :
    (down_domino d h).carrier =
      d.carrier.attach.image (fun p : {z // z ∈ d.carrier} =>
        ((⟨p.val.1.val, h p.val p.property⟩, p.val.2) : Fin m × Fin (2 * k))) := rfl

theorem down_domino_carrier_mem {m k : ℕ} (d : Domino (2 * m + 1) k)
    (h : ∀ z ∈ d.carrier, z.1.val < m) (z : Fin (2 * m + 1) × Fin (2 * k))
    (hz : z ∈ d.carrier) :
    ((⟨z.1.val, h z hz⟩, z.2) : Fin m × Fin (2 * k)) ∈ (down_domino d h).carrier := by
  rw [down_domino_carrier]
  exact Finset.mem_image.mpr ⟨⟨z, hz⟩, Finset.mem_attach _ _, rfl⟩

/-- В зеркально-замкнутом покрытии каждое домино, содержащее клетку верхней
половины, целиком лежит в верхней половине. -/
theorem top_filter_cover {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set)
    (x : Fin (2 * m + 1) × Fin (2 * k)) (hx : x.1.val < m) :
    ∃ d ∈ P.d_set, (∀ z ∈ d.carrier, z.1.val < m) ∧ x ∈ d.carrier := by
  obtain ⟨d, hd, hxd⟩ := P.covers x
  refine ⟨d, hd, ?_, hxd⟩
  intro z hz
  by_contra hge
  have hne : x ≠ z := by
    intro h
    rw [h] at hx
    exact hge hx
  have hpos := d.position x hxd z hz hne
  rcases hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · omega
  · have hxm : x.1.val = m - 1 := by omega
    have hzm : z.1.val = m := by omega
    have hcenter := fixed_center_domino hm P hfix d hd z hz hzm
    have hxm2 := hcenter x hxd
    omega

/-- Число домино верхней половины зеркально-замкнутого покрытия равно `m * k`. -/
theorem top_filter_card {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set) :
    (P.d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)).card
      = m * k := by
  classical
  set F : Finset (Domino (2 * m + 1) k) :=
    P.d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m) with hF
  set S : Finset (Fin (2 * m + 1) × Fin (2 * k)) :=
    (Finset.univ.filter (fun x : Fin (2 * m + 1) × Fin (2 * k) => x.1.val < m)) with hS
  have hFmem : ∀ d ∈ F, d ∈ P.d_set ∧ (∀ z ∈ d.carrier, z.1.val < m) := fun d hd =>
    Finset.mem_filter.mp hd
  have hcard2 : ∀ T ∈ F.image (fun d : Domino (2 * m + 1) k => d.carrier), T.card = 2 := by
    intro T hT
    obtain ⟨d, hd, rfl⟩ := Finset.mem_image.mp hT
    exact d.card
  have hsub : ∀ T ∈ F.image (fun d : Domino (2 * m + 1) k => d.carrier), T ⊆ S := by
    intro T hT u hu
    obtain ⟨d, hd, rfl⟩ := Finset.mem_image.mp hT
    rw [hS]
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, (hFmem d hd).2 u hu⟩
  have hdisj : ∀ T₁ ∈ F.image (fun d : Domino (2 * m + 1) k => d.carrier),
      ∀ T₂ ∈ F.image (fun d : Domino (2 * m + 1) k => d.carrier),
      T₁ ≠ T₂ → Disjoint T₁ T₂ := by
    intro T₁ h₁ T₂ h₂ hne
    obtain ⟨d₁, hd₁, rfl⟩ := Finset.mem_image.mp h₁
    obtain ⟨d₂, hd₂, rfl⟩ := Finset.mem_image.mp h₂
    rw [Finset.disjoint_iff_ne]
    intro x hx₁ y hy
    rcases eq_or_ne x y with hxy | hxy
    · exfalso
      have hx2 : x ∈ d₂.carrier := by rw [hxy]; exact hy
      exact hne (congrArg Domino.carrier
        (covers_unique P d₁ (hFmem d₁ hd₁).1 d₂ (hFmem d₂ hd₂).1 x hx₁ hx2))
    · exact hxy
  have hcover : ∀ x ∈ S, ∃ T ∈ F.image (fun d : Domino (2 * m + 1) k => d.carrier),
      x ∈ T := by
    intro x hx
    rw [hS, Finset.mem_filter] at hx
    obtain ⟨d, hd, hdx, hxd⟩ := top_filter_cover hm P hfix x hx.2
    exact ⟨d.carrier, Finset.mem_image.mpr
      ⟨d, Finset.mem_filter.mpr ⟨hd, hdx⟩, rfl⟩, hxd⟩
  have hkey := two_mul_card_of_pairwise_cover S
    (F.image (fun d : Domino (2 * m + 1) k => d.carrier)) hsub hcard2 hdisj hcover
  -- |S| = m * 2k: S — образ Fin m × Fin (2k) при инъективном вложении
  have hmap : S = (Finset.univ (α := Fin m × Fin (2 * k))).image
      (fun y : Fin m × Fin (2 * k) => ((⟨y.1.val, by have := y.1.isLt; omega⟩, y.2) :
        Fin (2 * m + 1) × Fin (2 * k))) := by
    ext x
    constructor
    · intro hx
      rw [hS, Finset.mem_filter] at hx
      refine Finset.mem_image.mpr ⟨(⟨x.1.val, by have := x.1.isLt; omega⟩, x.2),
        Finset.mem_univ _, ?_⟩
      exact Prod.ext (Fin.ext rfl) rfl
    · intro hx
      obtain ⟨y, hy, hyx⟩ := Finset.mem_image.mp hx
      rw [hS, Finset.mem_filter]
      have hx1 : x.1.val = y.1.val := by
        rw [← hyx]
      exact ⟨Finset.mem_univ _, by have := y.1.isLt; omega⟩
  have hScard : S.card = m * (2 * k) := by
    rw [hmap, Finset.card_image_of_injective _ (fun y z h => by
      apply Prod.ext
      · have h9 := congrArg (fun r : Fin (2 * m + 1) × Fin (2 * k) => r.1.val) h
        exact Fin.ext (by simpa using h9)
      · have h9 := congrArg (fun r : Fin (2 * m + 1) × Fin (2 * k) => r.2.val) h
        exact Fin.ext (by simpa using h9)), Finset.card_univ]
    simp [Fintype.card_prod, Fintype.card_fin]
  have hcardF2 : (F.image (fun d : Domino (2 * m + 1) k => d.carrier)).card = F.card :=
    Finset.card_image_of_injective _ (fun d d' h => domino_ext h)
  have hM : 2 * (m * k) = m * (2 * k) := by ring
  rw [hcardF2] at hkey
  rw [hScard, ← hM] at hkey
  omega

/-- Спуск зеркально-замкнутого покрытия на верхнюю половину. -/
noncomputable def down_cover {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set) : PerfectCover m k :=
  PerfectCover.mk
    ((P.d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)).attach.image
      (fun p : {d // d ∈ P.d_set.filter
        (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)} =>
        down_domino p.val (Finset.mem_filter.mp p.property).2))
    (by
      have hinj : Function.Injective (fun p : {d // d ∈ P.d_set.filter
          (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)} =>
          down_domino p.val (Finset.mem_filter.mp p.property).2) := by
        intro p q hpq
        have hp2 : ∀ z ∈ p.val.carrier, z.1.val < m := (Finset.mem_filter.mp p.property).2
        have hq2 : ∀ z ∈ q.val.carrier, z.1.val < m := (Finset.mem_filter.mp q.property).2
        have hc : (down_domino p.val hp2).carrier = (down_domino q.val hq2).carrier :=
          congrArg Domino.carrier hpq
        rw [down_domino_carrier, down_domino_carrier] at hc
        have hpc : p.val.carrier = q.val.carrier := by
          ext u
          constructor
          · intro hu
            have hu1 : u.1.val < m := hp2 u hu
            have hmem1 : (((⟨u.1.val, hu1⟩, u.2) : Fin m × Fin (2 * k)) ∈
                (down_domino p.val hp2).carrier) := by
              rw [down_domino_carrier]
              exact Finset.mem_image.mpr ⟨⟨u, hu⟩, Finset.mem_attach _ _, rfl⟩
            have hmem2 : (((⟨u.1.val, hu1⟩, u.2) : Fin m × Fin (2 * k)) ∈
                (down_domino q.val hq2).carrier) := by
              rw [down_domino_carrier, ← hc, ← down_domino_carrier]
              exact hmem1
            rw [down_domino_carrier] at hmem2
            obtain ⟨w, hw, hwu⟩ := Finset.mem_image.mp hmem2
            have hval : w.val = u := by
              apply Prod.ext
              · exact Fin.ext (by
                  have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.1.val) hwu
                  simpa using h9)
              · exact Fin.ext (by
                  have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.2.val) hwu
                  simpa using h9)
            rw [← hval]
            exact w.property
          · intro hu
            have hu1 : u.1.val < m := hq2 u hu
            have hmem1 : (((⟨u.1.val, hu1⟩, u.2) : Fin m × Fin (2 * k)) ∈
                (down_domino q.val hq2).carrier) := by
              rw [down_domino_carrier]
              exact Finset.mem_image.mpr ⟨⟨u, hu⟩, Finset.mem_attach _ _, rfl⟩
            have hmem2 : (((⟨u.1.val, hu1⟩, u.2) : Fin m × Fin (2 * k)) ∈
                (down_domino p.val hp2).carrier) := by
              rw [down_domino_carrier, hc, ← down_domino_carrier]
              exact hmem1
            rw [down_domino_carrier] at hmem2
            obtain ⟨w, hw, hwu⟩ := Finset.mem_image.mp hmem2
            have hval : w.val = u := by
              apply Prod.ext
              · exact Fin.ext (by
                  have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.1.val) hwu
                  simpa using h9)
              · exact Fin.ext (by
                  have h9 := congrArg (fun r : Fin m × Fin (2 * k) => r.2.val) hwu
                  simpa using h9)
            rw [← hval]
            exact w.property
        exact Subtype.ext (domino_ext hpc)
      rw [Finset.card_image_of_injective _ hinj, Finset.card_attach]
      exact top_filter_card hm P hfix)
    (by
      intro x
      have hup : (up_cell x).1.val = x.1.val := rfl
      obtain ⟨d, hd, hdx, hxd⟩ := top_filter_cover hm P hfix (up_cell x) (by
        have := x.1.isLt; omega)
      refine ⟨down_domino d hdx, Finset.mem_image.mpr
        ⟨⟨d, Finset.mem_filter.mpr ⟨hd, hdx⟩⟩, Finset.mem_attach _ _, rfl⟩, ?_⟩
      rw [down_domino_carrier]
      exact Finset.mem_image.mpr
        ⟨⟨up_cell x, hxd⟩, Finset.mem_attach _ _,
          Prod.ext (Fin.val_injective rfl) (Fin.val_injective rfl)⟩)

/-- CLAIM B: у чётной нетривиальной доски `2k x 2k` чётное число покрытий. -/
theorem claimB (k : ℕ) (hk : 0 < k) : Even (Fintype.card (PerfectCover (2 * k) k)) :=
  even_card_of_involutive diag_cover_involutive
    (fun P h => diag_cover_no_fixed hk P h)

/-! ## CLAIM 0: покрытия доски 1 x 2k -/

/-- Двухэлементный набор: порядок элементов не важен. -/
theorem pair_comm {α : Type u} [DecidableEq α] (a b : α) :
    (insert a ({b} : Finset α)) = (insert b ({a} : Finset α)) := by
  ext z
  simp only [Finset.mem_insert, Finset.mem_singleton]
  tauto

/-- Любая клетка доски `1 x 2k` лежит в строке 0. -/
theorem row_zero {k : ℕ} (x : Fin 1 × Fin (2 * k)) : x.1 = ⟨0, Nat.succ_pos 0⟩ := by
  apply Fin.ext
  have := x.1.isLt
  omega

/-- Горизонтальное домино `(0,2t)-(0,2t+1)` на доске `1 x 2k`. -/
noncomputable def dimZeroDomino {k : ℕ} (t : Fin k) : Domino 1 k :=
  Domino.mk
    ({(⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
      (⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩)} :
      Finset (Fin 1 × Fin (2 * k)))
    (Finset.card_eq_two.mpr
      ⟨(⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
       (⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩), by
        intro h
        have h2 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h
        simp only at h2
        have := t.isLt
        omega, rfl⟩)
    (by
      intro i hi j hj hij
      simp only [Finset.mem_insert, Finset.mem_singleton] at hi hj
      rcases hi with hi | hi
      · rcases hj with hj | hj
        · rw [hi, hj] at hij
          exact absurd rfl hij
        · rw [hi, hj]
          exact Or.inl ⟨rfl, Or.inl rfl⟩
      · rcases hj with hj | hj
        · rw [hi, hj]
          exact Or.inl ⟨rfl, Or.inr rfl⟩
        · rw [hi, hj] at hij
          exact absurd rfl hij)

theorem dimZeroDomino_carrier {k : ℕ} (t : Fin k) :
    (dimZeroDomino t).carrier =
      {(⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
       (⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩)} := rfl

theorem dimZeroDomino_injective {k : ℕ} :
    Function.Injective (dimZeroDomino (k := k)) := by
  intro t s h
  apply Fin.ext
  have h3 : (⟨(0 : ℕ), Nat.succ_pos 0⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) ∈
      (dimZeroDomino (k := k) t).carrier := Finset.mem_insert_self _ _
  rw [h] at h3
  rw [dimZeroDomino_carrier] at h3
  simp only [Finset.mem_insert, Finset.mem_singleton] at h3
  rcases h3 with h4 | h4
  · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
    simp at h5
    omega
  · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
    simp at h5
    omega

/-- Единственное покрытие доски `1 x 2k`. -/
noncomputable def dimZeroCover (k : ℕ) : PerfectCover 1 k :=
  PerfectCover.mk
    ((Finset.univ : Finset (Fin k)).image (fun t => dimZeroDomino (k := k) t))
    (by
      rw [Finset.card_image_of_injective _ dimZeroDomino_injective]
      simp)
    (by
      intro x
      have hx1 := x.1.isLt
      have hx2 := x.2.isLt
      refine ⟨dimZeroDomino ⟨x.2.val / 2, by omega⟩,
        Finset.mem_image_of_mem _ (Finset.mem_univ _), ?_⟩
      rw [dimZeroDomino_carrier]
      simp only [Finset.mem_insert, Finset.mem_singleton]
      have hmod : 2 * (x.2.val / 2) + x.2.val % 2 = x.2.val := Nat.div_add_mod _ _
      have hlt : x.2.val % 2 < 2 := Nat.mod_lt _ (by norm_num)
      rcases Nat.lt_or_ge (x.2.val % 2) 1 with h1 | h1
      · left
        have h0 : x.2.val % 2 = 0 := by omega
        exact Prod.ext (Fin.val_injective (show x.1.val = 0 by omega))
          (Fin.val_injective (show x.2.val = 2 * (x.2.val / 2) by omega))
      · right
        have h0 : x.2.val % 2 = 1 := by omega
        exact Prod.ext (Fin.val_injective (show x.1.val = 0 by omega))
          (Fin.val_injective (show x.2.val = 2 * (x.2.val / 2) + 1 by omega)))

/-- Клетка `(0, 2t)` закрыта домино `dimZeroDomino t`, если домино с меньшими
индексами уже присутствуют в покрытии. -/
theorem step_one {k : ℕ} (P : PerfectCover 1 k) (t : Fin k)
    (hprev : ∀ s : Fin k, s.val < t.val → dimZeroDomino (k := k) s ∈ P.d_set) :
    dimZeroDomino (k := k) t ∈ P.d_set := by
  have ht := t.isLt
  obtain ⟨d, hd, hx⟩ := P.covers (⟨0, Nat.succ_pos 0⟩, ⟨2 * t.val, by omega⟩)
  -- явные числовые факты о канонической клетке (omega не редуцирует проекции)
  have hxc1 : ((⟨0, Nat.succ_pos 0⟩, (⟨2 * t.val, by omega⟩ : Fin (2 * k))) :
      Fin 1 × Fin (2 * k)).1.val = 0 := rfl
  have hxc2 : ((⟨0, Nat.succ_pos 0⟩, (⟨2 * t.val, by omega⟩ : Fin (2 * k))) :
      Fin 1 × Fin (2 * k)).2.val = 2 * t.val := rfl
  obtain ⟨a, b, hab, hcar⟩ := Finset.card_eq_two.mp d.card
  rcases Finset.mem_insert.mp (hcar ▸ hx) with hx0 | hx1
  · -- (0, 2t) = a
    rw [← hx0] at hab hcar
    have hpos := d.position (⟨0, Nat.succ_pos 0⟩, (⟨2 * t.val, by omega⟩ : Fin (2 * k))) hx b
      (by rw [hcar]; exact Finset.mem_insert_of_mem (Finset.mem_singleton_self b)) hab
    rw [hxc1, hxc2] at hpos
    rcases hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · rcases h2 with h3 | h3
      · -- столбец b = 2t+1: d = dimZeroDomino t
        have hb : b = (⟨(0 : ℕ), Nat.succ_pos 0⟩, (⟨2 * t.val + 1, by omega⟩ : Fin (2 * k))) :=
          Prod.ext (Fin.val_injective (show b.1.val = 0 by omega))
            (Fin.val_injective (show b.2.val = 2 * t.val + 1 by omega))
        rw [hb] at hcar
        have hdeq : d = dimZeroDomino t := by
          refine domino_ext ?_
          rw [dimZeroDomino_carrier]
          rw [hcar]
        rw [hdeq] at hd
        exact hd
      · -- столбец b = 2t-1: занято dimZeroDomino (t-1) при t > 0
        rcases Nat.eq_zero_or_pos t.val with ht0 | ht0
        · omega
        · have ht1 : t.val - 1 < t.val := by omega
          have hprev' := hprev ⟨t.val - 1, by omega⟩ ht1
          have hb2 : b.2.val = 2 * t.val - 1 := by omega
          have hbne : d ≠ dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩ := by
            intro h
            rw [h] at hx
            rw [dimZeroDomino_carrier] at hx
            simp only [Finset.mem_insert, Finset.mem_singleton] at hx
            rcases hx with h4 | h4
            · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
              simp at h5
              omega
            · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
              simp at h5
              omega
          have hbmem : b ∈ d.carrier := by
            rw [hcar]
            exact Finset.mem_insert_of_mem (Finset.mem_singleton_self b)
          have hbmem2 : b ∈ (dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩).carrier := by
            rw [dimZeroDomino_carrier]
            simp only [Finset.mem_insert, Finset.mem_singleton]
            right
            exact Prod.ext (Fin.val_injective (show b.1.val = 0 by omega))
              (Fin.val_injective (show b.2.val = 2 * (t.val - 1) + 1 by omega))
          exact absurd
            (covers_unique P d hd (dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩) hprev'
              b hbmem hbmem2) hbne
    · -- вертикальная форма: обе клетки в строке 0 — невозможно
      have hb1 := b.1.isLt
      omega
  · -- (0, 2t) = b — симметрично
    obtain hx1' : (⟨0, Nat.succ_pos 0⟩, (⟨2 * t.val, by omega⟩ : Fin (2 * k))) = b :=
      Finset.mem_singleton.mp hx1
    rw [← hx1'] at hab hcar
    have hpos := d.position (⟨0, Nat.succ_pos 0⟩, (⟨2 * t.val, by omega⟩ : Fin (2 * k))) hx a
      (by rw [hcar]; exact Finset.mem_insert_self _ _) (Ne.symm hab)
    rw [hxc1, hxc2] at hpos
    rcases hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · rcases h2 with h3 | h3
      · -- столбец a = 2t+1: d = dimZeroDomino t
        have ha : a = (⟨(0 : ℕ), Nat.succ_pos 0⟩, (⟨2 * t.val + 1, by omega⟩ : Fin (2 * k))) :=
          Prod.ext (Fin.val_injective (show a.1.val = 0 by omega))
            (Fin.val_injective (show a.2.val = 2 * t.val + 1 by omega))
        rw [ha] at hcar
        have hdeq : d = dimZeroDomino t := by
          refine domino_ext ?_
          rw [dimZeroDomino_carrier]
          rw [hcar, pair_comm]
        rw [hdeq] at hd
        exact hd
      · rcases Nat.eq_zero_or_pos t.val with ht0 | ht0
        · omega
        · have ht1 : t.val - 1 < t.val := by omega
          have hprev' := hprev ⟨t.val - 1, by omega⟩ ht1
          have ha2 : a.2.val = 2 * t.val - 1 := by omega
          have hane : d ≠ dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩ := by
            intro h
            rw [h] at hx
            rw [dimZeroDomino_carrier] at hx
            simp only [Finset.mem_insert, Finset.mem_singleton] at hx
            rcases hx with h4 | h4
            · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
              simp at h5
              omega
            · have h5 := congrArg (fun (p : Fin 1 × Fin (2 * k)) => p.2.val) h4
              simp at h5
              omega
          have hamem : a ∈ d.carrier := by
            rw [hcar]
            exact Finset.mem_insert_self _ _
          have hamem2 : a ∈ (dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩).carrier := by
            rw [dimZeroDomino_carrier]
            simp only [Finset.mem_insert, Finset.mem_singleton]
            right
            exact Prod.ext (Fin.val_injective (show a.1.val = 0 by omega))
              (Fin.val_injective (show a.2.val = 2 * (t.val - 1) + 1 by omega))
          exact absurd
            (covers_unique P d hd (dimZeroDomino (k := k) ⟨t.val - 1, by omega⟩) hprev'
              a hamem hamem2) hane
    · -- вертикальная форма: невозможно
      have ha1 := a.1.isLt
      omega

/-- В любом покрытии доски `1 x 2k` присутствуют все домино `dimZeroDomino n`. -/
theorem one_board_dimZero_mem {k : ℕ} (P : PerfectCover 1 k) :
    ∀ n : Fin k, dimZeroDomino (k := k) n ∈ P.d_set := by
  intro n
  have hinner : ∀ j : ℕ, ∀ s : Fin k, s.val < j → dimZeroDomino (k := k) s ∈ P.d_set := by
    intro j
    induction j with
    | zero =>
      intro s hs
      exact absurd hs (by have := s.isLt; omega)
    | succ j ih =>
      intro s hs
      rcases Nat.lt_succ_iff_lt_or_eq.mp hs with hseq | hseq
      · exact ih s hseq
      · have hs' : s = ⟨j, by have := s.isLt; omega⟩ := Fin.ext hseq
        rw [hs']
        exact step_one P ⟨j, by have := s.isLt; omega⟩ (ih)
  exact hinner (n.val + 1) n (by omega)

/-- Носитель набора домино любого покрытия доски `1 x 2k` совпадает
с каноническим `dimZeroCover`. -/
theorem one_board_dset_eq {k : ℕ} (P : PerfectCover 1 k) :
    P.d_set = (dimZeroCover k).d_set := by
  refine (Finset.eq_of_subset_of_card_le ?_ ?_).symm
  · intro d hd
    rw [show (dimZeroCover k).d_set =
        (Finset.univ : Finset (Fin k)).image (fun t => dimZeroDomino (k := k) t) from rfl] at hd
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hd
    exact one_board_dimZero_mem P t
  · rw [P.d_card, (dimZeroCover k).d_card]

/-- Число покрытий доски `1 x 2k` равно 1. -/
theorem card_cover_one (k : ℕ) : Fintype.card (PerfectCover 1 k) = 1 :=
  Fintype.card_eq_one_of_forall_eq (i := dimZeroCover k)
    (fun Q => perfectCover_ext
      ((one_board_dset_eq Q).trans (one_board_dset_eq (dimZeroCover k)).symm))

/-- Носитель набора домино покрытия пустой доски пуст. -/
theorem empty_cover_dset {k : ℕ} (P : PerfectCover 0 k) : P.d_set = ∅ :=
  Finset.card_eq_zero.mp (by rw [P.d_card]; exact Nat.zero_mul k)

/-- Единственное покрытие пустой доски. -/
noncomputable def emptyCover (k : ℕ) : PerfectCover 0 k :=
  PerfectCover.mk ∅ (by simp) (fun x => absurd x.1.isLt (by omega))

/-- Число покрытий пустой доски равно 1. -/
theorem card_cover_empty (k : ℕ) : Fintype.card (PerfectCover 0 k) = 1 :=
  Fintype.card_eq_one_of_forall_eq (i := emptyCover k)
    (fun P => perfectCover_ext
      ((empty_cover_dset P).trans (empty_cover_dset (emptyCover k)).symm))


/-! ## Построение вверх: из покрытия `m x 2k` — зеркально-симметричное
покрытие доски `(2m+1) x 2k` -/

theorem up_cell_injective {m k : ℕ} :
    Function.Injective (up_cell (m := m) (k := k)) := by
  intro x y hxy
  have h1 : x.1.val = y.1.val := by
    have h9 := congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) hxy
    simpa using h9
  have h2 : x.2 = y.2 := by
    have h9 := congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.2) hxy
    simpa using h9
  exact Prod.ext (Fin.val_injective h1) h2

/-- Домино верхней половины, вложенное в большую доску. -/
noncomputable def up_domino {m k : ℕ} (d : Domino m k) : Domino (2 * m + 1) k :=
  Domino.mk
    (d.carrier.image up_cell)
    (by rw [Finset.card_image_of_injective _ up_cell_injective]; exact d.card)
    (by
      intro i hi j hj hij
      simp only [Finset.mem_image] at hi hj
      obtain ⟨p, hp, rfl⟩ := hi
      obtain ⟨q, hq, rfl⟩ := hj
      have hpq : p ≠ q := by
        intro he
        exact hij (congrArg (fun r : Fin m × Fin (2 * k) => up_cell r) he)
      exact d.position p hp q hq hpq)

theorem up_domino_carrier {m k : ℕ} (d : Domino m k) :
    (up_domino d).carrier = d.carrier.image up_cell := rfl

/-- Горизонтальное домино центральной строки `(m, 2t) - (m, 2t+1)`. -/
noncomputable def center_domino {m k : ℕ} (t : Fin k) : Domino (2 * m + 1) k :=
  Domino.mk
    ({(⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
      (⟨m, by omega⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩)} :
      Finset (Fin (2 * m + 1) × Fin (2 * k)))
    (Finset.card_eq_two.mpr
      ⟨(⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
       (⟨m, by omega⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩), by
        intro h
        have h2 := congrArg (fun (p : Fin (2 * m + 1) × Fin (2 * k)) => p.2.val) h
        simp only at h2
        have := t.isLt
        omega, rfl⟩)
    (by
      intro i hi j hj hij
      simp only [Finset.mem_insert, Finset.mem_singleton] at hi hj
      rcases hi with hi | hi
      · rcases hj with hj | hj
        · rw [hi, hj] at hij
          exact absurd rfl hij
        · rw [hi, hj]
          exact Or.inl ⟨rfl, Or.inl rfl⟩
      · rcases hj with hj | hj
        · rw [hi, hj]
          exact Or.inl ⟨rfl, Or.inr rfl⟩
        · rw [hi, hj] at hij
          exact absurd rfl hij)

theorem center_domino_carrier {m k : ℕ} (t : Fin k) :
    (center_domino (m := m) (k := k) t).carrier =
      ({(⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
        (⟨m, by omega⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩)} :
        Finset (Fin (2 * m + 1) × Fin (2 * k))) := rfl

theorem center_domino_injective {m k : ℕ} :
    Function.Injective (center_domino (m := m) (k := k)) := by
  intro t s h
  apply Fin.ext
  have h3 : ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
      Fin (2 * m + 1) × Fin (2 * k)) ∈
      (center_domino (m := m) (k := k) t).carrier := Finset.mem_insert_self _ _
  rw [h] at h3
  rw [center_domino_carrier] at h3
  simp only [Finset.mem_insert, Finset.mem_singleton] at h3
  rcases h3 with h4 | h4
  · have h5 := congrArg (fun (p : Fin (2 * m + 1) × Fin (2 * k)) => p.2.val) h4
    simp at h5
    have ht := t.isLt
    have hs := s.isLt
    omega
  · have h5 := congrArg (fun (p : Fin (2 * m + 1) × Fin (2 * k)) => p.2.val) h4
    simp at h5
    have ht := t.isLt
    have hs := s.isLt
    omega

/-- Зеркало клетки центральной строки — сама клетка. -/
theorem mirror_cell_center {m k : ℕ} (c : Fin (2 * k)) :
    mirror_cell ((⟨m, by omega⟩, c) : Fin (2 * m + 1) × Fin (2 * k)) =
      ((⟨m, by omega⟩, c) : Fin (2 * m + 1) × Fin (2 * k)) := by
  have hv : (mirror_cell ((⟨m, by omega⟩, c) : Fin (2 * m + 1) × Fin (2 * k))).1.val
      = 2 * m + 1 - 1 - ((⟨m, by omega⟩, c) : Fin (2 * m + 1) × Fin (2 * k)).1.val := rfl
  have hb : ((⟨m, by omega⟩, c) : Fin (2 * m + 1) × Fin (2 * k)).1.val = m := rfl
  exact Prod.ext (Fin.ext (by omega)) rfl

/-- Строки клеток домино верхней половины меньше `m`. -/
theorem up_domino_row_lt {m k : ℕ} (d : Domino m k) :
    ∀ z ∈ (up_domino d).carrier, z.1.val < m := by
  intro z hz
  rw [up_domino_carrier] at hz
  obtain ⟨x, hx, rfl⟩ := Finset.mem_image.mp hz
  exact x.1.isLt

/-- Строки клеток центрального домино равны `m`. -/
theorem center_domino_row_eq {m k : ℕ} (t : Fin k) :
    ∀ z ∈ (center_domino (m := m) (k := k) t).carrier, z.1.val = m := by
  intro z hz
  rw [center_domino_carrier] at hz
  simp only [Finset.mem_insert, Finset.mem_singleton] at hz
  rcases hz with h | h
  · exact congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) h
  · exact congrArg (fun p : Fin (2 * m + 1) × Fin (2 * k) => p.1.val) h

/-- Строки клеток нижнего (зеркального) домино больше `m`. -/
theorem mirror_up_row_gt {m k : ℕ} (d : Domino m k) :
    ∀ z ∈ (mirror_domino (up_domino d)).carrier, z.1.val > m := by
  intro z hz
  rw [mirror_domino_carrier] at hz
  obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hz
  rw [up_domino_carrier] at hy
  obtain ⟨x, hx, rfl⟩ := Finset.mem_image.mp hy
  have h1 : x.1.val < m := x.1.isLt
  have h2 : (up_cell x).1.val = x.1.val := rfl
  have h3 : (mirror_cell (up_cell x)).1.val =
      2 * m + 1 - 1 - (up_cell x).1.val := rfl
  have h4 : (mirror_cell (up_cell x)).1.val < 2 * m + 1 :=
    (mirror_cell (up_cell x)).1.isLt
  omega

/-- `up_domino` инъективен. -/
theorem up_domino_injective {m k : ℕ} :
    Function.Injective (up_domino (m := m) (k := k)) := by
  intro d₁ d₂ h
  apply domino_ext
  have h2 := congrArg Domino.carrier h
  rw [up_domino_carrier, up_domino_carrier] at h2
  exact Finset.image_injective up_cell_injective h2

/-- Центральное домино переходит в себя при зеркалировании. -/
theorem center_domino_mirror {m k : ℕ} (t : Fin k) :
    mirror_domino (center_domino (m := m) (k := k) t) =
      center_domino (m := m) (k := k) t := by
  refine domino_ext ?_
  rw [mirror_domino_carrier, center_domino_carrier]
  ext z
  constructor
  · intro hz
    obtain ⟨y, hy, hzy⟩ := Finset.mem_image.mp hz
    rcases Finset.mem_insert.mp hy with h | h
    · rw [← hzy, h, mirror_cell_center]
      exact Finset.mem_insert_self _ _
    · rw [← hzy, Finset.mem_singleton.mp h, mirror_cell_center]
      exact Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
  · intro hz
    refine Finset.mem_image.mpr ⟨z, hz, ?_⟩
    have hzm := center_domino_row_eq (m := m) (k := k) t z hz
    rw [show z = ((⟨m, by omega⟩, z.2) : Fin (2 * m + 1) × Fin (2 * k)) from
      Prod.ext (Fin.ext hzm) rfl, mirror_cell_center]

/-- Клетка нижней половины — в точности зеркало соответствующей клетки
верхней половины. -/
theorem mirror_up_cell_eq {m k : ℕ} {x : Fin (2 * m + 1) × Fin (2 * k)}
    (hm : m < x.1.val) (hx : x.1.val < 2 * m + 1) :
    x = mirror_cell (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
      Fin m × Fin (2 * k))) := by
  have hb1 : (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
      Fin m × Fin (2 * k))).1.val = 2 * m + 1 - 1 - x.1.val := rfl
  have hb2 : (mirror_cell (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
      Fin m × Fin (2 * k)))).1.val =
      2 * m + 1 - 1 - (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
        Fin m × Fin (2 * k))).1.val := rfl
  have hcol : (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
      Fin m × Fin (2 * k))).2 = x.2 := rfl
  have hrow : (mirror_cell (up_cell ((⟨2 * m + 1 - 1 - x.1.val, by omega⟩, x.2) :
      Fin m × Fin (2 * k)))).1.val = x.1.val := by
    rw [hb2, hb1]
    omega
  exact (Prod.ext (Fin.ext hrow) hcol).symm

/-- Вложение покрытия `m x 2k` в зеркально-симметричное покрытие
`(2m+1) x 2k`: верхняя половина + канонические домино центральной строки +
зеркальный образ верхней половины. -/
noncomputable def up_cover {m k : ℕ} (R : PerfectCover m k) : PerfectCover (2 * m + 1) k :=
  PerfectCover.mk
    ((R.d_set.image up_domino) ∪
      ((Finset.univ : Finset (Fin k)).image (center_domino (m := m) (k := k))) ∪
      ((R.d_set.image up_domino).image (mirror_domino (n := 2 * m + 1) (k := k))))
    (by
      classical
      set T : Finset (Domino (2 * m + 1) k) := R.d_set.image up_domino with hT
      set C : Finset (Domino (2 * m + 1) k) :=
        (Finset.univ : Finset (Fin k)).image (center_domino (m := m) (k := k)) with hC
      set B : Finset (Domino (2 * m + 1) k) :=
        T.image (mirror_domino (n := 2 * m + 1) (k := k)) with hB
      have hcardT : T.card = m * k := by
        rw [hT, Finset.card_image_of_injective _ up_domino_injective]
        exact R.d_card
      have hcardC : C.card = k := by
        rw [hC, Finset.card_image_of_injective _ center_domino_injective,
          Finset.card_univ, Fintype.card_fin]
      have hcardB : B.card = m * k := by
        rw [hB, Finset.card_image_of_injective _ mirror_domino_injective, hcardT]
      -- попарная дизъюнктность по строкам клеток
      have hne : ∀ d : Domino (2 * m + 1) k, d.carrier.Nonempty :=
        fun d => Finset.card_pos.mp (show 0 < d.carrier.card by have := d.card; omega)
      have hTC : Disjoint T C := by
        refine Finset.disjoint_right.mpr ?_
        intro d hdC hdT
        obtain ⟨z, hz⟩ := hne d
        obtain ⟨t, ht, hde⟩ := Finset.mem_image.mp hdC
        obtain ⟨d₀, hd₀, hde₂⟩ := Finset.mem_image.mp hdT
        have hzC : z ∈ (center_domino t).carrier := by rw [hde]; exact hz
        have hzT : z ∈ (up_domino d₀).carrier := by rw [hde₂]; exact hz
        have h1 : z.1.val = m := center_domino_row_eq t z hzC
        have h2 : z.1.val < m := up_domino_row_lt d₀ z hzT
        omega
      have hTB : Disjoint T B := by
        refine Finset.disjoint_right.mpr ?_
        intro d hdB hdT
        obtain ⟨z, hz⟩ := hne d
        obtain ⟨e, he, hde⟩ := Finset.mem_image.mp hdB
        obtain ⟨d₀, hd₀, hde₂⟩ := Finset.mem_image.mp he
        obtain ⟨d₂, hd₂, hde₃⟩ := Finset.mem_image.mp hdT
        have hzB : z ∈ (mirror_domino (up_domino d₀)).carrier := by
          rw [hde₂, hde]; exact hz
        have hzT : z ∈ (up_domino d₂).carrier := by rw [hde₃]; exact hz
        have h1 : z.1.val > m := mirror_up_row_gt d₀ z hzB
        have h2 : z.1.val < m := up_domino_row_lt d₂ z hzT
        omega
      have hCB : Disjoint C B := by
        refine Finset.disjoint_right.mpr ?_
        intro d hdB hdC
        obtain ⟨z, hz⟩ := hne d
        obtain ⟨e, he, hde⟩ := Finset.mem_image.mp hdB
        obtain ⟨d₀, hd₀, hde₂⟩ := Finset.mem_image.mp he
        obtain ⟨t, ht, hde₃⟩ := Finset.mem_image.mp hdC
        have hzB : z ∈ (mirror_domino (up_domino d₀)).carrier := by
          rw [hde₂, hde]; exact hz
        have hzC : z ∈ (center_domino t).carrier := by rw [hde₃]; exact hz
        have h1 : z.1.val > m := mirror_up_row_gt d₀ z hzB
        have h2 : z.1.val = m := center_domino_row_eq t z hzC
        omega
      have hdisjB : Disjoint (T ∪ C) B := Finset.disjoint_union_left.mpr ⟨hTB, hCB⟩
      rw [Finset.card_union_of_disjoint hdisjB, Finset.card_union_of_disjoint hTC,
        hcardT, hcardC, hcardB]
      ring)
    (by
      intro x
      have hxl : x.1.val < 2 * m + 1 := x.1.isLt
      rcases Nat.lt_trichotomy x.1.val m with hc | hc | hc
      · -- верхняя половина
        obtain ⟨d₀, hd₀, hy⟩ := R.covers ((⟨x.1.val, by have := x.1.isLt; omega⟩, x.2) :
          Fin m × Fin (2 * k))
        refine ⟨up_domino d₀, Finset.mem_union_left _ (Finset.mem_union_left _
          (Finset.mem_image_of_mem _ hd₀)), ?_⟩
        rw [up_domino_carrier]
        exact Finset.mem_image.mpr
          ⟨(⟨x.1.val, by have := x.1.isLt; omega⟩, x.2), hy, rfl⟩
      · -- центральная строка
        have hj : x.2.val < 2 * k := x.2.isLt
        have ht : x.2.val / 2 < k := by omega
        have hje : x.2.val = 2 * (x.2.val / 2) ∨ x.2.val = 2 * (x.2.val / 2) + 1 := by omega
        refine ⟨center_domino (m := m) (k := k) ⟨x.2.val / 2, ht⟩,
          Finset.mem_union_left _ (Finset.mem_union_right _
            (Finset.mem_image_of_mem _ (Finset.mem_univ _))), ?_⟩
        rw [center_domino_carrier]
        rcases hje with hje | hje
        · refine Finset.mem_insert.mpr (Or.inl ?_)
          exact Prod.ext (Fin.val_injective hc) (Fin.val_injective hje)
        · refine Finset.mem_insert.mpr (Or.inr ?_)
          exact Finset.mem_singleton.mpr
            (Prod.ext (Fin.val_injective hc) (Fin.val_injective hje))
      · -- нижняя половина: зеркало верхней
        have hc' : 2 * m + 1 - 1 - x.1.val < m := by omega
        obtain ⟨d₀, hd₀, hy⟩ := R.covers
          ((⟨2 * m + 1 - 1 - x.1.val, hc'⟩, x.2) : Fin m × Fin (2 * k))
        have hmem1 : up_domino d₀ ∈ R.d_set.image up_domino :=
          Finset.mem_image_of_mem _ hd₀
        have hmem2 : mirror_domino (up_domino d₀) ∈
            (R.d_set.image up_domino).image (mirror_domino (n := 2 * m + 1) (k := k)) :=
          Finset.mem_image_of_mem _ hmem1
        refine ⟨mirror_domino (up_domino d₀), Finset.mem_union_right _ hmem2, ?_⟩
        rw [mirror_domino_carrier]
        have hx2 : x.1.val < 2 * m + 1 := x.1.isLt
        refine Finset.mem_image.mpr
          ⟨up_cell ((⟨2 * m + 1 - 1 - x.1.val, hc'⟩, x.2) : Fin m × Fin (2 * k)), ?_, ?_⟩
        · rw [up_domino_carrier]
          exact Finset.mem_image.mpr
            ⟨(⟨2 * m + 1 - 1 - x.1.val, hc'⟩, x.2), hy, rfl⟩
        · exact (mirror_up_cell_eq (m := m) (by omega) hx2).symm)

/-! ## Структура домино в зеркально-замкнутом покрытии -/

/-- В зеркально-замкнутом покрытии каждое домино целиком в верхней половине,
целиком в центральной строке или целиком в нижней половине. -/
theorem fixed_domino_trichotomy {m k : ℕ} (hm : 1 ≤ m)
    (P : PerfectCover (2 * m + 1) k) (hfix : (mirror_cover P).d_set = P.d_set)
    {d : Domino (2 * m + 1) k} (hd : d ∈ P.d_set) :
    (∀ z ∈ d.carrier, z.1.val < m) ∨ (∀ z ∈ d.carrier, z.1.val = m) ∨
      (∀ z ∈ d.carrier, z.1.val > m) := by
  have hne : d.carrier.Nonempty := Finset.card_pos.mp
    (show 0 < d.carrier.card by have := d.card; omega)
  by_cases hcenter : ∃ z ∈ d.carrier, z.1.val = m
  · obtain ⟨z, hz, hzm⟩ := hcenter
    exact Or.inr (Or.inl (fixed_center_domino hm P hfix d hd z hz hzm))
  · push_neg at hcenter
    obtain ⟨z₀, hz₀⟩ := hne
    rcases Nat.lt_or_ge z₀.1.val m with hlt | hge
    · refine Or.inl ?_
      intro w hw
      by_cases hwz : w = z₀
      · rw [hwz]; exact hlt
      · have hpos := d.position z₀ hz₀ w hw (Ne.symm hwz)
        rcases hpos with ⟨_, h2⟩ | ⟨_, h2⟩
        · omega
        · have := hcenter w hw
          omega
    · refine Or.inr (Or.inr ?_)
      have hne0 := hcenter z₀ hz₀
      have hgt : z₀.1.val > m := by omega
      intro w hw
      by_cases hwz : w = z₀
      · rw [hwz]; exact hgt
      · have hpos := d.position z₀ hz₀ w hw (Ne.symm hwz)
        rcases hpos with ⟨_, h2⟩ | ⟨_, h2⟩
        · omega
        · have := hcenter w hw
          omega

/-- `t.val - 1` корректно укладывается в `Fin k` (замкнутый proof, независимый
от локального контекста — иначе rw по клеткам ломает мотив). -/
private theorem fin_pred_val_lt {k : ℕ} (t : Fin k) : t.val - 1 < k := by
  have hk : 0 < k := by have := t.isLt; omega
  omega

/-- В зеркально-замкнутом покрытии все канонические домино центральной строки
лежат в покрытии (индукция по столбцу). -/
theorem center_domino_mem_of_fixed {m k : ℕ} (hm : 1 ≤ m)
    (P : PerfectCover (2 * m + 1) k) (hfix : (mirror_cover P).d_set = P.d_set) :
    ∀ j : ℕ, ∀ t : Fin k, t.val < j →
      center_domino (m := m) (k := k) t ∈ P.d_set := by
  intro j
  induction j with
  | zero =>
    intro t ht
    have := t.isLt
    omega
  | succ j ih =>
    intro t ht
    rcases Nat.lt_succ_iff_lt_or_eq.mp ht with hlt | heq
    · exact ih t hlt
    · subst heq
      obtain ⟨d, hd, hxd⟩ := P.covers
        ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
          Fin (2 * m + 1) × Fin (2 * k))
      have hallm : ∀ z ∈ d.carrier, z.1.val = m :=
        fixed_center_domino hm P hfix d hd _ hxd rfl
      have hz₀ : ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
          Fin (2 * m + 1) × Fin (2 * k)) ∈ d.carrier := hxd
      have hz₀1 : ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
          Fin (2 * m + 1) × Fin (2 * k)).1.val = m := rfl
      have hz₀2 : ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
          Fin (2 * m + 1) × Fin (2 * k)).2.val = 2 * t.val := rfl
      have hwex : ∃ w ∈ d.carrier,
          w ≠ ((⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩) :
            Fin (2 * m + 1) × Fin (2 * k)) := by
        by_contra hall0
        push_neg at hall0
        have hsub : d.carrier ⊆
            ({(⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩)} :
              Finset (Fin (2 * m + 1) × Fin (2 * k))) :=
          fun u hu => Finset.mem_singleton.mpr (hall0 u hu)
        have hle := Finset.card_le_card hsub
        rw [Finset.card_singleton] at hle
        have hcard := d.card
        omega
      obtain ⟨w, hw, hwz⟩ := hwex
      have hpos := d.position _ hz₀ w hw (Ne.symm hwz)
      have hpair : ({(⟨m, by omega⟩, ⟨2 * t.val, by have := t.isLt; omega⟩),
          w} : Finset (Fin (2 * m + 1) × Fin (2 * k))) = d.carrier := by
        refine Finset.eq_of_subset_of_card_le ?_ ?_
        · intro u hu
          rcases Finset.mem_insert.mp hu with hu' | hu'
          · rw [hu']; exact hz₀
          · rw [Finset.mem_singleton.mp hu']; exact hw
        · rw [Finset.card_insert_of_notMem
            (by intro h; exact hwz (Finset.mem_singleton.mp h).symm),
            Finset.card_singleton]
          have hcard := d.card
          omega
      rcases hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · -- горизонтально: столбец w = 2t ± 1
        rcases h2 with h3 | h3
        · -- w.2.val = 2t + 1: d = center_domino t
          have hcol : w.2.val = 2 * t.val + 1 := by omega
          have hwm : w.1.val = m := hallm w hw
          have hweq : w = ((⟨m, by omega⟩, ⟨2 * t.val + 1, by have := t.isLt; omega⟩) :
              Fin (2 * m + 1) × Fin (2 * k)) :=
            Prod.ext (Fin.val_injective hwm) (Fin.val_injective hcol)
          have hcarr : d.carrier =
              (center_domino (m := m) (k := k) t).carrier := by
            rw [← hpair, center_domino_carrier, hweq]
          have hdeq : d = center_domino (m := m) (k := k) t := domino_ext hcarr
          rw [← hdeq]
          exact hd
        · -- w.2.val = 2t - 1: противоречие с каноническим домино t-1
          have ht1 : 1 ≤ t.val := by omega
          have hte : ((⟨t.val - 1, fin_pred_val_lt t⟩ : Fin k)).val = t.val - 1 := rfl
          have hprev := ih ⟨t.val - 1, fin_pred_val_lt t⟩ (by omega)
          have hcol : w.2.val = 2 * (t.val - 1) + 1 := by omega
          have hwm : w.1.val = m := hallm w hw
          have hweq : w = ((⟨m, by omega⟩, ⟨2 * (t.val - 1) + 1, by have := t.isLt; omega⟩) :
              Fin (2 * m + 1) × Fin (2 * k)) :=
            Prod.ext (Fin.val_injective hwm) (Fin.val_injective hcol)
          have hwprev : w ∈
              (center_domino (m := m) (k := k) ⟨t.val - 1, fin_pred_val_lt t⟩).carrier := by
            rw [hweq, center_domino_carrier]
            exact Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
          have hdu := covers_unique P d hd
            (center_domino (m := m) (k := k) ⟨t.val - 1, fin_pred_val_lt t⟩) hprev w hw hwprev
          rw [hdu, center_domino_carrier] at hz₀
          rcases Finset.mem_insert.mp hz₀ with h4 | h4
          · have h5 := congrArg (fun (p : Fin (2 * m + 1) × Fin (2 * k)) => p.2.val) h4
            simp at h5
            have ht := t.isLt
            omega
          · have h5 := congrArg (fun (p : Fin (2 * m + 1) × Fin (2 * k)) => p.2.val)
              (Finset.mem_singleton.mp h4)
            simp at h5
            have ht := t.isLt
            omega
      · -- вертикальное домино в центральной строке невозможно
        have hwm : w.1.val = m := hallm w hw
        rcases h2 with h3 | h3
        · exact absurd h3 (by omega)
        · exact absurd h3 (by omega)

end Unsorry.Egmo2022P5
