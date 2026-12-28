#!/usr/bin/env bash
set -euo pipefail
v="$(blood version)"; echo "$v"; [[ "$v" =~ ^blood[[:space:]]0\.0\.25([[:space:]]|$) ]] || exit 2
s="$(mktemp -d)";trap 'rm -rf -- "$s"' EXIT
cp main.blood package.blood "$s/";cd "$s"
blood check;blood lint;blood test
blood build -o "$s/demo"
python3 - "$s/demo" <<'PY'
import itertools,subprocess,sys
MAX=2**64-1
cases=[]
for n,k in itertools.product([0,1,24,25,26,50,51,MAX],[1,2,25,MAX]):
    cases.append(([str(n),str(k)],str((n+k-1)//k)))
for n,k in [('1','0'),('abc','25'),('-1','25'),('01','25'),('1','025'),('1','abc'),(str(MAX+1),'25'),('1',str(MAX+1)),('','25'),(' 1','25'),('+1','25')]:
    cases.append(([n,k],'REJECT'))
cases.extend([([], 'Usage: batch_planner ROWS SIZE'), (['demo'],'51 rows / 25 = 3 batches; 50 / 25 = 2; zero size rejected')])
for argv,expected in cases:
    r=subprocess.run([sys.argv[1],*argv],capture_output=True,text=True,timeout=5)
    assert (r.returncode,r.stdout.strip())==(0,expected),(argv,expected,r.returncode,r.stdout,r.stderr)
print(f'{len(cases)}/{len(cases)} native CLI checks passed')
PY
