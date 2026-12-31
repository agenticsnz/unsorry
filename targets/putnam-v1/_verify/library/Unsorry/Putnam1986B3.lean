import Mathlib

open  Real Equiv Polynomial

theorem putnam_1986_b3 (n p : ℕ)
    (nppos : n > 0 ∧ p > 0)
    (pprime : Nat.Prime p)
    (cong : Polynomial ℤ → Polynomial ℤ → ℤ → Prop)
    (hcong : ∀ f g m, cong f g m ↔ ∀ i : ℕ, m ∣ (f - g).coeff i)
    (f g h r s : Polynomial ℤ)
    (hcoprime : cong (r * f + s * g) 1 p)
    (hprod : cong (f * g) h p)
    : (∃ F G : Polynomial ℤ, cong F f p ∧ cong G g p ∧ cong (F * G) h (p ^ n)) := by
  -- The given Bezout relation suffices even without primality.
  have _ := pprime
  let q : Polynomial ℤ := C (p : ℤ)
  have iffD (a b : Polynomial ℤ) (m : ℤ) : cong a b m ↔ C m ∣ a-b :=
    (hcong a b m).trans (C_dvd_iff_dvd_coeff m (a-b)).symm
  have bez : q ∣ r*f+s*g-1 := (iffD _ _ _).mp hcoprime
  have fg : q ∣ f*g-h := (iffD _ _ _).mp hprod
  have lift (k : ℕ) (hk : 1 ≤ k) : ∃ F G : Polynomial ℤ,
      q ∣ F-f ∧ q ∣ G-g ∧ q^k ∣ F*G-h := by
    induction k, hk using Nat.le_induction with
    | base => exact ⟨f,g,by simpa using fg⟩
    | succ k hk ih =>
      obtain ⟨F,G,hF,hG,hD⟩ := ih
      let D := F * G - h
      have hd : q ∣ D := (dvd_pow_self q (by omega : k ≠ 0)).trans hD
      have hb : q ∣ r*F+s*G-1 := by
        rw [show r*F+s*G-1 = (r*f+s*g-1) + r*(F-f) + s*(G-g) by ring]
        exact dvd_add (dvd_add bez (dvd_mul_of_dvd_right hF _)) (dvd_mul_of_dvd_right hG _)
      -- Cancel the first-order error using the given polynomial identity.
      refine ⟨F-s*D, G-r*D, ?_, ?_, ?_⟩
      · rw [show F-s*D-f = (F-f)-s*D by ring]
        exact dvd_sub hF (dvd_mul_of_dvd_right hd _)
      · rw [show G-r*D-g = (G-g)-r*D by ring]
        exact dvd_sub hG (dvd_mul_of_dvd_right hd _)
      · have he : q ∣ r*s*D - (r*F+s*G-1) :=
          dvd_sub (dvd_mul_of_dvd_right hd _) hb
        rw [pow_succ, show (F-s*D)*(G-r*D)-h = D*(r*s*D - (r*F+s*G-1)) by
          unfold D
          ring]
        exact mul_dvd_mul hD he
  obtain ⟨F,G,hF,hG,hD⟩ := lift n nppos.1
  refine ⟨F,G,(iffD _ _ _).mpr hF,(iffD _ _ _).mpr hG,(iffD _ _ _).mpr ?_⟩
  rw [map_pow]
  exact hD
