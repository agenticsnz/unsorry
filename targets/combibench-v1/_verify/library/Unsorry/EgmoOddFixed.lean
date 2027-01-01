import Mathlib
import Unsorry.Egmo2022P5

set_option linter.unusedVariables false

namespace Unsorry.EgmoOddFixed
open Unsorry.Egmo2022P5

/-!
Изолированный модуль подлемм CLAIM A (egmo-2022-p5): биекция неподвижных точек
зеркала с покрытием верхней половины. Все определения и вспомогательные леммы
берутся из Unsorry.Egmo2022P5 (import); ниже — только справка о сигнатурах,
rfl-скаффолдинг и подлеммы.
-/

/-! Справка: объекты и леммы Unsorry.Egmo2022P5. -/
-- structure Domino (n k) where carrier : Finset (Fin n × Fin (2*k)); card : carrier.card = 2;
--   position : ∀ i ∈ carrier, ∀ j ∈ carrier, i ≠ j → (i.1.val = j.1.val ∧ (i.2.val+1 = j.2.val ∨ j.2.val+1 = i.2.val)) ∨ (i.2.val = j.2.val ∧ (i.1.val+1 = j.1.val ∨ j.1.val+1 = i.1.val))
-- domino_ext : d.carrier = d'.carrier → d = d'
-- structure PerfectCover (n k) where d_set : Finset (Domino n k); d_card : d_set.card = n*k;
--   covers : ∀ i : Fin n × Fin (2*k), ∃ d ∈ d_set, i ∈ d.carrier
-- perfectCover_ext : P.d_set = P'.d_set → P = P'
-- covers_unique (P : PerfectCover n k) : ∀ d₁ ∈ P.d_set, ∀ d₂ ∈ P.d_set, ∀ x,
--   x ∈ d₁.carrier → x ∈ d₂.carrier → d₁ = d₂
-- mirror_cell (x : Fin n × Fin (2*k)) : Fin n × Fin (2*k) := (⟨n-1-x.1.val, _⟩, x.2)
-- mirror_cell_involutive : Function.Involutive (mirror_cell (n := n) (k := k))
-- mirror_domino (d : Domino n k) : Domino n k
-- mirror_domino_carrier (d) : (mirror_domino d).carrier = d.carrier.image (mirror_cell (n := n) (k := k))
-- mirror_domino_involutive : Function.Involutive (mirror_domino (n := n) (k := k))
-- mirror_domino_mem_of_fixed (P : PerfectCover n k) (hfix : (mirror_cover P).d_set = P.d_set)
--   (hd : d ∈ P.d_set) : mirror_domino d ∈ P.d_set
-- mirror_cover (P : PerfectCover n k) : PerfectCover n k
-- mirror_cover_carrier (P) : (mirror_cover P).d_set = P.d_set.image (mirror_domino (n := n) (k := k))
-- mirror_cover_involutive : Function.Involutive (mirror_cover (n := n) (k := k))
-- up_cell (x : Fin m × Fin (2*k)) : Fin (2*m+1) × Fin (2*k) := (⟨x.1.val, _⟩, x.2)
-- up_domino (d : Domino m k) : Domino (2*m+1) k
-- up_domino_carrier (d) : (up_domino d).carrier = d.carrier.image up_cell
-- up_domino_row_lt (d : Domino m k) : ∀ z ∈ (up_domino d).carrier, z.1.val < m
-- up_domino_injective : Function.Injective (up_domino (m := m) (k := k))
-- center_domino (t : Fin k) : Domino (2*m+1) k
-- center_domino_carrier (t) : (center_domino (m := m) (k := k) t).carrier =
--   {(⟨m, _⟩, ⟨2*t.val, _⟩), (⟨m, _⟩, ⟨2*t.val+1, _⟩)}
-- center_domino_row_eq (t) : ∀ z ∈ (center_domino (m := m) (k := k) t).carrier, z.1.val = m
-- center_domino_mirror (t) : mirror_domino (center_domino (m := m) (k := k) t) = center_domino (m := m) (k := k) t
-- down_domino (d : Domino (2*m+1) k) (h : ∀ z ∈ d.carrier, z.1.val < m) : Domino m k
-- down_domino_carrier (d) (h) : (down_domino d h).carrier = d.carrier.attach.image
--   (fun p : {z // z ∈ d.carrier} => ((⟨p.val.1.val, h p.val p.property⟩, p.val.2) : Fin m × Fin (2*k)))
-- top_filter_cover (hm : 1 ≤ m) (P : PerfectCover (2*m+1) k) (hfix : (mirror_cover P).d_set = P.d_set)
--   (x) (hx : x.1.val < m) : ∃ d ∈ P.d_set, (∀ z ∈ d.carrier, z.1.val < m) ∧ x ∈ d.carrier
-- top_filter_card (hm : 1 ≤ m) (P : PerfectCover (2*m+1) k) (hfix) :
--   (P.d_set.filter (fun d : Domino (2*m+1) k => ∀ z ∈ d.carrier, z.1.val < m)).card = m * k
-- fixed_domino_trichotomy (hm : 1 ≤ m) (P : PerfectCover (2*m+1) k) (hfix) (hd : d ∈ P.d_set) :
--   (∀ z ∈ d.carrier, z.1.val < m) ∨ (∀ z ∈ d.carrier, z.1.val = m) ∨ (∀ z ∈ d.carrier, z.1.val > m)
-- center_domino_mem_of_fixed (hm : 1 ≤ m) (P : PerfectCover (2*m+1) k) (hfix) :
--   ∀ j : ℕ, ∀ t : Fin k, t.val < j → center_domino (m := m) (k := k) t ∈ P.d_set
-- down_cover (hm : 1 ≤ m) (P : PerfectCover (2*m+1) k) (hfix : (mirror_cover P).d_set = P.d_set) : PerfectCover m k
-- up_cover (R : PerfectCover m k) : PerfectCover (2*m+1) k

/-- Скаффолдинг: развёртки up_cover / down_cover (rfl). -/
lemma up_cover_dset {m k : ℕ} (R : PerfectCover m k) :
    (up_cover (m := m) (k := k) R).d_set =
      ((R.d_set.image up_domino) ∪
        ((Finset.univ : Finset (Fin k)).image (center_domino (m := m) (k := k))) ∪
        ((R.d_set.image up_domino).image (mirror_domino (n := 2 * m + 1) (k := k)))) := rfl

lemma down_cover_dset {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set) :
    (down_cover hm P hfix).d_set =
      (P.d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)).attach.image
        (fun p : {d // d ∈ P.d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m)} =>
          down_domino p.val (Finset.mem_filter.mp p.property).2) := rfl

/-- Скаффолдинг: арифметика строк зеркала и вложения. -/
lemma mirror_cell_row {n k : ℕ} (x : Fin n × Fin (2 * k)) :
    (mirror_cell x).1.val = n - 1 - x.1.val := rfl

lemma up_cell_row {m k : ℕ} (x : Fin m × Fin (2 * k)) : (up_cell x).1.val = x.1.val := rfl

/-- Общий roundtrip: если `g (F x hx) = x` на `s`, то образ `attach.image F`
после `g` возвращается в `s`. -/
lemma image_attach_roundtrip {α β : Type*} [DecidableEq α] [DecidableEq β] (s : Finset α)
    (F : (x : α) → x ∈ s → β) (g : β → α) (hg : ∀ (x : α) (hx : x ∈ s), g (F x hx) = x) :
    ((s.attach.image fun p : {w // w ∈ s} => F p.val p.property).image g) = s := by
  ext x
  constructor
  · intro hx
    rw [Finset.mem_image] at hx
    obtain ⟨y, hy, hyx⟩ := hx
    rw [Finset.mem_image] at hy
    obtain ⟨p, hp, rfl⟩ := hy
    have hxp : x = p.val := hyx.symm.trans (hg p.val p.property)
    cases hxp
    exact p.property
  · intro hx
    refine Finset.mem_image.mpr ⟨F x hx, ?_, hg x hx⟩
    exact Finset.mem_image.mpr ⟨⟨x, hx⟩, Finset.mem_attach _ _, rfl⟩

/-- Roundtrip №2: элементы `s.image f` возвращаются на `s`. -/
lemma image_attach_roundtrip2 {α β : Type*} [DecidableEq α] [DecidableEq β] (s : Finset α)
    (f : α → β) (F : (y : β) → y ∈ s.image f → α)
    (hF : ∀ (x : α) (hx : x ∈ s), F (f x) (Finset.mem_image_of_mem f hx) = x) :
    ((s.image f).attach.image fun p : {w // w ∈ s.image f} => F p.val p.property) = s := by
  ext x
  constructor
  · intro hx
    rw [Finset.mem_image] at hx
    obtain ⟨p, hp, rfl⟩ := hx
    obtain ⟨q, hq⟩ := p
    obtain ⟨z, hz, rfl⟩ := Finset.mem_image.mp hq
    have h4 : F (f z) hq = F (f z) (Finset.mem_image_of_mem f hz) :=
      congrArg (F (f z)) (proof_irrel hq (Finset.mem_image_of_mem f hz))
    rw [h4, hF z hz]
    exact hz
  · intro hx
    refine Finset.mem_image.mpr
      ⟨⟨f x, Finset.mem_image_of_mem f hx⟩, Finset.mem_attach _ _, hF x hx⟩

/-! ## Подлеммы (цели Goedel) -/

theorem down_up_domino {m k : ℕ} (d : Domino (2 * m + 1) k)
    (h : ∀ z ∈ d.carrier, z.1.val < m) :
    up_domino (down_domino d h) = d := by
  apply domino_ext
  rw [up_domino_carrier, down_domino_carrier]
  exact image_attach_roundtrip d.carrier
    (fun z hz => ((⟨z.1.val, h z hz⟩, z.2) : Fin m × Fin (2 * k))) up_cell
    (fun z hz => Prod.ext (Fin.ext rfl) rfl)

theorem up_down_domino {m k : ℕ} (d : Domino m k) :
    down_domino (up_domino d) (up_domino_row_lt d) = d := by
  apply domino_ext
  rw [down_domino_carrier]
  exact image_attach_roundtrip2 d.carrier up_cell
    (fun y hy => ((⟨y.1.val, (up_domino_row_lt d) y hy⟩, y.2) : Fin m × Fin (2 * k)))
    (fun z hz => Prod.ext (Fin.ext (up_cell_row z)) rfl)

theorem up_cover_filter_top {m k : ℕ} (R : PerfectCover m k) :
    ((up_cover R).d_set.filter (fun d : Domino (2 * m + 1) k => ∀ z ∈ d.carrier, z.1.val < m))
      = R.d_set.image up_domino := by
  ext d
  constructor
  · intro hd
    have hd1 : d ∈ (up_cover R).d_set := (Finset.mem_filter.mp hd).1
    have htop : ∀ z ∈ d.carrier, z.1.val < m := (Finset.mem_filter.mp hd).2
    rw [up_cover_dset] at hd1
    simp only [Finset.mem_union] at hd1
    rcases hd1 with (hT | hC) | hB
    · exact hT
    · obtain ⟨t, -, hde⟩ := Finset.mem_image.mp hC
      obtain ⟨z, hz⟩ := Finset.card_pos.mp
        (show 0 < d.carrier.card by have := d.card; omega)
      rw [← hde] at htop hz
      have h1 := htop z hz
      have h2 := center_domino_row_eq t z hz
      omega
    · obtain ⟨e, he, hde⟩ := Finset.mem_image.mp hB
      obtain ⟨d₀, hd₀, hdv⟩ := Finset.mem_image.mp he
      obtain ⟨z, hz⟩ := Finset.card_pos.mp
        (show 0 < d.carrier.card by have := d.card; omega)
      rw [← hde, ← hdv] at htop hz
      have h1 := htop z hz
      have h2 := mirror_up_row_gt d₀ z hz
      omega
  · intro hd
    obtain ⟨d₀, hd₀, rfl⟩ := Finset.mem_image.mp hd
    refine Finset.mem_filter.mpr ⟨?_, up_domino_row_lt d₀⟩
    rw [up_cover_dset]
    simp only [Finset.mem_union]
    exact Or.inl (Or.inl (Finset.mem_image_of_mem _ hd₀))

theorem up_cover_mirror_fixed {m k : ℕ} (hm : 1 ≤ m) (R : PerfectCover m k) :
    (mirror_cover (up_cover R)).d_set = (up_cover R).d_set := by
  rw [mirror_cover_carrier, up_cover_dset]
  ext d
  constructor
  · intro hd
    rw [Finset.mem_image] at hd
    obtain ⟨e, he, hde⟩ := hd
    simp only [Finset.mem_union] at he
    rcases he with (heA | heB) | heC
    · rw [← hde]
      simp only [Finset.mem_union]
      exact Or.inr (Finset.mem_image.mpr ⟨e, heA, rfl⟩)
    · obtain ⟨t, -, rfl⟩ := Finset.mem_image.mp heB
      rw [← hde, center_domino_mirror]
      simp only [Finset.mem_union]
      exact Or.inl (Or.inr (Finset.mem_image_of_mem _ (Finset.mem_univ _)))
    · obtain ⟨d₀, hd₀, rfl⟩ := Finset.mem_image.mp heC
      rw [← hde, mirror_domino_involutive]
      simp only [Finset.mem_union]
      exact Or.inl (Or.inl hd₀)
  · intro hd
    simp only [Finset.mem_union] at hd
    rcases hd with (hA | hB) | hC
    · refine Finset.mem_image.mpr ⟨mirror_domino d, ?_, mirror_domino_involutive d⟩
      simp only [Finset.mem_union]
      exact Or.inr (Finset.mem_image.mpr ⟨d, hA, rfl⟩)
    · obtain ⟨t, -, rfl⟩ := Finset.mem_image.mp hB
      refine Finset.mem_image.mpr ⟨center_domino t, ?_, center_domino_mirror t⟩
      simp only [Finset.mem_union]
      exact Or.inl (Or.inr (Finset.mem_image_of_mem _ (Finset.mem_univ _)))
    · obtain ⟨d₀, hd₀, rfl⟩ := Finset.mem_image.mp hC
      refine Finset.mem_image.mpr ⟨d₀, ?_, rfl⟩
      simp only [Finset.mem_union]
      exact Or.inl (Or.inl hd₀)

theorem down_cover_up_cover {m k : ℕ} (hm : 1 ≤ m) (R : PerfectCover m k) :
    down_cover hm (up_cover R) (up_cover_mirror_fixed hm R) = R := by
  refine perfectCover_ext (Finset.eq_of_subset_of_card_le ?_ ?_)
  · intro d hd
    rw [down_cover_dset] at hd
    rw [Finset.mem_image] at hd
    obtain ⟨p, hp, hpd⟩ := hd
    have hpd2 : down_domino p.val ((Finset.mem_filter.mp p.property).2) = d := hpd
    have h1 : p.val ∈ R.d_set.image up_domino := by
      rw [← up_cover_filter_top]
      exact p.property
    obtain ⟨d₀, hd₀, hdv⟩ := Finset.mem_image.mp h1
    have hbridge : down_domino (up_domino d₀) (up_domino_row_lt d₀)
        = down_domino p.val ((Finset.mem_filter.mp p.property).2) := by
      simp [hdv]
    have hfin : d = d₀ := hpd2.symm.trans (hbridge.symm.trans (up_down_domino d₀))
    rw [hfin]
    exact hd₀
  · have h1 := R.d_card
    have h2 := (down_cover hm (up_cover R) (up_cover_mirror_fixed hm R)).d_card
    omega

theorem up_cover_down_cover {m k : ℕ} (hm : 1 ≤ m) (P : PerfectCover (2 * m + 1) k)
    (hfix : (mirror_cover P).d_set = P.d_set) :
    up_cover (down_cover hm P hfix) = P := by
  refine perfectCover_ext (Finset.eq_of_subset_of_card_le ?_ ?_)
  · intro d hd
    rw [up_cover_dset] at hd
    simp only [Finset.mem_union] at hd
    rcases hd with (h | hC) | hB
    · rw [Finset.mem_image] at h
      obtain ⟨e, he, hde⟩ := h
      rw [down_cover_dset] at he
      rw [Finset.mem_image] at he
      obtain ⟨p, hp, hpe⟩ := he
      have hpe2 : down_domino p.val ((Finset.mem_filter.mp p.property).2) = e := hpe
      have h2 := down_up_domino p.val ((Finset.mem_filter.mp p.property).2)
      rw [← hde, ← hpe2, h2]
      exact (Finset.mem_filter.mp p.property).1
    · rw [Finset.mem_image] at hC
      obtain ⟨t, -, hde⟩ := hC
      rw [← hde]
      exact center_domino_mem_of_fixed hm P hfix (t.val + 1) t (Nat.lt_succ_self t)
    · rw [Finset.mem_image] at hB
      obtain ⟨f, hf, hfd⟩ := hB
      rw [Finset.mem_image] at hf
      obtain ⟨p, hp, hpf⟩ := hf
      rw [down_cover_dset] at hp
      rw [Finset.mem_image] at hp
      obtain ⟨q, hq, hqp⟩ := hp
      have hqp2 : down_domino q.val ((Finset.mem_filter.mp q.property).2) = p := hqp
      have h2 := down_up_domino q.val ((Finset.mem_filter.mp q.property).2)
      rw [← hfd, ← hpf, ← hqp2, h2]
      exact mirror_domino_mem_of_fixed P hfix (Finset.mem_filter.mp q.property).1
  · have h1 := P.d_card
    have h2 := (up_cover (down_cover hm P hfix)).d_card
    omega

/-- Зеркальное покрытие неподвижно как функция тогда и только тогда, когда его
множество домино зеркально-инвариантно. -/
lemma mirror_cover_fixed_equiv {n k : ℕ} (P : PerfectCover n k) :
    mirror_cover P = P ↔ (mirror_cover P).d_set = P.d_set := by
  constructor
  · intro h
    exact congrArg PerfectCover.d_set h
  · intro h
    exact perfectCover_ext h

/-- Формы «зеркально неподвижно как функция» и «множество домино зеркально-
инвариантно» задают биективные подтипы. -/
noncomputable def mirror_dset_equiv {m k : ℕ} :
    {x : PerfectCover (2 * m + 1) k // mirror_cover x = x}
      ≃ {P : PerfectCover (2 * m + 1) k // (mirror_cover P).d_set = P.d_set} where
  toFun := fun P => ⟨P.1, (mirror_cover_fixed_equiv P.1).1 P.2⟩
  invFun := fun P => ⟨P.1, (mirror_cover_fixed_equiv P.1).2 P.2⟩
  left_inv := by intro P; apply Subtype.ext; rfl
  right_inv := by intro P; apply Subtype.ext; rfl

/-- Биекция между зеркально-неподвижными покрытиями доски (2m+1)x2k и
покрытиями доски m x 2k (форма: множество домино зеркально-инвариантно). -/
noncomputable def fixed_cover_equiv {m k : ℕ} (hm : 1 ≤ m) :
    {P : PerfectCover (2 * m + 1) k // (mirror_cover P).d_set = P.d_set} ≃ PerfectCover m k where
  toFun := fun P => down_cover hm P.1 P.2
  invFun := fun R =>
    (⟨up_cover R, up_cover_mirror_fixed hm R⟩ :
      {P : PerfectCover (2 * m + 1) k // (mirror_cover P).d_set = P.d_set})
  left_inv := by
    intro P
    apply Subtype.ext
    exact up_cover_down_cover hm P.1 P.2
  right_inv := by
    intro R
    exact down_cover_up_cover hm R

theorem fixed_cover_equiv_card {m k : ℕ} (hm : 1 ≤ m) :
    Fintype.card {P : PerfectCover (2 * m + 1) k // (mirror_cover P).d_set = P.d_set}
      = Fintype.card (PerfectCover m k) := by
  exact Fintype.card_congr (fixed_cover_equiv hm)

theorem odd_cover_iff_odd_half {m k : ℕ} (hm : 1 ≤ m) (hk : 0 < k) :
    Odd (Fintype.card (PerfectCover (2 * m + 1) k)) ↔
      Odd (Fintype.card (PerfectCover m k)) := by
  have h := odd_card_iff_odd_fixed (mirror_cover_involutive (n := 2 * m + 1) (k := k))
  rw [h]
  -- переходим к Nat.card (инстанс-независимо), затем соединяем через биекции
  have hc : Nat.card {x : PerfectCover (2 * m + 1) k // mirror_cover x = x}
      = Nat.card (PerfectCover m k) := by
    rw [Nat.card_congr
      (mirror_dset_equiv : {x : PerfectCover (2 * m + 1) k // mirror_cover x = x}
          ≃ {P : PerfectCover (2 * m + 1) k // (mirror_cover P).d_set = P.d_set})]
    rw [Nat.card_congr (fixed_cover_equiv hm)]
  simp [← Nat.card_eq_fintype_card, hc]

end Unsorry.EgmoOddFixed
