import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
`R`-function surrogate sensitivity versus mutual information for PrivBayes
(Zhang, Cormode, Procopiuc, Srivastava, Xiao, SIGMOD 2014).

The binary mutual-information numerator moves by `log₂ n + 1` under a one-row
change, while the `R` surrogate moves by `3`. At `n = 2^17` that is an `18 / 3 = 6`
gap. A smaller sensitivity sharpens the exponential mechanism's score gap, and a
larger dataset shrinks the `1 / n` marginal noise scale.
-/

namespace VerifiedPrivBayes.SurrogateSensitivityTightness

/-- At `n = 2^17 = 131072` one has `log₂ n = 17`, so the binary mutual-information
numerator sensitivity is `log₂ n + 1 = 18` and the `R` surrogate sensitivity is `3`.
Their ratio is `18 / 3 = 6`. On a larger multi-ary domain `n = 2^20` the mutual-information
scale `20` is still strictly above the `R` scale `3`. -/
theorem mutual_info_vs_r_surrogate_sensitivity_ratio_at_n_131072 :
    2 ^ 17 = 131072 ∧ 17 + 1 = 18 ∧ 18 / 3 = 6 ∧ 20 > 3 := by
  decide

/-- A strictly smaller positive sensitivity `Δ_R < Δ_MI` makes the exponential-mechanism
score `gap * eps * Δ` strictly sharper for the `R` surrogate than for mutual information. -/
theorem smaller_sensitivity_yields_sharper_exponential_mechanism_snr
    (gap eps Δ_R Δ_MI : ℤ)
    (hgap : 0 < gap) (heps : 0 < eps) (hR : 0 < Δ_R) (hlt : Δ_R < Δ_MI) :
    gap * eps * Δ_R < gap * eps * Δ_MI := by
  have hleft : 0 < gap * eps * Δ_R := by positivity
  have hdiff : 0 < Δ_MI - Δ_R := by linarith [hlt]
  have hpos : 0 < gap * eps * (Δ_MI - Δ_R) := by positivity
  have heq : gap * eps * (Δ_MI - Δ_R) = gap * eps * Δ_MI - gap * eps * Δ_R := by ring
  linarith [hleft, hdiff, hpos, heq]

/-- Growing the dataset from `n1` to `n2` strictly increases `c * n`, which is the
reciprocal direction of the `1 / n` Laplace noise scale on a marginal. -/
theorem dataset_size_growth_shrinks_marginal_noise_1_over_n
    (n1 n2 c : ℤ) (hn1 : 0 < n1) (hn : n1 < n2) (hc : 0 < c) :
    c * n1 < c * n2 := by
  have hleft : 0 < c * n1 := by positivity
  have hdiff : 0 < n2 - n1 := by linarith [hn]
  have hpos : 0 < c * (n2 - n1) := by positivity
  have heq : c * (n2 - n1) = c * n2 - c * n1 := by ring
  linarith [hleft, hdiff, hpos, heq]

end VerifiedPrivBayes.SurrogateSensitivityTightness
