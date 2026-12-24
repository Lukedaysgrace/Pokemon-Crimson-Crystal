#!/usr/bin/env python3
"""Linker for the TCG half of the ROM.

usage: link.py <layout file> <output dir> <object files...>

rgblink cannot do what this port needs, so this replaces it for tcg/ only:

* Sections nothing refers to are dropped, starting from the entry points in the
  layout file. That is how the systems that were not ported disappear.
* The "common block" (what was TCG's home bank) is written at the start of
  every code bank, at the same address. Code in it can switch between code
  banks and keep running, and code in any of them can call it.
* A call or jump to a function in another code bank goes through a stub: a far
  call and a ret. Stubs are made here, so the sources do not have to know which
  bank anything is in. The far call keeps every register and flag.
* A pointer to data must be used while the bank it points into is mapped.
  Sections joined by such pointers are kept in one bank; if the layout makes
  that impossible, linking fails and says where.

Writes bank_XX.bin for each bank, tcg.sym, entry.asm (addresses for the main
game) and layout.txt (what went where).
"""

import collections
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rgbobj import (Program, PATCH_BYTE, PATCH_WORD, PATCH_JR,  # noqa: E402
                    ROMX, ROM0)

CALLS = {0xcd, 0xc4, 0xcc, 0xd4, 0xdc,          # call
         0xc3, 0xc2, 0xca, 0xd2, 0xda}          # jp
RST_FARCALL = 0xe7
STUB_SIZE = 5
BANK_SIZE = 0x4000


class LinkError(Exception):
    pass


class Layout:
    """The layout file: lines of "keyword arguments", # starts a comment."""

    def __init__(self, path):
        self.first_bank = self.last_bank = None
        self.roots, self.exports = [], []
        self.blocks = []        # (name, [sections]) in consecutive banks
        self.code = []          # (name, [prefixes])
        self.common = []        # prefixes or names
        self.banked = []        # home code that is not in the common block
        self.far_ok = set()     # (section, symbol) pointers known to be fine
        self.anywhere = []      # prefixes of data only read with an explicit bank
        self.pointer_bank = []  # (prefix, [marker sections])
        self.free = []          # prefixes of data that can go anywhere
        current = None
        for n, line in enumerate(Path(path).read_text().split('\n'), 1):
            line = line.split('#')[0].rstrip()
            if not line.strip():
                continue
            if line[0].isspace():
                current += [Pattern(w.strip()) for w in line.strip().split(',') if w.strip()]
                continue
            word, _, rest = line.partition(' ')
            rest = rest.strip()
            if word == 'banks':
                a, b = rest.split('-')
                self.first_bank, self.last_bank = int(a, 16), int(b, 16)
            elif word == 'roots':
                current = self.roots
                current += rest.split()
            elif word == 'export':
                current = self.exports
                current += rest.split()
            elif word == 'block':
                current = []
                self.blocks.append((rest, current))
            elif word == 'code':
                current = []
                self.code.append((rest, current))
            elif word == 'common':
                current = self.common
            elif word == 'banked':
                current = self.banked
            elif word == 'free':
                current = self.free
            elif word == 'anywhere':
                current = self.anywhere
            elif word == 'pointers':
                a, b = [x.strip() for x in rest.split('->')]
                self.pointer_bank.append((a, [x.strip() for x in b.split(',')]))
            elif word == 'far':
                a, b = [x.strip() for x in rest.split('->')]
                self.far_ok.add((a, b))
            else:
                raise SystemExit('%s:%d: unknown keyword %s' % (path, n, word))


class Pattern(str):
    """A name in the layout file. "A .. B" is a range of pieces."""

    def __new__(cls, text):
        self = super().__new__(cls, text)
        self.ends = [w.strip() for w in text.split(' .. ')] if ' .. ' in text else None
        self.range = None
        return self


def short(section):
    """The label a piece made by sectionize.py is named after."""
    return section.name.split('@')[-1].split('#')[0]


def matches(section, patterns):
    """How specifically a list of names picks a section: 0 for not at all."""
    best = 0
    for p in patterns:
        if p in (short(section), section.name, section.name.split('#')[0]):
            return 1000
        if p.range is not None:
            if section in p.range:
                best = 500
            continue
        if section.name.startswith(p):
            best = max(best, len(p))
    return best


