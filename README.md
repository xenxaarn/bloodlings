# bloodlings

Learn the [Blood](https://github.com/anomalyco/blood) programming language by fixing small broken programs. Follows the format of [Ziglings](https://codeberg.org/ziglings/exercises).

> **Early pre-alpha notice:** Blood is early pre-alpha with no backward compatibility before 1.0. These exercises are tested on `v0.0.26` (see [`VERIFICATION_NOTES.md`](VERIFICATION_NOTES.md)).

## Prerequisites

Install the Blood toolchain from [`anomalyco/blood`](https://github.com/anomalyco/blood#get-started):

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh &&
  sh install.sh
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

Blood also needs Clang 16+ (Debian/Ubuntu: `sudo apt install clang lld`).

`scripts/verify.sh` also uses `python3` to read `manifest.json`.

## How to Play

1. Run the verifier from the repository root:

   ```sh
   ./scripts/verify.sh
   ```

   It checks exercises in order (`001` through `017`), stages each exercise into a temporary `package.blood` directory, and stops at the first broken program so you can read the unaltered Blood compiler output.

2. Open the failing file in `exercises/` (for example, `exercises/001_hello.blood`), read the header comment, and fix the defect.

3. Re-run `./scripts/verify.sh`, or check a single exercise:

   ```sh
   ./scripts/verify.sh --one 001
   ```

4. If you get stuck, compare your edit with the minimal fix in `solutions/`.

To verify all reference solutions (for maintainers and CI):

```sh
./scripts/verify.sh --solutions
```

## Curriculum

| # | Exercise | Mode | Topics |
|---|---|---|---|
| 001 | `exercises/001_hello.blood` | `blood run` | `main`, `std.sys.Stdio`, `?` propagation |
| 002 | `exercises/002_bindings.blood` | `blood run` | `let` mutability (no `let mut`) |
| 003 | `exercises/003_strings.blood` | `blood run` | String interpolation (no `+` on `str`) |
| 004 | `exercises/004_numeric_types.blood` | `blood run` | Explicit conversions (`.to_u64()`, no `as`) |
| 005 | `exercises/005_loops.blood` | `blood run` | Stateful `loop` & `continue(...)` arity |
| 006 | `exercises/006_functions_closures.blood` | `blood run` | Closures (`{ x => ... }`) & `Vec.retain` |
| 007 | `exercises/007_structs.blood` | `blood run` | Struct update syntax (`..p`) |
| 008 | `exercises/008_enums.blood` | `blood run` | Leading-dot enum variants (`.Some`) |
| 009 | `exercises/009_pattern_matching.blood` | `blood run` | Exhaustive `match` |
| 010 | `exercises/010_generics.blood` | `blood run` | Generic trait bounds (`std.Ord`) |
| 011 | `exercises/011_ownership_mut.blood` | `blood run` | Call-site `mut` borrow mode |
| 012 | `exercises/012_ownership_move.blood` | `blood run` | `move` & `use_after_move` |
| 013 | `exercises/013_ownership_linear.blood` | `blood run` | `linear struct` & `linear_not_consumed` |
| 014 | `exercises/014_derive.blood` | `blood test` | `@derive(std.Eq)` |
| 015 | `exercises/015_effects_fails.blood` | `blood test` | `fails { ... }` & `catch` |
| 016 | `exercises/016_services_provide.blood` | `blood test` | `needs { std.sys.Fs }` & `provide { std.sys.MemFs }` |
| 017 | `exercises/017_concurrency_race.blood` | `blood test --engine vm` | `race` & `std.tasks.Tasks.Deterministic` |

## Repository Layout

```text
bloodlings/
├── exercises/        # Broken exercises (edit these)
├── solutions/        # Minimal working fixes
├── tests/            # Expected stdout or exit status per exercise
├── scripts/
│   └── verify.sh     # Stages each file in a temp package.blood and runs blood
├── manifest.json     # Ordered exercise index, commands, topics, and doc refs
├── package.blood     # Marks exercises/ and solutions/ unloaded at repo root
├── CONTRIBUTING.md
├── VERIFICATION_NOTES.md
└── LICENSE
```

### Why `package.blood` marks `exercises/` and `solutions/` unloaded

`blood check`, `blood test`, and `blood build` require a `package.blood` or `workspace.blood` manifest (otherwise exiting `2` with `no_project`). Because `exercises/` and `solutions/` share the same `namespace` names and `exercises/` intentionally fail to compile, the root `package.blood` excludes both directories via `unloaded`. `scripts/verify.sh` stages one file at a time inside an isolated temporary package directory so you see only that exercise's compiler output.

## References

- **Blood language & compiler:** <https://github.com/anomalyco/blood>
- **Ziglings (structure & UX inspiration):** <https://codeberg.org/ziglings/exercises>

## License

Original files in `bloodlings` are licensed under the MIT + NO CLAUDE License (MITNC-1.0), SPDX identifier `LicenseRef-MITNC-1.0`. Source-available (not OSI Open Source). See [`LICENSE`](LICENSE).

Code snippets adapted from [`anomalyco/blood`](https://github.com/anomalyco/blood) (such as examples referenced in exercise headers) remain under `anomalyco/blood`'s MIT License (`Copyright (c) 2026 Anomaly`). [`ziglings/exercises`](https://codeberg.org/ziglings/exercises) remains under its own MIT License.
