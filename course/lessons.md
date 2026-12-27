# Four lessons: a decision, a boundary, a test

## 1. Run a program before changing it

Read [`package.blood`](../package.blood). The package has a name, a version, and an entry point, `capability_lab.main`. [`main.blood`](../main.blood) declares `namespace capability_lab`. The project is intentionally small so you can read the entire implementation.

At the repository root with the pinned compiler available, run:

```sh
blood check
blood test
blood lint
blood run -- viewer read-note no
blood run -- editor write-note yes
blood run -- viewer write-note yes
```

Predict the last three outputs before you execute them. You should see `ALLOW`, `ALLOW`, `DENY`. If check/build fails, inspect the actual message; do not change language syntax to make a guess work. This lab's historical evidence records 16 native tests and 37 CLI cases. Your run is the evidence for your own environment.

## 2. Model the inputs with enums

Read the two enum declarations and the two parse functions in `main.blood`. An enum models a finite set of named alternatives. `parse_role` accepts a string and returns the corresponding `Role` variant. The fallback arm `_ => .Unknown` catches everything else. The analogous tool parser maps unrecognized commands to `Tool.Unknown`.

```blood
pub fn parse_role(name: str) -> Role {
    match name {
        "viewer" => .Viewer
        "editor" => .Editor
        "auditor" => .Auditor
        _ => .Unknown
    }
}
```

The function is an excerpt from this lab. The leading dot is an enum-variant shorthand in context; the exact source derives `Copy` and `Eq` for its enums. The final arm makes unknown strings an explicit state instead of assuming a role.

**Exercise.** Predict `Editor` (uppercase), `auditor`, and `guest`. Inspect the source before running `blood run -- Editor write-note yes` and `blood run -- guest read-note yes`.

## 3. Keep permission decisions pure, then test them

Read `allowed` and `verdict`. The first computes a Boolean using only its arguments. The latter validates the approval string, calls both parsers and converts the decision to a printable response.

```blood
pub fn allowed(role: Role, tool: Tool, approved: bool) -> bool {
    match role {
        .Viewer => tool == .ReadNote
        .Editor => tool == .ReadNote || (tool == .WriteNote && approved)
        .Auditor => tool == .ReadAudit
        .Unknown => false
    }
}
```

A `true` approval value is not sufficient by itself. The editor must also request the particular permitted operation; a viewer never gains write access. Before evaluation, `verdict` rejects anything other than the exact strings `yes`/`no`. The program prints a result but does not execute the requested operation.

**Exercise.** Fill out these predictions, then run each command with `blood run --`:

| Role | Tool | Approval | Your prediction |
|---|---|---|---|
| editor | read-note | no | |
| viewer | write-note | yes | |
| auditor | read-audit | no | |
| editor | shell | yes | |
| editor | read-note | true | |

Read the named tests at the bottom of `main.blood`. A useful regression test distinguishes a boundary that allows the desired action from a nearby action that should remain denied.

## 4. Declare a service boundary and test a provider

The actual program contains this helper:

```blood
fn read_example() -> str needs { std.sys.Fs } {
    std.sys.Fs.read_text("example.txt") ?? "missing"
}
```

`needs { std.sys.Fs }` declares the filesystem service requirement. The example's `??` expression handles a missing result with a fallback. In `main`, `provide { std.sys.MemFs }` runs the contained code with the in-memory provider; the demo creates a synthetic note and reads it. The outer function declares standard I/O/environment services, and the I/O error it may fail with. Read the complete source to see the `?` propagation on I/O operations.

```sh
blood run -- demo
```

Expected result: `synthetic note`. This example uses no real document. The native test suite also checks a missing synthetic file and an existing synthetic file.

**Negative control.** Inspect [`fixtures/undeclared-file-access.blood.txt`](../fixtures/undeclared-file-access.blood.txt). It lacks the service declaration. Do not overwrite the working source tree. Use `bash verify.sh` in the original checkout; the script copies source into isolated temporary directories, requires the pinned version, and checks the negative fixture exits nonzero with `service_wiring`. Then it repeats positive checks. Read [`evidence/negative-control.txt`](../evidence/negative-control.txt) for the actual recorded diagnostic.

A successful check establishes that the tested compiler rejected this particular missing-service declaration. It is not evidence that a malicious program cannot access a real filesystem or that every compiler bug is prevented. The `MemFs` example and policy table are learning tools, not an operating-system isolation boundary.

## Next: build something small

Before reading the [answers](answers.md), write one new test in a disposable local copy: a request that looks plausible but must still be denied. Then inspect your own compiler result. Implementing a new feature requires rerunning positive and negative cases. See sibling examples in the repository when they are added and verified; their results have their own evidence.
