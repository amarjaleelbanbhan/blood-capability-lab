# Batch planner: avoid missing the last page

If the page size is 25, then 51 rows require 3 batches. The ordinary expression `(rows + size - 1) / size` can overflow at very large unsigned inputs. This example uses quotient and remainder instead. The CLI rejects invalid size, malformed/overflowed integers and noncanonical decimal text.

```sh
blood check
blood test
blood run -- 51 25
blood run -- 18446744073709551615 2
blood run -- 1 0
bash verify.sh
```

Expected results are 3, 9223372036854775808, REJECT. The pure helper returns 0 for invalid size but the CLI checks size separately before calling it; callers must not treat the sentinel as successful computation. The harness checks 45 independent native executable outcomes, including upper bounds and malformed text. Eight Blood tests pass; one generated test ran 8 cases, not an exhaustive proof. Lint had zero findings. See verify.log (temporary path redacted).

This calculator does not actually fetch pages, manage cursor tokens or guarantee snapshot consistency. It is a small educational program, not a production pagination implementation. No new license is granted.
