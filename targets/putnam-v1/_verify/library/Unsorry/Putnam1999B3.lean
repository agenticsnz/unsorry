import Mathlib

section

open Filter Topology

private lemma closedConeSum (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (ha : x*y^2 < 1) (hb : x^2*y < 1) :
    HasSum (fun p : ℕ × ℕ =>
      if p.2 ≤ 2*p.1 ∧ p.1 ≤ 2*p.2 then x^p.1 * y^p.2 else 0)
      ((1 + x*y + (x*y)^2) * ((1-x*y^2)⁻¹ * (1-x^2*y)⁻¹)) := by
  let e : Fin 3 × ℕ × ℕ → ℕ × ℕ := fun ⟨k,i,j⟩ =>
    (k.val + (i + 2*j), k.val + (2*i + j))
  have hinj : Function.Injective e := by
    rintro ⟨k,i,j⟩ ⟨l,a,b⟩ h
    simp only [e, Prod.mk.injEq] at h ⊢
    exact ⟨Fin.ext (by omega), by omega, by omega⟩
  apply (hinj.hasSum_iff ?_).mp
  · have A := hasSum_geometric_of_lt_one (by positivity) ha
    have B := hasSum_geometric_of_lt_one (by positivity) hb
    have AB := A.mul B (A.summable.mul_of_nonneg B.summable
      (fun i => by dsimp; positivity) (fun j => by dsimp; positivity))
    have C : HasSum (fun k : Fin 3 => (x*y)^k.val) (1 + x*y + (x*y)^2) := by
      convert hasSum_fintype (fun k : Fin 3 => (x*y)^k.val) using 1
      simp [Fin.sum_univ_succ, add_assoc]
    have total := C.mul AB (C.summable.mul_of_nonneg AB.summable
      (fun k => by dsimp; positivity) (fun q => by dsimp; positivity))
    apply total.congr_fun
    rintro ⟨k,i,j⟩
    dsimp only [Function.comp, e]
    rw [if_pos (by constructor <;> omega)]
    simp only [pow_add, pow_mul, mul_pow]
    ring
  · rintro ⟨m,n⟩ h
    exact if_neg (by
      rintro ⟨h₁,h₂⟩
      apply h
      refine ⟨(⟨(2*m-n)%3, by omega⟩, (2*n-m)/3, (2*m-n)/3), ?_⟩
      simp only [e, Prod.mk.injEq]
      dsimp only at h₁ h₂
      constructor <;> omega)

private lemma positiveConeSum (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (ha : x*y^2 < 1) (hb : x^2*y < 1) :
    (∑' m : ℕ, ∑' n : ℕ, if (m > 0 ∧ n > 0 ∧ (1 : ℝ)/2 ≤ (m : ℝ)/n ∧
      (m : ℝ)/n ≤ 2) then x^m * y^n else 0) =
      (1 + x*y + (x*y)^2) * ((1-x*y^2)⁻¹ * (1-x^2*y)⁻¹) - 1 := by
  let f : ℕ × ℕ → ℝ := fun ⟨m,n⟩ => if m > 0 ∧ n > 0 ∧
    (1 : ℝ)/2 ≤ (m : ℝ)/n ∧ (m : ℝ)/n ≤ 2 then x^m * y^n else 0
  have h : HasSum f ((1 + x*y + (x*y)^2) * ((1-x*y^2)⁻¹ * (1-x^2*y)⁻¹) - 1) := by
    apply ((closedConeSum x y hx hy ha hb).sub
      (hasSum_ite_eq ((0,0) : ℕ × ℕ) (1 : ℝ))).congr_fun
    rintro ⟨m,n⟩
    by_cases hn : n = 0
    · subst n
      by_cases hm : m = 0 <;> simp [f, hm]
    have hp : 0 < (n : ℝ) := by exact_mod_cast Nat.pos_of_ne_zero hn
    have iff : (m > 0 ∧ n > 0 ∧ (1 : ℝ)/2 ≤ (m : ℝ)/n ∧ (m : ℝ)/n ≤ 2) ↔
        n ≤ 2*m ∧ m ≤ 2*n := by
      rw [le_div_iff₀ hp, div_le_iff₀ hp, div_mul_eq_mul_div, div_le_iff₀ (by norm_num : (0:ℝ)<2)]
      norm_cast
      omega
    simp only [f, iff]
    simp [hn]
  exact h.summable.tsum_prod.symm.trans h.tsum_eq

end

open Filter Topology Metric
abbrev putnam_1999_b3_solution : ℝ := 3

theorem putnam_1999_b3 (A : Set (ℝ × ℝ))
(hA : A = {xy | 0 ≤ xy.1 ∧ xy.1 < 1 ∧ 0 ≤ xy.2 ∧ xy.2 < 1})
(S : ℝ → ℝ → ℝ)
(hS : S = fun x y => ∑' m : ℕ, ∑' n : ℕ, if (m > 0 ∧ n > 0 ∧ (1 : ℝ)/2 ≤ (m : ℝ)/n ∧ (m : ℝ)/n ≤ 2) then x^m * y^n else 0)
: Tendsto (fun xy : (ℝ × ℝ) => (1 - xy.1 * xy.2^2) * (1 - xy.1^2 * xy.2) * (S xy.1 xy.2)) (𝓝[A] ⟨1,1⟩) (𝓝 putnam_1999_b3_solution) := by
  let F : ℝ × ℝ → ℝ := fun p => 1 + p.1*p.2 + (p.1*p.2)^2 -
    (1-p.1*p.2^2) * (1-p.1^2*p.2)
  have hF : Continuous F := by unfold F; fun_prop
  have hlim : Tendsto F (𝓝[A] (1,1)) (𝓝 putnam_1999_b3_solution) := by
    rw [show putnam_1999_b3_solution = F (1,1) by norm_num [F, putnam_1999_b3_solution]]
    exact hF.continuousWithinAt
  refine hlim.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with p hp
  rcases p with ⟨x,y⟩
  rw [hA] at hp
  obtain ⟨hx,hx',hy,hy'⟩ : 0 ≤ x ∧ x < 1 ∧ 0 ≤ y ∧ y < 1 := hp
  have ha : x*y^2 < 1 := by
    have h : y^2 < 1 := pow_lt_one₀ hy hy' (by decide)
    nlinarith [mul_nonneg hx (sub_nonneg.mpr h.le)]
  have hb : x^2*y < 1 := by
    have h : x^2 < 1 := pow_lt_one₀ hx hx' (by decide)
    nlinarith [mul_nonneg hy (sub_nonneg.mpr h.le)]
  dsimp only [F]
  have hs : S x y = (1 + x*y + (x*y)^2) * ((1-x*y^2)⁻¹ * (1-x^2*y)⁻¹) - 1 := by
    rw [hS]
    exact positiveConeSum x y hx hy ha hb
  rw [hs]
  have na := (sub_pos.mpr ha).ne'
  have nb := (sub_pos.mpr hb).ne'
  rw [mul_sub ((1-x*y^2)*(1-x^2*y)), mul_one, mul_left_comm _ (1 + x*y + (x*y)^2),
    mul_mul_mul_comm (1-x*y^2) (1-x^2*y), mul_inv_cancel₀ na, mul_inv_cancel₀ nb,
    one_mul, mul_one]
