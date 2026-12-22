"""Reader for RGBDS object files (format revision used by rgbds 1.0.x).

Only what tools/tcg/link.py needs: symbols, sections, patches and the RPN
expression evaluator. See rgbds(5) for the format.
"""

import struct

WRAM0, VRAM, ROMX, ROM0, HRAM, WRAMX, SRAM, OAM = range(8)

PATCH_BYTE, PATCH_WORD, PATCH_LONG, PATCH_JR = range(4)

BINARY = {
    0x00: lambda a, b: a + b,
    0x01: lambda a, b: a - b,
    0x02: lambda a, b: a * b,
    0x03: lambda a, b: a // b,
    0x04: lambda a, b: a % b,
    0x06: lambda a, b: a ** b,
    0x10: lambda a, b: a | b,
    0x11: lambda a, b: a & b,
    0x12: lambda a, b: a ^ b,
    0x21: lambda a, b: int(bool(a) and bool(b)),
    0x22: lambda a, b: int(bool(a) or bool(b)),
    0x30: lambda a, b: int(a == b),
    0x31: lambda a, b: int(a != b),
    0x32: lambda a, b: int(a > b),
    0x33: lambda a, b: int(a < b),
    0x34: lambda a, b: int(a >= b),
    0x35: lambda a, b: int(a <= b),
    0x40: lambda a, b: a << b,
    0x41: lambda a, b: a >> b,
    0x42: lambda a, b: (a & 0xffffffff) >> b,
}


class Symbol:
    __slots__ = ('name', 'kind', 'section', 'value', 'line', 'index', 'obj')

    def resolve(self):
        """Follow an import to the symbol that defines it."""
        return self

    def __repr__(self):
        return self.name


class Patch:
    __slots__ = ('offset', 'kind', 'rpn', 'line', 'node', 'pc_section', 'pc_offset')


class Section:
    def __init__(self):
        self.patches = []
        self.symbols = []
        self.data = None
        self.address = None
        self.bank = None

    def __repr__(self):
        return '<%s>' % self.name


class Reader:
    def __init__(self, data):
        self.d = data
        self.p = 0

    def byte(self):
        v = self.d[self.p]
        self.p += 1
        return v

    def long(self):
        v, = struct.unpack_from('<i', self.d, self.p)
        self.p += 4
        return v

    def string(self):
        e = self.d.index(0, self.p)
        s = self.d[self.p:e].decode('utf-8')
        self.p = e + 1
        return s

    def raw(self, n):
        v = self.d[self.p:self.p + n]
        self.p += n
        return v


class ObjectFile:
    def __init__(self, path):
        r = Reader(open(path, 'rb').read())
        if r.raw(4) != b'RGB9':
            raise SystemExit('%s: not an RGBDS object file' % path)
        self.revision = r.long()
        if self.revision != 13:
            raise SystemExit('%s: object revision %d; this linker was written for '
                             'revision 13 (rgbds 1.0.x)' % (path, self.revision))
        nsym, nsec = r.long(), r.long()
        nodes = []
        for _ in range(r.long()):
            parent, line, kind = r.long(), r.long(), r.byte() & 0x7f
            if kind == 0:
                name = '<rept>'
                for _ in range(r.long()):
                    r.long()
            else:
                name = r.string()
            nodes.append((parent, line, kind, name))
        self.nodes = nodes[::-1]
        self.path = path
        self.symbols = []
        for i in range(nsym):
            s = Symbol()
            s.name, s.kind, s.index, s.obj = r.string(), r.byte(), i, self
            s.section, s.value, s.line = None, None, None
            if s.kind != 1:
                node, s.line, s.section, s.value = r.long(), r.long(), r.long(), r.long()
            self.symbols.append(s)
        self.sections = []
        for _ in range(nsec):
            s = Section()
            s.obj = self
            s.name = r.string()
            s.node, s.line, s.size = r.long(), r.long(), r.long()
            t = r.byte()
            s.kind, s.union, s.fragment = t & 7, bool(t & 0x80), bool(t & 0x40)
            s.org, s.fixed_bank = r.long(), r.long()
            s.align, s.align_ofs = r.byte(), r.long()
            if s.kind in (ROMX, ROM0):
                s.data = bytearray(r.raw(s.size))
                for _ in range(r.long()):
                    p = Patch()
                    p.node, p.line, p.offset = r.long(), r.long(), r.long()
                    p.pc_section, p.pc_offset, p.kind = r.long(), r.long(), r.byte()
                    p.rpn = self.parse_rpn(r.raw(r.long()))
                    s.patches.append(p)
            self.sections.append(s)
        for s in self.symbols:
            if s.section is not None:
                if s.section < 0:
                    s.section = None
                else:
                    s.section = self.sections[s.section]
                    s.section.symbols.append(s)
        self.assertions = []
        for _ in range(r.long()):
            p = Patch()
            p.node, p.line, p.offset = r.long(), r.long(), r.long()
            p.pc_section, p.pc_offset, p.kind = r.long(), r.long(), r.byte()
            p.rpn = self.parse_rpn(r.raw(r.long()))
            self.assertions.append((p, r.string()))

    @staticmethod
    def parse_rpn(raw):
        r = Reader(raw)
        out = []
        while r.p < len(raw):
            op = r.byte()
            if op == 0x80:
                out.append((op, r.long()))
            elif op in (0x50, 0x81):
                out.append((op, r.long()))
            elif op in (0x51, 0x53, 0x54):
                out.append((op, r.string()))
            elif op in (0x55, 0x56, 0x62):
                out.append((op, r.byte()))
            else:
                out.append((op, None))
        return out

    def where(self, node, line):
        parts = []
        while node != -1:
            parent, pline, kind, name = self.nodes[node]
            parts.append('%s(%d)' % (name, line))
            node, line = parent, pline
        return ' <- '.join(parts)


