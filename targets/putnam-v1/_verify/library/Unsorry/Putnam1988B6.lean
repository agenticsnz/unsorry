import Mathlib

open Set Filter Topology

theorem putnam_1988_b6 (trinums : Set ℤ)
(htrinums : trinums = {t : ℤ | ∃ n : ℤ, t ≥ 0 ∧ t = (n * (n + 1)) / 2})
: {(a, b) : ℤ × ℤ | ∀ t > 0, (a * t + b) ∈ trinums ↔ t ∈ trinums}.encard = ⊤ := by
  have tri (t : ℤ) : t ∈ trinums ↔ ∃ m : ℤ, 8*t+1 = m^2 := by
    rw [htrinums, Set.mem_setOf_eq]
    constructor
    · rintro ⟨n,_,eq⟩
      obtain ⟨z,hz⟩ := Int.even_mul_succ_self n
      have e : 2*t = n*(n+1) := by omega
      exact ⟨2*n+1, by linarith⟩
    · rintro ⟨m,e⟩
      have hm : Odd (m^2) := ⟨4*t, by linarith⟩
      obtain ⟨n,rfl⟩ := (Int.odd_pow' (by decide : 2 ≠ 0)).mp hm
      have g : n*(n+1) = 2*t := by linarith
      exact ⟨n, by nlinarith [sq_nonneg (2*n+1)], by omega⟩
  -- Multiplying 8t+1 by a nonzero square preserves and reflects squareness.
  let family (n : ℕ) : ℤ × ℤ := ((8*(n:ℤ)+1)^2, 8*(n:ℤ)^2+2*n)
  have inj : Function.Injective family := by
    intro i j h
    have e := congrArg Prod.fst h
    simp only [family] at e
    have h₁ : 0 < 8*(i:ℤ)+1 := by positivity
    have h₂ : 0 < 8*(j:ℤ)+1 := by positivity
    have := (sq_eq_sq₀ h₁.le h₂.le).mp e
    omega
  apply Set.encard_eq_top
  refine (Set.infinite_range_of_injective inj).mono ?_
  rintro _ ⟨n,rfl⟩ t _
  let k := 8*(n:ℤ)+1
  have hk : k ≠ 0 := by unfold k; positivity
  change k^2*t + (8*(n:ℤ)^2+2*n) ∈ trinums ↔ t ∈ trinums
  rw [tri, tri, show 8*(k^2*t+(8*(n:ℤ)^2+2*n))+1 = k^2*(8*t+1) by unfold k; ring]
  constructor
  · rintro ⟨m,e⟩
    have d : k^2 ∣ m^2 := ⟨_,e.symm⟩
    obtain ⟨z,rfl⟩ := (IsIntegrallyClosed.pow_dvd_pow_iff (by decide : 2 ≠ 0)).mp d
    rw [mul_pow] at e
    exact ⟨z,mul_left_cancel₀ (pow_ne_zero 2 hk) e⟩
  · rintro ⟨m,e⟩
    exact ⟨k*m,by rw [e,mul_pow]⟩
