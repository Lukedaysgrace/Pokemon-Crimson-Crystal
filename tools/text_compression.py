#!/usr/bin/env python3
"""The model for compressed text (docs/text-compression.md).

    make text-model     fit data/text/compression_model.inc to all text now
    make check-text     read every compressed text back out of the ROM

The method is from Polished Crystal's utils/huffman.py: a Huffman tree for each
common letter that can come before, and codes for common pairs of letters.
"""

import argparse
import collections
import heapq
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODEL = ROOT / 'data/text/compression_model.inc'
OBJECTS = ['home', 'main', 'data/text/common', 'data/maps/map_data', 'data/pokemon/dex_entries',
           'engine/movie/credits', 'engine/overworld/events']

SPACE, NEXT, ESCAPE = 0x7f, 0x4e, 0x5e
FIRST_HIGH_PAIR = ESCAPE + 1
SHIFT = FIRST_HIGH_PAIR - NEXT
NUM_PAIRS = SPACE - SHIFT
CTXT = 0x17
BREAKS = {SPACE, 0x4e, 0x4f, 0x51, 0x55, 0x1f}
VOWELS = {0x80, 0x84, 0x88, 0x8e, 0x94, 0xa0, 0xa4, 0xa8, 0xae, 0xb4}
OWN_TREES = 32


def is_letter(byte):
    return byte == SPACE or 0x80 <= byte <= 0x99 or 0xa0 <= byte <= 0xb9


def is_direct(byte):
    return NEXT <= byte < ESCAPE or byte >= SPACE


def pair_token(index):
    return index if index < NEXT else index + SHIFT


def choose_tokens(data, model):
    """(bits, [(token, byte), ...]) for the shortest way to write data."""
    pairs, contexts, lengths = model
    cost = [0] * (len(data) + 2)
    choice = [None] * len(data)
    for i in range(len(data) - 1, -1, -1):
        bits = lengths[contexts[data[i - 1] if i else SPACE]]
        best, token, step = bits[ESCAPE] + 8 + cost[i + 1], ESCAPE, 1
        if is_direct(data[i]) and data[i] in bits and bits[data[i]] + cost[i + 1] <= best:
            best, token = bits[data[i]] + cost[i + 1], data[i]
        pair = pairs.get(data[i:i + 2])
        if pair in bits and bits[pair] + cost[i + 2] <= best:
            best, token, step = bits[pair] + cost[i + 2], pair, 2
        cost[i], choice[i] = best, (token, step)
    out, i = [], 0
    while i < len(data):
        token, step = choice[i]
        out.append((contexts[data[i - 1] if i else SPACE], token, data[i]))
        i += step
    return cost[0], out


def make_tree(counts):
    """Canonical groups: result[n] has the tokens with codes of n + 1 bits."""
    tokens = sorted((t for t in counts if counts[t] >= 8 and t != ESCAPE), key=lambda t: (-counts[t], t))[:150]
    weights = {t: counts[t] for t in tokens}
    weights[ESCAPE] = 1 + sum(counts.values()) - sum(weights.values())
    if len(weights) == 1:
        weights[SPACE] = 1
    heap = [(w, t, [t]) for t, w in weights.items()]
    heapq.heapify(heap)
    length, serial = collections.Counter(), 256
    while len(heap) > 1:
        (w1, _, a), (w2, _, b) = heapq.heappop(heap), heapq.heappop(heap)
        length.update(a + b)
        heapq.heappush(heap, (w1 + w2, serial, a + b))
        serial += 1
    assert max(length.values()) <= 16, 'a code is too long for the assembler to add up'
    return [sorted(t for t in length if length[t] == n) for n in range(1, max(length.values()) + 1)]


def tree_lengths(tree):
    return {t: n for n, group in enumerate(tree, 1) for t in group}