class Program:
    """A set of object files with imports resolved and expressions evaluable
    once every section has an address and a bank."""

    def __init__(self, paths):
        self.objects = [ObjectFile(p) for p in paths]
        self.exports = {}
        self.sections = []
        self.by_name = {}
        for o in self.objects:
            for s in o.sections:
                self.sections.append(s)
                if s.name in self.by_name:
                    raise SystemExit('duplicate section "%s"' % s.name)
                self.by_name[s.name] = s
            for s in o.symbols:
                if s.kind == 2:
                    if s.name in self.exports:
                        raise SystemExit('duplicate symbol ' + s.name)
                    self.exports[s.name] = s
        for o in self.objects:
            for i, s in enumerate(o.symbols):
                if s.kind == 1:
                    if s.name not in self.exports:
                        s.kind = 'undefined'
                    else:
                        o.symbols[i] = self.exports[s.name]

    def value(self, sym):
        if sym.kind == 'undefined':
            raise KeyError('undefined symbol ' + sym.name)
        if sym.section is None:
            return sym.value
        return sym.section.address + sym.value

    def evaluate(self, obj, patch, symval=None):
        """Value of a patch expression. symval(sym) may override addresses."""
        symval = symval or self.value
        st = []
        for op, arg in patch.rpn:
            if op == 0x80:
                st.append(arg)
            elif op == 0x81:
                if arg == -1:
                    pc = obj.sections[patch.pc_section]
                    st.append(pc.address + patch.pc_offset)
                else:
                    st.append(symval(obj.symbols[arg]))
            elif op == 0x50:
                sym = obj.symbols[arg]
                if sym.kind == 'undefined':
                    raise KeyError('undefined symbol ' + sym.name)
                st.append(sym.section.bank)
            elif op == 0x51:
                st.append(self.by_name[arg].bank)
            elif op == 0x52:
                st.append(obj.sections[patch.pc_section].bank)
            elif op == 0x53:
                st.append(self.by_name[arg].size)
            elif op == 0x54:
                st.append(self.by_name[arg].address)
            elif op == 0x55:
                st.append({WRAM0: 0x2000, ROM0: 0x4000, ROMX: 0x4000}[arg])
            elif op == 0x56:
                st.append({WRAM0: 0xc000, ROM0: 0, ROMX: 0x4000}[arg])
            elif op == 0x60:
                v = st.pop()
                if not (0 <= v <= 0xff or 0xff00 <= v <= 0xffff):
                    raise ValueError('bad ldh operand $%x' % v)
                st.append(v & 0xff)
            elif op == 0x61:
                st.append(st.pop() | 0xc7)
            elif op == 0x62:
                st.append(st.pop() << 3 | arg)
            elif op == 0x70:
                st.append(st.pop() >> 8 & 0xff)
            elif op == 0x71:
                st.append(st.pop() & 0xff)
            elif op == 0x05:
                st.append(-st.pop())
            elif op == 0x13:
                st.append(~st.pop())
            elif op == 0x23:
                st.append(int(not st.pop()))
            else:
                b, a = st.pop(), st.pop()
                st.append(BINARY[op](a, b))
        v, = st
        return v

    def symbols_in(self, obj, patch):
        """(symbols whose value is used, symbols whose bank is used)"""
        return ([obj.symbols[a] for op, a in patch.rpn if op == 0x81 and a != -1],
                [obj.symbols[a] for op, a in patch.rpn if op == 0x50])

    @staticmethod
    def write(data, patch, value, pc):
        o = patch.offset
        if patch.kind == PATCH_BYTE:
            data[o] = value & 0xff
        elif patch.kind == PATCH_WORD:
            data[o:o + 2] = struct.pack('<H', value & 0xffff)
        elif patch.kind == PATCH_LONG:
            data[o:o + 4] = struct.pack('<I', value & 0xffffffff)
        else:
            d = value - (pc + 2)
            if not -128 <= d <= 127:
                raise ValueError('jr out of range (%d)' % d)
            data[o] = d & 0xff
