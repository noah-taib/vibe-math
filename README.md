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

## Get started

No Lean experience is needed to download the project and check the proofs. Allow several GB of free disk space for Mathlib.

### 1. Install the tools

You need [Git](https://git-scm.com/downloads) and [elan](https://github.com/leanprover/elan), which installs the right Lean version for you.

**Windows** (use Command Prompt, not PowerShell):

```bat
curl -O --location https://elan.lean-lang.org/elan-init.ps1
powershell -ExecutionPolicy Bypass -f elan-init.ps1
del elan-init.ps1
```

**macOS and Linux:**

```bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
```

Then close the terminal and open a new one, so that it can find the new `lake` command.

### 2. Download the project and check the proofs

```bash
git clone https://github.com/breatherx/vibe-math.git
cd vibe-math
lake exe cache get
lake build --wfail
```

`lake exe cache get` downloads a prebuilt Mathlib. Do not skip it, because building Mathlib yourself takes hours. `lake build --wfail` checks every proof and treats warnings as errors. If it ends with `Build completed successfully`, Lean accepted everything.

### 3. Prove something yourself

1. Create a file in the topic folder that fits, for example `VibeMath/DiscreteAndNumberTheory/OddSum.lean`:

   ```lean
   module

   public import Mathlib.Algebra.Ring.Parity

   /-! # The sum of two odd numbers is even -/

   public section

   namespace VibeMath

   theorem odd_add_odd_is_even (a b : ℕ) (ha : Odd a) (hb : Odd b) : Even (a + b) := by
     exact ha.add_odd hb

   end VibeMath
   ```

2. Add the file to `VibeMath.lean`. This command reports exit code 1 when it changes something, which is normal:

   ```bash
   lake exe mk_all
   ```

3. Check it:

   ```bash
   lake build --wfail
   ```

For live feedback while you type, open the folder in [VS Code](https://code.visualstudio.com/) with the [Lean 4 extension](https://marketplace.visualstudio.com/items?itemName=leanprover.lean4).

### 4. Optional: work with an AI assistant

You can describe a problem in plain language and let an AI coding assistant write the Lean. Lean still checks the result, so a wrong proof is rejected.

1. Install [uv](https://docs.astral.sh/uv/getting-started/installation/), then restart your assistant.
2. Open this folder in an assistant that supports MCP. Some read `.mcp.json` automatically. For others, follow the [lean-lsp-mcp setup guide](https://github.com/oOo0oOo/lean-lsp-mcp#setup).
3. Paste this, with your problem at the end:

   ```text
   Follow these steps for the math problem below.
   1. Write only the Lean theorem statement, with `sorry` as the proof. Explain in
      plain English what it says and point out any traps, such as natural number
      subtraction stopping at zero. Then wait for my approval.
   2. After I approve, prove it. Do not change the statement without asking me.
      Do not use sorry, admit, native_decide, or new axioms.
   3. Run `lake exe mk_all`, then `lake build --wfail`, and fix every problem.
   4. Explain the finished proof in simple terms.

   Problem:
   ```

Read the statement carefully before you approve it. Lean checks the proof, but only you can tell whether the statement asks the right question.

### 5. Share your proof

[Fork this repository](https://github.com/breatherx/vibe-math/fork), push your file and the updated `VibeMath.lean` to a branch of your fork, and open a pull request. The checks under [Continuous integration](#continuous-integration) must pass. To report a mistake or suggest a problem, [open an issue](https://github.com/breatherx/vibe-math/issues).

## What is proved

| Theorem | Statement | File |
| --- | --- | --- |
| `gauss_sum` | `2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1)` | [Warmup.lean](VibeMath/DiscreteAndNumberTheory/Warmup.lean) |
| `exists_prime_dvd_mod_four_eq_three` | If `m % 4 = 3`, some prime `p` divides `m` and has `p % 4 = 3` | [PrimesThreeModFour.lean](VibeMath/DiscreteAndNumberTheory/PrimesThreeModFour.lean) |
| `exists_prime_gt_mod_four_eq_three` | For every `n` there is a prime `p > n` with `p % 4 = 3`, so there are infinitely many | [PrimesThreeModFour.lean](VibeMath/DiscreteAndNumberTheory/PrimesThreeModFour.lean) |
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
├── LICENSE                         # Apache License 2.0
└── lean-toolchain                  # pinned Lean version
```

## Check which axioms a proof uses

Save this as `check.lean` in the project root and run `lake env lean check.lean`:

```lean
import VibeMath
#print axioms VibeMath.gauss_sum
```

## Continuous integration

Every pull request and every push to `main` runs [Lean CI](.github/workflows/lean_ci.yml), which fails if:

- any file produces an error or a warning, including the warning Lean gives for `sorry`
- any declaration depends on an axiom other than Lean's three standard ones: `propext`, `Classical.choice`, and `Quot.sound`. This rules out `sorry`, `native_decide`, and custom axioms.
- any file is missing from `VibeMath.lean`, which would hide it from the axiom audit

## License

[Apache License 2.0](LICENSE), the same license that Lean and Mathlib use. You can use, change, and share this project under its terms.
