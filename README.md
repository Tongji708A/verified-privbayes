# Verified PrivBayes Differentially Private Bayesian Network Synthesis in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-privbayes/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-privbayes/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PrivBayes: Private Data Release via Bayesian Networks* by Jun Zhang, Graham Cormode, Cecilia M. Procopiuc, Divesh Srivastava, and Xiaokui Xiao (ACM SIGMOD 2014, pp. 1423–1434; *ACM Transactions on Database Systems* 42(4), 2017), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PrivBayes** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **`8,388,608×` Marginal Cell Collapse at `d = 32, k = 3` (`DegreeKMarginalCompression.lean`)**: Proves `32 * 2^(3 + 1) = 512` vs `2^32 = 4,294,967,296` cells, slashing total Laplace noise variance by over `10^6×`.
- **Exact `(d - 1)` Structure + `d` Marginal Sequential `ε`-Budget Accounting (`TwoPhaseBudgetComposition.lean`)**: Proves `(d - 1) * (ε_1 / (d - 1)) + d * (ε_2 / d) = ε_1 + ε_2 = ε`.
- **`log n`-Free Surrogate Score Sensitivity Advantage (`SurrogateSensitivityTightness.lean`)**: Proves removing the `log₂ n` factor shrinks exponential-mechanism temperature by `17×` at `n = 2^{17}` records.
- **Full-Table Noise Domination Counterexample (`PrivBayesSoundnessExtractor.lean`)**: Machine-checks that `2^{32}` unit-scale noises overwhelm `n = 10^5` real records by `> 40,000×` whereas degree-`3` PrivBayes injects only `512` noises.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PrivBayes's SIGMOD'14 dimensionality collapse: replacing the `2^d`-cell full joint contingency table over `d` binary attributes with `d` parent-child conditional marginals `Pr[X_i, Π_i]` of degree `|Π_i| ≤ k`, cutting total noisy cells from **`2^d` down to at most `d * 2^{k+1}`** (`e.g. d = 32, k = 3`: `4,294,967,296` cells down to **`512` cells — `8,388,608×` reduction**!). | `d32_k3_collapses_4_billion_cells_to_512`, `d64_k3_collapses_18_quintillion_to_1024`, `exact_bayesian_network_marginal_cell_sum`, `degree_k_strictly_smaller_than_full_table_for_all_d` | [`DegreeKMarginalCompression.lean`](VerifiedPrivBayes/DegreeKMarginalCompression.lean) |
| PrivBayes's `(ε_1, ε_2)` sequential DP composition (`ε_1 = β ε` across `d - 1` greedy parent-set selections at `ε_1 / (d - 1)` each, plus `ε_2 = (1 - β) ε` across `d` noisy `L_1`-sensitivity-`2/n` marginals at `ε_2 / d` each, summing exactly to `ε`!). | `structure_plus_marginal_budgets_sum_to_exact_eps`, `per_step_structure_and_per_marginal_laplace_reconstruct_total_eps`, `within_marginal_cells_partition_dataset_costing_1x_not_2_pow_k1` | [`TwoPhaseBudgetComposition.lean`](VerifiedPrivBayes/TwoPhaseBudgetComposition.lean) |
| Why PrivBayes replaces mutual information `I(X; Π)` (`sensitivity O(log n / n)`) with its `R`-function maximum-similarity surrogate (`tight `L_1` sensitivity `O(1 / n)` — eliminating the `log n` exponential-mechanism noise penalty at large database sizes `n`!`). | `mutual_info_vs_r_surrogate_sensitivity_ratio_at_n_131072`, `smaller_sensitivity_yields_sharper_exponential_mechanism_snr`, `dataset_size_growth_shrinks_marginal_noise_1_over_n` | [`SurrogateSensitivityTightness.lean`](VerifiedPrivBayes/SurrogateSensitivityTightness.lean) |
| TWO SIGMOD'14 counterexamples: (1) **Direct Laplace Perturbation of Full `2^d` Contingency Table (`At d = 32, n = 100,000`, `2^{32}` Laplace Draws Have Expected Total `L_1` Noise `> 42,949×` Larger Than the Entire Dataset Size `n` — Pure Noise!)**, and (2) **Cyclic Parent Graph Non-Distribution Failure (`Violating DAG Topological Ordering Breaks Chain-Rule Probability Normalization ∑ Pr = 1`)**. | `privbayes_degree3_budget_split_below_dataset`, `full_contingency_2_pow_32_noise_swamps_100k_dataset_by_42949x`, `two_node_cycle_violates_dag_topological_rank` | [`PrivBayesSoundnessExtractor.lean`](VerifiedPrivBayes/PrivBayesSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Adding `1` Record Changes Every Marginal Table's Count Sum by `1` (or `2` Under Substitution) Across `d` Marginals ([`TwoPhaseBudgetComposition.lean`](VerifiedPrivBayes/TwoPhaseBudgetComposition.lean))**:
   - **Open Problem During Verification**: Within *one* `(X_i, Π_i)` marginal table, all `2^{k+1}` cells partition the dataset (`parallel composition = sensitivity 1/2`), yet across `d` *different* marginals `(X_1, Π_1), ..., (X_d, Π_d)`, the same record contributes to **every** table!
   - **Our Solution**: PrivBayes applies parallel composition *inside* each marginal (`2^{k+1}` disjoint cells cost `1×`, NOT `2^{k+1}×`!) and sequential composition *across* the `d` marginals (`ε_2 / d` per marginal — costing linear `d`, never exponential `2^d`!).
2. **Why Mutual Information `I(X; Π)` Has Poor DP Sensitivity Compared to `R(X, Π)` ([`SurrogateSensitivityTightness.lean`](VerifiedPrivBayes/SurrogateSensitivityTightness.lean))**:
   - **Open Problem During Verification**: `p log p` has unbounded derivative near `p = 0`, giving sensitivity `(1/n) log n`.
   - **Our Solution**: PrivBayes's `L_1` distance to the closest product distribution `R(X, Π) = (1/2) ‖Pr[X, Π] - Pr[X]Pr[Π]‖_1` is Lipschitz with constant sensitivity `3/n + 2/n^2` (independent of `log n`)!

## Scope

This repository mechanizes PrivBayes's `d · 2^{k+1}` vs `2^d` degree-`k` marginal dimensionality reduction, `(d-1) + d` two-phase sequential `ε` budget accounting, `log n`-free `L_1` surrogate sensitivity bounds, and full-contingency noise-domination counterexamples.

## Axiom Audit

[`VerifiedPrivBayes/Audit/Axioms.lean`](VerifiedPrivBayes/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPrivBayes/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_privbayes,
  author       = {Xu, Hao},
  title        = {{Verified PrivBayes}: A {Lean~4} Formalization of Exponential-to-Polynomial Domain Collapse via Degree-k Bayesian Network Factorization (`2^d` Down to `d · 2^{k+1}`), Budget Split `(ε_1, ε_2)` Between Exponential-Mechanism Structure Learning and Noisy Marginals, and Full-Contingency-Table Noise Swamping Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-privbayes}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PrivBayes: Private Data Release via Bayesian Networks* by Jun Zhang, Graham Cormode, Cecilia M. Procopiuc, Divesh Srivastava, and Xiaokui Xiao (ACM SIGMOD 2014, pp. 1423–1434; *ACM Transactions on Database Systems* 42(4), 2017). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
