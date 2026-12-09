#!/usr/bin/env python3
"""Static consistency checks for map data, scripts and lookup tables.

    python3 tools/deep_audit/static_checks.py [--only NAME ...]

Needs rgbasm (from local.mk / RGBDS) to evaluate constants, and a built
pokecrystal.sym for the cross-bank check. Every finding is printed as
"[check] file:line message"; the exit status is 1 if anything was found.
See README.md for what each check looks for.
"""
import argparse, collections, glob, os, re, sys
from pathlib import Path
from common import ROOT, strip, split_args, constants

C = constants()
FINDINGS = []


def report(check, where, msg):
    FINDINGS.append((check, where, msg))


def rel(path):
    return os.path.relpath(path, ROOT)


def asm_files(*globs):
    out = []
    for g in globs:
        out += [f for f in glob.glob(str(ROOT / g), recursive=True)
                if 'no longer implemented' not in f and 'crimson-editor' not in f]
    return sorted(set(out))


def read(path):
    return [strip(x) for x in open(path, encoding='utf-8', errors='replace').read().split('\n')]


# ---------------------------------------------------------------- map data

def load_maps():
    attrs = {}
    for raw in read(ROOT / 'data/maps/attributes.asm'):
        m = re.match(r'\s*map_attributes\s+(\w+),\s*(\w+)', raw)
        if m:
            attrs[m.group(1)] = m.group(2)
    maps = {}
    for f in asm_files('maps/*.asm'):
        L = read(f)
        for idx, l in enumerate(L):
            m = re.match(r'^(\w+)_MapEvents:', l)
            if m:
                ev = {'file': f, 'warps': [], 'coords': [], 'bgs': [], 'objs': []}
                order = [('warps', 'warp_event'), ('coords', 'coord_event'), ('bgs', 'bg_event'), ('objs', 'object_event')]
                j, k, filler = idx + 1, 0, False
                while j < len(L) and k < len(order):
                    t = L[j].strip()
                    j += 1
                    if not t:
                        continue
                    if t.startswith('db 0, 0') and not filler:
                        filler = True
                        continue
                    m2 = re.match(r'^db\s+(\S+)$', t)
                    if not m2:
                        break
                    key, mac = order[k]
                    want = int(m2.group(1))
                    while j < len(L):
                        u = L[j].strip()
                        mm = re.match(r'^(\w+)\s+(.*)', u)
                        if not u:
                            j += 1
                        elif mm and mm.group(1) == mac:
                            ev[key].append((j + 1, split_args(mm.group(2))))
                            j += 1
                        else:
                            break
                    if len(ev[key]) != want:
                        report('map-events', rel(f), f'{key}: declared {want}, found {len(ev[key])}')
                    k += 1
                maps[m.group(1)] = ev
            m = re.match(r'^(\w+)_MapScripts:', l)
            if m:
                j, k = idx + 1, 0
                while j < len(L) and k < 2:
                    t = L[j].strip()
                    j += 1
                    m2 = re.match(r'^db\s+(\S+)$', t)
                    if not m2:
                        continue
                    mac = ('scene_script', 'callback')[k]
                    n = 0
                    while j < len(L):
                        u = L[j].strip()
                        if not u:
                            j += 1
                        elif u.split()[0] == mac:
                            n += 1
                            j += 1
                        else:
                            break
                    if n != int(m2.group(1)):
                        report('map-events', rel(f), f'{mac}s: declared {m2.group(1)}, found {n}')
                    k += 1
    return attrs, maps


def check_map_events():
    attrs, maps = load_maps()
    by_const = {v: k for k, v in attrs.items()}
    for name, ev in maps.items():
        const = attrs.get(name)
        if not const:
            continue
        W, H = C.get(const + '_WIDTH', 0) * 2, C.get(const + '_HEIGHT', 0) * 2
        for key in ('warps', 'coords', 'bgs', 'objs'):
            for ln, a in ev[key]:
                try:
                    x, y = int(a[0]), int(a[1])
                except ValueError:
                    continue
                if W and (x >= W or y >= H) and key != 'objs':
                    report('map-events', f'{rel(ev["file"])}:{ln}', f'{key[:-1]} at ({x},{y}) is outside the {W}x{H} map')
        for ln, a in ev['warps']:
            dest, idx = a[2], a[3]
            if idx == '-1':
                continue
            dn = by_const.get(dest)
            if dn is None or dn not in maps:
                report('map-events', f'{rel(ev["file"])}:{ln}', f'warp to unknown map {dest}')
            elif not 1 <= int(idx) <= len(maps[dn]['warps']):
                report('map-events', f'{rel(ev["file"])}:{ln}', f'warp to {dest} #{idx}, which has {len(maps[dn]["warps"])} warps')
        for ln, a in ev['objs']:
            if len(a) > 11 and (a[11].endswith('_MapEvents') or a[11].endswith('_MapScripts') or a[11].startswith('MovementData')):
                report('scripts', f'{rel(ev["file"])}:{ln}', f'object script pointer {a[11]} is not a script')
    return attrs, maps


