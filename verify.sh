#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")" && pwd)"
version="$(blood version)"
printf '%s\n' "$version"
if [[ ! "$version" =~ ^blood[[:space:]]0\.0\.25([[:space:]]|$) ]]; then
    printf 'FAIL: expected Blood 0.0.25, got %s\n' "$version" >&2
    exit 2
fi
scratch="$(mktemp -d)"
trap 'rm -rf -- "$scratch"' EXIT
mkdir "$scratch/positive" "$scratch/negative"
cp -- "$project/main.blood" "$project/package.blood" "$scratch/positive/"
cp -- "$project/main.blood" "$project/package.blood" "$scratch/negative/"
cp -- "$project/fixtures/undeclared-file-access.blood.txt" "$scratch/negative/negative_control.blood"
cd "$scratch/positive"
blood check
blood lint
blood test
cd "$scratch/negative"
set +e
blood check >"$scratch/negative.log" 2>&1
status=$?
set -e
if [[ "$status" -ne 1 ]] || ! grep -Fq 'rejected service_wiring:' "$scratch/negative.log" || ! grep -Fq 'capability_lab.undeclared_file_access' "$scratch/negative.log"; then
    cat "$scratch/negative.log" >&2
    printf 'FAIL: expected exit 1 / service_wiring at undeclared_file_access, got exit %s\n' "$status" >&2
    exit 1
fi
printf 'Negative control: expected exit 1 / service_wiring at undeclared_file_access\n'
cd "$scratch/positive"
blood check
blood build -o "$scratch/capability-lab"
python3 - "$scratch/capability-lab" <<'PY'
import itertools,subprocess,sys
exe=sys.argv[1]
roles=['viewer','editor','auditor','unknown']
tools=['read-note','write-note','read-audit','unknown']
expected={'viewer':{'read-note'},'editor':{'read-note'},'auditor':{'read-audit'},'unknown':set()}
cases=[]
for role,tool,approval in itertools.product(roles,tools,['no','yes']):
    want='ALLOW' if tool in expected[role] or (role=='editor' and tool=='write-note' and approval=='yes') else 'DENY'
    cases.append(([role,tool,approval],want))
cases += [(['Editor','write-note','yes'],'DENY'),(['editor','read-note','true'],'DENY'),(['editor','shell','yes'],'DENY'),(['demo'],'synthetic note'),([],'Usage: capability_lab ROLE TOOL yes|no')]
for args,want in cases:
    p=subprocess.run([exe,*args],capture_output=True,text=True,timeout=5)
    assert (p.returncode,p.stdout.strip())==(0,want),(args,p.returncode,p.stdout,p.stderr)
print(f'{len(cases)}/{len(cases)} CLI cases passed')
PY
