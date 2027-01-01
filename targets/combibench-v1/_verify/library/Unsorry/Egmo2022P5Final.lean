import Mathlib
import Unsorry.Egmo2022P5
import Unsorry.EgmoOddFixed

set_option linter.unusedVariables false

/-!
# EGMO 2022 Problem 5 — финальная сборка

`f(n, 2k)` — число покрытий доски `n x 2k` домино. Ответ:
`n` нечётно и `f(n, 2k)` нечётно при всех `k > 0` ⇔ `n = 2^m - 1` (m > 0).

Содержательные леммы уже доказаны (основной модуль + изоляция EgmoOddFixed):
- `card_cover_one (k)` : `Fintype.card (PerfectCover 1 k) = 1`
- `card_cover_empty (k)` : `Fintype.card (PerfectCover 0 k) = 1`
- `claimB (k) (hk : 0 < k)` : `Even (Fintype.card (PerfectCover (2*k) k))`
- `odd_cover_iff_odd_half (hm : 1 ≤ m) (hk : 0 < k)` :
  `Odd (card (PerfectCover (2*m+1) k)) ↔ Odd (card (PerfectCover m k))`

Осталось собрать индукцию по `n`. Каркас ниже: `Good`/`Mersenne` предикаты,
несколько арифметических связок (стабы), итоговая `egmo_2022_p5` (стаб).
Заполнять стабы по одному, каждую проверять `lake build Unsorry.Egmo2022P5Final --wfail`.
Порядок индукции в `egmo_2022_p5` (подсказка):
  `n=0`  → l False (left: n>0 ложно; right: mersenne_not_zero).
  `n=1`  → l True (card_cover_one, k>0 → 1>0, Odd 1); r True (mersenne_one).
  `n` чётн., n=2k, k≥1 → l False (claimB даёт Even card, против Odd; mersenne_odd против r).
  `n` нечётн. >1, n=2m+1, m≥1 → обе стороны через odd_cover_iff_odd_half по IH на m=(n-1)/2.
-/

namespace Unsorry.Egmo2022P5Final
open Unsorry.Egmo2022P5
open Unsorry.EgmoOddFixed

/-- Свойство-цель: `n > 0` и для всех `k > 0` число покрытий `n x 2k` нечётно. -/
def Good (n : ℕ) : Prop := n > 0 ∧ ∀ k : ℕ, k > 0 → Odd (Fintype.card (PerfectCover n k))

/-- Числа Мерсенна `2^m - 1` с `m > 0`. -/
def Mersenne (n : ℕ) : Prop := ∃ m : ℕ, m > 0 ∧ 2 ^ m - 1 = n

/-- n=0 не является числом Мерсенна. -/
lemma mersenne_not_zero : ¬ Mersenne 0 := by
  rintro ⟨m, hm, h⟩
  obtain ⟨r, hr⟩ : ∃ r, m = r + 1 := ⟨m - 1, by omega⟩
  subst hr
  have hge : 2 ^ (r + 1) = 2 ^ r * 2 := by rw [Nat.pow_succ]
  have hpos2 : 0 < 2 ^ r := by positivity
  omega

/-- n=1 является числом Мерсенна (m=1). -/
lemma mersenne_one : Mersenne 1 := by
  exact ⟨1, by norm_num, by norm_num⟩

/-- 2^m - 1 (m > 0) нечётно: если n = 2^m - 1 с m>0, то ¬ Even n. -/
lemma mersenne_not_even {n : ℕ} (h : Mersenne n) : ¬ Even n := by
  obtain ⟨m, hm, hmn⟩ := h
  obtain ⟨r, hr⟩ : ∃ r, m = r + 1 := ⟨m - 1, by omega⟩
  subst hr
  have hge : 2 ^ (r + 1) = 2 ^ r * 2 := by rw [Nat.pow_succ]
  have hpos2 : 0 < 2 ^ r := by positivity
  intro he
  obtain ⟨j, hj⟩ := he
  -- n = 2^r * 2 - 1 нечётно, hj : n = 2*j — противоречие по модулю 2
  omega

/-- n = 2m+1 с m ≥ 1, и m — число Мерсенна ⟹ n — число Мерсенна.
Точно: `m = 2^j - 1` (j ≥ 1) даёт `n = 2^(j+1) - 1`. -/
lemma mersenne_of_half {n m j : ℕ} (hn : n = 2 * m + 1) (hm : 1 ≤ m)
    (hmj : m = 2 ^ j - 1) (hj : 0 < j) : Mersenne n := by
  refine ⟨j + 1, by omega, ?_⟩
  -- 2^(j+1) = 2*2^j, тогда n = 2*(2^j - 1) + 1 = 2^(j+1) - 1
  have hpow : 2 ^ (j + 1) = 2 ^ j * 2 := by rw [Nat.pow_succ]
  have hj1 : 0 < 2 ^ j := by positivity
  omega

