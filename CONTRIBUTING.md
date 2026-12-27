# Contributing

## Adding an Exercise

1. Choose the next zero-padded index (`NNN_topic.blood`) following the sequence in `manifest.json`:
   - Basics (`blood run`, entry point, printing, bindings, types, control flow, functions)
   - Compound data (structs, enums, pattern matching, generics)
   - Blood-specific features (ownership, `@derive`, effects/services, testing with replacement services, structured concurrency)
2. Create three matching files:
   - `exercises/NNN_topic.blood`: under 30 lines of code excluding comments, one concept, one realistic beginner defect.
   - `solutions/NNN_topic.blood`: minimal diff from the exercise file that compiles and passes.
   - `tests/NNN_topic.expected`: exact expected stdout (with trailing newline) for `run` exercises, or `exit 0` for `test` exercises.
3. Start both `.blood` files with a 5-15 line header comment describing:
   - what the program is trying to do,
   - what compiler or runtime behavior to observe,
   - a pointer to the relevant file/section in `anomalyco/blood`.
4. Register the exercise in `manifest.json`.
5. Ground every keyword, API, `@derive` macro, effect annotation, diagnostic name, and CLI flag in `anomalyco/blood`. Never borrow unverified syntax from Zig, Rust, OCaml, or Koka.
6. Verify your changes:

   ```sh
   # Confirm all solutions pass:
   ./scripts/verify.sh --solutions

   # Confirm your new exercise fails before editing:
   ./scripts/verify.sh --one NNN
   ```
