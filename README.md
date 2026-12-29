# vibe-math

[![Lean CI](https://github.com/breatherx/vibe-math/actions/workflows/lean_ci.yml/badge.svg?branch=main)](https://github.com/breatherx/vibe-math/actions/workflows/lean_ci.yml)
![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-blue)
![Mathlib v4.37.1](https://img.shields.io/badge/Mathlib-v4.37.1-blue)

Math theorems and algorithm correctness proofs, checked by the Lean 4 kernel.

A written proof can sound right and still be wrong. Here that does not matter: a proof counts only if Lean accepts it.

## How it works

```mermaid
flowchart LR
    P["Lean source files<br/>statements and proofs"] --> L["Lean 4 kernel<br/>checks every step"]
    L -->|goals and errors| M["lean-lsp-mcp<br/>live proof state"]
    M -->|feedback| P
    L -->|accepted proofs| CI["GitHub Actions<br/>rebuilds and audits"]
```

- **Lean source files** hold each formal statement and its proof.
- **The Lean 4 kernel** checks every proof deterministically.
- **[lean-lsp-mcp](https://github.com/oOo0oOo/lean-lsp-mcp)** exposes the current goals, error messages, and Mathlib search while a proof is being written.

The kernel guarantees that a proof matches its statement. Whether the statement says what was intended is still a human judgment.

## What is proved

| Theorem | Statement | File |
| --- | --- | --- |
| `gauss_sum` | `2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1)` | [Warmup.lean](VibeMath/DiscreteAndNumberTheory/Warmup.lean) |
| `lo_le_midpoint` | `lo ≤ lo + (hi - lo) / 2` | [Midpoint.lean](VibeMath/AlgorithmsVerified/Midpoint.lean) |
| `midpoint_le_hi` | `lo + (hi - lo) / 2 ≤ hi` when `lo ≤ hi` | [Midpoint.lean](VibeMath/AlgorithmsVerified/Midpoint.lean) |
| `midpoint_eq_average` | `lo + (hi - lo) / 2 = (lo + hi) / 2` when `lo ≤ hi` | [Midpoint.lean](VibeMath/AlgorithmsVerified/Midpoint.lean) |
| `midpoint_spec` | All three midpoint facts together | [Midpoint.lean](VibeMath/AlgorithmsVerified/Midpoint.lean) |

The midpoint theorems are about natural numbers, which are unbounded. They show the two formulas agree mathematically and do not model machine integers.

## Folder structure

```text
vibe-math/
├── VibeMath.lean                   # root module, imports everything below
├── VibeMath/
│   ├── DiscreteAndNumberTheory/    # discrete math and number theory
│   ├── AlgorithmsVerified/         # algorithm correctness proofs
│   └── CodeforcesMath/             # math behind Codeforces problems (no proofs yet)
├── .github/workflows/lean_ci.yml   # build and axiom audit
├── .mcp.json                       # lean-lsp MCP server configuration
├── lakefile.toml                   # Lake build configuration
└── lean-toolchain                  # pinned Lean version
```

## Check the proofs yourself

Install [elan](https://github.com/leanprover/elan), the Lean toolchain manager. Then:

```bash
git clone https://github.com/breatherx/vibe-math.git
cd vibe-math
lake exe cache get     # download prebuilt Mathlib
lake build --wfail     # check every proof, treating warnings as errors
```

To see which axioms a theorem depends on, save this as `check.lean` in the project root and run `lake env lean check.lean`:

```lean
import VibeMath
#print axioms VibeMath.gauss_sum
```

The optional `lean-lsp` MCP server in `.mcp.json` also needs [uv](https://docs.astral.sh/uv/).

## Continuous integration

Every pull request and every push to `main` runs [Lean CI](.github/workflows/lean_ci.yml), which fails if:

- any file produces an error or a warning, including the warning Lean gives for `sorry`
- any declaration depends on an axiom other than Lean's three standard ones: `propext`, `Classical.choice`, and `Quot.sound`. This rules out `sorry`, `native_decide`, and custom axioms.
- any file is missing from `VibeMath.lean`, which would hide it from the axiom audit