# ------------------------------------------------- scripts run as callbacks

def check_callback_subroutines():
    """A map callback runs its script once; a subroutine that ends in `return`
    pops its own frame and then stops the whole callback, so the caller's
    remaining commands never run and the callback's stack frame leaks."""
    files = asm_files('maps/*.asm', 'engine/**/*.asm', 'data/**/*.asm')
    labels, content = {}, {}
    for f in files:
        L = [x.strip() for x in read(f)]
        content[f] = L
        cur = None
        for i, l in enumerate(L):
            m = re.match(r'^([A-Za-z_]\w*)::?$', l)
            if m:
                labels[m.group(1)] = (f, i)
                cur = m.group(1)
            m = re.match(r'^(\.\w+):?$', l)
            if m and cur:
                labels[cur + m.group(1)] = (f, i)

    def ends_with_return(label):
        f, i = labels[label]
        L = content[f]
        for j in range(i + 1, min(i + 400, len(L))):
            if re.match(r'^[A-Za-z_]\w*::?$', L[j]):
                break
            if re.match(r'^(return|endcallback)\b', L[j]):
                return j + 1
        return None

    for f in asm_files('maps/*.asm'):
        L = content[f]
        for l in L:
            m = re.match(r'callback\s+(\w+),\s*(\.?\w+)', l)
            if not m:
                continue
            lab = m.group(2)
            start = next((i for i, x in enumerate(L) if re.match('^' + re.escape(lab) + r'::?$', x)), None)
            if start is None:
                continue
            owner = None
            for j in range(start, -1, -1):
                mm = re.match(r'^([A-Za-z_]\w*)::?$', L[j])
                if mm:
                    owner = mm.group(1)
                    break
            for j in range(start + 1, min(start + 80, len(L))):
                t = L[j]
                if re.match(r'^[A-Za-z_]\w*::?$', t):
                    break
                mm = re.match(r'^(scall|farscall)\s+(\.?\w+)', t)
                if mm:
                    tgt = mm.group(2)
                    full = (owner or '') + tgt if tgt.startswith('.') else tgt
                    if full in labels:
                        at = ends_with_return(full)
                        if at:
                            tf, _ = labels[full]
                            report('callbacks', f'{rel(f)}:{j + 1}',
                                   f'{m.group(1)} callback calls {full}, which ends with `return` ({rel(tf)}:{at}); use `end` in subroutines')


# ------------------------------------------------------------------ flags

def check_flags(maps):
    local = {}
    for f in asm_files('maps/*.asm'):
        for raw in read(f):
            m = re.match(r'\s*(?:DEF\s+)?(EVENT_\w+)\s+EQU\s+(EVENT_\w+)', raw)
            if m:
                local[m.group(1)] = m.group(2)

    def val(ev):
        while ev in local:
            ev = local[ev]
        return C.get(ev)

    trainers = collections.defaultdict(set)
    hidden = collections.defaultdict(list)
    for f in asm_files('maps/*.asm'):
        for n, raw in enumerate(read(f), 1):
            l = raw.strip()
            m = re.match(r'trainer\s+(.*)', l)
            if m:
                a = split_args(m.group(1))
                if len(a) >= 3:
                    trainers[val(a[2])].add((a[0], a[1], a[2], f'{rel(f)}:{n}'))
            m = re.match(r'hiddenitem\s+(.*)', l)
            if m:
                a = split_args(m.group(1))
                ev = [x for x in a if x.startswith('EVENT_')]
                if ev:
                    hidden[val(ev[0])].append((a[0], f'{rel(f)}:{n}'))
    for v, ts in trainers.items():
        ids = {(c, i) for c, i, _, _ in ts}
        classes = {c for c, i, _, _ in ts}
        # Twins sharing one flag (two trainer IDs, one class) is intentional.
        if len(ids) > 1 and not (len(classes) == 1 and 'TWINS' in classes):
            report('flags', sorted(ts)[0][3], f'trainer flag shared by {sorted(ids)}')
    for v, hs in hidden.items():
        items = {i for i, _ in hs}
        if len(items) > 1:
            report('flags', hs[0][1], f'hidden-item flag reused for different items {sorted(items)}')
    balls = collections.defaultdict(list)
    for name, ev in maps.items():
        for ln, a in ev['objs']:
            if len(a) > 12 and a[9] == 'OBJECTTYPE_ITEMBALL' and a[-1] != '-1':
                balls[val(a[-1])].append((name, f'{rel(ev["file"])}:{ln}'))
    for v, bs in balls.items():
        if v is not None and v < 8:
            report('flags', bs[0][1], 'item ball hidden by a temporary (map-reload) flag would respawn')


