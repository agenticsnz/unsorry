import Mathlib

open Set Function Filter Topology

theorem putnam_1964_b5 (a b : ℕ → ℕ)
(ha : StrictMono a ∧ ∀ n : ℕ, a n > 0)
(hb : b 0 = a 0 ∧ ∀ n : ℕ, b (n + 1) = lcm (b n) (a (n + 1)))
: (∃ L : ℝ, Tendsto (fun N ↦ ∑ n ∈ Finset.range N, (1 : ℝ) / b n) atTop (𝓝 L)) := by
  have hb_pos : ∀ n : ℕ, 0 < b n := by
    intro n
    induction n with
    | zero => rw [hb.1]; exact ha.2 0
    | succ n ih => rw [hb.2 n]; exact Nat.lcm_pos ih (ha.2 (n + 1))
  have hb_dvd : ∀ i j : ℕ, i ≤ j → b i ∣ b j := by
    intro i j hij
    induction j, hij using Nat.le_induction with
    | base => exact dvd_rfl
    | succ j hij ih =>
      rw [hb.2 j]
      exact dvd_trans ih (Nat.dvd_lcm_left _ _)
  have ha_dvd_b : ∀ n : ℕ, a n ∣ b n := by
    intro n
    cases n with
    | zero => rw [hb.1]
    | succ n => rw [hb.2 n]; exact Nat.dvd_lcm_right _ _
  have hdiv_card : ∀ m : ℕ, 0 < m → (m.divisors.card : ℝ) ≤ 2 * Real.sqrt (m : ℝ) := by
    intro m hm
    let s : ℕ := Nat.sqrt m
    have hsplit : m.divisors =
        m.divisors.filter (fun d => d ≤ s) ∪ m.divisors.filter (fun d => ¬ (d ≤ s)) := by
      ext d; simp only [Finset.mem_union, Finset.mem_filter]; tauto
    have hc1 : (m.divisors.filter (fun d => d ≤ s)).card ≤ s := by
      have hsub : m.divisors.filter (fun d => d ≤ s) ⊆ Finset.Icc 1 s := by
        intro d hd
        simp only [Finset.mem_filter, Nat.mem_divisors, Finset.mem_Icc] at hd ⊢
        exact ⟨Nat.pos_of_dvd_of_pos hd.1.1 hm, hd.2⟩
      exact (Finset.card_le_card hsub).trans (by rw [Nat.card_Icc]; omega)
    have hc2 : (m.divisors.filter (fun d => ¬ (d ≤ s))).card ≤ s := by
      have hcard_le : (m.divisors.filter (fun d => ¬ (d ≤ s))).card ≤
          ((m.divisors.filter (fun d => ¬ (d ≤ s))).image (fun d => m / d)).card := by
        rw [Finset.card_image_of_injOn]
        intro d1 hd1 d2 hd2 heq
        simp only [Finset.mem_coe, Finset.mem_filter, Nat.mem_divisors] at hd1 hd2
        dsimp only at heq
        have h1 := Nat.div_div_self hd1.1.1 hd1.1.2
        have h2 := Nat.div_div_self hd2.1.1 hd2.1.2
        rw [← h1, ← h2, heq]
      have hsub : (m.divisors.filter (fun d => ¬ (d ≤ s))).image (fun d => m / d) ⊆
          Finset.Icc 1 s := by
        intro q hq
        simp only [Finset.mem_image, Finset.mem_filter, Nat.mem_divisors, Finset.mem_Icc] at hq ⊢
        obtain ⟨d, ⟨⟨hdvd, _⟩, hgt⟩, rfl⟩ := hq
        have hd_le : d ≤ m := Nat.le_of_dvd hm hdvd
        have hd_pos : 0 < d := Nat.pos_of_dvd_of_pos hdvd hm
        have hq_pos : 1 ≤ m / d := Nat.div_pos hd_le hd_pos
        have hq_le : m / d ≤ s := by
          have hmul : d * (m / d) = m := Nat.mul_div_cancel' hdvd
          have hlt : m < (s + 1) * (s + 1) := Nat.lt_succ_sqrt m
          have hge : (s + 1) * (m / d) ≤ d * (m / d) := Nat.mul_le_mul_right _ (by omega)
          have : (s + 1) * (m / d) < (s + 1) * (s + 1) := lt_of_le_of_lt (hge.trans_eq hmul) hlt
          have := Nat.lt_of_mul_lt_mul_left this
          omega
        exact ⟨hq_pos, hq_le⟩
      exact hcard_le.trans ((Finset.card_le_card hsub).trans (by rw [Nat.card_Icc]; omega))
    have hnat : m.divisors.card ≤ 2 * s := by
      rw [hsplit]
      have := Finset.card_union_le
        (m.divisors.filter (fun d => d ≤ s)) (m.divisors.filter (fun d => ¬ (d ≤ s)))
      omega
    have hs_le : (s : ℝ) ≤ Real.sqrt (m : ℝ) := by
      rw [Real.le_sqrt (Nat.cast_nonneg _) (Nat.cast_nonneg _), sq]
      exact_mod_cast Nat.sqrt_le m
    have hcast : (m.divisors.card : ℝ) ≤ 2 * (s : ℝ) := by exact_mod_cast hnat
    linarith
  let F : ℕ → ℝ := fun N => ∑ n ∈ Finset.range N, (1 : ℝ) / (b n : ℝ)
  have hF_mono : Monotone F := by
    intro M N hMN
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.range_mono hMN)
      (fun n _ _ => by positivity)
  have hr_lt : (1 : ℝ) / Real.sqrt 2 < 1 := by
    rw [div_lt_one (Real.sqrt_pos.mpr (by norm_num))]
    rw [Real.lt_sqrt (by norm_num)]
    norm_num
  have hF_bdd : BddAbove (Set.range F) := by
    refine ⟨2 / (1 - 1 / Real.sqrt 2), ?_⟩
    rintro _ ⟨N, rfl⟩
    let V : Finset ℕ := (Finset.range N).image b
    have hpart : F N = ∑ v ∈ V,
        (((Finset.range N).filter (fun n => b n = v)).card : ℝ) / (v : ℝ) := by
      dsimp only [F]
      rw [← Finset.sum_fiberwise_of_maps_to (g := b) (t := V)
        (fun n hn => Finset.mem_image_of_mem b hn)]
      refine Finset.sum_congr rfl fun v _ => ?_
      have hconst : ∑ n ∈ (Finset.range N).filter (fun n => b n = v), (1 : ℝ) / (b n : ℝ) =
          ∑ _n ∈ (Finset.range N).filter (fun n => b n = v), (1 : ℝ) / (v : ℝ) := by
        refine Finset.sum_congr rfl fun n hn => ?_
        rw [(Finset.mem_filter.mp hn).2]
      rw [hconst, Finset.sum_const, nsmul_eq_mul, mul_one_div]
    rw [hpart]
    have hterm_le : ∀ v ∈ V,
        (((Finset.range N).filter (fun n => b n = v)).card : ℝ) / (v : ℝ) ≤
          2 / Real.sqrt (v : ℝ) := by
      intro v hv
      obtain ⟨n0, _, rfl⟩ := Finset.mem_image.mp hv
      have hv_pos : 0 < b n0 := hb_pos n0
      have hcard_le : ((Finset.range N).filter (fun n => b n = b n0)).card ≤
          (b n0).divisors.card := by
        have hinj : (((Finset.range N).filter (fun n => b n = b n0)).image a).card =
            ((Finset.range N).filter (fun n => b n = b n0)).card :=
          Finset.card_image_of_injective _ ha.1.injective
        rw [← hinj]
        refine Finset.card_le_card fun x hx => ?_
        simp only [Finset.mem_image, Finset.mem_filter, Nat.mem_divisors] at hx ⊢
        obtain ⟨n, ⟨_, hbn⟩, rfl⟩ := hx
        exact ⟨hbn ▸ ha_dvd_b n, by omega⟩
      have hc_real : (((Finset.range N).filter (fun n => b n = b n0)).card : ℝ) ≤
          2 * Real.sqrt (b n0 : ℝ) :=
        le_trans (by exact_mod_cast hcard_le) (hdiv_card (b n0) hv_pos)
      have hv_r : (0 : ℝ) < (b n0 : ℝ) := by exact_mod_cast hv_pos
      have hsq : Real.sqrt (b n0 : ℝ) * Real.sqrt (b n0 : ℝ) = (b n0 : ℝ) :=
        Real.mul_self_sqrt hv_r.le
      calc (((Finset.range N).filter (fun n => b n = b n0)).card : ℝ) / (b n0 : ℝ)
          ≤ (2 * Real.sqrt (b n0 : ℝ)) / (b n0 : ℝ) := div_le_div_of_nonneg_right hc_real hv_r.le
        _ = 2 / Real.sqrt (b n0 : ℝ) := by
          have hs_ne : Real.sqrt (b n0 : ℝ) ≠ 0 := (Real.sqrt_pos.mpr hv_r).ne'
          rw [div_eq_div_iff hv_r.ne' hs_ne]
          linear_combination 2 * hsq
    have hsum1 : ∑ v ∈ V, (((Finset.range N).filter (fun n => b n = v)).card : ℝ) / (v : ℝ) ≤
        ∑ v ∈ V, 2 / Real.sqrt (v : ℝ) := Finset.sum_le_sum hterm_le
    let e : Fin V.card ↪o ℕ := V.orderEmbOfFin rfl
    have he_mem : ∀ k : Fin V.card, e k ∈ V := fun k => V.orderEmbOfFin_mem rfl k
    have he_pos : ∀ k : Fin V.card, 0 < e k := by
      intro k
      obtain ⟨n0, _, hn0⟩ := Finset.mem_image.mp (he_mem k)
      rw [← hn0]; exact hb_pos n0
    have he_pow : ∀ k : Fin V.card, 2 ^ k.1 ≤ e k := by
      intro ⟨k, hk⟩
      induction k with
      | zero =>
        have := he_pos ⟨0, hk⟩
        simpa using this
      | succ k ih =>
        have hk' : k < V.card := by omega
        have hlt : e ⟨k, hk'⟩ < e ⟨k + 1, hk⟩ := e.strictMono (by show k < k + 1; omega)
        obtain ⟨i, _, hi⟩ := Finset.mem_image.mp (he_mem ⟨k, hk'⟩)
        obtain ⟨j, _, hj⟩ := Finset.mem_image.mp (he_mem ⟨k + 1, hk⟩)
        have hij : i < j := by
          by_contra hle
          push_neg at hle
          have hdvd : b j ∣ b i := hb_dvd j i hle
          have hle_b : b j ≤ b i := Nat.le_of_dvd (hb_pos i) hdvd
          rw [hi, hj] at hle_b
          omega
        have hdvd : e ⟨k, hk'⟩ ∣ e ⟨k + 1, hk⟩ := by
          rw [← hi, ← hj]; exact hb_dvd i j hij.le
        obtain ⟨q, hq⟩ := hdvd
        have hq_ge2 : 2 ≤ q := by
          by_contra hq1; push_neg at hq1
          have hcases : q = 0 ∨ q = 1 := by omega
          rcases hcases with rfl | rfl
          · have hpos1 := he_pos ⟨k + 1, hk⟩; simp at hq; omega
          · simp at hq
        have hih := ih hk'
        dsimp only at hih ⊢
        have h2 : 2 * e ⟨k, hk'⟩ ≤ e ⟨k + 1, hk⟩ := by rw [hq]; nlinarith
        rw [pow_succ']
        omega
    have hsum_emb : ∑ v ∈ V, 2 / Real.sqrt (v : ℝ) = ∑ k : Fin V.card, 2 / Real.sqrt (e k : ℝ) := by
      refine (Finset.sum_bij (fun (k : Fin V.card) _ => e k) (fun k _ => he_mem k)
        (fun k1 _ k2 _ h => e.injective h) (fun v hv => ?_) (fun _ _ => rfl)).symm
      have hmem : v ∈ Set.range e := by
        rw [Finset.range_orderEmbOfFin]; exact hv
      obtain ⟨k, rfl⟩ := hmem
      exact ⟨k, Finset.mem_univ k, rfl⟩
    have hsum2 : ∑ k : Fin V.card, 2 / Real.sqrt (e k : ℝ) ≤
        ∑ k ∈ Finset.range V.card, 2 * (1 / Real.sqrt 2) ^ k := by
      rw [Fin.sum_univ_eq_sum_range (fun j => 2 * (1 / Real.sqrt 2) ^ j) V.card |>.symm]
      refine Finset.sum_le_sum fun k _ => ?_
      have h2k : ((2 : ℝ) ^ k.1) ≤ (e k : ℝ) := by exact_mod_cast he_pow k
      have hsqrt_le : Real.sqrt ((2 : ℝ) ^ k.1) ≤ Real.sqrt (e k : ℝ) := Real.sqrt_le_sqrt h2k
      have hsqrt_pos : 0 < Real.sqrt ((2 : ℝ) ^ k.1) := Real.sqrt_pos.mpr (by positivity)
      have hdiv : 2 / Real.sqrt (e k : ℝ) ≤ 2 / Real.sqrt ((2 : ℝ) ^ k.1) :=
        div_le_div_of_nonneg_left (by norm_num) hsqrt_pos hsqrt_le
      have hsp : Real.sqrt ((2 : ℝ) ^ k.1) = (Real.sqrt 2) ^ k.1 := by
        rw [← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (Real.sqrt 2) ^ k.1), ← pow_mul, mul_comm,
          pow_mul, Real.sq_sqrt (by norm_num)]
      have hpow_eq : 2 / Real.sqrt ((2 : ℝ) ^ k.1) = 2 * (1 / Real.sqrt 2) ^ k.1 := by
        rw [hsp, one_div_pow, div_eq_mul_inv, one_div]
      linarith
    have hgeom : ∑ k ∈ Finset.range V.card, 2 * (1 / Real.sqrt 2) ^ k ≤
        2 / (1 - 1 / Real.sqrt 2) := by
      rw [← Finset.mul_sum, geom_sum_eq hr_lt.ne]
      have hden : 0 < 1 - 1 / Real.sqrt 2 := by linarith
      have hpow_nn : 0 ≤ (1 / Real.sqrt 2) ^ V.card := by positivity
      have hstep : ((1 / Real.sqrt 2) ^ V.card - 1) / (1 / Real.sqrt 2 - 1) =
          (1 - (1 / Real.sqrt 2) ^ V.card) / (1 - 1 / Real.sqrt 2) := by
        rw [← neg_div_neg_eq, neg_sub, neg_sub]
      rw [hstep]
      have h1 : (1 - (1 / Real.sqrt 2) ^ V.card) / (1 - 1 / Real.sqrt 2) ≤
          1 / (1 - 1 / Real.sqrt 2) := div_le_div_of_nonneg_right (by linarith) hden.le
      have h2 : 2 * (1 / (1 - 1 / Real.sqrt 2)) = 2 / (1 - 1 / Real.sqrt 2) := by ring
      linarith
    linarith
  exact ⟨⨆ N, F N, tendsto_atTop_ciSup hF_mono hF_bdd⟩
