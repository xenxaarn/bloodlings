# Verification Notes

Tested on Blood `0.0.25`, Linux x86-64.

- All 17 solutions pass.
- All 17 exercises fail before being edited.

To re-check the solutions after a Blood upgrade:

```sh
./scripts/verify.sh --solutions
```

Blood has no backward compatibility before 1.0, so diagnostics may change between releases.
The verifier has not been tested on macOS, Linux arm64 or Windows.
