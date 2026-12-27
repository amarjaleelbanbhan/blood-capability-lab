# Answers & verification

## Lesson 1

| Command arguments | Expected |
|---|---|
| `viewer read-note no` | ALLOW |
| `editor write-note yes` | ALLOW |
| `viewer write-note yes` | DENY |

## Lesson 2

`Editor` → Unknown (the parser is case-sensitive); `auditor` → Auditor; `guest` → Unknown. Both example CLI commands therefore deny.

## Lesson 3

| Inputs | Expected | Why |
|---|---|---|
| editor, read-note, no | ALLOW | Editor may read without additional approval. |
| viewer, write-note, yes | DENY | Viewer has no write permission in the policy. |
| auditor, read-audit, no | ALLOW | Auditor may read the audit note. |
| editor, shell, yes | DENY | `shell` maps to Unknown. |
| editor, read-note, true | DENY | Approval is invalid text, even for a normally allowed tool. |

An exercise for your own local copy (not part of the recorded baseline): add a test that checks `verdict("auditor", "read-audit", "YES") == "DENY\n"`. Predict why capitalized `YES` is rejected, then use the pinned compiler to test your change. This extra example is a prediction, not a reported native test run.

## Lesson 4

The historical `blood run -- demo` output is `synthetic note`. File operations here occur within the provided in-memory service. The negative fixture omits the required service declaration; the recorded diagnostic rejects it. A compile-time service declaration is a programming-language property tested in one specific compiler version, not a claim of secure sandboxing.

## Read the actual evidence

- [`tests.txt`](../evidence/tests.txt) — native suite, 16 tests.
- [`cli-matrix.json`](../evidence/cli-matrix.json) — 37 CLI controls, including the 32 role/tool/approval cases.
- [`negative-control.txt`](../evidence/negative-control.txt) — intentional failure.
- [`verify-v2.txt`](../evidence/verify-v2.txt) — replayed verifier.
- [`verify-guard-tests.txt`](../evidence/verify-guard-tests.txt) — synthetic checks of the verification wrapper itself.

These are recorded results from the pinned project, not benchmark results, proofs for later releases, or third-party validation of Blood as a security product. Run `bash verify.sh` to reproduce the baseline on your own isolated setup.