class Linker:
    def __init__(self, layout, objects):
        self.layout = layout
        self.p = Program(objects)
        self.names = {}
        for o in self.p.objects:
            for s in o.symbols:
                if s.kind in (0, 2) and s.section is not None:
                    self.names.setdefault(s.name, s)
        self.order = {s: i for i, s in enumerate(self.p.sections)}
        self.errors = []

    def error(self, text):
        self.errors.append(text)

    def fail_on_errors(self):
        if self.errors:
            for e in self.errors[:100]:
                print('link.py: ' + e, file=sys.stderr)
            raise SystemExit('link.py: %d errors' % len(self.errors))

    # what is needed

    def collect(self):
        wanted = self.layout.roots + self.layout.exports
        queue = []
        self.live = {}
        for n in wanted:
            if n not in self.names:
                raise SystemExit('link.py: no symbol %s' % n)
            s = self.names[n].section
            if s.data is not None and s not in self.live:
                self.live[s] = None
                queue.append(s)
        for _, names in self.layout.blocks:
            for n in names:
                s = self.p.by_name[n]
                if s not in self.live:
                    self.live[s] = None
                    queue.append(s)
        for _, markers in self.layout.pointer_bank:
            for n in markers:
                self.live.setdefault(self.p.by_name[n], None)
        while queue:
            s = queue.pop()
            for p in s.patches:
                values, banks = self.p.symbols_in(s.obj, p)
                for t in values + banks:
                    if t.kind == 'undefined':
                        self.error('%s is not defined, used in %s (%s)' %
                                   (t.name, s.name, s.obj.where(p.node, p.line)))
                        continue
                    t = t.section
                    if t is not None and t.data is not None and t not in self.live:
                        self.live[t] = s
                        queue.append(t)
                for op, arg in p.rpn:
                    if op in (0x51, 0x53, 0x54):
                        t = self.p.by_name[arg]
                        if t.data is not None and t not in self.live:
                            self.live[t] = s
                            queue.append(t)
        self.fail_on_errors()
        for s in self.p.sections:
            if s.data is None:      # RAM
                s.bank, s.address = max(s.fixed_bank, 0), s.org
                if s.name.startswith('VRAM'):
                    s.address = 0x8000
                elif s.org < 0:
                    raise SystemExit('link.py: RAM section "%s" needs a fixed address' % s.name)
        self.live = sorted(self.live, key=self.order.get)

    # who points to whom

    def references(self):
        """Fill self.refs: section -> [(patch, kind, target symbol)]
        kind is jr, call, far or near."""
        self.refs = {}
        for s in self.live:
            out = []
            by_offset = {p.offset: p for p in s.patches}
            local_banks = set()
            for p in s.patches:
                local_banks |= {b.section for b in self.p.symbols_in(s.obj, p)[1]}
                for op, arg in p.rpn:
                    if op == 0x51:
                        local_banks.add(self.p.by_name[arg])
            s.bank_refs = local_banks
            for p in s.patches:
                values, _ = self.p.symbols_in(s.obj, p)
                values = [v for v in values if v.section is not None and v.section.data is not None]
                if not values:
                    continue
                if len({v.section for v in values}) > 1:
                    kind = 'near'
                    if not self.p.symbols_in(s.obj, p)[1]:
                        self.error('%s measures the distance between two pieces: %s' % (
                            s.name, ' and '.join(v.name for v in values)))
                else:
                    kind = 'near'
                    t = values[0].section
                    if p.kind == PATCH_JR:
                        kind = 'jr'
                    elif p.kind == PATCH_WORD:
                        if self.bank_byte(s, by_offset.get(p.offset - 1), t) or \
                                self.bank_byte(s, by_offset.get(p.offset + 2), t):
                            kind = 'far'
                        elif p.offset and s.data[p.offset - 1] in CALLS and \
                                p.offset - 1 not in by_offset and not s.is_data:
                            kind = 'call'
                own_banks = {b.section for b in self.p.symbols_in(s.obj, p)[1]}
                for v in values:
                    out.append((p, 'far' if v.section in own_banks else kind, v))
            self.refs[s] = out

    def bank_byte(self, s, p, t):
        if p is None or p.kind != PATCH_BYTE:
            return False
        return any(b.section is t for b in self.p.symbols_in(s.obj, p)[1])

    def classify(self):
        L = self.layout
        fixed = {n for _, names in L.blocks for n in names}
        for patterns in [L.common, L.banked, L.free] + [c for _, c in L.code]:
            for p in patterns:
                if p.ends:
                    first, last = [self.names[n.split('@')[-1]].section for n in p.ends]
                    p.range = set(self.p.sections[self.order[first]:self.order[last] + 1])
                    if not p.range:
                        raise SystemExit('link.py: empty range ' + p)
        home = {s for o in self.p.objects if Path(o.path).stem == 'home' for s in o.sections}
        for s in self.live:
            s.is_data = s.name.endswith('#data')
            s.group = None
            if s.name in fixed:
                s.place = 'block'
            elif matches(s, L.free):
                s.place = 'free'
            elif matches(s, L.common) > matches(s, L.banked):
                s.place = 'common'
            else:
                s.place = 'code'
                best = 0
                for name, prefixes in L.code:
                    m = matches(s, prefixes)
                    if m > best:
                        best, s.group = m, name
                if s.group is None:
                    self.error('the layout does not say where "%s" goes%s' %
                               (s.name, ' (home code)' if s in home else ''))
        self.fail_on_errors()

    # placing

    def run(self, outdir):
        self.collect()
        self.classify()
        self.references()
        self.place_common()
        self.place_code()
        self.place_data()
        self.check()
        self.write(outdir)

    def common_stub_targets(self):
        """Functions outside the common block that common code calls."""
        out = {}
        for s in self.common:
            for p, kind, v in self.refs[s]:
                if kind == 'call' and v.section.place == 'code':
                    out.setdefault(self.key(s, p, v))
        return list(out)

    def key(self, s, p, v):
        """What a call goes to: (section, offset)."""
        value = self.p.evaluate(s.obj, p, lambda x: x.value if x is v else self.p.value(x))
        return v.section, value

    def place_common(self):
        self.common = [s for s in self.live if s.place == 'common']
        address = 0x4000
        print('common block: %d bytes' % sum(s.size for s in self.common))
        for s in self.common:
            s.address, s.bank = address, self.layout.first_bank
            address += s.size
        self.common_stubs = {}
        for t in self.common_stub_targets():
            self.common_stubs[t] = address
            address += STUB_SIZE
        self.common_end = address

    def place_code(self):
        bank = self.layout.first_bank
        self.code_banks = []
        self.stubs = {}
        markers = {}
        for name, _ in self.layout.code:
            sections = [s for s in self.live if s.place == 'code' and s.group == name]
            for s in sections:
                s.bank = bank
                markers[s.name] = bank
            self.code_banks.append((bank, name, sections))
            bank += 1
        self.next_bank = bank
        # stubs each bank needs, now that every function has a bank
        need = {b: {} for b, _, _ in self.code_banks}
        for b, name, sections in self.code_banks:
            for s in sections:
                user, others = self.pointer_user(s)
                for p, kind, v in self.refs[s]:
                    t = v.section
                    if t.place != 'code' or kind in ('far', 'jr'):
                        continue
                    if user != b and t.is_data and t.bank == b or t.bank in others:
                        continue
                    if t.bank != user and (kind == 'call' or self.is_function_pointer(s, p, v)):
                        need[user].setdefault(self.key(s, p, v))
        for b, name, sections in self.code_banks:
            address = self.common_end
            for s in sections:
                s.address = address
                address += s.size
            for t in need[b]:
                self.stubs[b, t] = address
                address += STUB_SIZE
            self.used = getattr(self, 'used', {})
            self.used[b] = address - 0x4000
            if address > 0x8000:
                self.error('code bank "%s" is $%x bytes too big' % (name, address - 0x8000))

    def pointer_user(self, s):
        """(bank that is mapped when pointers in s are used, the banks that are
        mapped if bit 15, bit 14 or both are inverted in the pointer)"""
        for prefix, markers in self.layout.pointer_bank:
            if s.name.startswith(prefix):
                banks = [self.p.by_name[m].bank for m in markers]
                return banks[0], banks[1:]
        return s.bank, []

    def is_function_pointer(self, s, p, v):
        return not v.section.is_data

    def place_data(self):
        bank = self.next_bank
        L = self.layout
        for name, names in L.blocks:
            for n in names:
                s = self.p.by_name[n]
                s.bank, s.address = bank, 0x4000
                self.used[bank] = s.size
                bank += 1
        # free data: keep what points at each other together, then first fit
        free = [s for s in self.live if s.place == 'free']
        parent = {s: s for s in free}

        def find(s):
            while parent[s] is not s:
                parent[s] = parent[parent[s]]
                s = parent[s]
            return s
        for s in free:
            for p, kind, v in self.refs[s]:
                if kind != 'far' and v.section.place == 'free':
                    parent[find(s)] = find(v.section)
        clusters = collections.defaultdict(list)
        for s in free:
            clusters[find(s)].append(s)
        room = {b: 0x4000 - u for b, u in self.used.items()}
        for sections in sorted(clusters.values(), key=lambda c: -sum(s.size for s in c)):
            size = sum(s.size for s in sections)
            if size > 0x4000:
                self.error('data around "%s" does not fit in a bank' % sections[0].name)
                continue
            fits = [b for b in room if room[b] >= size]
            if not fits:
                room[bank], self.used[bank] = 0x4000, 0
                fits = [bank]
                bank += 1
            b = min(fits, key=lambda b: room[b])
            for s in sections:
                s.bank, s.address = b, 0x8000 - room[b]
                room[b] -= s.size
            self.used[b] = 0x4000 - room[b]
        if bank - 1 > L.last_bank:
            self.error('out of banks: needs up to $%02x, may use up to $%02x' % (bank - 1, L.last_bank))
        self.end_bank = bank

    # patching and checking

    def target(self, s, p, kind, v):
        """Address to use for symbol v in patch p of s, or None if it cannot work."""
        t = v.section
        plain = self.p.value(v)
        if t.place == 'common' or kind == 'far' or s.name == 'Kernel image' and kind != 'call':
            return plain
        if t.place in ('block', 'free'):
            if s.place == t.place and s.bank != t.bank and not self.allowed(s, v):
                return None
            return plain    # only reachable through the kernel, checked in check()
        if s.place == 'common':
            if kind == 'call':
                return self.common_stubs[self.key(s, p, v)]
            return plain if t in s.bank_refs or self.allowed(s, v) else None
        user, others = self.pointer_user(s)
        if t.bank == user or t.is_data and t.bank == s.bank:
            return plain
        if t.bank in others:
            return plain ^ (0x8000, 0x4000, 0xc000)[others.index(t.bank)]
        stub = self.stubs.get((user, self.key(s, p, v)))
        if stub is not None:
            return stub
        return plain if t in s.bank_refs or self.allowed(s, v) else None

    def allowed(self, s, v):
        return (short(s), v.name) in self.layout.far_ok or \
            (v.section.is_data or v.section.place == 'block') and \
            matches(v.section, self.layout.anywhere) > 0

    def check(self):
        for s in self.live:
            for p, kind, v in self.refs[s]:
                t = v.section
                where = '%s (%s)' % (s.name, s.obj.where(p.node, p.line).split(' <- ')[0])
                if kind == 'jr' and (s.bank != t.bank or s.place != t.place):
                    self.error('jr to another bank: %s in %s' % (v.name, where))
                elif self.target(s, p, kind, v) is None:
                    self.error('%s (bank $%02x) is used from bank $%02x without its bank: %s' %
                               (v.name, t.bank, s.bank, where))
                elif t.place in ('block', 'free') and s.place in ('code', 'common') and \
                        kind != 'far' and t not in s.bank_refs and not self.allowed(s, v) and \
                        not any(b is not None and b.bank == t.bank for b in s.bank_refs):
                    self.error('data %s is used without BANK() of it: %s' % (v.name, where))
        self.fail_on_errors()

    def link_section(self, s):
        data = bytearray(s.data)
        kinds = {}
        for p, kind, v in self.refs[s]:
            kinds.setdefault(id(p), {})[v] = kind
        for p in s.patches:
            k = kinds.get(id(p), {})

            def symval(sym):
                if sym in k:
                    address = self.target(s, p, k[sym], sym)
                    if address != self.p.value(sym):
                        # a stub stands for symbol + constant as a whole
                        address -= self.key(s, p, sym)[1] - sym.value
                    return address
                return self.p.value(sym)
            try:
                value = self.p.evaluate(s.obj, p, symval)
                pc_section = s.obj.sections[p.pc_section]
                self.p.write(data, p, value, pc_section.address + p.pc_offset)
            except (ValueError, KeyError) as e:
                self.error('%s: %s' % (s.obj.where(p.node, p.line), e))
        return data

    def stub(self, target):
        section, offset = target
        address = section.address + offset
        return bytes([RST_FARCALL, section.bank, address & 0xff, address >> 8, 0xc9])

    def write(self, outdir):
        banks = {b: bytearray(BANK_SIZE) for b in range(self.layout.first_bank, self.end_bank)}
        common = bytearray()
        for s in self.common:
            common += self.link_section(s)
        for t in self.common_stubs:
            common += self.stub(t)
        for b, _, _ in self.code_banks:
            banks[b][:len(common)] = common
        for s in self.live:
            if s.place != 'common':
                o = s.address - 0x4000
                banks[s.bank][o:o + s.size] = self.link_section(s)
        for (b, t), address in self.stubs.items():
            banks[b][address - 0x4000:address - 0x4000 + STUB_SIZE] = self.stub(t)
        self.assertions()
        self.fail_on_errors()
        out = Path(outdir)
        out.mkdir(parents=True, exist_ok=True)
        for old in out.glob('bank_*.bin'):
            old.unlink()
        for b, data in banks.items():
            (out / ('bank_%02x.bin' % b)).write_bytes(data)
        self.write_symbols(out)
        self.write_exports(out)
        self.report(out)

    def assertions(self):
        live = set(self.live)
        for o in self.p.objects:
            for p, message in o.assertions:
                values, bank_symbols = self.p.symbols_in(o, p)
                used = [v.section for v in values + bank_symbols if v.section is not None]
                if any(x.data is not None and x not in live for x in used):
                    continue
                if not self.p.evaluate(o, p):
                    self.error('assertion failed: %s (%s)' % (message, o.where(p.node, p.line)))

    def write_symbols(self, out):
        lines = []
        live = set(self.live)
        for o in self.p.objects:
            for v in o.symbols:
                if v.kind in (0, 2) and v.section is not None:
                    s = v.section
                    if s.data is None or s in live:
                        lines.append('%02x:%04x %s' % (s.bank, s.address + v.value, v.name))
        for t, address in self.common_stubs.items():
            lines.append('%02x:%04x Stub_%s_%x' % (self.layout.first_bank, address, short(t[0]), t[1]))
        for (b, t), address in self.stubs.items():
            lines.append('%02x:%04x Stub_%s_%x' % (b, address, short(t[0]), t[1]))
        (out / 'tcg.sym').write_text('\n'.join(sorted(set(lines))) + '\n')

    def write_exports(self, out):
        lines = ['; Made by tools/tcg/link.py. What the main game needs to know about tcg/.', '',
                 'DEF TCG_FIRST_BANK EQU $%02x' % self.layout.first_bank,
                 'DEF TCG_NUM_BANKS EQU %d' % (self.end_bank - self.layout.first_bank)]
        for n in self.layout.exports:
            v = self.names[n]
            lines.append('DEF TCG_%s EQU $%04x' % (n, self.p.value(v)))
        for n in ('KernelImage', 'EnterTCG'):
            lines.append('DEF TCG_%s_Bank EQU $%02x' % (n, self.names[n].section.bank))
        lines += ['', '; one section per bank, placed by pokecrystal.link',
                  'MACRO_TCG_BANKS: MACRO' if False else '']
        for b in range(self.layout.first_bank, self.end_bank):
            lines += ['SECTION "TCG %02x", ROMX, BANK[$%02x]' % (b, b),
                      'INCBIN "tcg/bin/bank_%02x.bin"' % b]
        (out / 'banks.asm').write_text('\n'.join(l for l in lines if 'SECTION' in l or 'INCBIN' in l) + '\n')
        (out / 'entry.asm').write_text('\n'.join(l for l in lines[:lines.index('', 3)]) + '\n')

    def report(self, out):
        lines = ['Bank  used  free  contents',
                 'common block: %d bytes (%d of stubs), in each of %d code banks' %
                 (self.common_end - 0x4000, len(self.common_stubs) * STUB_SIZE, len(self.code_banks))]
        names = {b: n for b, n, _ in self.code_banks}
        counts = collections.Counter(b for b, _ in self.stubs)
        inside = collections.defaultdict(list)
        for s in self.live:
            if s.place in ('block', 'free'):
                inside[s.bank].append(s.name.split('@')[0] if s.place == 'block' else short(s))
        for b in range(self.layout.first_bank, self.end_bank):
            what = 'code: %s (%d stubs)' % (names[b], counts[b]) if b in names else ''
            data = inside[b]
            if data:
                what += (', ' if what else '') + ', '.join(data[:3]) + (' and %d more' % (len(data) - 3) if len(data) > 3 else '')
            lines.append(' $%02x %5d %5d  %s' % (b, self.used[b], 0x4000 - self.used[b], what))
        lines.append('%d banks, %d bytes free in them' %
                     (self.end_bank - self.layout.first_bank,
                      sum(0x4000 - u for u in self.used.values())))
        (out / 'layout.txt').write_text('\n'.join(lines) + '\n')
        print('\n'.join(lines))


def main():
    layout = Layout(sys.argv[1])
    linker = Linker(layout, sys.argv[3:])
    linker.run(sys.argv[2])


if __name__ == '__main__':
    main()
