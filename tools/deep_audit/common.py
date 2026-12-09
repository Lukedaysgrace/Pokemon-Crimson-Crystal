"""Shared helpers for tools/deep_audit (run from anywhere; paths are repo-relative)."""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / '.tmpbuild' / 'deep_audit'


def strip(line):
    """Drop a trailing ; comment (ignoring ; inside strings)."""
    out, inq = [], False
    for ch in line:
        if ch == '"':
            inq = not inq
        if ch == ';' and not inq:
            break
        out.append(ch)
    return ''.join(out).rstrip()


def split_args(s):
    args, cur, depth, inq = [], '', 0, False
    for ch in s:
        if ch == '"':
            inq = not inq
        if not inq:
            if ch == '(':
                depth += 1
            elif ch == ')':
                depth -= 1
            elif ch == ',' and depth == 0:
                args.append(cur.strip())
                cur = ''
                continue
        cur += ch
    if cur.strip():
        args.append(cur.strip())
    return args


def rgbasm_path():
    exe = os.environ.get('RGBASM')
    if exe:
        return exe
    rgbds = os.environ.get('RGBDS')
    if rgbds is None:
        rgbds = ''
        for mk in (ROOT / '.env.make', ROOT / 'local.mk'):  # local.mk wins, as in the Makefile
            if mk.exists():
                m = re.search(r'RGBDS\s*:?=\s*(\S+)', mk.read_text())
                if m:
                    rgbds = os.path.expandvars(m.group(1).replace('$(HOME)', os.path.expanduser('~')))
    exe = rgbds + 'rgbasm'
    if rgbds and not Path(exe).exists() and not Path(exe + '.exe').exists():
        exe = 'rgbasm'  # fall back to PATH
    return exe


def constants():
    """Every constant defined under constants/, evaluated by rgbasm itself."""
    CACHE.mkdir(parents=True, exist_ok=True)
    out = CACHE / 'constants.json'
    newest = max(p.stat().st_mtime for p in (ROOT / 'constants').glob('*.asm'))
    if out.exists() and out.stat().st_mtime > newest:
        return json.loads(out.read_text())
    names, seen = [], set()
    regs = {'a', 'b', 'c', 'd', 'e', 'h', 'l', 'af', 'bc', 'de', 'hl', 'sp', 'nz', 'z', 'nc', 'hli', 'hld'}
    for f in sorted((ROOT / 'constants').glob('*.asm')):
        for raw in f.read_text(encoding='utf-8', errors='replace').split('\n'):
            l = strip(raw).strip()
            m = re.match(r'(?:const|map_const|enum)\s+(\w+)', l) or re.match(r'(?:DEF\s+)?(\w+)\s+(?:EQU|=|SET)\s', l)
            if m and m.group(1) not in seen and m.group(1).lower() not in regs and not m.group(1).startswith('_'):
                seen.add(m.group(1))
                names.append(m.group(1))
            m = re.match(r'map_const\s+(\w+)', l)
            if m:
                names += ['GROUP_' + m.group(1), 'MAP_' + m.group(1), m.group(1) + '_WIDTH', m.group(1) + '_HEIGHT']
    src = ['INCLUDE "constants.asm"'] + [f'IF DEF({n})\nPRINTLN "{n}=", {n}\nENDC' for n in names]
    tmp = CACHE / 'dump.asm'
    tmp.write_text('\n'.join(src) + '\n')
    r = subprocess.run([rgbasm_path(), '-o', os.devnull, str(tmp)], cwd=ROOT, capture_output=True, text=True)
    if r.returncode:
        sys.exit('rgbasm failed while dumping constants:\n' + r.stderr[:2000])
    vals = {}
    for line in r.stdout.splitlines():
        k, _, v = line.partition('=')
        v = v.strip()
        try:
            vals[k] = int(v[1:], 16) if v.startswith('$') else int(v)
        except ValueError:
            pass
    out.write_text(json.dumps(vals))
    return vals
