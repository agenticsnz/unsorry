import Mathlib

open MvPolynomial

theorem putnam_2003_a2 (n : ℕ)
    (hn : 0 < n)
    (a b : Fin n → ℝ)
    (abnneg : ∀ i, a i ≥ 0 ∧ b i ≥ 0) :
    (∏ i, a i) ^ ((1 : ℝ) / n) +
    (∏ i, b i) ^ ((1 : ℝ) / n) ≤
    (∏ i, (a i + b i)) ^ ((1 : ℝ) / n) := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  let d (i : Fin n) := a i + b i
  by_cases h : ∃ i, d i = 0
  · obtain ⟨i, hi⟩ := h
    have ha := (abnneg i).1
    have hb := (abnneg i).2
    unfold d at hi
    have h₁ : ∏ j, a j = 0 := Finset.prod_eq_zero (Finset.mem_univ i) (by linarith)
    have h₂ : ∏ j, b j = 0 := Finset.prod_eq_zero (Finset.mem_univ i) (by linarith)
    have h₃ : ∏ j, (a j + b j) = 0 := Finset.prod_eq_zero (Finset.mem_univ i) hi
    rw [h₁, h₂, h₃, Real.zero_rpow (by positivity : (1 : ℝ) / n ≠ 0), zero_add]
  push Not at h
  have hd (i : Fin n) : 0 < d i :=
    lt_of_le_of_ne (add_nonneg (abnneg i).1 (abnneg i).2) (h i).symm
  have hp : 0 < ∏ i, d i := Finset.prod_pos fun i _ => hd i
  have avg (v : Fin n → ℝ) (hv : ∀ i, 0 ≤ v i) :
      (∏ i, v i) ^ ((1 : ℝ) / n) / (∏ i, d i) ^ ((1 : ℝ) / n) ≤
      (∑ i, v i / d i) / n := by
    have hg := Real.geom_mean_le_arith_mean Finset.univ (fun _ : Fin n => (1 : ℝ))
      (fun i => v i / d i) (fun _ _ => zero_le_one) (by simpa using hn')
      (fun i _ => div_nonneg (hv i) (hd i).le)
    rw [← Real.div_rpow (Finset.prod_nonneg (fun i _ => hv i)) hp.le,
      ← Finset.prod_div_distrib]
    simpa [one_div] using hg
  have he : (∑ i, a i / d i) / n + (∑ i, b i / d i) / n = 1 := by
    rw [← add_div, ← Finset.sum_add_distrib]
    have hpoint (i : Fin n) : a i / d i + b i / d i = 1 := by
      rw [← add_div]
      exact div_self (hd i).ne'
    simp only [hpoint, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul, mul_one, div_self hn'.ne']
  have le := add_le_add (avg a (fun i => (abnneg i).1)) (avg b (fun i => (abnneg i).2))
  rw [he, ← add_div, div_le_iff₀ (Real.rpow_pos_of_pos hp _), one_mul] at le
  exact le
