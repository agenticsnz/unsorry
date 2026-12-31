import Mathlib

open Filter Topology Real

theorem putnam_1995_a3 (relation : (Fin 9 → ℤ) → (Fin 9 → ℤ) → Prop)
(digits_to_num : (Fin 9 → ℤ) → ℤ)
(hdigits_to_num : digits_to_num = fun dig => ∑ i : Fin 9, (dig i) * 10^i.1)
(hrelation : ∀ d e : (Fin 9 → ℤ), relation d e ↔ (∀ i : Fin 9, d i < 10 ∧ d i ≥ 0 ∧ e i < 10 ∧ e i ≥ 0) ∧ (∀ i : Fin 9, 7 ∣ (digits_to_num (fun j : Fin 9 => if j = i then e j else d j))))
: ∀ d e f : (Fin 9 → ℤ), ((relation d e) ∧ (relation e f)) → (∀ i : Fin 9, 7 ∣ d i - f i) := by
  have changeDigit (x y : Fin 9 → ℤ) (h : relation x y) (i : Fin 9) :
      7 ∣ digits_to_num x + (y i - x i) * 10^i.val := by
    have hd := ((hrelation x y).mp h).2 i
    have he : digits_to_num (fun j => if j = i then y j else x j) =
        digits_to_num x + (y i - x i) * 10^i.val := by
      rw [hdigits_to_num]
      change (∑ j : Fin 9, (if j = i then y j else x j) * 10^j.val) = _
      calc
        _ = ∑ j : Fin 9, (x j * 10^j.val +
            if j = i then (y i - x i) * 10^i.val else 0) := by
          apply Finset.sum_congr rfl
          intro j _
          by_cases hj : j = i
          · subst j
            rw [if_pos rfl, if_pos rfl]
            ring
          · simp [hj]
        _ = _ := by simp [Finset.sum_add_distrib]
    rwa [he] at hd
  intro d e f h i
  have total : (7 : ℤ) ∣ 8 * digits_to_num d + digits_to_num e := by
    have hs := Finset.dvd_sum (s := Finset.univ) (fun j _ => changeDigit d e h.1 j)
    simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, sub_mul, Finset.sum_sub_distrib] at hs
    rw [hdigits_to_num] at hs ⊢
    convert hs using 1
    ring
  have hd := changeDigit d e h.1 i
  have he := changeDigit e f h.2 i
  have hprod : (7 : ℤ) ∣ (d i - f i) * 10^i.val := by
    rw [sub_mul] at hd he ⊢
    omega
  have hp : Prime (7 : ℤ) := by norm_num
  exact (hp.dvd_or_dvd hprod).resolve_right
    (fun hpow => (by norm_num : ¬ (7 : ℤ) ∣ 10) (hp.dvd_of_dvd_pow hpow))