/-- n = 2m+1, 1 ≤ m, и для всех k>0 card(PerfectCover m k) нечётно
⟹ Для всех k>0 card(PerfectCover n k) нечётно.
Это ровно `odd_cover_iff_odd_half` □. -/
lemma good_of_half_odd {n m : ℕ} (hn : n = 2 * m + 1) (hm : 1 ≤ m)
    (hg : ∀ k : ℕ, k > 0 → Odd (Fintype.card (PerfectCover m k))) :
    ∀ k : ℕ, k > 0 → Odd (Fintype.card (PerfectCover n k)) := by
  intro k hk
  rw [hn]
  exact (odd_cover_iff_odd_half hm hk).mpr (hg k hk)

/-- n чётное, n = 2k, 0 < k ⟹ не все: найдётся k>0 с чётным card. -/
lemma not_good_even {n k : ℕ} (hn : n = 2 * k) (hk : 0 < k) : ¬ Good n := by
  intro hg
  obtain ⟨hpos, hall⟩ := hg
  obtain ⟨t, ht⟩ := hall k hk   -- Odd (card (PerfectCover n k))
  obtain ⟨j, hj⟩ := claimB k hk -- Even (card (PerfectCover (2*k) k))
  rw [← hn] at hj               -- Even (card (PerfectCover n k))
  omega

/-- Вспомогательное: `2^r ≥ 2` при `r ≥ 1` (succ-форма + positivity). -/
private lemma two_pow_ge_two {r : ℕ} (hr : 1 ≤ r) : 2 ≤ 2 ^ r := by
  obtain ⟨s, hs⟩ : ∃ s, r = s + 1 := ⟨r - 1, by omega⟩
  subst hs
  have hge : 2 ^ (s + 1) = 2 ^ s * 2 := by rw [Nat.pow_succ]
  have hpos2 : 0 < 2 ^ s := by positivity
  omega

/-- Итоговая теорема. -/
theorem egmo_2022_p5 : {n | n > 0 ∧ ∀ k > 0, Odd (Fintype.card (PerfectCover n k))} =
    (({x | ∃ m > 0, 2 ^ m - 1 = x}) : Set ℕ) := by
  ext n
  simp only [Set.mem_setOf_eq]
  constructor
  · -- прямая: Good n → Mersenne n (сильная индукция по n)
    intro hg
    revert hg
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro hg
      obtain ⟨hpos, hall⟩ := hg
      rcases Nat.even_or_odd n with he | ho
      · -- чётное: n = 2k; k = 0 противоречит n > 0, k > 0 — claimB против Odd
        obtain ⟨k, hk⟩ := he
        subst hk
        rcases Nat.eq_zero_or_pos k with h0 | hk0
        · omega
        · have hk2 : k + k = 2 * k := by omega
          exact absurd (⟨hpos, hall⟩ : Good (k + k)) (not_good_even hk2 hk0)
      · -- нечётное: n = 2m+1; m = 0 → n = 1; иначе IH на m
        obtain ⟨m, hm⟩ := ho
        subst hm
        rcases Nat.eq_zero_or_pos m with h0 | hm1
        · subst h0
          exact mersenne_one
        · have hlt : m < 2 * m + 1 := by omega
          have hodd_m : ∀ k : ℕ, k > 0 → Odd (Fintype.card (PerfectCover m k)) := by
            intro k hk
            exact (odd_cover_iff_odd_half hm1 hk).mp (hall k hk)
          obtain ⟨j, hj, hmj⟩ := ih m hlt ⟨hm1, hodd_m⟩
          exact mersenne_of_half rfl hm1 hmj.symm hj
  · -- обратная: Mersenne n → Good n (сильная индукция по n)
    intro hm
    revert hm
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro hm
      obtain ⟨m, hmpos, hmn⟩ := hm
      obtain ⟨r, hr⟩ : ∃ r, m = r + 1 := ⟨m - 1, by omega⟩
      subst hr
      have hge : 2 ^ (r + 1) = 2 ^ r * 2 := by rw [Nat.pow_succ]
      have hpos2 : 0 < 2 ^ r := by positivity
      refine ⟨?_, ?_⟩
      · -- n = 2*2^r - 1 ≥ 1
        omega
      · intro k hk
        rcases Nat.lt_or_ge r 1 with hr1 | hr2
        · -- r = 0: n = 1, единственное покрытие 1 x 2k нечётно
          have hr0 : r = 0 := by omega
          subst hr0
          norm_num at hmn
          subst hmn
          rw [card_cover_one k]
          exact ⟨0, rfl⟩
        · -- r ≥ 1: n = 2*(2^r - 1) + 1, половина — Мерсенна (r ≥ 1), Good по IH
          have hp2 : 2 ≤ 2 ^ r := two_pow_ge_two hr2
          have hpow' : n = 2 * (2 ^ r - 1) + 1 := by omega
          have hlt : 2 ^ r - 1 < n := by omega
          obtain ⟨hp', hgp⟩ := ih (2 ^ r - 1) hlt ⟨r, hr2, rfl⟩
          exact good_of_half_odd hpow' (by omega) hgp k hk

end Unsorry.Egmo2022P5Final
