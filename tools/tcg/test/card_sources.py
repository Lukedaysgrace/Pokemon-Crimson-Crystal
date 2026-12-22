#!/usr/bin/env python3
"""Where every card comes from: makes sure that all of them can be had.

    card_sources.py [--list]

Reads the booster packs and cards in tcg/src, who gives which packs
(data/tcg/rewards.asm and the scripts) and which cards scripts give.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
TYPES = ['GRASS', 'FIRE', 'WATER', 'LIGHTNING', 'FIGHTING', 'PSYCHIC', 'COLORLESS', 'TRAINER', 'ENERGY']


def read(name):
    return (ROOT / name).read_text()


def cards():
    """name -> (id, type, rarity, set)"""
    numbers, value = {}, 0
    for line in read('tcg/src/constants/card_constants.asm').splitlines():
        match = re.match(r'\tconst(_def)?\s*(\w+)?', line)
        if match and match[1]:
            value = int(match[2] or 0)
        elif match:
            numbers[match[2]] = value
            value += 1
    out = {}
    for body in re.split(r'\n(?=\w+Card:|\w+:\n\tdb TYPE)', read('tcg/src/data/cards.asm')):
        kind = re.search(r'db (TYPE_\w+)', body)
        name = re.search(r'\tdb ([A-Z][A-Z0-9_]+)(?: ; id)?\n', body[body.index('; sets') if '; sets' in body else 0:])
        rarity, group = re.search(r'db (\w+) ; rarity', body), re.search(r'db (.*?) ; sets', body)
        if kind and rarity and group and name and name[1] in numbers:
            out[name[1]] = numbers[name[1]], kind[1], rarity[1], group[1].split(' | ')[0].strip()
    return out


def packs():
    """TCG_BOOSTER_* -> (set, the types it can hold)"""
    order = re.findall(r'\tconst (BOOSTER_\w+?_\w+)\s*;', read('tcg/src/constants/booster_constants.asm'))
    order = [name for name in order if 'CARD_TYPE' not in name]
    table = re.findall(r'\tdw (BoosterPack_\w+)', read('tcg/src/engine/booster_packs.asm'))
    assert len(order) == len(table)
    text, out = read('tcg/src/data/booster_packs.asm'), {}
    for constant, label in zip(order, table):
        body = re.search(rf'^{label}::\n(.*?)(?=^\w|\Z)', text, re.M | re.S)[1]
        chances = [int(n) for n in re.findall(r'\tdb\s+(\d+) ;', body)]
        out['TCG_' + constant] = (re.search(r'booster_set (\w+)', body)[1],
                                  {kind for kind, chance in zip(TYPES, chances) if chance},
                                  re.search(r'\tdw (\w+)', body)[1])
    return out


def booster_type(kind):
    kind = kind.replace('TYPE_PKMN_', '')
    if kind.startswith('TYPE_TRAINER'):
        return 'TRAINER'
    return 'ENERGY' if kind.startswith('TYPE_ENERGY') else kind


def main():
    # packs that somebody gives
    given = {}
    text = read('data/tcg/rewards.asm')
    for line in text[text.index('CardBoosterRewards:'):].splitlines():
        for pack in re.findall(r'TCG_BOOSTER_\w+', line):
            given.setdefault(pack, set()).add(line.split(';')[1].strip())
    scripts = {p.name: p.read_text() for p in (ROOT / 'maps').glob('Tcg*.asm')}
    scripts['visitors.asm'] = read('engine/tcg/visitors.asm')
    gifts = {}
    for name, text in scripts.items():
        for pack in re.findall(r'setval (TCG_BOOSTER_\w+)', text):
            given.setdefault(pack, set()).add(name)
        for card in re.findall(r'setval TCG_CARD_(\w+)\n\tspecial ReceiveCard', text):
            gifts.setdefault(card, set()).add(name)
        for card in re.findall(r'card_trade \w+, \w+, TCG_CARD_(\w+)', text):
            gifts.setdefault(card, set()).add(name + ' (trade)')
    prizes = re.search(r'\.Prizes:(.*?)\.End:', read('engine/tcg/progress.asm'), re.S)[1]
    for card in re.findall(r'TCG_CARD_(\w+)', prizes):
        gifts.setdefault(card, set()).add('the Challenge Cup')

    everything, all_packs = cards(), packs()
    assert len(everything) == 228 and set(given) <= set(all_packs)
    # the names that scripts use have the right numbers
    wrong = [name for name, number in re.findall(r'^TCG_CARD_(\w+)\s+EQU (\d+)', read('constants/tcg_constants.asm'), re.M)
             if everything[{'IMAKUNI': 'IMAKUNI_CARD'}.get(name, name)][0] != int(number)]
    missing = []
    for name, (number, kind, rarity, group) in sorted(everything.items(), key=lambda item: item[1][0]):
        sources = sorted(gifts.get(name.replace('IMAKUNI_CARD', 'IMAKUNI'), ()))
        for pack in given:
            held, types, energy = all_packs[pack]
            if booster_type(kind) == 'ENERGY':  # Double Colorless Energy is drawn, from any set
                ok = energy.startswith('Generate') and number <= 6 or energy == name
                ok = ok or number > 6 and 'ENERGY' in types
            else:
                ok = held == group and booster_type(kind) in types
            if ok:
                sources.append(pack[12:])
        if not sources:
            missing.append(name)
        if '--list' in sys.argv:
            print(f'{number:3} {name:28} {", ".join(sources) or "NOWHERE"}')
    print('packs that nobody gives:', ', '.join(sorted(p[12:] for p in set(all_packs) - set(given))) or 'none')
    print('wrong numbers:', wrong or 'none')
    print('cards that cannot be had:', missing or 'none')
    return bool(missing or wrong)


if __name__ == '__main__':
    sys.exit(main())
