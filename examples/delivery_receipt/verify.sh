#!/usr/bin/env bash
set -euo pipefail
v="$(blood version)"; echo "$v"; [[ "$v" =~ ^blood[[:space:]]0\.0\.25([[:space:]]|$) ]] || exit 2
s="$(mktemp -d)";trap 'rm -rf -- "$s"' EXIT
cp main.blood package.blood "$s/";cd "$s"
blood check;blood lint;blood test
blood build -o "$s/demo"
python3 - "$s/demo" <<'PY'
import itertools, subprocess, sys
cases=[]
for state,stored,incoming in itertools.product(['missing','found','invalid'],['','abc','xyz'],['','abc','xyz']):
    if not incoming or state not in ('missing','found') or (state=='missing' and stored) or (state=='found' and not stored): expected='REJECT'
    elif state=='missing':expected='APPLY'
    else:expected='DUPLICATE' if stored==incoming else 'CONFLICT'
    cases.append(([state,stored,incoming],expected))
cases.extend([(['FOUND','abc','abc'],'REJECT'),([], 'Usage: delivery_receipt missing|found STORED INCOMING'),(['found','abc'],'Usage: delivery_receipt missing|found STORED INCOMING')])
for argv,expected in cases:
    r=subprocess.run([sys.argv[1],*argv],capture_output=True,text=True,timeout=5)
    assert (r.returncode,r.stdout.strip())==(0,expected),(argv,expected,r.returncode,r.stdout,r.stderr)
print(f'{len(cases)}/{len(cases)} native CLI checks passed')
PY
