# Learn Blood from a small working program

Start with a concrete question: **should a request be allowed?** You will use the repository's existing Blood 0.0.25 example to learn how an enum, a match expression, a pure function, tests, and a service requirement fit together. No prior Blood experience is assumed; basic programming helps.

- [Visual workshop](index.html) — open locally in a browser; experiment with the role, tool and approval yourself. The calculator is JavaScript illustrating the documented truth table, not a Blood interpreter.
- [Four lessons and exercises](lessons.md) — read and run the actual Blood program, not a simulated compiler.
- [Answers and verification](answers.md) — compare predictions, inspect the evidence, and understand the limits.
- [Two practical native CLI examples](../examples/README.md) — continue with the delivery receipt and batch planner; their separate recorded checks are described in each example.

**Version:** Blood v0.0.25 (pre-alpha). Follow the [official repository](https://github.com/anomalyco/blood) and [pinned release](https://github.com/anomalyco/blood/releases/tag/v0.0.25). Use the pinned compiler in a disposable or restricted learning environment. The lab requires Clang 16+ on Linux for native tests; see the [project README](../README.md) for exact verified prerequisites and checksum. No credentials, real data, or cloud subscription are needed.

This course explains the original code already in this repository. Its tested baseline is recorded in [evidence](../evidence/), not a claim that every exercise or future compiler version is tested. Blood is early-stage software. The role/tool strings and approval flag are untrusted toy inputs; this isn't an authentication or production security mechanism.

For a local check of the interactive model, run `node course/test-workshop.mjs` from the repository root. This checks 80 JavaScript truth-table cases; it does not execute Blood. The page's HTML IDs, labels and local document links were checked. A browser-rendered visual test was unavailable in the review environment; the workshop remains a local HTML teaching aid, not an independently validated live web application.
