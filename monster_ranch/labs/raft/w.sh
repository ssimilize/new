# sh labs/raft/w.sh <spec>: one spec in short
timeout ${2:-110} lune run scripts/runtime/worker -- systems/raft/tests/$1.spec.luau 2>&1 | python -c "
import sys,json
for l in sys.stdin:
    if l.startswith('#case'):
        d=json.loads(l[6:]);m=d.get('message')
        print('FAIL' if m else 'ok  ',d['name']);
        if m: print('    ',chr(10).join(x[:260] for x in m.split(chr(10))[:3] if 'worker' not in x))
    else: print(l.rstrip()[:300])"