def fit(texts):
    before, next_to = collections.Counter(), collections.Counter()
    for data in texts:
        before.update(b for b in data[:-1] if b not in BREAKS)
        next_to.update(data[i:i + 2] for i in range(len(data) - 1)
                       if is_letter(data[i]) and is_letter(data[i + 1]))
    ranked = lambda counts: sorted(counts, key=lambda k: (-counts[k], k))
    pairs = {pair: pair_token(i) for i, pair in enumerate(ranked(next_to)[:NUM_PAIRS])}
    contexts = [0 if b in BREAKS else 1 if b in VOWELS else 2 for b in range(256)]
    for i, b in enumerate(ranked(before)[:OWN_TREES], 3):
        contexts[b] = i
    everything = {t: 1 for t in range(256)}
    lengths = [everything] * (3 + OWN_TREES)
    best = None
    for _ in range(12):
        counts, size = [collections.Counter() for _ in lengths], 0
        for data in texts:
            bits, tokens = choose_tokens(data, (pairs, contexts, lengths))
            size += min(len(data), 1 + (bits + 7) // 8)
            for tree, token, _ in tokens:
                counts[tree][token] += 1
        if lengths[0] is not everything:
            size += sum(2 + len(group) for tree in trees for group in tree)
            if best is None or size < best[0]:
                best = size, trees
        trees = [make_tree(c) for c in counts]
        lengths = [tree_lengths(tree) for tree in trees]
    return pairs, contexts, best[1]


def write_model(pairs, contexts, trees):
    lines = ['; Made by tools/text_compression.py (`make text-model`).',
             '; Used twice: the encoder and the decoder each say what the x_ macros do.', '', 'MACRO text_pairs']
    lines += [f'\tx_text_pair ${p[0]:02x}, ${p[1]:02x}' for p in pairs]
    lines += ['ENDM', '', 'MACRO text_contexts ; the tree to use after each character']
    lines += ['\tx_text_contexts ' + ', '.join(map(str, contexts[i:i + 16])) for i in range(0, 256, 16)]
    lines += ['ENDM', '', f'DEF NUM_TEXT_TREES EQU {len(trees)}']
    for i, tree in enumerate(trees):
        lines += [f'MACRO text_tree_{i}']
        lines += [('\tx_text_codes ' + ', '.join(f'${t:02x}' for t in group)).rstrip() for group in tree]
        lines += ['ENDM']
    MODEL.write_text('\n'.join(lines) + '\n')


def read_model():
    pairs, contexts, trees = {}, [], []
    for line in MODEL.read_text().splitlines():
        numbers = [int(n.strip().lstrip('$'), 16 if '$' in n else 10)
                   for n in line.split(' ', 1)[1].split(',')] if line.startswith('\tx_text_') and ' ' in line else []
        if line.startswith('\tx_text_pair '):
            pairs[bytes(numbers)] = pair_token(len(pairs))
        elif line.startswith('\tx_text_contexts '):
            contexts += numbers
        elif line.startswith('MACRO text_tree_'):
            trees.append([])
        elif line.startswith('\tx_text_codes'):
            trees[-1].append(numbers)
    return pairs, contexts, trees


def corpus(rgbasm):
    """[(label, text)] for all text that may be compressed."""
    out = []
    for name in OBJECTS:
        run = subprocess.run([rgbasm, '-D', 'TEXT_CORPUS', '-D', 'RAW_TEXT', '-o', '/dev/null', name + '.asm'],
                             cwd=ROOT, capture_output=True, text=True)
        if run.returncode:
            sys.exit(run.stderr[:3000])
        for line in run.stdout.splitlines():
            if line.startswith('TEXT '):
                _, label, data = line.split(' ')
                out.append((label, bytes.fromhex(data)))
    return out


def decode(rom, at, model):
    pairs, contexts, trees = model
    second = {token: pair for pair, token in pairs.items()}
    codes = [{} for _ in trees]
    for table, tree in zip(codes, trees):
        code = 0
        for n, group in enumerate(tree, 1):
            code <<= 1
            for token in group:
                table[n, code] = token
                code += 1
    out, bit = bytearray(), 0

    def read(n):
        nonlocal bit
        value = 0
        for _ in range(n):
            value = value << 1 | rom[at + bit // 8] >> (7 - bit % 8) & 1
            bit += 1
        return value
    while not out or out[-1] not in (0x50, 0x57, 0x58):
        table = codes[contexts[out[-1] if out else SPACE]]
        code, n = 0, 0
        while (n, code) not in table:
            code, n = code << 1 | read(1), n + 1
        token = table[n, code]
        if token == ESCAPE:
            out.append(read(8))
        elif token in second:
            out += second[token]
        else:
            out.append(token)
    return bytes(out), at + (bit + 7) // 8


def check(texts, rom_path):
    """Every text must be in the ROM behind its label, whole."""
    rom = Path(rom_path).read_bytes()
    symbols = {}
    for line in Path(rom_path).with_suffix('.sym').read_text().splitlines():
        if m := re.match(r'([0-9a-f]+):([0-9a-f]{4}) (\S+)', line):
            symbols.setdefault(m[3], int(m[1], 16) * 0x4000 + (int(m[2], 16) & 0x3fff))
    model = read_model()
    position, packed, raw, stored = {}, 0, 0, 0
    for label, data in texts:
        start = position.get(label, symbols.get(label))
        if start is None:
            sys.exit(f'{label} is not in {rom_path}')
        # the texts of one label are in order, with commands between them
        for at in range(start, start + 600):
            if rom[at] != 0:
                continue
            if rom[at + 1] == CTXT:
                text, end = decode(rom, at + 2, model)
            else:
                text, end = rom[at + 1:at + 1 + len(data)], at + 1 + len(data)
            if text == data:
                break
        else:
            sys.exit(f'{label}: the text in the ROM is not {data.hex()}')
        position[label] = end
        packed += rom[at + 1] == CTXT
        raw += len(data)
        stored += end - at - 1
    print(f'{len(texts):,} texts are right, {packed:,} of them compressed: {raw:,} bytes became {stored:,}')


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--rgbasm', default='rgbds/rgbasm')
    parser.add_argument('--check', metavar='ROM', nargs='+')
    args = parser.parse_args()
    texts = corpus(args.rgbasm)
    if args.check:
        for rom in args.check:
            check(texts, rom)
        return
    data = [t for _, t in texts]
    pairs, contexts, trees = fit(data)
    write_model(pairs, contexts, trees)
    lengths = [tree_lengths(tree) for tree in trees]
    size = sum(min(len(t), 1 + (choose_tokens(t, (pairs, contexts, lengths))[0] + 7) // 8) for t in data)
    print(f'{len(data):,} texts: {sum(map(len, data)):,} bytes will take {size:,}, and the model '
          f'{sum(2 + len(g) for tree in trees for g in tree) + 2 * len(trees) + 256 + 2 * len(pairs):,}')


if __name__ == '__main__':
    main()