# ------------------------------------------------------------ map blocks

def labeled_incbins():
    res = {}
    extra = collections.Counter()
    for f in asm_files('**/*.asm'):
        pend, last = [], None
        for raw in read(f):
            l = raw.strip()
            m = re.match(r'^(\w+)::?\s*(INCBIN\s+"[^"]+")?$', l)
            if m and not l.startswith(('INCBIN', 'INCLUDE')):
                pend.append(m.group(1))
                if not m.group(2):
                    continue
                l = m.group(2)
            m = re.match(r'^(INCBIN|INCLUDE)\s+"([^"]+)"', l)
            if m:
                for p in pend:
                    res.setdefault(p, m.group(2))
                last, pend = pend, []
                continue
            if l.startswith('db ') and last:
                for p in last:
                    extra[p] += len(split_args(l[3:]))
                continue
            if l:
                pend, last = [], None
    return res, extra


def check_blocks(attrs):
    inc, extra = labeled_incbins()
    tilesets = [re.match(r'\s*tileset\s+(\w+)', x).group(1) for x in read(ROOT / 'data/tilesets.asm')
                if re.match(r'\s*tileset\s+(\w+)', x)]

    def nblocks(ts):
        meta = inc.get(ts + 'Meta')
        if not meta:
            return None
        return (os.path.getsize(ROOT / meta) + extra[ts + 'Meta']) // 16

    maptiles = {}
    for raw in read(ROOT / 'data/maps/maps.asm'):
        m = re.match(r'\s*map\s+(\w+),\s*(\w+)', raw)
        if m:
            maptiles[m.group(1)] = m.group(2)
    for name, tconst in maptiles.items():
        if tconst not in C or name not in attrs:
            continue
        ts = tilesets[C[tconst]]
        nb = nblocks(ts)
        blk = inc.get(name + '_Blocks')
        if nb is None or not blk:
            continue
        data = (ROOT / blk).read_bytes()
        const = attrs[name]
        if len(data) != C[const + '_WIDTH'] * C[const + '_HEIGHT']:
            report('blocks', blk, f'{len(data)} bytes, but {name} is {C[const + "_WIDTH"]}x{C[const + "_HEIGHT"]} blocks')
        bad = sorted({b for b in data if b >= nb})
        if bad:
            report('blocks', blk, f'uses blocks {bad[:12]} but {ts} has only {nb}')
        f = ROOT / 'maps' / (name + '.asm')
        if not f.exists():
            continue
        loc = {}
        for n, raw in enumerate(read(f), 1):
            l = raw.strip()
            mm = re.match(r'(?:DEF\s+)?(\w+)\s+EQU\s+(\$?[0-9a-fA-F]+)$', l)
            if mm:
                loc[mm.group(1)] = int(mm.group(2).replace('$', '0x'), 0)
            mm = re.match(r'changeblock\s+(.*)', l)
            if mm:
                v = split_args(mm.group(1))[2]
                try:
                    b = int(v.replace('$', '0x'), 0)
                except ValueError:
                    b = loc.get(v, C.get(v))
                if b is not None and b >= nb:
                    report('blocks', f'{rel(f)}:{n}', f'changeblock to {v} but {ts} has only {nb} blocks')


# ------------------------------------------------------------ table alignment

def check_tables():
    def N(s):
        return re.sub(r'[^A-Z0-9]', '', s.upper())
    byval = collections.defaultdict(list)
    for raw in read(ROOT / 'constants/move_constants.asm'):
        m = re.match(r'\s*const\s+(\w+)', raw)
        if m and m.group(1) in C:
            byval[C[m.group(1)]].append(m.group(1))
    moves = [x for x in read(ROOT / 'data/moves/moves.asm') if re.match(r'\s*move\s', x)]
    names = [x for x in read(ROOT / 'data/moves/names.asm') if re.match(r'\s*(db|li)\s+"', x)]
    if len(moves) != C['NUM_ATTACKS']:
        report('tables', 'data/moves/moves.asm', f'{len(moves)} moves for NUM_ATTACKS = {C["NUM_ATTACKS"]}')
    if len(names) != C['NUM_ATTACKS']:
        report('tables', 'data/moves/names.asm', f'{len(names)} names for NUM_ATTACKS = {C["NUM_ATTACKS"]}')
    raw = open(ROOT / 'data/moves/moves.asm', encoding='utf-8').read().split('\n')
    k = 0
    for line in raw:
        if re.match(r'\s*move\s', line):
            k += 1
            if ';' in line:
                tag = line.split(';')[-1].strip()
                if tag and not any(N(tag) == N(x) for x in byval.get(k, [])):
                    report('tables', 'data/moves/moves.asm', f'entry {k} is commented {tag} but move {k} is {byval.get(k)}')


