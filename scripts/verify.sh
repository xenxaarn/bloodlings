#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MANIFEST="$ROOT_DIR/manifest.json"
USE_SOLUTIONS=0
ONLY=""

usage() {
  cat <<'EOF'
Usage: ./scripts/verify.sh [--solutions] [--one ID_OR_PREFIX]

Options:
  --solutions       Verify solutions/ instead of exercises/ (does not stop on first failure)
  --one ID          Run only the exercise whose id matches or starts with ID (e.g. 001)
  -h, --help        Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --solutions)
      USE_SOLUTIONS=1
      shift
      ;;
    --one)
      [ $# -ge 2 ] || { echo "error: --one requires an argument" >&2; exit 2; }
      ONLY="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! command -v blood >/dev/null 2>&1; then
  echo "error: 'blood' not found in PATH." >&2
  echo "Install Blood from https://github.com/anomalyco/blood#get-started" >&2
  exit 127
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: 'python3' is required to parse manifest.json." >&2
  exit 127
fi

python3 - "$ROOT_DIR" "$MANIFEST" "$USE_SOLUTIONS" "$ONLY" <<'PY'
import json
import os
import shutil
import subprocess
import sys
import tempfile

root_dir, manifest_path, use_solutions_s, only = sys.argv[1:5]
use_solutions = use_solutions_s == "1"

with open(manifest_path, "r", encoding="utf-8") as f:
    manifest = json.load(f)

exercises = manifest["exercises"]
if only:
    exercises = [e for e in exercises if e["id"] == only or e["id"].startswith(only)]
    if not exercises:
        print(f"error: no exercise matching '{only}'", file=sys.stderr)
        sys.exit(2)

passed = 0
failed = 0

for ex in exercises:
    ex_id = ex["id"]
    rel_src = ex["solution"] if use_solutions else ex["file"]
    src_path = os.path.join(root_dir, rel_src)
    expected_path = os.path.join(root_dir, ex["expected"])
    mode = ex["mode"]
    entry = ex["entry"]
    flags = ex.get("flags", [])
    expected_type = ex["expected_type"]

    with open(expected_path, "r", encoding="utf-8") as f:
        expected_text = f.read()

    tmp_dir = tempfile.mkdtemp(prefix=f"bloodlings_{ex_id}_")
    try:
        # Stage a single isolated package so exercises/solutions never collide on namespaces.
        if mode == "run":
            pkg_manifest = f'Package {{\n    name: "bloodlings"\n    entry: "{entry}"\n}}\n'
        else:
            pkg_manifest = 'Package {\n    name: "bloodlings"\n}\n'

        with open(os.path.join(tmp_dir, "package.blood"), "w", encoding="utf-8") as f:
            f.write(pkg_manifest)
        shutil.copyfile(src_path, os.path.join(tmp_dir, "main.blood"))

        cmd = ["blood", mode, *flags]
        proc = None
        if mode == "test":
            # `blood check` reports every refused definition; `blood test` can hide the root cause.
            check = subprocess.run(["blood", "check"], cwd=tmp_dir, capture_output=True, text=True)
            if check.returncode != 0:
                cmd, proc = ["blood", "check"], check
        if proc is None:
            proc = subprocess.run(cmd, cwd=tmp_dir, capture_output=True, text=True)

        ok = False
        reason = ""
        if proc.returncode != 0:
            reason = f"command exited {proc.returncode}"
        elif expected_type == "stdout":
            if proc.stdout == expected_text:
                ok = True
            else:
                reason = (
                    f"stdout mismatch\n"
                    f"  expected: {expected_text!r}\n"
                    f"  got:      {proc.stdout!r}"
                )
        elif expected_type == "exit_status":
            ok = True
        else:
            reason = f"unknown expected_type: {expected_type}"

        if ok:
            print(f"[PASS] {rel_src}")
            passed += 1
        else:
            print(f"[FAIL] {rel_src} ({reason})")
            if proc.stdout:
                sys.stdout.write(proc.stdout)
                if not proc.stdout.endswith("\n"):
                    sys.stdout.write("\n")
            if proc.stderr:
                sys.stderr.write(proc.stderr)
                if not proc.stderr.endswith("\n"):
                    sys.stderr.write("\n")
            failed += 1
            if not use_solutions:
                print(f"\nFix {rel_src} and run ./scripts/verify.sh again.")
                sys.exit(1)
    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)

print(f"\nSummary: {passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
PY
