import Mathlib

noncomputable abbrev putnam_1977_a1_solution : ℝ := -7 / 8

theorem putnam_1977_a1 (y : ℝ → ℝ)
(hy : y = fun x ↦ 2 * x ^ 4 + 7 * x ^ 3 + 3 * x - 5)
(S : Finset ℝ)
(hS : S.card = 4)
: (Collinear ℝ {P : Fin 2 → ℝ | P 0 ∈ S ∧ P 1 = y (P 0)} → (∑ x ∈ S, x) / 4 = putnam_1977_a1_solution) := by
  intro h
  obtain ⟨a,b,c,d,hab,hac,had,hbc,hbd,hcd,hs⟩ := Finset.card_eq_four.mp hS
  have ha : a ∈ S := by simp [hs]
  have hb : b ∈ S := by simp [hs]
  have hc : c ∈ S := by simp [hs]
  have hd : d ∈ S := by simp [hs]
  rw [collinear_iff_exists_forall_eq_smul_vadd] at h
  obtain ⟨p,v,hv⟩ := h
  have coord (x : ℝ) (hx : x ∈ S) :
      ∃ r : ℝ, x = r * v 0 + p 0 ∧ y x = r * v 1 + p 1 := by
    obtain ⟨r,hr⟩ := hv ![x, y x] ⟨hx, rfl⟩
    refine ⟨r, ?_, ?_⟩
    · exact congrFun hr 0
    · exact congrFun hr 1
  have hv0 : v 0 ≠ 0 := by
    intro hz
    obtain ⟨r,hr,_⟩ := coord a ha
    obtain ⟨s,hs',_⟩ := coord b hb
    rw [hz, mul_zero, zero_add] at hr hs'
    exact hab (hr.trans hs'.symm)
  let m := v 1 / v 0
  have line (x : ℝ) (hx : x ∈ S) : y x = (x - p 0) * m + p 1 := by
    obtain ⟨r,hr,hy'⟩ := coord x hx
    rw [hy', hr]
    unfold m
    field_simp
    ring
  let q (x : ℝ) := 2*(a^3 + a^2*x + a*x^2 + x^3) + 7*(a^2 + a*x + x^2) + 3
  have slope (x : ℝ) (hx : x ∈ S) (hn : a ≠ x) : q x = m := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr hn)
    have hu := line a ha
    have hw := line x hx
    rw [hy] at hu hw
    unfold q
    linear_combination hu - hw
  -- Successive divided differences of the line must vanish.
  let u (x : ℝ) := 2*(a^2 + a*(b+x) + b^2 + b*x + x^2) + 7*(a+b+x)
  have second (x : ℝ) (hx : x ∈ S) (hn : a ≠ x) (hn' : b ≠ x) : u x = 0 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr hn')
    calc
      (b - x) * u x = q b - q x := by unfold u q; ring
      _ = (b - x) * 0 := by rw [slope b hb hab, slope x hx hn, sub_self, mul_zero]
  have total : 2 * (a + b + c + d) + 7 = 0 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr hcd)
    calc
      _ = u c - u d := by unfold u; ring
      _ = (c - d) * 0 := by rw [second c hc hac hbc, second d hd had hbd, sub_self, mul_zero]
  simp [hs, hab, hac, had, hbc, hbd, hcd, putnam_1977_a1_solution]
  linarith
