import Mathlib

section

private lemma realPartTerm {z w : ℂ} (hw : ‖w‖ = 1) (h : z ≠ w) :
    (2 * z * (1 / (z - w)) - 1).re = (‖z‖ ^ 2 - 1) * (Complex.normSq (z - w))⁻¹ := by
  have e : 2 * z * (1 / (z - w)) - 1 = (z + w) / (z - w) := by
    have h' := sub_ne_zero.mpr h
    field_simp
    ring
  have hw' : Complex.normSq w = 1 := by rw [Complex.normSq_eq_norm_sq, hw, one_pow]
  rw [e, Complex.div_re, ← Complex.normSq_eq_norm_sq, ← hw']
  simp only [Complex.add_re, Complex.sub_re, Complex.add_im, Complex.sub_im,
    Complex.normSq_apply, div_eq_mul_inv]
  ring

private lemma realPartSum (z : ℂ) (s : Multiset ℂ)
    (h : ∀ w ∈ s, ‖w‖ = 1 ∧ z ≠ w) :
    ∃ t : ℝ, 0 ≤ t ∧ (0 < s.card → 0 < t) ∧
      (2 * z * (s.map (fun w => 1 / (z - w))).sum - (s.card : ℂ)).re =
        (‖z‖ ^ 2 - 1) * t := by
  induction s using Multiset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | cons w s ih =>
    obtain ⟨hw, hne⟩ := h w (Multiset.mem_cons_self _ _)
    obtain ⟨t, ht, _, he⟩ := ih (fun v hv => h v (Multiset.mem_cons_of_mem hv))
    have hp := inv_pos.mpr (Complex.normSq_pos.mpr (sub_ne_zero.mpr hne))
    refine ⟨(Complex.normSq (z - w))⁻¹ + t, by positivity, fun _ => by positivity, ?_⟩
    simp only [Multiset.map_cons, Multiset.sum_cons, Multiset.card_cons, Nat.cast_add,
      Nat.cast_one]
    rw [mul_add, show ∀ a b c : ℂ, a + b - (c + 1) = (a - 1) + (b - c)
      from fun a b c => by ring, Complex.add_re, realPartTerm hw hne, he, mul_add]

end

open Nat Set

theorem putnam_2005_a3 (p : Polynomial ℂ)
    (n : ℕ)
    (hn : 0 < n)
    (g : ℂ → ℂ)
    (pdeg : p.degree = n)
    (pzeros : ∀ z : ℂ, p.eval z = 0 → ‖z‖ = 1)
    (hg : ∀ z : ℂ, g z = (p.eval z) / z ^ ((n : ℂ) / 2))
    (z : ℂ)
    (hz : z ≠ 0 ∧ DifferentiableAt ℂ g z ∧ deriv g z = 0) :
    ‖z‖ = 1 := by
  by_cases hp : p.eval z = 0
  · exact pzeros z hp
  -- Squaring avoids differentiating a complex half-power across its branch cut.
  have eq : ((fun w => p.eval w) ^ 2 : ℂ → ℂ) =ᶠ[nhds z]
      (g ^ 2 * (fun w : ℂ => w) ^ n) := by
    filter_upwards [isOpen_ne.mem_nhds hz.1] with w hw
    change w ≠ 0 at hw
    simp only [Pi.pow_apply, Pi.mul_apply, hg, div_pow, ← Complex.cpow_mul_nat]
    rw [show (n : ℂ) / 2 * ↑(2 : ℕ) = n by push_cast; ring, Complex.cpow_natCast,
      div_mul_cancel₀ _ (pow_ne_zero n hw)]
  have he := ((p.hasDerivAt z).pow 2).unique
    (((hz.2.1.hasDerivAt.pow 2).mul ((hasDerivAt_id' z).pow n)).congr_of_eventuallyEq eq)
  simp only [hz.2.2, mul_zero, zero_mul, zero_add, Pi.pow_apply, mul_one,
    Nat.cast_ofNat, show (2 : ℕ) - 1 = 1 by rfl, pow_one] at he
  have ee : g z ^ 2 * z ^ (n - 1) * z = p.eval z ^ 2 := by
    rw [mul_assoc, ← pow_succ, Nat.sub_add_cancel hn]
    exact eq.self_of_nhds.symm
  have hd : 2 * z * (p.derivative.eval z / p.eval z) = n := by
    rw [← mul_div_assoc, div_eq_iff hp]
    apply mul_right_cancel₀ hp
    linear_combination z * he + (n : ℂ) * ee
  have split := IsAlgClosed.splits p
  have hc : p.roots.card = n :=
    split.natDegree_eq_card_roots.symm.trans (Polynomial.natDegree_eq_of_degree_eq_some pdeg)
  have hs (w : ℂ) (hw : w ∈ p.roots) : ‖w‖ = 1 ∧ z ≠ w := by
    have e : p.eval w = 0 := Polynomial.isRoot_of_mem_roots hw
    exact ⟨pzeros w e, fun h => hp (h.symm ▸ e)⟩
  obtain ⟨t, _, ht, hr⟩ := realPartSum z p.roots hs
  rw [← split.eval_derivative_div_eval_of_ne_zero hp, hc, hd, sub_self, Complex.zero_re] at hr
  have ht' := ht (hc.symm ▸ hn)
  have e := (mul_eq_zero.mp hr.symm).resolve_right ht'.ne'
  nlinarith [norm_nonneg z]
