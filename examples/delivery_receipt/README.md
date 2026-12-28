# Delivery receipt: classify a retried event

A webhook may be delivered twice. This toy command classifies one synthetic event using a supplied lookup result and payload fingerprints, without touching a database or network.

| State | Stored | Incoming | Output |
|---|---|---|---|
| missing | empty | abc | APPLY |
| found | abc | abc | DUPLICATE |
| found | abc | xyz | CONFLICT |
| found | empty | abc | REJECT |

With pinned Blood v0.0.25 and a supported native toolchain:

```sh
blood check
blood test
blood run -- missing '' abc
blood run -- found abc abc
blood run -- found abc xyz
bash verify.sh
```

The supplied verify script builds a native executable in a disposable directory, runs 30 separately calculated expected-output checks, and does not modify the original source. The compiler ran in a restricted local filesystem with networking denied. See verify.log (only the temporary path redacted). Eight language test cases passed, no lint findings.

This is a pure decision model, not exactly-once processing: a real service needs transactional lookup plus uniqueness enforcement and durable persistence, and must check the actual signature/canonical fingerprint instead of trusting flags or hashes supplied by a requester. Do not deploy this example unchanged. No new license is granted.
