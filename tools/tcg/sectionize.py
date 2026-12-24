#!/usr/bin/env python3
"""Split TCG source into one ROMX section per relocatable piece.

usage: sectionize.py <src dir> <build dir> <list file>

The TCG sources are written as a few huge sections. tools/tcg/link.py can only
move or drop whole sections, so this writes copies of the listed files with a
SECTION line in front of every global label that nothing falls into: that is,
whose previous statement is an unconditional jump or return, or data. The
sources themselves stay readable and unchanged.

Pieces are named "file@Label", with "#data" after it when they start with data.

The list file names one file or directory per line. "keep" after a file name
means it stays one section (tables that are indexed across labels), "whole"
that the original file is used (it has a LOAD block, for instance).
"""

import re
import sys
from pathlib import Path

LABEL = re.compile(r'^([A-Za-z_][\w#$@]*)::?(?!:)(.*)$')
END = re.compile(r'^(ret|reti|retbc|jp\s+[^,]+|jr\s+[^,]+)$')
DATA = re.compile(r'^(d[bwln]|ds|dbw|dwb|tx|textitem|textpointer|INCBIN|cursor_transition|'
                  r'gbpal|rgb|energy|card_item|deck_list_end|bigdw|menu_params|frame_\w+|anim_\w+)\b')


CODE = set("""adc add and bit call ccf cp cpl daa dec di ei halt inc jp jr ld ldh nop or pop push
res ret reti rl rla rlc rlca rr rra rrc rrca rst sbc scf set sla sra srl stop sub swap xor
farcall bank1call ldtx lb ldgbpal ldfw retbc debug_nop get_turn_duelist_var cp16 cphl
lda_id""".split())
NEITHER = re.compile(r'^(IF|ELSE|ELIF|ENDC|DEF|ASSERT|table_width|REPT|ENDR|deck_list_start|vc_\w+)\b')


def statement(line):
    """The line without comment or indentation."""
    out, quote = '', False
    for c in line:
        if c == '"':
            quote = not quote
        if c == ';' and not quote:
            break
        out += c
    return out.strip()


def is_code(lines):
    """Whether the first statement in these lines is an instruction."""
    for line in lines:
        s = statement(line)
        m = LABEL.match(s)
        if m:
            s = m.group(2).strip()
        if s.startswith('.'):
            s = (s.split(None, 1) + [''])[1]
        if s and not NEITHER.match(s):
            return s.split()[0].lower() in CODE
    return False


def split(text, stem, keep):
    out = []
    n = 0
    previous = 'start'  # start / end / data / code
    macro = 0
    lines = text.split('\n')
    for i, line in enumerate(lines):
        s = statement(line)
        m = LABEL.match(line)
        if m and not macro:
            if previous == 'start' or (not keep and previous in ('end', 'data')):
                kind = '' if is_code(lines[i:]) else '#data'
                out.append('SECTION "%s@%s%s", ROMX' % (stem, m.group(1), kind))
                n += 1
            s = m.group(2).split(';')[0].strip()
            if s:
                previous = 'data' if DATA.match(s) else 'code'
            elif previous != 'data':
                previous = 'code'
            else:
                previous = 'label'
            out.append(line)
            continue
        out.append(line)
        if s.startswith('SECTION'):
            previous = 'start'
            continue
        if not s or s.startswith('.') or macro and not s.startswith('ENDM'):
            if s.startswith('.') and not macro:
                # a local label: something may jump here, so whatever follows
                # decides; the label itself does not end a piece
                rest = s.split(None, 1)
                previous = 'code'
                if len(rest) > 1 and DATA.match(rest[1]):
                    previous = 'data'
            continue
        if s.startswith('INCLUDE'):
            if previous == 'code':
                raise SystemExit('%s: code falls into %s' % (stem, s))
            previous = 'data'
        elif re.match(r'MACRO\b', s):
            macro += 1
        elif s.startswith('ENDM'):
            macro -= 1
        elif re.match(r'(IF|ELSE|ELIF|ENDC|DEF|ASSERT|table_width|assert_|const|vc_|REPT|ENDR|SHIFT|EXPORT|deck_list_start)', s):
            pass
        elif END.match(s):
            previous = 'end'
        elif DATA.match(s):
            previous = 'data'
        else:
            previous = 'code'
    return '\n'.join(out), n


def main():
    src, build, listing = map(Path, sys.argv[1:])
    total = 0
    names, whole = [], set()
    for line in listing.read_text().split('\n'):
        line = line.split('#')[0].split()
        if not line:
            continue
        if 'whole' in line[1:]:
            whole.add(line[0])
            continue
        keep = 'keep' in line[1:]
        if (src / line[0]).is_dir():
            names += [(str(p.relative_to(src)), False) for p in sorted((src / line[0]).rglob('*.asm'))]
        else:
            names.append((line[0], keep))
    for name, keep in names:
        if name in whole:
            continue
        text = (src / name).read_text()
        stem = name[:-4].replace('engine/', '').replace('duel/', '')
        result, n = split(text, stem, keep)
        total += n
        target = build / name
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists() or target.read_text() != result:
            target.write_text(result)
    print('sectionize: %d sections' % total)


if __name__ == '__main__':
    main()
