import Mathlib.Algebra.Algebra.Rat
import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Max
import Mathlib.Data.Prod.Lex
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.Tactic.Linarith

-- In the order given by f, breaking ties by the real coordinate, the signed
-- difference of the two extreme points has just one representation.
private theorem unique_extreme_gap (S : Finset ℝ) (hne : S.Nonempty) (f : ℝ →ₗ[ℚ] ℚ) :
    ∃ a ∈ S, ∃ b ∈ S, (∀ x ∈ S, f a ≤ f x ∧ f x ≤ f b) ∧
      ∀ x ∈ S, ∀ y ∈ S, y - x = b - a → x = a ∧ y = b := by
  let key (x : ℝ) := toLex (f x, x)
  obtain ⟨a, ha, hmin⟩ := S.exists_min_image key hne
  obtain ⟨b, hb, hmax⟩ := S.exists_max_image key hne
  simp only [key, Prod.Lex.toLex_le_toLex'] at hmin hmax
  refine ⟨a, ha, b, hb, fun x hx => ⟨(hmin x hx).1, (hmax x hx).1⟩, ?_⟩
  intro x hx y hy he
  have hf := congrArg f he
  rw [map_sub, map_sub] at hf
  obtain ⟨hax, hax'⟩ := hmin x hx
  obtain ⟨hyb, hyb'⟩ := hmax y hy
  have ha' := hax' (by linarith only [hf, hax, hyb])
  have hb' := hyb' (by linarith only [hf, hax, hyb])
  constructor <;> linarith only [he, ha', hb']

theorem putnam_1964_a6 (S : Finset ℝ)
    (pairs : Set (ℝ × ℝ))
    (hpairs : pairs = {(a, b) | (a ∈ S) ∧ (b ∈ S) ∧ (a < b)})
    (distance : ℝ × ℝ → ℝ)
    (hdistance : distance = fun (a, b) ↦ b - a)
    (hrepdist : ∀ p ∈ pairs, (∃ m ∈ pairs, distance m > distance p) →
      ∃ q ∈ pairs, q ≠ p ∧ distance p = distance q) :
    (∀ p q : pairs, q ≠ p → ∃ r : ℚ, distance p / distance q = r) := by
  subst pairs distance
  rintro ⟨⟨u, v⟩, hu, hv, huv⟩ ⟨⟨w, z⟩, hw, hz, hwz⟩ _
  change ∃ r : ℚ, (v - u) / (z - w) = r
  have hne : S.Nonempty := ⟨u, hu⟩
  obtain ⟨l, hl, hlo⟩ := S.exists_min_image id hne
  obtain ⟨r, hr, hhi⟩ := S.exists_max_image id hne
  simp only [id_eq] at hlo hhi
  have hlr : l < r := (hlo u hu).trans_lt (huv.trans_le (hhi v hv))
  -- Every positive gap with a unique representation must equal the diameter.
  have diam : ∀ a ∈ S, ∀ b ∈ S, a < b →
      (∀ x ∈ S, ∀ y ∈ S, y - x = b - a → x = a ∧ y = b) → b - a = r - l := by
    intro a ha b hb hab huniq
    refine (sub_le_sub (hhi b hb) (hlo a ha)).eq_or_lt.resolve_right ?_
    intro hlt
    obtain ⟨⟨x, y⟩, ⟨hx, hy, _⟩, hne', he⟩ :=
      hrepdist (a, b) ⟨ha, hb, hab⟩ ⟨(l, r), ⟨hl, hr, hlr⟩, hlt⟩
    obtain ⟨rfl, rfl⟩ := huniq x hx y hy he.symm
    exact hne' rfl
  -- A functional annihilating the diameter must be constant on S:
  -- otherwise its extreme gap, in either orientation, contradicts this.
  have commensurable (x y : ℝ) (hx : x ∈ S) (hy : y ∈ S) :
      y - x ∈ Submodule.span ℚ ({r - l} : Set ℝ) := by
    by_contra h
    obtain ⟨f, hf, hker⟩ := Submodule.exists_le_ker_of_notMem h
    have hd : f (r - l) = 0 :=
      hker (Submodule.subset_span (Set.mem_singleton (r - l)))
    obtain ⟨a, ha, b, hb, hbounds, huniq⟩ := unique_extreme_gap S hne f
    have he : f a = f b := by
      rcases lt_trichotomy a b with hab | hab | hab
      · rw [← diam a ha b hb hab huniq, map_sub] at hd
        exact (sub_eq_zero.mp hd).symm
      · rw [hab]
      · have rev : a - b = r - l := by
          apply diam b hb a ha hab
          intro i hi j hj hij
          exact (huniq j hj i hi (by linarith only [hij])).symm
        rw [← rev, map_sub] at hd
        exact sub_eq_zero.mp hd
    rw [map_sub] at hf
    exact hf (by linarith only [(hbounds x hx).1, (hbounds x hx).2,
      (hbounds y hy).1, (hbounds y hy).2, he])
  obtain ⟨s, hs⟩ := Submodule.mem_span_singleton.mp (commensurable u v hu hv)
  obtain ⟨t, ht⟩ := Submodule.mem_span_singleton.mp (commensurable w z hw hz)
  refine ⟨s / t, ?_⟩
  rw [← hs, ← ht, Rat.smul_def, Rat.smul_def, Rat.cast_div]
  exact mul_div_mul_right _ _ (sub_ne_zero.mpr hlr.ne')