# ----------------------------------------------------------------- text

EXP = {'<PLAYER>': 7, '<PLAY_G>': 7, '<RIVAL>': 7, '<PKMN>': 2, '<POKE>': 4, '<PC>': 2, '<TM>': 2,
       '<TRAINER>': 7, '<ROCKET>': 6, '<MOM>': 3, '<RED>': 3, '<GREEN>': 5, '<ENEMY>': 6,
       '<TARGET>': 12, '<USER>': 12, '<……>': 2}


def width(s):
    w, i = 0, 0
    while i < len(s):
        if s[i] == '<':
            j = s.find('>', i)
            w += EXP.get(s[i:j + 1], 1)
            i = j + 1
        elif s[i] == '#':
            w += 4
            i += 1
        elif s[i:i + 2] in ("'d", "'l", "'m", "'r", "'s", "'t", "'v"):
            w += 1
            i += 2
        elif s[i] == '@':
            break
        else:
            w += 1
            i += 1
    return w


def check_text():
    for f in asm_files('maps/*.asm', 'data/text/*.asm', 'data/phone/**/*.asm', 'engine/**/*.asm'):
        for n, raw in enumerate(open(f, encoding='utf-8', errors='replace'), 1):
            m = re.match(r'^\s*(text|line|cont|para)\s+"(.*)"', raw)
            if m and '<SCROLL>' not in m.group(2) and '<LF>' not in m.group(2) and width(m.group(2)) > 18:
                report('text', f'{rel(f)}:{n}', f'{width(m.group(2))} characters: "{m.group(2)}"')


# ------------------------------------------------------------ cross-bank calls

def check_crossbank():
    symf = ROOT / 'pokecrystal.sym'
    if not symf.exists():
        report('crossbank', 'pokecrystal.sym', 'not built; skipped')
        return
    sym = {}
    for line in symf.read_text().split('\n'):
        m = re.match(r'([0-9a-f]+):([0-9a-f]{4}) (\S+)', line)
        if m:
            sym[m.group(3)] = (int(m.group(1), 16), int(m.group(2), 16))
    for f in asm_files('engine/**/*.asm', 'data/**/*.asm', 'maps/*.asm', 'gfx/**/*.asm', 'audio/**/*.asm'):
        cur, macro = None, False
        for i, raw in enumerate(read(f)):
            l = raw.strip()
            if re.match(r'^\w+:\s*MACRO', l):
                macro = True
            if l.startswith('ENDM'):
                macro = False
                continue
            if macro:
                continue
            m = re.match(r'^([A-Za-z_]\w*)::?', l)
            if m and m.group(1) in sym:
                cur = m.group(1)
                continue
            m = re.match(r'^(call|jp|jr)\s+(?:(?:z|nz|c|nc)\s*,\s*)?([A-Za-z_]\w*)$', l)
            if m and cur and m.group(2) in sym:
                cb, ca = sym[cur]
                tb, ta = sym[m.group(2)]
                if 0x4000 <= ta < 0x8000 and ca >= 0x4000 and tb != cb:
                    report('crossbank', f'{rel(f)}:{i + 1}',
                           f'{m.group(1)} {m.group(2)} (bank ${tb:02x}) from {cur} (bank ${cb:02x}) without farcall')


CHECKS = ['map-events', 'callbacks', 'flags', 'blocks', 'tables', 'text', 'crossbank']


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--only', nargs='*', choices=CHECKS)
    args = ap.parse_args()
    run = set(args.only or CHECKS)
    attrs, maps = check_map_events()
    if 'callbacks' in run:
        check_callback_subroutines()
    if 'flags' in run:
        check_flags(maps)
    if 'blocks' in run:
        check_blocks(attrs)
    if 'tables' in run:
        check_tables()
    if 'text' in run:
        check_text()
    if 'crossbank' in run:
        check_crossbank()
    shown = [x for x in FINDINGS if x[0] in run or (x[0] in ('map-events', 'scripts') and 'map-events' in run)]
    for check, where, msg in shown:
        print(f'[{check}] {where} {msg}')
    print(f'{len(shown)} finding(s)')
    return 1 if shown else 0


if __name__ == '__main__':
    sys.exit(main())
