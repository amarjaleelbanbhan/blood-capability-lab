# Blood Capability Lab

A tiny original learning project in [Blood](https://github.com/anomalyco/blood) v0.0.25: a deny-by-default role/tool policy, with explicit approval for writes and a compile-time example of service requirements. This is a teaching model, **not** an actual OS sandbox, access-control product, or proof of compiler security.

![Syntax map](docs/syntax-map.svg)

## Learn and try it

- [Visual course and four lessons](course/README.md) — learn the policy lab step by step; the workshop is a teaching calculator, not a Blood interpreter.
- [Two native CLI demo projects](examples/README.md) — delivery receipt and batch planner, with recorded checks and reproducible commands.

## Try it

Use the pinned official v0.0.25 release, with Clang 16+ on Linux (we used 19.1.7). See the [release notes](https://github.com/anomalyco/blood/releases/tag/v0.0.25) and verify the archive checksum before use. No credentials, network services, real documents, or subscriptions are needed.

```sh
blood check
blood test
blood lint
blood run -- viewer read-note no
blood run -- editor write-note yes
blood run -- viewer write-note yes
blood run -- demo
```

Expected: ALLOW, ALLOW, DENY, synthetic note. Demo reads an in-memory synthetic file, not your filesystem. The role/tool strings and approval are toy inputs, not authenticated identities or trusted approvals.

## Policy table

| Role | Read Note | Write Note | Read Audit |
|---|---|---|---|
| viewer | Allow | Deny | Deny |
| editor | Allow | Explicit approval required | Deny |
| auditor | Deny | Deny | Allow |
| unknown | Deny | Deny | Deny |

Unknown tools and invalid approval values deny. The CLI only prints a decision; no requested tool is executed.

## Evidence

Actual isolated Linux run on Dec 28, 2026 PKT using Blood 0.0.25, verified official archive SHA-256 0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84, local Clang 19.1.7 extracted from signed Debian package metadata, no global install. Compiler check and lint passed, 16/16 native Blood tests passed and a native ELF build passed 37/37 CLI controls (32 role/tool/approval combinations, invalid values, demo, and usage). Deliberately undeclared file-service fixture rejected with service_wiring exit 1; after removal the checker/test/lint passed again. See evidence/ for outputs and cases. Initial VM-only run passed 14 pure policy tests, but two service tests were refused because they required native execution; local Clang solved that blocker. The compiler was run in a restricted filesystem with network syscalls denied.

To repeat all controls: bash verify.sh (Python 3 and Blood available on PATH). The script requires the pinned Blood version and copies only the project source into two unique temporary directories. It checks the negative fixture for exit 1 and the specific service_wiring diagnostic, then runs the positive build and CLI controls. It leaves your source tree untouched and removes its temporary directory on exit.

The revised verification script was rerun end-to-end with 16/16 native tests and 37/37 CLI cases again. Four separate synthetic stub-compiler guard controls reject a wrong compiler version, a wrong negative exit code, a wrong diagnostic, and an unexpected negative-control pass; the source hashes stayed unchanged. A1 peer verified the earlier ZIP and records, not an independent native compiler execution.

Blood is early pre-alpha; known ownership-check gaps and unaudited TLS/crypto are disclosed by maintainers. These bounded toy tests are not a comparative performance study or evidence of production safety.

Public source availability is intended for inspection and education. An explicit reuse license has not yet been selected by the repository owner.
