# Verification Notes

The `blood` compiler was **not** installed in the environment where this repository was generated. No `.blood` file in `exercises/` or `solutions/` has been compiled or executed yet.

All syntax, standard library signatures, ownership rules, `@derive` macros, effect/service annotations, diagnostic codes, and CLI commands were grounded against `anomalyco/blood` (`dev` branch docs and examples as of December 2026, around `v0.0.23`/`v0.0.24`).

## Items Requiring Execution Against `blood`

1. **`blood run` & `package.blood` staging (`scripts/verify.sh`):**
   - `docs/guide/traps.md` documents that `blood check`, `blood test`, and `blood build` exit `2` (`no_project`) outside a `package.blood`/`workspace.blood` tree.
   - `scripts/verify.sh` stages each single `.blood` file into a temp directory with `Package { name: "bloodlings" }` (plus `entry: "<ns>.main"` for `run` exercises). Confirm `blood run` prints only program stdout (no compiler chatter on stdout) and accepts the staged `package.blood` without a `package.lock`.
2. **Root `package.blood` `unloaded` syntax:**
   - Confirm `unloaded: ["exercises/*.blood", "solutions/*.blood"]` is accepted by the installed `blood` version (matching `pkg/http/package.blood` in `anomalyco/blood`).
3. **Exercise 001 (`001_hello.blood`) defect behavior:**
   - Confirm omitting `?` on `std.sys.Stdio.write_out("hello, blood\n")` produces an error (`unhandled_failure`) when `main` declares `fails { std.sys.IoError }`.
4. **Exercises 002-013 exact stdout and diagnostics:**
   - Confirm `blood run` output matches `tests/NNN_*.expected` byte-for-byte with trailing newline and exit code `0`.
   - Confirm each broken exercise fails for the single intended reason:
     - `002_bindings`: `let mut` rejected as syntax error.
     - `003_strings`: `"hello, " + name` rejected for `str`.
     - `004_numeric_types`: `x as u64` rejected.
     - `005_loops`: `continue(i + 1)` rejected with `loop_arity_mismatch`.
     - `006_functions_closures`: `{ |x| ... }` rejected; `v.retain { x => x % 2 == 0 }` compiles and returns length `2`.
     - `007_structs`: missing field `y` in `Point { x: p.x + dx }` rejected; `..p` accepted.
     - `008_enums`: bare `Some(n)` rejected with `unbound_name`.
     - `009_pattern_matching`: non-exhaustive `match` on `Shape` rejected.
     - `010_generics`: `a.cmp(b)` without `std.Ord` rejected.
     - `011_ownership_mut`: `bump(n)` without `mut` rejected.
     - `012_ownership_move`: `msg.len()` after `consume(move msg)` rejected with `use_after_move`.
     - `013_ownership_linear`: unconsumed `linear struct Ticket` rejected with `linear_not_consumed`.
5. **Exercises 014-017 (`blood test`):**
   - Confirm `blood test` runs inline `test "..."` blocks inside `main.blood` in the staged temp package (per `docs/guide/packages.md`: "inline `test` also work").
   - Confirm `014_derive`: omitting `std.Eq` fails on `==` / `!=`; adding `std.Eq` passes.
   - Confirm `015_effects_fails`: omitting `fails { TooBig }` fails with `unhandled_failure`; adding `fails { TooBig }` passes.
   - Confirm `016_services_provide`: omitting `needs { std.sys.Fs }` fails with `service_wiring`; adding it passes with `provide { std.sys.MemFs }`.
   - Confirm `017_concurrency_race`: omitting `provide { std.tasks.Tasks.Deterministic }` fails; adding it passes under `blood test --engine vm`.
6. **Pre-alpha drift:**
   - Because Blood explicitly states no backward compatibility before 1.0, check `UPGRADE.md` / release notes in `anomalyco/blood` if using a newer release than `v0.0.24`.
7. **GitHub Actions workflow (`.github/workflows/ci.yml`):**
   - Not executed in this environment; confirm `install.sh` works non-interactively on `ubuntu-latest` with Clang 16+ installed and an x86-64-v3 runner (or set `BLOOD_CPU=generic` if needed).
